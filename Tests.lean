import Lean
import LeaVenTex.Cli
import LeaVenTex.Document

/-! A small end-to-end test suite for the LeaVenTex renderer.

Each check elaborates a Lean source file through the real frontend, renders the
requested declaration, and compares the resulting LaTeX with a fixed string.
The suite exits with code 1 if any check fails. -/

namespace LeaVenTex.Tests

open Lean

structure TestState where
  checks : Nat := 0
  failures : Nat := 0

abbrev TestM := StateT TestState IO

def check (label actual expected : String) : TestM Unit := do
  modify fun s => { s with checks := s.checks + 1 }
  if actual == expected then
    pure ()
  else
    modify fun s => { s with failures := s.failures + 1 }
    IO.eprintln s!"FAIL {label}\n  expected: {expected}\n  actual:   {actual}"

def checkContains (label actual needle : String) : TestM Unit := do
  modify fun s => { s with checks := s.checks + 1 }
  if actual.contains needle then
    pure ()
  else
    modify fun s => { s with failures := s.failures + 1 }
    IO.eprintln s!"FAIL {label}\n  expected substring: {needle}\n  actual: {actual}"

def checkNotContains (label actual needle : String) : TestM Unit := do
  modify fun s => { s with checks := s.checks + 1 }
  if actual.contains needle then
    modify fun s => { s with failures := s.failures + 1 }
    IO.eprintln s!"FAIL {label}\n  unexpected substring: {needle}\n  actual: {actual}"

def checkTrue (label : String) (condition : Bool) : TestM Unit := do
  modify fun s => { s with checks := s.checks + 1 }
  unless condition do
    modify fun s => { s with failures := s.failures + 1 }
    IO.eprintln s!"FAIL {label}"

def countOccurrences (s needle : String) : Nat :=
  (s.splitOn needle).length - 1

def checkEnvironmentBalance (label latex : String) : TestM Unit := do
  for env in (["leaventexthm", "leaventexdef", "leaventexax", "leaventexop", "proof", "lstlisting", "document"] : List String) do
    let begins := countOccurrences latex ("\\begin{" ++ env ++ "}")
    let ends := countOccurrences latex ("\\end{" ++ env ++ "}")
    modify fun s => { s with checks := s.checks + 1 }
    if begins != ends then
      modify fun s => { s with failures := s.failures + 1 }
      IO.eprintln s!"FAIL {label}: unbalanced environment '{env}' ({begins} begins, {ends} ends)"

def findItem (result : ExtractResult) (suffix : String) : TestM Item := do
  match result.items.find? (fun item => item.name.toString.endsWith suffix) with
  | some item => pure item
  | none =>
    modify fun s => { s with failures := s.failures + 1 }
    IO.eprintln s!"FAIL could not find declaration ending in '{suffix}'"
    return { name := .anonymous, kind := .theorem, type := .sort .zero, source := "" }

def renderIn (result : ExtractResult) (suffix : String) : TestM String := do
  let item ← findItem result suffix
  let locals : NameSet := result.items.foldl (fun acc i => acc.insert i.name) {}
  let (rendered, _warnings, _errors) :=
    renderWithConfig {} (some item.name) item.type result.env? locals
  return rendered.tex

unsafe def checkExample (path : String) (expected : List (String × String)) : TestM Unit := do
  let source ← IO.FS.readFile path
  let result ← extractFile source path
  unless result.errors.isEmpty do
    for e in result.errors do
      IO.eprintln e
    modify fun s => { s with failures := s.failures + 1 }
    IO.eprintln s!"FAIL {path}: example failed to elaborate"
    return
  for (suffix, tex) in expected do
    check s!"{path}:{suffix}" (← renderIn result suffix) tex

def testSource : String :=
  r#"def Real : Type := Int
def Set (α : Type) : Type := α → Prop
def Set.Mem {α : Type} (x : α) (s : Set α) : Prop := s x
def Set.Subset {α : Type} (s t : Set α) : Prop := ∀ x, Set.Mem x s → Set.Mem x t
def Finset (α : Type) : Type := α → Prop
def Finset.univ {α : Type} : Finset α := fun _ => True
def Finset.sum {α : Type} (s : Finset α) (f : α → Int) : Int := 0
def deriv {α : Type} (f : α → α) (x : α) : α := f x

theorem precedence (a b c : Nat) : a * (b + c) = a * b + a * c := by
  rw [Nat.mul_add]

theorem power (a b : Nat) : a ^ (b + 1) = a ^ b * a := by
  rw [Nat.pow_succ]

theorem quant (a b : Nat) : ∀ n : Nat, a + n + b = a + b + n := by
  intro n
  rw [Nat.add_right_comm]

theorem logic (P Q R : Prop) : (P → Q) → (Q → R) → P → R := by
  intro hpq hqr hp
  exact hqr (hpq hp)

theorem lists : [1, 2] ++ [3] = [1, 2, 3] := by rfl

theorem pair : Prod.fst (1, 2) = 1 := by rfl

theorem sets (s t : Set Nat) : Set.Subset s t → Set.Subset s t := fun h => h

theorem sums : Finset.sum Finset.univ (fun n : Nat => n) = 0 := rfl

theorem derivative : deriv (fun x : Nat => x * x) 3 = 9 := by decide
"#

/-- One declaration of every supported kind (`def` and `abbrev` are both
definitions), with types the renderer handles without warnings. -/
def declarationKindsSource : String :=
  r#"def kindDef (n : Nat) : Nat := n + 1
abbrev kindAbbrev : Type := Nat
axiom kindAxiom : ∀ n : Nat, n = n
opaque kindOpaque : Nat → Nat := fun n => n
theorem kindTheorem (n : Nat) : n = n := rfl
"#

unsafe def runTests : IO UInt32 := do
  initSearchPath (← findSysroot)
  enableInitializersExecution
  let result ← extractFile testSource "Test.lean"
  unless result.errors.isEmpty do
    for e in result.errors do
      IO.eprintln e
    IO.eprintln "test source failed to elaborate"
    return 1
  let (_, state) ← (do
    check "precedence"
      (← renderIn result "precedence")
      "\\forall\\ a\\ b\\ c : \\mathbb{N},\\ a \\cdot (b + c) = a \\cdot b + a \\cdot c"
    check "power"
      (← renderIn result "power")
      "\\forall\\ a\\ b : \\mathbb{N},\\ a^{b + 1} = a^{b} \\cdot a"
    check "quantifier grouping"
      (← renderIn result "quant")
      "\\forall\\ a\\ b\\ n : \\mathbb{N},\\ a + n + b = a + b + n"
    check "nested logic"
      (← renderIn result "logic")
      "\\forall\\ P\\ Q\\ R : \\mathrm{Prop},\\ (P \\to Q) \\to (Q \\to R) \\to P \\to R"
    check "list append"
      (← renderIn result "lists")
      "[1, 2] \\mathbin{+\\!\\!+} [3] = [1, 2, 3]"
    check "pair"
      (← renderIn result "pair")
      "\\mathrm{fst}((1, 2)) = 1"
    checkContains "sets" (← renderIn result "sets") "\\subseteq"
    checkContains "powerset" (← renderIn result "sets") "\\mathcal{P}(\\mathbb{N})"
    checkContains "finset sum" (← renderIn result "sums") "\\sum_{n}\\ n = 0"
    checkContains "derivative" (← renderIn result "derivative") "\\mathrm{deriv}("
    -- Unknown constants: warn under `name`, fail under `error`.
    let unknown : Expr := mkApp (mkConst `NoSuchConstant) (mkNatLit 1)
    let (_, warnings, errors) := renderWithConfig {} none unknown
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if warnings.isEmpty || !errors.isEmpty then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL unknown constant should warn and succeed under the default fallback"
    let (_, _, errors2) := renderWithConfig { fallback := .error } none unknown
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if errors2.isEmpty then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL unknown constant should error under fallback := .error"
    -- Unsupported integral shapes should use the warning fallback.
    let unsupportedMeasureIntegral : Expr :=
      mkApp (mkConst `MeasureTheory.integral) (mkNatLit 1)
    let (_, measureWarnings, measureErrors) :=
      renderWithConfig {} none unsupportedMeasureIntegral
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if measureWarnings.isEmpty || !measureErrors.isEmpty then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL unsupported measure integral should warn and use the default fallback"
    let unsupportedIntegral : Expr :=
      mkApp (mkConst `intervalIntegral.integral) (mkNatLit 1)
    let (_, integralWarnings, integralErrors) :=
      renderWithConfig {} none unsupportedIntegral
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if integralWarnings.isEmpty || !integralErrors.isEmpty then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL unsupported integral should warn and use the default fallback"
    let nonLambdaMeasureIntegral : Expr :=
      mkApp (mkApp (mkConst `MeasureTheory.integral) (mkNatLit 1)) (mkConst `f)
    let (_, measureShapeWarnings, measureShapeErrors) :=
      renderWithConfig {} none nonLambdaMeasureIntegral
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if measureShapeWarnings.isEmpty || !measureShapeErrors.isEmpty then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL non-lambda measure integrand should warn and use the default fallback"
    let nonLambdaIntegral : Expr :=
      mkApp (mkApp (mkApp (mkConst `intervalIntegral.integral) (mkNatLit 1)) (mkNatLit 2)) (mkConst `f)
    let (_, integralShapeWarnings, integralShapeErrors) :=
      renderWithConfig {} none nonLambdaIntegral
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if integralShapeWarnings.isEmpty || !integralShapeErrors.isEmpty then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL non-lambda integral integrand should warn and use the default fallback"
    -- Document assembly
    let fragment := buildDocument "Test.lean" result.items {} result.env?
    checkContains "fragment preamble" fragment.latex "\\newtheorem{leaventexthm}"
    checkContains "fragment theorem" fragment.latex "\\begin{leaventexthm}"
    checkContains "fragment label" fragment.latex "\\label{leaventex:thm:precedence}"
    checkEnvironmentBalance "fragment" fragment.latex
    -- Namespace grouping
    let namespaceItems : Array Item := #[
      { name := `Alpha.first, kind := .theorem, type := .sort .zero, source := "" },
      { name := `Beta.second, kind := .theorem, type := .sort .zero, source := "" },
      { name := `Alpha.third, kind := .theorem, type := .sort .zero, source := "" },
      { name := `Outer.Inner.fourth, kind := .theorem, type := .sort .zero, source := "" }
    ]
    let ungrouped := buildDocument "Namespaces.lean" namespaceItems {} none
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if ungrouped.latex.contains "\\section*{Alpha}" then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL namespace headings should be disabled by default"

    let grouped := buildDocument "Namespaces.lean" namespaceItems
      { groupNamespaces := true } none
    checkContains "Alpha namespace heading" grouped.latex "\\section*{Alpha}"
    checkContains "Beta namespace heading" grouped.latex "\\section*{Beta}"
    checkContains "nested namespace heading" grouped.latex "\\section*{Outer.Inner}"
    check "reopened namespace grouped once"
      (toString (countOccurrences grouped.latex "\\section*{Alpha}"))
      "1"
    let afterFirst := ((grouped.latex.splitOn "\\operatorname{Alpha.first}").drop 1).headD ""
    check "source order preserved within reopened namespace"
      (if afterFirst.contains "\\operatorname{Alpha.third}" then "true" else "false")
      "true"
    check "namespace declarations preserved"
      (toString (countOccurrences grouped.latex "\\begin{leaventexthm}"))
      "4"

    let namespaceOpts := match LeaVenTex.Cli.parseArgs
      ["--group-namespaces", "Namespaces.lean"] {} with
      | .ok opts => opts.cfg.groupNamespaces && opts.input == some "Namespaces.lean"
      | .error _ => false
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !namespaceOpts then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL --group-namespaces should be parsed correctly"
    let noLabels := buildDocument "Test.lean" result.items { labels := false } result.env?
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if noLabels.latex.contains "\\label{" then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL labels should be omitted when labels := false"
    let escapedItem : Item := {
      name := `LeaVenTexExamples.mem_union, kind := .theorem, type := .sort .zero, source := "" }
    check "label encoding"
      (LeaVenTex.labelFor escapedItem)
      "leaventex:thm:LeaVenTexExamples.mem_00005funion"
    let standalone := buildDocument "Test.lean" result.items
      { includeProofs := true, standalone := true } result.env?
    checkContains "standalone class" standalone.latex "\\documentclass"
    checkContains "standalone begin" standalone.latex "\\begin{document}"
    checkContains "standalone end" standalone.latex "\\end{document}"
    checkContains "proof listing" standalone.latex "\\begin{lstlisting}"
    checkContains "proof listing keeps code only" standalone.latex "\\begin{lstlisting}\nby"
    checkEnvironmentBalance "standalone" standalone.latex
    let bomResult ← extractFile "\uFEFFtheorem bom_check : 0 = 0 := rfl\n" "Bom.lean"
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !bomResult.errors.isEmpty || bomResult.items.size != 1 then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln s!"FAIL a leading UTF-8 BOM should be ignored (items: {bomResult.items.size})"
      for e in bomResult.errors do IO.eprintln e
    -- Declaration kinds and selection options, end to end: extraction keeps
    -- every kind with its name, and the selection flags decide which
    -- environment blocks and labels reach the document.
    let kindResult ← extractFile declarationKindsSource "Kinds.lean"
    checkTrue "kind fixture elaborates without errors" kindResult.errors.isEmpty
    checkTrue "kind fixture elaborates without warnings" kindResult.messages.isEmpty
    for e in kindResult.errors do IO.eprintln e
    let extractedKinds := kindResult.items.map fun (item : Item) => (item.name.toString, item.kind)
    let expectedKinds : Array (String × ItemKind) := #[
      ("kindDef", .definition),
      ("kindAbbrev", .definition),
      ("kindAxiom", .axiom),
      ("kindOpaque", .opaque),
      ("kindTheorem", .theorem)
    ]
    check "kind fixture names and kinds" (reprStr extractedKinds) (reprStr expectedKinds)
    let theoremsOnlyCfg := match LeaVenTex.Cli.parseArgs
      ["--theorems-only", "Kinds.lean"] {} with
      | .ok opts => opts.cfg
      | .error _ => {}
    checkTrue "--theorems-only sets theoremsOnly" theoremsOnlyCfg.theoremsOnly
    let definitionsCfg := match LeaVenTex.Cli.parseArgs
      ["--definitions", "Kinds.lean"] {} with
      | .ok opts => opts.cfg
      | .error _ => {}
    checkTrue "--definitions sets includeDefinitions" definitionsCfg.includeDefinitions
    let bothCfg := match LeaVenTex.Cli.parseArgs
      ["--definitions", "--theorems-only", "Kinds.lean"] {} with
      | .ok opts => opts.cfg
      | .error _ => {}
    check "default selection is theorems only"
      (toString (selectedItems {} kindResult.items).size) "1"
    check "--theorems-only selection"
      (toString (selectedItems theoremsOnlyCfg kindResult.items).size) "1"
    check "--definitions selection keeps every kind"
      (toString (selectedItems definitionsCfg kindResult.items).size) "5"
    check "--theorems-only overrides --definitions"
      (toString (selectedItems bothCfg kindResult.items).size) "1"
    -- Default and explicit theorems-only documents contain no definition,
    -- axiom or opaque blocks or labels. (The preamble always defines the
    -- environments, so check the \begin{...} blocks, not the names.)
    for (label, cfg) in [("default", ({} : Config)), ("theorems-only", theoremsOnlyCfg)] do
      let doc := buildDocument "Kinds.lean" kindResult.items cfg kindResult.env?
      checkContains s!"{label} keeps the theorem block" doc.latex "\\begin{leaventexthm}"
      checkContains s!"{label} keeps the theorem label" doc.latex
        "\\label{leaventex:thm:kindTheorem}"
      checkNotContains s!"{label} omits definition blocks" doc.latex "\\begin{leaventexdef}"
      checkNotContains s!"{label} omits axiom blocks" doc.latex "\\begin{leaventexax}"
      checkNotContains s!"{label} omits opaque blocks" doc.latex "\\begin{leaventexop}"
      checkNotContains s!"{label} omits definition labels" doc.latex "\\label{leaventex:def:"
      checkNotContains s!"{label} omits axiom labels" doc.latex "\\label{leaventex:ax:"
      checkNotContains s!"{label} omits opaque labels" doc.latex "\\label{leaventex:op:"
      checkTrue s!"{label} renders without warnings or errors"
        (doc.warnings.isEmpty && doc.errors.isEmpty && doc.diagnostics.isEmpty)
    -- --definitions renders every kind in its own environment with its own
    -- label kind: def and abbrev share the definition block and label.
    let definitionsDoc :=
      buildDocument "Kinds.lean" kindResult.items definitionsCfg kindResult.env?
    check "definitions definition blocks (def + abbrev)"
      (toString (countOccurrences definitionsDoc.latex "\\begin{leaventexdef}")) "2"
    check "definitions axiom blocks"
      (toString (countOccurrences definitionsDoc.latex "\\begin{leaventexax}")) "1"
    check "definitions opaque blocks"
      (toString (countOccurrences definitionsDoc.latex "\\begin{leaventexop}")) "1"
    check "definitions theorem blocks"
      (toString (countOccurrences definitionsDoc.latex "\\begin{leaventexthm}")) "1"
    checkContains "definitions def label" definitionsDoc.latex
      "\\label{leaventex:def:kindDef}"
    checkContains "definitions abbrev label" definitionsDoc.latex
      "\\label{leaventex:def:kindAbbrev}"
    checkContains "definitions axiom label" definitionsDoc.latex
      "\\label{leaventex:ax:kindAxiom}"
    checkContains "definitions opaque label" definitionsDoc.latex
      "\\label{leaventex:op:kindOpaque}"
    checkContains "definitions theorem label" definitionsDoc.latex
      "\\label{leaventex:thm:kindTheorem}"
    checkTrue "definitions renders without warnings or errors"
      (definitionsDoc.warnings.isEmpty && definitionsDoc.errors.isEmpty &&
        definitionsDoc.diagnostics.isEmpty)
    checkEnvironmentBalance "definitions" definitionsDoc.latex
    let definitionsDocAgain :=
      buildDocument "Kinds.lean" kindResult.items definitionsCfg kindResult.env?
    check "definitions output is deterministic"
      definitionsDocAgain.latex definitionsDoc.latex
    -- Bundled notation examples must elaborate and render as documented.
    checkExample "examples/Sets.lean" [
      ("mem_union", r#"\forall\ x : \mathbb{N},\ s\ t : \mathcal{P}(\mathbb{N}),\ x \in s \cup t \leftrightarrow x \in s \lor x \in t"#),
      ("subset_union_left", r#"\forall\ s\ t : \mathcal{P}(\mathbb{N}),\ s \subseteq s \cup t"#),
      ("compl_mem", r#"\forall\ x : \mathbb{N},\ s : \mathcal{P}(\mathbb{N}),\ x \in s^{\complement} \leftrightarrow \neg x \in s"#),
      ("image_range", r#"\forall\ f : \mathbb{N} \to \mathbb{N},\ s : \mathcal{P}(\mathbb{N}),\ f\,[\,s\,] \subseteq \mathrm{range}(f)"#)
    ]
    checkExample "examples/Sums.lean" [
      ("sum_univ", r#"\forall\ n : \mathbb{N},\ \sum_{k}\ k \cdot n = 0"#),
      ("sum_range", r#"\forall\ n : \mathbb{N},\ \sum_{k=0}^{n-1}\ k = 0"#),
      ("sum_over", r#"\forall\ s : \mathrm{Finset}\ \mathbb{N},\ \sum_{k \in s}\ k + 1 = 0"#),
      ("prod_range", r#"\forall\ n : \mathbb{N},\ \prod_{k=0}^{n-1}\ k = 1"#),
      ("infinite_sum", r#"\sum'_{k}\ k = 0"#)
    ]
    checkExample "examples/Derivatives.lean" [
      ("deriv_square", r#"\forall\ x : \mathbb{R},\ \mathrm{deriv}(\lambda y : \mathbb{R},\ y \cdot y)(x) = x \cdot x"#),
      ("hasDerivAt_square", r#"\forall\ x : \mathbb{R},\ \mathrm{HasDerivAt}(\lambda y : \mathbb{R},\ y \cdot y, 2 \cdot x, x)"#)
    ]
    checkExample "examples/Integrals.lean" [
      ("integral_square", r#"\forall\ a\ b : \mathbb{R},\ \int_{a}^{b} x \cdot x\,dx = a \cdot a"#),
      ("integral_zero", r#"\forall\ a : \mathbb{R},\ \int_{a}^{a} x \cdot x\,dx = a \cdot a"#),
      ("bochner_integral_square", r#"\forall\ m : \mathbb{R},\ \int x \cdot x\,dm = m \cdot m"#)
    ]
    checkExample "examples/Matrices.lean" [
      ("matrix_mul_type", r#"\forall\ a : \mathrm{Mat}_{2 \times 3}(\mathbb{R}),\ b : \mathrm{Mat}_{3 \times 4}(\mathbb{R}),\ a \cdot b = a \cdot b"#),
      ("matrix_transpose", r#"\forall\ a : \mathrm{Mat}_{2 \times 3}(\mathbb{R}),\ a^{\mathsf{T}} = a^{\mathsf{T}}"#),
      ("matrix_det", r#"\forall\ a : \mathrm{Mat}_{2 \times 2}(\mathbb{R}),\ \det(a) = 0"#)
    ]
    let checkOpts := match LeaVenTex.Cli.parseArgs ["--check", "examples/Minimal.lean"] {} with
      | .ok opts => opts.check && opts.input == some "examples/Minimal.lean"
      | .error _ => false
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !checkOpts then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL --check should be parsed as a flag with an input file"
    let stdinOpts := match LeaVenTex.Cli.parseArgs ["-"] {} with
      | .ok opts => opts.input == some "-"
      | .error _ => false
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !stdinOpts then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL '-' should be accepted as the stdin input path"
    -- --diagnostics CLI option parsing
    let diagJsonOpts := match LeaVenTex.Cli.parseArgs ["--diagnostics", "json", "examples/Minimal.lean"] {} with
      | .ok opts => opts.diagnostics == DiagnosticsFormat.json && opts.input == some "examples/Minimal.lean"
      | .error _ => false
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !diagJsonOpts then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL --diagnostics json should be parsed"
    let diagEqOpts := match LeaVenTex.Cli.parseArgs ["--diagnostics=json", "examples/Minimal.lean"] {} with
      | .ok opts => opts.diagnostics == DiagnosticsFormat.json
      | .error _ => false
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !diagEqOpts then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL --diagnostics=json should be parsed"
    let diagBadOpts := match LeaVenTex.Cli.parseArgs ["--diagnostics", "xml", "examples/Minimal.lean"] {} with
      | .ok _ => false
      | .error _ => true
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !diagBadOpts then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL --diagnostics xml should be rejected"
    let diagUsageJson :=
      LeaVenTex.Cli.diagnosticsFormatFromArgs ["--diagnostics", "json", "--unknown"] == DiagnosticsFormat.json &&
      LeaVenTex.Cli.diagnosticsFormatFromArgs ["--diagnostics=text", "--unknown"] == DiagnosticsFormat.text
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !diagUsageJson then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln "FAIL usage errors should keep the requested diagnostics format"
    let hasDiagEntry (jsonStr expectedSev expectedFile : String) : Bool :=
      match Lean.Json.parse jsonStr with
      | .error _ => false
      | .ok j =>
        let verOk := match j.getObjValAs? Nat "version" with
          | .ok 1 => true
          | _ => false
        let arrOk := match j.getObjValAs? (Array Lean.Json) "diagnostics" with
          | .ok arr =>
            match arr[0]? with
            | some entry =>
              let sevOk := match entry.getObjValAs? String "severity" with
                | .ok s => s == expectedSev
                | _ => false
              let fileOk := match entry.getObjValAs? String "file" with
                | .ok f => f == expectedFile
                | _ => false
              let msgOk := match entry.getObjValAs? String "message" with
                | .ok m => !m.isEmpty
                | _ => false
              let rangeOk := match entry.getObjVal? "range" with
                | .ok r => (r.getObjVal? "start").isOk && (r.getObjVal? "end").isOk
                | .error _ => false
              sevOk && fileOk && msgOk && rangeOk
            | none => false
          | _ => false
        verOk && arrOk
    -- Diagnostics: renderer warning + JSON schema
    let warnSource := "def helper : Nat := 1\ntheorem uses_helper : helper = 1 := rfl\n"
    let warnExtract ← extractFile warnSource "Warn.lean"
    let warnDoc := buildDocument "Warn.lean" warnExtract.items {} warnExtract.env?
    let warnDiags := warnExtract.diagnostics ++ warnDoc.diagnostics
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if warnDiags.size != 1 || warnDiags[0]!.severity != DiagnosticSeverity.warning ||
       warnDiags[0]!.file != some "Warn.lean" || warnDiags[0]!.range.isNone then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln s!"FAIL expected 1 warning diagnostic with file and range, got {repr warnDiags}"
    let warnJsonStr := LeaVenTex.Cli.diagnosticsToJson warnDiags
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !hasDiagEntry warnJsonStr "warning" "Warn.lean" then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln s!"FAIL warning JSON did not match schema:\n{warnJsonStr}"
    -- Diagnostics: Lean elaboration error + JSON schema
    let errExtract ← extractFile "theorem broken : = := by\n" "Err.lean"
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if errExtract.diagnostics.isEmpty || errExtract.diagnostics[0]!.severity != DiagnosticSeverity.error ||
       errExtract.diagnostics[0]!.file != some "Err.lean" || errExtract.diagnostics[0]!.range.isNone then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln s!"FAIL expected error diagnostic with file and range, got {repr errExtract.diagnostics}"
    let errJsonStr := LeaVenTex.Cli.diagnosticsToJson errExtract.diagnostics
    modify (fun (s : TestState) => { s with checks := s.checks + 1 })
    if !hasDiagEntry errJsonStr "error" "Err.lean" then
      modify (fun (s : TestState) => { s with failures := s.failures + 1 })
      IO.eprintln s!"FAIL error JSON did not match schema:\n{errJsonStr}"
    pure ()).run {}
  if state.failures == 0 then
    IO.println s!"All {state.checks} checks passed."
    return 0
  else
    IO.eprintln s!"{state.failures} of {state.checks} checks failed."
    return 1

end LeaVenTex.Tests

unsafe def main : IO UInt32 := LeaVenTex.Tests.runTests
