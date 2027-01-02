import Lean
import LeaVenTex.Render

namespace LeaVenTex

open Lean

inductive ItemKind where
  | theorem
  | definition
  | axiom
  | opaque
  | inductive
  | structure
  | instance
  deriving Repr, DecidableEq, Inhabited

namespace ItemKind

def label : ItemKind → String
  | .theorem => "Theorem"
  | .definition => "Definition"
  | .axiom => "Axiom"
  | .opaque => "Opaque declaration"
  | .inductive => "Inductive type"
  | .structure => "Structure"
  | .instance => "Instance"

def lowerLabel : ItemKind → String
  | .theorem => "theorem"
  | .definition => "definition"
  | .axiom => "axiom"
  | .opaque => "opaque declaration"
  | .inductive => "inductive type"
  | .structure => "structure"
  | .instance => "instance"

end ItemKind

structure Item where
  name : Name
  kind : ItemKind
  type : Expr
  source : String
  proofSource? : Option String := none
  range? : Option SourceRange := none
  constructors : Array (Name × Expr) := #[]
  fields : Array (Name × Expr) := #[]
  deriving Inhabited

structure ExtractResult where
  items : Array Item := #[]
  errors : Array String := #[]
  messages : Array String := #[]
  diagnostics : Array Diagnostic := #[]
  env? : Option Environment := none

def isPrivateName (n : Name) : Bool :=
  n.components.any fun c =>
    let s := c.toString
    s.startsWith "_private" || s.startsWith "_uniq"

/-- Take the source text covered by a syntax node. -/
def sourceOf (input : String) (stx : Syntax) : String :=
  match stx.getRange? with
  | some range =>
    let start := range.start.byteIdx
    let stop := range.stop.byteIdx
    if start <= stop && stop <= input.utf8ByteSize then
      (String.fromUTF8! (input.toByteArray.extract start stop)).trimAscii.copy
    else ""
  | none => ""

/-- Convert a syntax node's byte range into 1-based line / 0-based column positions. -/
def sourceRangeOf (fileMap : FileMap) (stx : Syntax) : Option SourceRange :=
  stx.getRange?.map fun r =>
    let s := fileMap.toPosition r.start
    let e := fileMap.toPosition r.stop
    { «start» := { line := s.line, column := s.column }
      «end» := { line := e.line, column := e.column } }

def identOfSyntax (stx : Syntax) : Option Name :=
  if stx.isIdent then
    some stx.getId
  else
    match stx.getArgs.find? (·.isIdent) with
    | some id => some id.getId
    | none => none

/-- Find a declaration identifier nested inside optional parser nodes. -/
partial def findDeclIdSyntax (stx : Syntax) : Option Syntax :=
  if stx.getKind == ``Parser.Command.declId then
    some stx
  else
    stx.getArgs.findSome? findDeclIdSyntax

/-- The declared name of a declaration, when it has a source-level name. -/
def declNameOf (decl : Syntax) : Option Name :=
  if decl.getKind == ``Parser.Command.«instance» then
    (findDeclIdSyntax decl).bind identOfSyntax
  else if decl.getNumArgs < 2 then
    none
  else
    identOfSyntax decl[1]

def declarationKind? (decl : Syntax) : Option ItemKind :=
  let k := decl.getKind
  if k == ``Parser.Command.«theorem» then some .theorem
  else if k == ``Parser.Command.definition ||
      k == ``Parser.Command.«abbrev» then some .definition
  else if k == ``Parser.Command.«axiom» then some .axiom
  else if k == ``Parser.Command.«opaque» then some .opaque
  else if k == ``Parser.Command.«inductive» then some .inductive
  else if k == ``Parser.Command.classInductive ||
      k == ``Parser.Command.«structure» then some .structure
  else if k == ``Parser.Command.«instance» then some .instance
  else none

def isDeclVal (stx : Syntax) : Bool :=
  stx.getKind == ``Parser.Command.declValSimple ||
  stx.getKind == ``Parser.Command.declValEqns ||
  stx.getKind == ``Parser.Command.whereStructInst

def proofSourceOf (input : String) (decl : Syntax) : Option String :=
  match decl.getArgs.find? isDeclVal with
  | some val =>
    let text := sourceOf input val
    let text :=
      if text.startsWith ":=" then (text.drop 2).trimAscii.copy else text
    some text
  | none => none

def kindOfConstant (env : Environment) (ci : ConstantInfo) : Option ItemKind :=
  match ci with
  | .thmInfo _ => some .theorem
  | .defnInfo _ => some .definition
  | .axiomInfo _ => some .axiom
  | .opaqueInfo _ => some .opaque
  | .inductInfo _ =>
      if Lean.isStructure env ci.name then
        some .structure
      else
        some .inductive
  | _ => none

structure ScopeState where
  stack : Array Name := #[]
  current : Name := .anonymous

/-- Elaborate a Lean source string and extract its user-written declarations. -/
unsafe def extractFile (input : String) (fileName : String) : IO ExtractResult := do
  -- Editors on Windows frequently prepend a UTF-8 byte-order mark.
  let input := if input.startsWith "\uFEFF" then (input.drop 1).copy else input
  -- `processHeader` disables initializer execution again when it finishes, so a
  -- second conversion in the same process must re-enable it before importing.
  enableInitializersExecution
  let inputCtx := Parser.mkInputContext input fileName
  let (header, parserState, headerMessages) ← Parser.parseHeader inputCtx
  let (env, headerMessages) ←
    Elab.processHeader header {} headerMessages inputCtx (mainModule := `LeaVenTexInput)
  let state ←
    Elab.IO.processCommands inputCtx parserState (Elab.Command.mkState env headerMessages {})
  let mut errors : Array String := #[]
  let mut messages : Array String := #[]
  let mut diagnostics : Array Diagnostic := #[]
  for msg in state.commandState.messages.toList do
    let text ← msg.toString
    let rawMsg := (← msg.data.toString).trimAscii.copy
    let startPos : SourcePos := { line := msg.pos.line, column := msg.pos.column }
    let endPos : SourcePos := match msg.endPos with
      | some p => { line := p.line, column := p.column }
      | none => startPos
    let diagRange : SourceRange := { «start» := startPos, «end» := endPos }
    match msg.severity with
    | .error =>
      errors := errors.push text
      diagnostics := diagnostics.push {
        severity := .error
        message := rawMsg
        file := some msg.fileName
        range := some diagRange
      }
    | .warning =>
      messages := messages.push text
      diagnostics := diagnostics.push {
        severity := .warning
        message := rawMsg
        file := some msg.fileName
        range := some diagRange
      }
    | .information => pure ()
  let mut items : Array Item := #[]
  if !errors.isEmpty then
    return { items, errors, messages, diagnostics }
  let mut scope : ScopeState := {}
  for cmd in state.commands do
    let k := cmd.getKind
    if k == ``Parser.Command.namespace then
      if cmd.getNumArgs >= 2 then
        match identOfSyntax cmd[1] with
        | some n =>
          scope := {
            stack := scope.stack.push scope.current
            current := scope.current ++ n }
        | none => pure ()
    else if k == ``Parser.Command.section || k == ``Parser.Command.mutual then
      scope := { scope with stack := scope.stack.push scope.current }
    else if k == ``Parser.Command.end then
      match scope.stack.back? with
      | some previous =>
        scope := { stack := scope.stack.pop, current := previous }
      | none => pure ()
    else if k == ``Parser.Command.declaration then
      let decl := cmd[1]
      match declarationKind? decl, declNameOf decl with
      | some syntaxKind, some shortName =>
        let fullName := scope.current ++ shortName
        if !isPrivateName fullName then
          let env := state.commandState.env
          match env.find? fullName with
          | some ci =>
            let kind :=
              if syntaxKind == .instance then
                some .instance
              else
                kindOfConstant env ci
            match kind with
            | some itemKind =>
              let source := sourceOf input cmd
              let proofSource? :=
                if itemKind == .theorem then
                  proofSourceOf input decl
                else
                  none
              let range? := sourceRangeOf inputCtx.fileMap cmd

              let constructors : Array (Name × Expr) :=
                match ci with
                | .inductInfo info =>
                    info.ctors.toArray.filterMap fun ctorName =>
                      match env.find? ctorName with
                      | some ctorInfo => some (ctorName, ctorInfo.type)
                      | none => none
                | _ => #[]

              let fields : Array (Name × Expr) :=
                if itemKind == .structure then
                  (Lean.getStructureFields env fullName).filterMap fun fieldName =>
                    match Lean.getProjFnForField? env fullName fieldName with
                    | some projName =>
                        match env.find? projName with
                        | some fieldInfo => some (fieldName, fieldInfo.type)
                        | none => none
                    | none => none
                else
                  #[]

              items := items.push {
                name := fullName
                kind := itemKind
                type := ci.type
                source := source
                proofSource? := proofSource?
                range? := range?
                constructors := constructors
                fields := fields
              }
            | none => pure ()
          | none => pure ()
      | _, _ => pure ()
  return { items, errors, messages, diagnostics, env? := some state.commandState.env }

end LeaVenTex
