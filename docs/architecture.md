# Architecture and data flow

LeaVenTex is a small Lean 4 package that turns a Lean source file into LaTeX. The
pipeline has four stages: read and elaborate the source with Lean's own
frontend, extract the user-written declarations, render each elaborated type to
LaTeX, and assemble a fragment or standalone document.

## Data flow

```text
input.lean
   │
   ▼
Cli.lean            parse arguments, read the file, choose the output
   │
   ▼
Extract.lean        Lean parser + elaborator (processHeader, processCommands)
   │                → ExtractResult { items, errors, messages, env? }
   ▼
Document.lean       select items, render each type, wrap in theorem environments
   │                → BuiltDocument { latex, warnings, errors }
   ▼
Cli.lean            print to stdout or write <input>.tex, pick the exit code
```

## Modules

| Module | Responsibility |
| --- | --- |
| `LeaVenTex.lean` | Aggregate import root for the library. |
| `LeaVenTex/Version.lean` | Project version constant printed by `--version`; checked against `lakefile.lean` in CI. |
| `LeaVenTex/Config.lean` | `Config` (CLI options) and `FallbackMode` (`name`, `placeholder`, `error`). |
| `LeaVenTex/Extract.lean` | Elaborates a Lean source string and collects the declarations written in it. |
| `LeaVenTex/Render.lean` | Precedence-aware `Expr` → LaTeX renderer and the constant table. |
| `LeaVenTex/Document.lean` | Item selection, LaTeX preamble, theorem environments, standalone wrapper, proof listings and source appendix. |
| `LeaVenTex/Cli.lean` | Argument parsing, filesystem I/O, warning and error printing, exit codes. |
| `Main.lean` | Entry point of the `leaventex` executable; delegates to `LeaVenTex.Cli.main`. |
| `Tests.lean` | End-to-end test runner built as `render-tests`; elaborates a fixture and compares rendered LaTeX with exact strings. |

## Stages

### 1. Extraction (`Extract.lean`)

`extractFile` strips a leading UTF-8 byte-order mark, parses the file header, and
elaborates the commands with `Elab.IO.processCommands` so imports resolve and
declarations are type-checked. Compiler messages are split into errors and
warnings; if Lean reports any error, extraction stops and no items are returned.

Declarations are collected by walking `state.commands`, not by scanning the
environment. The walk tracks `namespace`, `section`, `mutual` and `end` to build
fully qualified names, matches `Parser.Command.declaration` nodes of kind
`theorem`, `definition`/`abbrev`, `axiom` or `opaque`, skips private and
compiler-generated names, and looks up the elaborated `ConstantInfo` in the
environment. Each `Item` keeps:

- `name` and `kind`
- `type`, the elaborated `Expr` that the renderer consumes
- `source`, the original command text, used for the appendix
- `proofSource?`, the proof text for theorems, used by `--include-proofs`

### 2. Rendering (`Render.lean`)

`renderWithConfig` is pure: it takes the configuration, the declaration name, the
`Expr` to render, the environment (for implicit-argument detection) and the set
of local declaration names, and returns a `Rendered` value plus warnings and
errors.

`Rendered` carries the LaTeX string and a precedence level. `mkBin` and
`childTex` insert parentheses only when a child binds more loosely than its
context, which is what keeps the output readable without guessing.

`renderForall` groups consecutive binders that share a binder info and a rendered
type, and emits `\to` for non-dependent arrows. `knownConst` dispatches on
constant name for types, logic, arithmetic, relations, sets, functions, lists,
pairs, options and sums, big operators, limits, derivatives, integrals and
matrices. Anything else goes to `renderUnknownConst`, which applies the selected
`FallbackMode`; names declared in the same file are rendered as operators
without a warning.

Escaping helpers keep text safe: `texEscapeText` for names and text, `texName`
for `\operatorname{...}` identifiers, and `texListing` for proof listings, where
Unicode notation is wrapped so it still compiles with pdfLaTeX.

### 3. Document assembly (`Document.lean`)

`selectedItems` decides what is emitted: only theorems by default, theorems only
when `--theorems-only` is set, and all kinds when `--definitions` is set.
`buildDocument` renders each selected type and wraps it with `itemBlock` in the
matching environment (`leaventexthm`, `leaventexdef`, `leaventexax`,
`leaventexop`). With `--include-proofs`, the original proof follows as a
`lstlisting` inside a `proof` environment and an appendix lists the original
sources. Warnings are emitted as `% WARNING` comments at the top of the output;
errors from `--fallback=error` are returned to the caller and nothing is written.
`--standalone` prepends `standaloneHead`, which adds the document class and
preamble. By default each declaration block carries a stable
`\label{leaventex:<kind>:<encoded name>}`; `--no-labels` (`cfg.labels := false`)
omits it. With `--group-namespaces` (`cfg.groupNamespaces := true`),
`buildDocument` groups blocks under `\section*{<namespace>}` headings in
first-seen namespace order, while keeping source order inside each group.

### 4. CLI (`Cli.lean`)

`Cli.lean` is the only module that touches the filesystem or process state. It
parses arguments into `CliOptions`, reads the input file, calls `extractFile`
then `buildDocument`, prints Lean messages and renderer warnings, and maps
failures to exit codes. `--check` stops after `extractFile`: it prints Lean
messages and returns 0 when elaboration succeeds, without calling
`buildDocument` or writing any output. Passing `-` as the input path reads
standard input and uses `(stdin)` as the source name in messages and titles;
output defaults to standard output for stdin input unless `-o` is given.

Exit codes:

| Exit code | Meaning |
| --- | --- |
| 0 | success |
| 1 | usage error |
| 2 | Lean parse or elaboration error |
| 3 | rendering error (for example `--fallback=error`) |
| 4 | input/output error |

## Extension points

| Change | Where |
| --- | --- |
| Render a new constant | add a case to `knownConst` in `Render.lean`, add an exact-string test in `Tests.lean` |
| Change fallback behaviour | `FallbackMode`/`Config` in `Config.lean`, `renderUnknownConst` in `Render.lean`, `parseFallback` and help text in `Cli.lean` |
| Add a CLI option | `CliOptions`, `parseArgs` and `helpText` in `Cli.lean`; pass it through `Config` if the document builder needs it |
| Add a declaration kind | `ItemKind` and `declarationKind?` in `Extract.lean`, environments and labels in `Document.lean` |
| Change document styling | `preamble`, `standaloneHead`, `itemBlock` and `appendixBlock` in `Document.lean` |
| Bump the version | `lakefile.lean`, `CHANGELOG.md` and `LeaVenTex/Version.lean` together |

## Design constraints

- `Render.lean` stays a pure library; `Cli.lean` is the only module that reads
  and writes files.
- Statements come from the elaborated `Expr`, never from re-parsing source text,
  so implicit arguments, coercions and binder structure are respected.
- Output is deterministic: the same input always produces the same document.
- Precedence changes are deliberate; `Tests.lean` compares exact strings so an
  accidental parenthesis change fails the suite.

See [CI.md](CI.md) for the checks that guard these modules, [rendering.md](rendering.md)
for the Lean-to-LaTeX table, [diagnostics.md](diagnostics.md) for the
`--diagnostics json` schema, [library.md](library.md) for using the modules directly
from Lean code, and [CONTRIBUTING.md](../CONTRIBUTING.md) for the contribution process.
