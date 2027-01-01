import Lean
import LeaVenTex.Config

namespace LeaVenTex

open Lean

/-! ## Warnings and renderer state -/

structure Warning where
  declName : Option Name := none
  message : String
  deriving Repr, Inhabited

structure RenderState where
  cfg : Config := {}
  declName : Option Name := none
  warnings : Array Warning := #[]
  errors : Array String := #[]
  locals : NameSet := {}

abbrev RM := StateM RenderState

private def warn (message : String) : RM Unit := do
  let s ← get
  set { s with warnings := s.warnings.push { declName := s.declName, message } }

private def fail (message : String) : RM Unit := do
  let s ← get
  set { s with errors := s.errors.push message }

/-! ## Precedence-aware LaTeX fragments -/

structure Rendered where
  tex : String
  prec : Nat
  deriving Repr, Inhabited

/-- Higher numbers bind more tightly. -/
def pLambda : Nat := 3
/-- `cases` has no closing delimiter, so text after a `match` reads as part of a row. -/
def pMatch : Nat := 2
def pQuant : Nat := 5
def pIff : Nat := 10
def pImpl : Nat := 20
def pOr : Nat := 30
def pAnd : Nat := 35
def pNot : Nat := 40
def pRel : Nat := 50
def pSet : Nat := 55
def pAdd : Nat := 60
def pNeg : Nat := 61
def pMul : Nat := 70
def pComp : Nat := 75
def pPow : Nat := 80
def pApp : Nat := 90
def pAtom : Nat := 100

inductive Assoc where
  | left
  | right
  | none
  deriving Repr, DecidableEq

def childTex (r : Rendered) (prec : Nat) (sameNeedsParens : Bool) : String :=
  if r.prec < prec || (sameNeedsParens && r.prec == prec) then
    "(" ++ r.tex ++ ")"
  else
    r.tex

def mkBin (op : String) (prec : Nat) (assoc : Assoc) (a b : Rendered) : Rendered :=
  let leftSame  := assoc == .right
  let rightSame := assoc == .left
  { tex := childTex a prec leftSame ++ " " ++ op ++ " " ++ childTex b prec rightSame
    prec }

def appArg (r : Rendered) : String :=
  if r.prec < pApp then "(" ++ r.tex ++ ")" else r.tex

/-- A position followed by its own delimiter, such as `in` or a comma. Only a `match` needs parentheses. -/
def delimited (r : Rendered) : String := childTex r pLambda (sameNeedsParens := false)

/-- Body of a big operator: an open-ended `let` or `\lambda` would swallow what follows the sum. -/
def bigOpBody (r : Rendered) : String := childTex r pQuant (sameNeedsParens := false)

/-! ## Text and name escaping -/

def texEscapeChar (c : Char) : String :=
  match c with
  | '\\' => "\\textbackslash{}"
  | '{'  => "\\{"
  | '}'  => "\\}"
  | '_'  => "\\_"
  | '%'  => "\\%"
  | '&'  => "\\&"
  | '#'  => "\\#"
  | '$'  => "\\$"
  | '^'  => "\\textasciicircum{}"
  | '~'  => "\\textasciitilde{}"
  | 'α'  => "\\alpha{}"
  | 'β'  => "\\beta{}"
  | 'γ'  => "\\gamma{}"
  | 'δ'  => "\\delta{}"
  | 'ε'  => "\\epsilon{}"
  | 'ζ'  => "\\zeta{}"
  | 'η'  => "\\eta{}"
  | 'θ'  => "\\theta{}"
  | 'ι'  => "\\iota{}"
  | 'κ'  => "\\kappa{}"
  | 'λ'  => "\\lambda{}"
  | 'μ'  => "\\mu{}"
  | 'ν'  => "\\nu{}"
  | 'ξ'  => "\\xi{}"
  | 'π'  => "\\pi{}"
  | 'ρ'  => "\\rho{}"
  | 'σ'  => "\\sigma{}"
  | 'τ'  => "\\tau{}"
  | 'υ'  => "\\upsilon{}"
  | 'φ'  => "\\phi{}"
  | 'χ'  => "\\chi{}"
  | 'ψ'  => "\\psi{}"
  | 'ω'  => "\\omega{}"
  | 'Γ'  => "\\Gamma{}"
  | 'Δ'  => "\\Delta{}"
  | 'Θ'  => "\\Theta{}"
  | 'Λ'  => "\\Lambda{}"
  | 'Ξ'  => "\\Xi{}"
  | 'Π'  => "\\Pi{}"
  | 'Σ'  => "\\Sigma{}"
  | 'Υ'  => "\\Upsilon{}"
  | 'Φ'  => "\\Phi{}"
  | 'Ψ'  => "\\Psi{}"
  | 'Ω'  => "\\Omega{}"
  | c    => c.toString

def texEscapeText (s : String) : String :=
  s.toList.foldl (fun acc c => acc ++ texEscapeChar c) ""

/-- LaTeX math spelling for Unicode characters that commonly occur in Lean source. -/
def texListingMath (c : Char) : Option String :=
  match c with
  | '∀' => some "\\forall"
  | '∃' => some "\\exists"
  | '⟨' => some "\\langle"
  | '⟩' => some "\\rangle"
  | '→' => some "\\to"
  | '←' => some "\\leftarrow"
  | '↔' => some "\\leftrightarrow"
  | '↦' => some "\\mapsto"
  | '∧' => some "\\land"
  | '∨' => some "\\lor"
  | '¬' => some "\\neg"
  | '≤' => some "\\le"
  | '≥' => some "\\ge"
  | '≠' => some "\\neq"
  | '≈' => some "\\approx"
  | '≡' => some "\\equiv"
  | '∼' => some "\\sim"
  | '×' => some "\\times"
  | '·' => some "\\cdot"
  | '∘' => some "\\circ"
  | '∈' => some "\\in"
  | '∉' => some "\\notin"
  | '⊆' => some "\\subseteq"
  | '⊂' => some "\\subset"
  | '∪' => some "\\cup"
  | '∩' => some "\\cap"
  | '∅' => some "\\emptyset"
  | 'ℕ' => some "\\mathbb{N}"
  | 'ℤ' => some "\\mathbb{Z}"
  | 'ℚ' => some "\\mathbb{Q}"
  | 'ℝ' => some "\\mathbb{R}"
  | 'ℂ' => some "\\mathbb{C}"
  | '⊤' => some "\\top"
  | '⊥' => some "\\bot"
  | '⊢' => some "\\vdash"
  | 'Σ' => some "\\Sigma"
  | 'Π' => some "\\Pi"
  | 'λ' => some "\\lambda"
  | '∞' => some "\\infty"
  | '∂' => some "\\partial"
  | '∫' => some "\\int"
  | '∑' => some "\\sum"
  | '∏' => some "\\prod"
  | '√' => some "\\sqrt{\\ }"
  | 'α' => some "\\alpha"
  | 'β' => some "\\beta"
  | 'γ' => some "\\gamma"
  | 'δ' => some "\\delta"
  | 'ε' => some "\\epsilon"
  | 'ζ' => some "\\zeta"
  | 'η' => some "\\eta"
  | 'θ' => some "\\theta"
  | 'ι' => some "\\iota"
  | 'κ' => some "\\kappa"
  | 'μ' => some "\\mu"
  | 'ν' => some "\\nu"
  | 'ξ' => some "\\xi"
  | 'π' => some "\\pi"
  | 'ρ' => some "\\rho"
  | 'σ' => some "\\sigma"
  | 'τ' => some "\\tau"
  | 'υ' => some "\\upsilon"
  | 'φ' => some "\\phi"
  | 'χ' => some "\\chi"
  | 'ψ' => some "\\psi"
  | 'ω' => some "\\omega"
  | 'Γ' => some "\\Gamma"
  | 'Δ' => some "\\Delta"
  | 'Θ' => some "\\Theta"
  | 'Λ' => some "\\Lambda"
  | 'Ξ' => some "\\Xi"
  | 'Υ' => some "\\Upsilon"
  | 'Φ' => some "\\Phi"
  | 'Ψ' => some "\\Psi"
  | 'Ω' => some "\\Omega"
  | _ => none

/-- Prepare text for a `lstlisting` that uses `escapeinside={(*@}{@*)}`.

ASCII passes through verbatim; Unicode notation is wrapped in a LaTeX escape so
that the listing shows the right symbol and still compiles with pdfLaTeX. -/
def texListing (s : String) : String :=
  s.toList.foldl (fun acc c =>
    if c.toNat < 128 then
      acc.push c
    else
      match texListingMath c with
      | some tex => acc ++ "(*@\\ensuremath{" ++ tex ++ "}@*)"
      | none => acc ++ "(*@\\texttt{U+" ++ toString c.toNat ++ "}@*)"
  ) ""

def texName (n : Name) : String :=
  let s := String.intercalate "." (n.components.map (fun c => c.toString))
  "\\operatorname{" ++ texEscapeText s ++ "}"

def texLevel : Level → String
  | .zero => "0"
  | .succ l => "\\mathrm{succ}(" ++ texLevel l ++ ")"
  | .max a b => "\\max(" ++ texLevel a ++ ", " ++ texLevel b ++ ")"
  | .imax a b => "\\mathrm{imax}(" ++ texLevel a ++ ", " ++ texLevel b ++ ")"
  | .param n => texEscapeText n.toString
  | .mvar _ => "?"

/-! ## Binder context -/

structure Ctx where
  names : List (Name × String) := []
  env? : Option Environment := none

def Ctx.push (ctx : Ctx) (n : Name) (display : String) : Ctx :=
  { ctx with names := (n, display) :: ctx.names }

def Ctx.lookup (ctx : Ctx) (i : Nat) : String :=
  match ctx.names[i]? with
  | some (_, s) => s
  | none => "x_{" ++ toString i ++ "}"

def lastComponent? (n : Name) : Option String :=
  match n.components.getLast? with
  | some c => some c.toString
  | none => none

def validBinderName (s : String) : Bool :=
  !s.isEmpty && !s.startsWith "_" && !s.contains '✝' && s != "inst" && s != "this"

def fallbackBinderBase (ty : Expr) : String :=
  match ty.getAppFn with
  | .const `Nat _ => "n"
  | .const `Int _ => "z"
  | .const `Rat _ => "q"
  | .const `Real _ => "x"
  | .const `Complex _ => "z"
  | .const `Bool _ => "b"
  | .const `Prop _ => "h"
  | .const `List _ => "xs"
  | .const `Set _ => "s"
  | .const `Function _ => "f"
  | _ => "x"

def freshDisplay (ctx : Ctx) (base : String) : String :=
  if ctx.names.any (fun (_, s) => s == base) then
    base ++ "_" ++ toString ctx.names.length
  else
    base

/-- The name the user wrote for a binder, if it has a usable one. -/
def userBinderName? (n : Name) : Option String :=
  -- The last component of a macro-scoped name such as `_` is a number.
  if n.hasMacroScopes then none else (lastComponent? n).filter validBinderName

def binderDisplay (ctx : Ctx) (n : Name) (ty : Expr) : String :=
  freshDisplay ctx ((userBinderName? n).getD (fallbackBinderBase ty))

/-! ## Match expressions -/

structure MatchAlt where
  /-- Names and types of the alternative's binders, outermost first. -/
  binders : Array (Name × Expr) := #[]
  patterns : Array Expr
  body : Expr

structure MatchParts where
  discrs : Array Expr
  alts : Array MatchAlt
  /-- Arguments applied to the result of the match. -/
  extra : Array Expr

/-- Pair an alternative with its patterns. The matcher gives alternative `fun xs => body` the type
`∀ xs, motive patterns`, so both sides are opened together and share the same bound variables. -/
partial def matchAlt? (motive : FVarId) (type alt : Expr)
    (binders : Array (Name × Expr) := #[]) : Option MatchAlt :=
  match type.consumeMData, alt.consumeMData with
  | .forallE _ _ type _, .lam n ty body _ => matchAlt? motive type body (binders.push (n, ty))
  | type, body =>
    if type.getAppFn == .fvar motive then
      some { binders, patterns := type.getAppArgs, body }
    else none

/-- Recover the source form of a `match`, which elaborates to an application of a generated matcher
`f.match_1 params motive discrs alts`. Returns `none` for any shape that cannot be shown faithfully,
including `match h : x with`, whose `h` has no place in the output. -/
def matchParts? (env : Environment) (name : Name) (args : Array Expr) : Option MatchParts := do
  let info ← Meta.Match.Extension.getMatcherInfo? env name
  let ci ← env.find? name
  guard (args.size >= info.arity && info.numAlts > 0)
  guard (info.discrInfos.all (·.hName?.isNone))
  let motive : FVarId := ⟨`motive⟩
  let mut type := ci.type
  let mut alts := #[]
  for i in [0:info.arity] do
    let .forallE _ dom body _ := type | none
    if i >= info.getFirstAltPos then
      alts := alts.push (← matchAlt? motive dom args[i]!)
    type := body.instantiate1 (if i == info.getMotivePos then .fvar motive else args[i]!)
  return {
    discrs := args.extract info.getFirstDiscrPos info.getFirstAltPos
    alts
    extra := args.extract info.arity args.size }

/-! ## Generic helpers -/

def lastArg (args : Array Expr) (i : Nat) : Expr :=
  if i < args.size then args[args.size - 1 - i]! else mkSort .zero

def hasArgs (args : Array Expr) (n : Nat) : Bool := args.size >= n

def collectBinderInfos (ty : Expr) : Array BinderInfo :=
  go ty #[]
where
  go : Expr → Array BinderInfo → Array BinderInfo
    | .forallE _ _ body bi, acc => go body (acc.push bi)
    | _, acc => acc

def binderInfosFor (env? : Option Environment) (name : Name) (n : Nat) : Array BinderInfo :=
  match env? with
  | none => #[]
  | some env =>
    match env.find? name with
    | some ci =>
      let bis := collectBinderInfos ci.type
      bis.extract 0 (Nat.min n bis.size)
    | none => #[]

/-- The explicit arguments of a constant application, dropping implicit and instance arguments. -/
def explicitArgs (ctx : Ctx) (name : Name) (args : Array Expr) : Array Expr :=
  let bis := binderInfosFor ctx.env? name args.size
  if bis.isEmpty then
    args
  else
    (args.toList.zip (List.range args.size)).filterMap (fun (a, i) =>
      match bis[i]? with
      | some .default => some a
      | some _ => none
      | none => some a) |>.toArray

partial def collectListElements (e : Expr) : Option (List Expr) :=
  match e.getAppFn with
  | .const `List.nil _ => some []
  | .const `List.cons _ =>
    let args := e.getAppArgs
    if args.size >= 2 then
      let head := lastArg args 1
      let tail := lastArg args 0
      match collectListElements tail with
      | some rest => some (head :: rest)
      | none => none
    else none
  | _ => none

/-! ## Rendering expressions -/

structure QGroup where
  names : Array String := #[]
  tyTex : String := ""
  bi : BinderInfo := .default
  deriving Repr, Inhabited

def finishQuant (groups : Array QGroup) (body : Rendered) : Rendered :=
  if groups.isEmpty then body
  else
    let specs := groups.toList.map fun g =>
      let ns := String.intercalate "\\ " g.names.toList
      match g.bi with
      | .default => ns ++ " : " ++ g.tyTex
      | .implicit => "\\{" ++ ns ++ " : " ++ g.tyTex ++ "\\}"
      | .strictImplicit => "\\{" ++ ns ++ " : " ++ g.tyTex ++ "\\}"
      | .instImplicit => "[" ++ ns ++ " : " ++ g.tyTex ++ "]"
    { tex := "\\forall\\ " ++ String.intercalate ",\\ " specs ++ ",\\ " ++ body.tex
      prec := pQuant }

mutual
partial def applyExtra (ctx : Ctx) (r : Rendered) (extra : Array Expr) : RM Rendered := do
  if extra.isEmpty then
    return r
  else
    let rs ← extra.mapM (renderExpr ctx)
    let fnTex := if r.prec < pApp then "(" ++ r.tex ++ ")" else r.tex
    let argTex := String.intercalate ", " (rs.toList.map appArg)
    return { tex := fnTex ++ "(" ++ argTex ++ ")", prec := pApp }

partial def renderExpr (ctx : Ctx) (e : Expr) : RM Rendered := do
  match e with
  | .bvar i =>
    return { tex := ctx.lookup i, prec := pAtom }
  | .fvar id =>
    return { tex := texName id.name, prec := pAtom }
  | .mvar id =>
    return { tex := "?m_{" ++ texEscapeText id.name.toString ++ "}", prec := pAtom }
  | .sort l =>
    let tex :=
      match l with
      | .zero => "\\mathrm{Prop}"
      | .succ .zero => "\\mathrm{Type}"
      | _ => "\\mathrm{Type}_{" ++ texLevel l ++ "}"
    return { tex, prec := pAtom }
  | .const n _ =>
    renderConstApp ctx e n #[]
  | .lit (.natVal v) =>
    return { tex := toString v, prec := pAtom }
  | .lit (.strVal s) =>
    return { tex := "\\texttt{" ++ texEscapeText s ++ "}", prec := pAtom }
  | .app .. =>
    renderApp ctx e
  | .lam n ty body _ =>
    let disp := binderDisplay ctx n ty
    let tyR ← renderExpr ctx ty
    let bodyR ← renderExpr (ctx.push n disp) body
    return { tex := "\\lambda " ++ disp ++ " : " ++ delimited tyR ++ ",\\ " ++ bodyR.tex, prec := pLambda }
  | .forallE .. =>
    renderForall ctx e
  | .letE n ty val body _ =>
    let disp := binderDisplay ctx n ty
    let tyR ← renderExpr ctx ty
    let valR ← renderExpr ctx val
    let bodyR ← renderExpr (ctx.push n disp) body
    return {
      tex := "\\mathrm{let}\\ " ++ disp ++ " : " ++ delimited tyR ++ " := " ++ delimited valR
        ++ "\\ \\mathrm{in}\\ " ++ bodyR.tex
      prec := pLambda }
  | .mdata _ body =>
    renderExpr ctx body
  | .proj _ i body =>
    let bodyR ← renderExpr ctx body
    return { tex := "\\mathrm{proj}_{" ++ toString (i + 1) ++ "}(" ++ bodyR.tex ++ ")", prec := pApp }

partial def renderApp (ctx : Ctx) (e : Expr) : RM Rendered := do
  let fn := e.getAppFn
  let args := e.getAppArgs
  match fn with
  | .const n _ => renderConstApp ctx e n args
  | _ =>
    let fnR ← renderExpr ctx fn
    let argRs ← args.mapM (renderExpr ctx)
    let fnTex := if fnR.prec < pApp then "(" ++ fnR.tex ++ ")" else fnR.tex
    let argTex := String.intercalate ", " (argRs.toList.map appArg)
    return { tex := fnTex ++ "(" ++ argTex ++ ")", prec := pApp }

partial def renderForall (ctx : Ctx) (e : Expr) : RM Rendered := do
  let rec go (ctx : Ctx) (groups : Array QGroup) (e : Expr) : RM Rendered := do
    match e with
    | .forallE n ty body bi =>
      if body.hasLooseBVar 0 then
        let tyR ← renderExpr ctx ty
        let disp := binderDisplay ctx n ty
        let groups :=
          if groups.isEmpty then
            groups.push { names := #[disp], tyTex := delimited tyR, bi }
          else
            let last := groups[groups.size - 1]!
            if last.bi == bi && last.tyTex == delimited tyR then
              groups.set! (groups.size - 1) { last with names := last.names.push disp }
            else
              groups.push { names := #[disp], tyTex := delimited tyR, bi }
        go (ctx.push n disp) groups body
      else
        let tyR ← renderExpr ctx ty
        let bodyR ← renderExpr (ctx.push n (binderDisplay ctx n ty)) body
        let arrow := mkBin "\\to" pImpl .right tyR bodyR
        return finishQuant groups arrow
    | _ =>
      let bodyR ← renderExpr ctx e
      return finishQuant groups bodyR
  go ctx #[] e

partial def renderConstApp (ctx : Ctx) (whole : Expr) (name : Name) (args : Array Expr) : RM Rendered := do
  match ← knownConst ctx whole name args with
  | some r => return r
  | none => renderUnknownConst ctx name args

partial def knownConst (ctx : Ctx) (whole : Expr) (name : Name) (args : Array Expr) : RM (Option Rendered) := do
  match name with
  -- Types with dedicated notation ------------------------------------------------
  | `Nat => if args.isEmpty then return some { tex := "\\mathbb{N}", prec := pAtom } else return none
  | `Int => if args.isEmpty then return some { tex := "\\mathbb{Z}", prec := pAtom } else return none
  | `Rat => if args.isEmpty then return some { tex := "\\mathbb{Q}", prec := pAtom } else return none
  | `Real => if args.isEmpty then return some { tex := "\\mathbb{R}", prec := pAtom } else return none
  | `Complex => if args.isEmpty then return some { tex := "\\mathbb{C}", prec := pAtom } else return none
  | `Bool => if args.isEmpty then return some { tex := "\\mathbb{B}", prec := pAtom } else return none
  | `String => if args.isEmpty then return some { tex := "\\mathrm{String}", prec := pAtom } else return none
  | `Char => if args.isEmpty then return some { tex := "\\mathrm{Char}", prec := pAtom } else return none
  | `Unit | `PUnit => if args.isEmpty then return some { tex := "\\mathbf{1}", prec := pAtom } else return none
  | `Empty => if args.isEmpty then return some { tex := "\\emptyset", prec := pAtom } else return none
  | `True => if args.isEmpty then return some { tex := "\\top", prec := pAtom } else return none
  | `False => if args.isEmpty then return some { tex := "\\bot", prec := pAtom } else return none
  | `List =>
    if args.size == 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{List}\\ " ++ appArg a, prec := pApp }
    else return none
  | `Option => if args.size == 1 then let a ← renderExpr ctx (lastArg args 0); return some { tex := "\\mathrm{Option}\\ " ++ appArg a, prec := pApp } else return none
  | `Array => if args.size == 1 then let a ← renderExpr ctx (lastArg args 0); return some { tex := "\\mathrm{Array}\\ " ++ appArg a, prec := pApp } else return none
  | `Multiset => if args.size == 1 then let a ← renderExpr ctx (lastArg args 0); return some { tex := "\\mathrm{Multiset}\\ " ++ appArg a, prec := pApp } else return none
  | `Finset => if args.size == 1 then let a ← renderExpr ctx (lastArg args 0); return some { tex := "\\mathrm{Finset}\\ " ++ appArg a, prec := pApp } else return none
  | `Set =>
    if args.size == 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathcal{P}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Prod =>
    if args.size == 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\times" pMul .none a b)
    else return none
  | `Sum =>
    if args.size == 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\oplus" pMul .none a b)
    else return none
  | `Fin =>
    if args.size == 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{Fin}\\ " ++ appArg a, prec := pApp }
    else return none
  | `Vector =>
    if args.size == 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let n ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{Vector}\\ " ++ appArg a ++ "\\ " ++ appArg n, prec := pApp }
    else return none
  | `Subtype =>
    if args.size >= 2 then
      let α ← renderExpr ctx (lastArg args 1)
      let p := lastArg args 0
      match p with
      | .lam n ty body _ =>
        let disp := binderDisplay ctx n ty
        let bodyR ← renderExpr (ctx.push n disp) body
        return some { tex := "\\{\\, " ++ disp ++ " : " ++ α.tex ++ " \\mid " ++ bodyR.tex ++ "\\,\\}", prec := pAtom }
      | _ =>
        let pR ← renderExpr ctx p
        return some { tex := "\\{\\, x : " ++ α.tex ++ " \\mid " ++ pR.tex ++ "\\,\\}", prec := pAtom }
    else return none
  | `Matrix =>
    if args.size >= 3 then
      let m ← renderExpr ctx (lastArg args 2)
      let n ← renderExpr ctx (lastArg args 1)
      let α ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{Mat}_{" ++ m.tex ++ " \\times " ++ n.tex ++ "}(" ++ α.tex ++ ")", prec := pAtom }
    else return none
  | `Sigma | `PSigma =>
    if args.size >= 2 then
      let α ← renderExpr ctx (lastArg args 1)
      let p := lastArg args 0
      match p with
      | .lam n ty body _ =>
        let disp := binderDisplay ctx n ty
        let bodyR ← renderExpr (ctx.push n disp) body
        return some { tex := "\\Sigma\\, " ++ disp ++ " : " ++ α.tex ++ ",\\ " ++ bodyR.tex, prec := pQuant }
      | _ => return none
    else return none
  -- Logic ----------------------------------------------------------------------
  | `Eq =>
    if args.size >= 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "=" pRel .none a b)
    else return none
  | `Ne =>
    if args.size >= 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\neq" pRel .none a b)
    else return none
  | `HEq =>
    if args.size >= 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\simeq" pRel .none a b)
    else return none
  | `And =>
    if args.size >= 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\land" pAnd .right a b)
    else return none
  | `Or =>
    if args.size >= 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\lor" pOr .right a b)
    else return none
  | `Iff =>
    if args.size >= 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\leftrightarrow" pIff .none a b)
    else return none
  | `Not =>
    let a := lastArg args 0
    match a.getAppFn, a.getAppArgs with
    | .const `Eq _, eqArgs =>
      if eqArgs.size >= 2 then
        let x ← renderExpr ctx (lastArg eqArgs 1)
        let y ← renderExpr ctx (lastArg eqArgs 0)
        return some (mkBin "\\neq" pRel .none x y)
      else return none
    | _, _ =>
      let r ← renderExpr ctx a
      let inner := if r.prec < pNot then "(" ++ r.tex ++ ")" else r.tex
      return some { tex := "\\neg " ++ inner, prec := pNot }
  | `Exists | `ExistsUnique =>
    if args.size >= 1 then
      let quant := if name == `Exists then "\\exists" else "\\exists!"
      let p := lastArg args 0
      match p with
      | .lam n ty body _ =>
        let disp := binderDisplay ctx n ty
        let tyR ← renderExpr ctx ty
        let bodyR ← renderExpr (ctx.push n disp) body
        return some { tex := quant ++ "\\ " ++ disp ++ " : " ++ delimited tyR ++ ",\\ " ++ bodyR.tex, prec := pQuant }
      | _ =>
        let αR ← if args.size >= 2 then renderExpr ctx (lastArg args 1) else pure { tex := "\\_", prec := pAtom }
        let pR ← renderExpr ctx p
        return some { tex := quant ++ "\\ x : " ++ αR.tex ++ ",\\ " ++ pR.tex ++ "(x)", prec := pQuant }
    else return none
  -- Arithmetic -----------------------------------------------------------------
  | `HAdd.hAdd | `Nat.add | `Int.add =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "+" pAdd .left a b)
    else return none
  | `HSub.hSub | `Nat.sub | `Int.sub =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "-" pAdd .left a b)
    else return none
  | `HMul.hMul | `Nat.mul | `Int.mul =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\cdot" pMul .left a b)
    else return none
  | `HDiv.hDiv | `Nat.div | `Int.div =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "/" pMul .left a b)
    else return none
  | `HPow.hPow | `Nat.pow =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      let base := if a.prec <= pPow then "(" ++ a.tex ++ ")" else a.tex
      return some { tex := base ++ "^{" ++ b.tex ++ "}", prec := pPow }
    else return none
  | `Neg.neg | `Int.neg =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      let inner := if a.prec < pNeg then "(" ++ a.tex ++ ")" else a.tex
      return some { tex := "-" ++ inner, prec := pNeg }
    else return none
  | `OfNat.ofNat =>
    let lit? := args.toList.findSome? fun a =>
      match a with
      | .lit (.natVal v) => some v
      | _ => none
    match lit? with
    | some v => return some { tex := toString v, prec := pAtom }
    | none => return none
  | `Nat.succ =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{succ}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Nat.cast | `Int.cast | `Rat.cast | `NatCast.natCast | `Coe.coe =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some a
    else return none
  -- Relations ------------------------------------------------------------------
  | `LE.le | `Nat.le | `Int.le =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\le" pRel .none a b)
    else return none
  | `LT.lt | `Nat.lt | `Int.lt =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "<" pRel .none a b)
    else return none
  | `GE.ge =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\ge" pRel .none a b)
    else return none
  | `GT.gt =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin ">" pRel .none a b)
    else return none
  | `Dvd.dvd =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\mid" pRel .none a b)
    else return none
  -- Sets -----------------------------------------------------------------------
  | `Membership.mem | `Set.Mem =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let s ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\in" pRel .none a s)
    else return none
  | `HasSubset.Subset | `Set.Subset =>
    if hasArgs args 2 then
      let s ← renderExpr ctx (lastArg args 1)
      let t ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\subseteq" pRel .none s t)
    else return none
  | `Union.union | `Set.union =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\cup" pSet .right a b)
    else return none
  | `Inter.inter | `Set.inter =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\cap" pSet .right a b)
    else return none
  | `SDiff.sdiff | `Set.diff =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\setminus" pSet .none a b)
    else return none
  | `Compl.compl | `Set.compl =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      let base := if a.prec < pApp then "(" ++ a.tex ++ ")" else a.tex
      return some { tex := base ++ "^{\\complement}", prec := pApp }
    else return none
  | `Set.empty => if args.isEmpty then return some { tex := "\\emptyset", prec := pAtom } else return none
  | `Set.univ => if args.isEmpty then return some { tex := "\\mathrm{univ}", prec := pAtom } else return none
  | `Set.singleton =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\{" ++ a.tex ++ "\\}", prec := pAtom }
    else return none
  | `Set.insert =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let s ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{insert}(" ++ a.tex ++ ", " ++ s.tex ++ ")", prec := pApp }
    else return none
  | `Set.image =>
    if hasArgs args 2 then
      let f ← renderExpr ctx (lastArg args 1)
      let s ← renderExpr ctx (lastArg args 0)
      return some { tex := f.tex ++ "\\,[\\," ++ s.tex ++ "\\,]", prec := pApp }
    else return none
  | `Set.range =>
    if hasArgs args 1 then
      let f ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{range}(" ++ f.tex ++ ")", prec := pApp }
    else return none
  -- Functions, pairs, lists ----------------------------------------------------
  | `Function.comp =>
    let vis := explicitArgs ctx name args
    if vis.size >= 2 then
      let f ← renderExpr ctx vis[0]!
      let g ← renderExpr ctx vis[1]!
      let comp := mkBin "\\circ" pComp .right f g
      return some (← applyExtra ctx comp (vis.extract 2 vis.size))
    else return none
  | `Function.Injective =>
    if hasArgs args 1 then
      let f ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{Injective}(" ++ f.tex ++ ")", prec := pApp }
    else return none
  | `Function.Surjective =>
    if hasArgs args 1 then
      let f ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{Surjective}(" ++ f.tex ++ ")", prec := pApp }
    else return none
  | `Function.Bijective =>
    if hasArgs args 1 then
      let f ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{Bijective}(" ++ f.tex ++ ")", prec := pApp }
    else return none
  | `id => return some { tex := "\\mathrm{id}", prec := pAtom }
  | `Prod.mk =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some { tex := "(" ++ a.tex ++ ", " ++ b.tex ++ ")", prec := pAtom }
    else return none
  | `Prod.fst =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{fst}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Prod.snd =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{snd}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Subtype.mk =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let h ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\langle " ++ a.tex ++ ", " ++ h.tex ++ "\\rangle", prec := pAtom }
    else return none
  | `of_decide_eq_true | `decide =>
    return some { tex := "\\mathrm{by\\ decide}", prec := pAtom }
  | `Subtype.val =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{val}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Sigma.mk | `PSigma.mk =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\langle " ++ a.tex ++ ", " ++ b.tex ++ "\\rangle", prec := pAtom }
    else return none
  | `Sigma.fst | `PSigma.fst =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{fst}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Sigma.snd | `PSigma.snd =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{snd}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `List.nil => return some { tex := "[]", prec := pAtom }
  | `List.cons =>
    match collectListElements whole with
    | some elems =>
      let rs ← elems.mapM (renderExpr ctx)
      return some { tex := "[" ++ String.intercalate ", " (rs.map (·.tex)) ++ "]", prec := pAtom }
    | none => return none
  | `List.append | `HAppend.hAppend =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\mathbin{+\\!\\!+}" pAdd .right a b)
    else return none
  | `List.length =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "|" ++ a.tex ++ "|", prec := pAtom }
    else return none
  | `List.map =>
    if hasArgs args 2 then
      let f ← renderExpr ctx (lastArg args 1)
      let xs ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{map}(" ++ f.tex ++ ", " ++ xs.tex ++ ")", prec := pApp }
    else return none
  | `List.reverse =>
    if hasArgs args 1 then
      let xs ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{reverse}(" ++ xs.tex ++ ")", prec := pApp }
    else return none
  | `Option.some =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{some}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Option.none => return some { tex := "\\mathrm{none}", prec := pAtom }
  | `Sum.inl =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{inl}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  | `Sum.inr =>
    if hasArgs args 1 then
      let a ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{inr}(" ++ a.tex ++ ")", prec := pApp }
    else return none
  -- Big operators, limits, derivatives and integrals ---------------------------
  | `Finset.sum | `Finset.prod =>
    if hasArgs args 2 then
      let s := lastArg args 1
      let f := lastArg args 0
      let op := if name == `Finset.sum then "\\sum" else "\\prod"
      match f with
      | .lam n ty body _ =>
        let disp := binderDisplay ctx n ty
        let bodyR ← renderExpr (ctx.push n disp) body
        match s.getAppFn with
        | .const `Finset.univ _ =>
          return some { tex := op ++ "_{" ++ disp ++ "}\\ " ++ bigOpBody bodyR, prec := pApp }
        | .const `Finset.range _ =>
          let sargs := s.getAppArgs
          let nR ← renderExpr ctx (lastArg sargs 0)
          return some { tex := op ++ "_{" ++ disp ++ "=0}^{" ++ nR.tex ++ "-1}\\ " ++ bigOpBody bodyR, prec := pApp }
        | _ =>
          let sR ← renderExpr ctx s
          return some { tex := op ++ "_{" ++ disp ++ " \\in " ++ sR.tex ++ "}\\ " ++ bigOpBody bodyR, prec := pApp }
      | _ =>
        let fR ← renderExpr ctx f
        let sR ← renderExpr ctx s
        return some { tex := op ++ "_{" ++ sR.tex ++ "}\\ " ++ fR.tex, prec := pApp }
    else return none
  | `tsum =>
    if hasArgs args 1 then
      let f := lastArg args 0
      match f with
      | .lam n ty body _ =>
        let disp := binderDisplay ctx n ty
        let bodyR ← renderExpr (ctx.push n disp) body
        return some { tex := "\\sum'_{" ++ disp ++ "}\\ " ++ bigOpBody bodyR, prec := pApp }
      | _ =>
        let fR ← renderExpr ctx f
        return some { tex := "\\sum'\\ " ++ fR.tex, prec := pApp }
    else return none
  | `HasSum =>
    if hasArgs args 2 then
      let f := lastArg args 1
      let a ← renderExpr ctx (lastArg args 0)
      let sumTex ←
        match f with
        | .lam n ty body _ =>
          let disp := binderDisplay ctx n ty
          let bodyR ← renderExpr (ctx.push n disp) body
          pure ("\\sum'_{" ++ disp ++ "}\\ " ++ bigOpBody bodyR)
        | _ =>
          let fR ← renderExpr ctx f
          pure ("\\sum'\\ " ++ fR.tex)
      return some { tex := sumTex ++ " = " ++ a.tex, prec := pRel }
    else return none
  | `HasDerivAt =>
    if hasArgs args 3 then
      let f ← renderExpr ctx (lastArg args 2)
      let f' ← renderExpr ctx (lastArg args 1)
      let x ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{HasDerivAt}(" ++ f.tex ++ ", " ++ f'.tex ++ ", " ++ x.tex ++ ")", prec := pApp }
    else return none
  | `deriv =>
    let vis := explicitArgs ctx name args
    if vis.size >= 1 then
      let f ← renderExpr ctx vis[0]!
      let d : Rendered := { tex := "\\mathrm{deriv}(" ++ f.tex ++ ")", prec := pApp }
      return some (← applyExtra ctx d (vis.extract 1 vis.size))
    else return none
  | `intervalIntegral.integral =>
    let vis := explicitArgs ctx name args
    if vis.size == 3 then
      let a ← renderExpr ctx vis[0]!
      let b ← renderExpr ctx vis[1]!
      match vis[2]! with
      | .lam n ty body _ =>
        let disp := binderDisplay ctx n ty
        let bodyR ← renderExpr (ctx.push n disp) body
        return some {
          tex := "\\int_{" ++ a.tex ++ "}^{" ++ b.tex ++ "} " ++ bigOpBody bodyR ++ "\\,d" ++ disp,
          prec := pApp
        }
      | _ => return none
    else return none
  | `MeasureTheory.integral =>
    let vis := explicitArgs ctx name args
    if vis.size == 2 then
      let μ ← renderExpr ctx vis[0]!
      match vis[1]! with
      | .lam n ty body _ =>
        let disp := binderDisplay ctx n ty
        let bodyR ← renderExpr (ctx.push n disp) body
        return some {
          tex := "\\int " ++ bigOpBody bodyR ++ "\\,d" ++ μ.tex,
          prec := pApp
        }
      | _ => return none
    else return none
  | `Filter.Tendsto =>
    if hasArgs args 3 then
      let f ← renderExpr ctx (lastArg args 2)
      let l ← renderExpr ctx (lastArg args 1)
      let l' ← renderExpr ctx (lastArg args 0)
      return some { tex := "\\mathrm{Tendsto}(" ++ f.tex ++ ", " ++ l.tex ++ ", " ++ l'.tex ++ ")", prec := pApp }
    else return none
  | `Matrix.mul =>
    if hasArgs args 2 then
      let a ← renderExpr ctx (lastArg args 1)
      let b ← renderExpr ctx (lastArg args 0)
      return some (mkBin "\\cdot" pMul .left a b)
    else return none
  | `Matrix.transpose =>
    let vis := explicitArgs ctx name args
    if vis.size >= 1 then
      let a ← renderExpr ctx vis[0]!
      let t : Rendered := { tex := appArg a ++ "^{\\mathsf{T}}", prec := pApp }
      return some (← applyExtra ctx t (vis.extract 1 vis.size))
    else return none
  | `Matrix.det =>
    let vis := explicitArgs ctx name args
    if vis.size >= 1 then
      let a ← renderExpr ctx vis[0]!
      let d : Rendered := { tex := "\\det(" ++ a.tex ++ ")", prec := pApp }
      return some (← applyExtra ctx d (vis.extract 1 vis.size))
    else return none
  -- Match ----------------------------------------------------------------------
  | `namedPattern =>
    if args.size == 4 then
      let x ← renderExpr ctx args[1]!
      let p ← renderExpr ctx args[2]!
      return some { tex := x.tex ++ "@" ++ appArg p, prec := pApp }
    else return none
  | _ =>
    match ctx.env?.bind (matchParts? · name args) with
    | some parts => return some (← renderMatch ctx parts)
    | none => return none

partial def renderMatch (ctx : Ctx) (parts : MatchParts) : RM Rendered := do
  let discrs ← parts.discrs.mapM (renderExpr ctx)
  -- `let`, `\lambda` and quantifiers would swallow the comma before the next discriminant.
  let discrTexs := discrs.map (childTex · pQuant (sameNeedsParens := true))
  let discrTex := if discrs.size == 1 then delimited discrs[0]! else String.intercalate ", " discrTexs.toList
  let rows ← parts.alts.mapM (renderAlt ctx)
  let r : Rendered := {
    tex := "\\mathrm{match}\\ " ++ discrTex ++ "\\ \\mathrm{with}\\ \\begin{cases} "
      ++ String.intercalate " \\\\ " rows.toList ++ " \\end{cases}"
    prec := pMatch }
  applyExtra ctx r parts.extra

partial def renderAlt (ctx : Ctx) (alt : MatchAlt) : RM String := do
  let mut ctx := ctx
  for h : i in [0:alt.binders.size] do
    let (n, ty) := alt.binders[i]
    let unused := !alt.body.hasLooseBVar (alt.binders.size - 1 - i)
    ctx := ctx.push n (if unused && (userBinderName? n).isNone then "\\_" else binderDisplay ctx n ty)
  let patterns ← alt.patterns.mapM (renderExpr ctx)
  let body ← renderExpr ctx alt.body
  return String.intercalate ", " (patterns.toList.map (·.tex)) ++ " & \\Rightarrow " ++ body.tex

partial def renderUnknownConst (ctx : Ctx) (name : Name) (args : Array Expr) : RM Rendered := do
  let st ← get
  let msg := s!"unsupported constant '{name}'"
  let renderNamed : RM Rendered := do
    let bis := binderInfosFor ctx.env? name args.size
    let visible := (args.toList.zip (List.range args.size)).filter fun (_, i) =>
      match bis[i]? with
      | some .default => true
      | some _ => false
      | none => true
    let argRs ← visible.mapM fun (a, _) => renderExpr ctx a
    let head := texName name
    if argRs.isEmpty then
      return { tex := head, prec := pAtom }
    else
      return { tex := head ++ "(" ++ String.intercalate ", " (argRs.map (fun r => r.tex)) ++ ")", prec := pApp }
  if st.locals.contains name then
    renderNamed
  else
    match st.cfg.fallback with
    | .error =>
      fail msg
      return { tex := "\\langle\\text{?}\\rangle", prec := pAtom }
    | .placeholder =>
      warn msg
      return { tex := "\\langle \\operatorname{" ++ texEscapeText name.toString ++ "} \\rangle", prec := pAtom }
    | .name =>
      warn msg
      renderNamed

end -- mutual

/-- Run the renderer for one declaration, returning the warning and error lists. -/
def renderWithConfig (cfg : Config) (declName : Option Name) (e : Expr)
    (env? : Option Environment := none) (locals : NameSet := {}) :
    Rendered × Array Warning × Array String :=
  let ctx : Ctx := { names := [], env? }
  let (r, s) := (renderExpr ctx e).run { cfg, declName, locals }
  (r, s.warnings, s.errors)

end LeaVenTex
