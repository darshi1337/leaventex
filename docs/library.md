# Using LeaVenTex as a library

The `leaventex` executable is a thin wrapper around the `LeaVenTex` library. You
can import the library and render declarations yourself, without going through
the command line or the filesystem.

[`examples/LibraryUsage.lean`](../examples/LibraryUsage.lean) is a complete,
runnable example. It builds one declaration directly as a Lean `Expr`, passes it
to `buildDocument`, and prints the LaTeX fragment:

```sh
lake env lean examples/LibraryUsage.lean
```

The output is:

```latex
\begin{leaventexthm}[$\operatorname{LibraryExample.refl}$]
\label{leaventex:thm:LibraryExample.refl}
\[
  \forall\ n : \mathbb{N},\ n = n
\]
\end{leaventexthm}
```

The preamble and environment definitions are printed before this block.

## Main entry points

| Name | Module | What it does |
| --- | --- | --- |
| `Item` | `Extract.lean` | One declaration: `name`, `kind`, elaborated `type`, original `source`, and optional `proofSource?`. |
| `Config` | `Config.lean` | Renderer and document options: `fallback`, `theoremsOnly`, `includeDefinitions`, `includeProofs`, `standalone`, `labels`, `groupNamespaces`. |
| `renderWithConfig` | `Render.lean` | Renders a single `Expr` and returns `Rendered × Array Warning × Array String`. |
| `buildDocument` | `Document.lean` | Selects items, renders each type and returns a `BuiltDocument { latex, warnings, errors }`. |
| `extractFile` | `Extract.lean` | Elaborates a Lean source string and returns the declarations it contains. |

## Minimal program

```lean
import LeaVenTex

open Lean LeaVenTex

def item : Item := {
  name := `MyNamespace.my_theorem
  kind := .theorem
  type := myExpr
  source := "theorem my_theorem : ... := ..."
}

def doc : BuiltDocument :=
  buildDocument "my-file" #[item] {} none

#eval IO.println doc.latex
```

`buildDocument` is pure: it returns the LaTeX string, warnings and errors rather
than printing or writing anything, so callers decide how to present them.

## Rendering a Lean source string

`extractFile` runs Lean's parser and elaborator on a source string. It needs the
Lean search path and initializers to be set up, as `Cli.lean` does with
`initSearchPath (← findSysroot)` and `enableInitializersExecution`. After that,
`result.items` can be passed straight to `buildDocument`.

## Choosing options

All options live in `Config` and can be set with structure update syntax:

```lean
let cfg : Config := { standalone := true, labels := false, groupNamespaces := true }
let doc := buildDocument "my-file" result.items cfg result.env?
```

See the [architecture document](architecture.md) for how the stages fit together
and the [rendering reference](rendering.md) for what each renderer produces.
