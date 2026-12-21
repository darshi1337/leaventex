import LeaVenTex

/-!
# Using LeaVenTex as a library

This example imports the `LeaVenTex` library directly, builds one declaration
without the CLI or any filesystem access, and prints the LaTeX fragment.

Run it from the repository root with:

```sh
lake env lean examples/LibraryUsage.lean
```
-/

open Lean LeaVenTex

/-- The type of `∀ n : Nat, n = n`, built directly as a Lean expression. -/
def exampleType : Expr :=
  Expr.forallE `n (Expr.const ``Nat [])
    (mkApp2 (Expr.const ``Eq [0]) (Expr.bvar 0) (Expr.bvar 0))
    BinderInfo.default

/-- A declaration record as `Extract.lean` would produce it. -/
def exampleItem : Item := {
  name := `LibraryExample.refl
  kind := .theorem
  type := exampleType
  source := "theorem refl (n : Nat) : n = n := rfl"
}

/-- Build the LaTeX fragment. Pass a `Config` to select definitions,
proofs, standalone output or label behaviour. -/
def exampleDoc : BuiltDocument :=
  buildDocument "library-example" #[exampleItem] {} none

#eval IO.println exampleDoc.latex
