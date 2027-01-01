# Troubleshooting

Find the message you see, then try the fix under it. Each entry gives the
symptom, the likely cause and something concrete to try.

Run the commands from the repository root unless an entry says otherwise. They
were run on Ubuntu 24.04 with Lean `v4.36.0` and TeX Live 2023. The PowerShell notes
were checked in Windows PowerShell 5.1. Nothing was run on macOS. Anything else that
was not run is marked **untested**.

| Where it fails | Exit code | Section |
| --- | --- | --- |
| `lake` does not start, or cannot find `leaventex` | not from LeaVenTex | [Setup](#setup) |
| `leaventex` rejects the command line | `1` | [Usage errors](#usage-errors) |
| Lean reports errors in the input | `2` | [Lean errors](#lean-errors) |
| Rendering stops at an unknown constant | `3` | [Rendering errors](#rendering-errors) |
| A file cannot be read or written | `4` | [File errors](#file-errors) |
| The `.tex` file does not compile, or the PDF is wrong | not from LeaVenTex | [LaTeX errors](#latex-errors) |

To see the exit code of the last command, run `echo $?`, or `$LASTEXITCODE` in
PowerShell. The codes are defined in the
[command-line reference](cli.md#exit-codes).

## Setup

### `lake: command not found`

PowerShell says `The term 'lake' is not recognized`.

**Cause:** elan is not installed, or this terminal does not have elan's folder on
its `PATH`.

**Fix:** if you have already installed elan, load its settings and check again:

```sh
. "$HOME/.elan/env"
command -v lake
```

If the second command prints nothing, [install elan](getting-started.md#1-install-elan).
On Windows, close PowerShell after installing it and open a new window.

### `no configuration file`, `no default toolchain configured` or `unknown executable leaventex`

**Cause:** you are not in the LeaVenTex checkout. The first two messages mean that
the folder is not a Lake project. The third means that it is a different one.

**Fix:** change to the folder you cloned, then try again:

```sh
cd leaventex
lake exe leaventex --help
```

### `error during download`

**Cause:** the first `lake` command downloads the pinned Lean version, and elan
could not reach the server.

**Fix:** check your connection. Behind a proxy, set `HTTPS_PROXY`. Then run
`lake --version` again. The message was reproduced with a blocked download; the
retry is untested.

## Usage errors

These exit with code 1, before LeaVenTex reads the input.

| Message | Likely cause | Try |
| --- | --- | --- |
| `no input file was given` | The command has options but no input. | `lake exe leaventex examples/Minimal.lean --stdout` |
| `more than one input file was given` | The path contains a space, or you passed two files. | Put the path in quotes: `lake exe leaventex "my file.lean"`. Run the command once per file. |
| `unknown option '--output=x.tex'` | `-o` and `--output` do not accept `=`. | `--output x.tex` |
| `option --fallback requires a mode argument` | The mode is missing. | `--fallback=name`, `--fallback=placeholder` or `--fallback=error` |
| `unknown fallback mode 'skip'` | The mode is not one of the three above. | Same as above. |

See [Option syntax](cli.md#option-syntax) for the full rules.

## Lean errors

These exit with code 2. LeaVenTex renders a file only if Lean accepts it.

### `Lean reported errors; no LaTeX was written`

**Cause:** the input has a syntax error or a proof that fails. The lines above this
message give the file, line and column:

```text
bad.lean:1:23: error: Type mismatch
```

**Fix:** correct the Lean code at that position, then check it without writing
any LaTeX:

```sh
lake exe leaventex input.lean --check
```

If the reported line looks correct and the file has an `import`, read the next
entry.

### Strange errors in a file that has an `import`

**Symptom:** Lean rejects code that is correct, with messages such as
`expected token` or `` Unknown constant `OfNat` ``.

**Cause:** an import failed, so even basic notation is missing. LeaVenTex shows
these follow-on errors but not the import error itself.

**Fix:** ask Lean for the real error:

```sh
lake env lean input.lean
```

| Lean says | Cause | Try |
| --- | --- | --- |
| `unknown module prefix 'Mathlib'`, or another package | The package is not available here. LeaVenTex does not install dependencies. | Run LeaVenTex from the project that has the package, as shown below. |
| `unknown module prefix`, naming your own module | The module is not built yet. | `lake build` in that project |
| No error, but LeaVenTex still fails | The project uses another Lean version than LeaVenTex. | Use the same version in both `lean-toolchain` files, then run `lake build` in both. |

To run LeaVenTex from another Lake project, build LeaVenTex first. Then, in the
other project:

```sh
lake build
lake env /path/to/leaventex/.lake/build/bin/leaventex input.lean --check
```

This was run with a small local module. Running it with Mathlib is untested.

### A type appears as a variable, such as `{Real : Type}`

**Symptom:** the command succeeds, but the LaTeX contains
`\forall\ \{Real : \mathrm{Type}_{u\_1}\}` where you expected a known type.

**Cause:** an import is missing. Lean does not know the name, so it treats it as an
implicit variable. The statement is not the one you meant.

**Fix:** add this line after the imports and run the command again:

```lean
set_option autoImplicit false
```

Lean now reports `` Unknown identifier `Real` ``. Add the import that defines it.

## Rendering errors

### `rendering aborted because --fallback=error was selected`

**Cause:** a theorem uses a constant that LeaVenTex has no notation for, and
`--fallback=error` turns that into an error with exit code 3. The lines above the
message name the constant:

```text
error: unsupported constant 'LeaVenTexExamples.double'
```

**Fix:** if the constant is defined in the same file, include the definitions:

```sh
lake exe leaventex examples/Basic.lean --stdout --fallback=error --definitions
```

If it is imported, `--definitions` does not help. Choose a mode that continues with
a warning and exit code 0:

```sh
lake exe leaventex examples/Basic.lean --stdout --fallback=placeholder
```

To see which line each error comes from, add `--diagnostics=json`. See
[Fallback modes](cli.md#fallback-modes) for what each mode prints.

## File errors

These exit with code 4.

| Message | Likely cause | Try |
| --- | --- | --- |
| `cannot read '…': no such file or directory` | The path is wrong. It is relative to the current folder. | `ls examples` to check the name |
| `cannot read '…': … containing non UTF-8 data` | The file was saved in another encoding. | Save it as UTF-8. For a Latin-1 file: `iconv -f ISO-8859-1 -t UTF-8 old.lean > new.lean` |
| `cannot write '…': no such file or directory` | The output folder does not exist. | `mkdir -p out`, then `-o out/Minimal.tex` |
| `inappropriate type … illegal operation on a directory` | The input or output path is a folder. | Give a file name, such as `-o out/Minimal.tex` |

## LaTeX errors

These come from the TeX engine, after LeaVenTex has finished. The notes on engines
cover only the cases described here.

### `pdflatex: command not found`

The project's scripts say `pdflatex was not found` or `Missing xelatex on PATH`.

**Cause:** there is no TeX distribution, or its folder is not on your `PATH`.

**Fix:** install one, open a new terminal and run `pdflatex --version`. On Ubuntu,
the packages that CI uses for pdfLaTeX are (installation untested):

```sh
sudo apt-get install texlive-latex-recommended cm-super
```

For XeLaTeX and LuaLaTeX, see the
[package list in CI.md](CI.md#xelatex-and-lualatex).

### ``File `….sty' not found``

**Cause:** your TeX installation does not have that LaTeX package.

**Fix:** check whether TeX can find it. This prints a path if it can and nothing if
it cannot:

```sh
kpsewhich listings.sty
```

On Ubuntu, `listings` and `xcolor` are in `texlive-latex-recommended`. With
upstream TeX Live, try `tlmgr install listings`. With MiKTeX, use the MiKTeX
Console. Both are untested.

### `Undefined control sequence` at `\lstset` or `\operatorname`

**Cause:** the default output is a fragment, not a complete document. It was
compiled alone or added to a document that does not load its packages.

**Fix:** generate a complete document:

```sh
lake exe leaventex examples/Minimal.lean --standalone -o Minimal.tex
pdflatex -interaction=nonstopmode -halt-on-error Minimal.tex
```

Or load the packages in your own document before `\input`:

```latex
\usepackage{amsmath,amssymb,amsthm,listings}
```

### `Command \leaventexthm already defined`

**Cause:** the document includes two or more fragments, and each one defines the
same theorem environments.

**Fix:** keep the `\newtheorem` lines in the first fragment and delete them from the
others:

```sh
sed -i.bak '/^\\newtheorem{leaventex/d' second.tex
```

Do this again each time you regenerate the fragment.

### `Unicode character … not set up for use with LaTeX`, or letters missing from the PDF

**Symptom:** the Lean file uses names such as `α` or `x₁`. pdfLaTeX stops with this
error. XeLaTeX and LuaLaTeX finish without an error, but those letters are missing
from the PDF. To check for that, search the log:

```sh
grep "Missing character" Minimal.log
```

**Cause:** LeaVenTex writes variable names as they are in Lean. pdfLaTeX has no
definition for these characters, and the default XeLaTeX and LuaLaTeX fonts do not
contain them.

**Fix:** use ASCII names in the Lean file, such as `A` and `x1`. Or define each
character in the preamble of your document:

```latex
\usepackage{newunicodechar}
\newunicodechar{α}{\ensuremath{\alpha}}
\newunicodechar{₁}{\ensuremath{_1}}
```

This compiled with all three engines, with no characters missing. On Ubuntu,
`newunicodechar` is in `texlive-latex-extra`.

### `There were undefined references`, or `Rerun to get cross-references right`

**Cause:** LaTeX needs a second run to fill in `\ref` numbers.

**Fix:** run the same `pdflatex` command again. If a reference is still undefined,
check the label name against the [FAQ](FAQ.md#8-how-do-i-cross-reference-a-theorem),
and that you did not use `--no-labels`.

## Still stuck?

Ask in the place listed in [SUPPORT.md](../SUPPORT.md). Include a small `.lean`
input, the exact command, its full output and the output of `lean --version`.
