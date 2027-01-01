# Command-line reference

This page lists every `leaventex` option with its default value and accepted
syntax, and explains where output goes and what each exit code means. For a
guided first run, see [getting-started.md](getting-started.md). For the short
built-in summary, run `lake exe leaventex --help`.

Run the commands on this page from the repository root.

## Usage

```text
leaventex <input.lean> [options]
leaventex - [options]
```

Give exactly one input: a path to a Lean file, or `-` to read Lean source from
standard input. Options can come before or after the input, in any order.

## Options

| Option | Default | Effect |
| --- | --- | --- |
| `-o <file>`, `--output <file>` | `<input>.tex`, or standard output when the input is `-` | Write the LaTeX to `<file>`. |
| `--stdout` | off | Write the LaTeX to standard output. |
| `--check` | off | Parse and elaborate only; write no LaTeX. |
| `--theorems-only` | theorems only | Include only theorems. |
| `--definitions` | off | Also include definitions, axioms and opaque declarations. |
| `--include-proofs` | off | Include the original Lean proofs as listings, plus a source appendix. |
| `--standalone` | off (LaTeX fragment) | Emit a complete document with a preamble and `\begin{document}`. |
| `--no-labels` | labels on | Do not emit `\label` for declarations. |
| `--group-namespaces` | off | Group declarations under namespace headings. |
| `--fallback <mode>`, `--fallback=<mode>` | `name` | What to do with unknown constants: `name`, `placeholder` or `error`. See [Fallback modes](#fallback-modes). |
| `--diagnostics <fmt>`, `--diagnostics=<fmt>` | `text` | Format of messages on standard error: `text` or `json`. See [Diagnostics formats](#diagnostics-formats). |
| `-V`, `--version` | | Print the version and exit. |
| `-h`, `--help` | | Show the built-in help and exit. |

### Option syntax

- Only `--fallback` and `--diagnostics` accept the `--option=value` form.
  `-o` and `--output` need a space before the file name: `--output=out.tex` and
  `-oout.tex` are rejected as unknown options.
- `-o` takes the next argument as its file name, even if that argument starts
  with `-`.
- If `-o`, `--fallback` or `--diagnostics` is repeated, the last value wins.
- `--theorems-only` overrides `--definitions`, whichever comes first.
- Arguments are read from left to right, and `--help` or `--version` stops the
  reading. A mistake before it is still a usage error; anything after it is
  ignored.
- An argument that starts with `-` is read as an option, except `-` itself. For
  an input file with such a name, add `./`, for example `./-input.lean`.

## Input and output

| Command line | LaTeX goes to |
| --- | --- |
| `leaventex input.lean` | `input.tex`, next to the input |
| `leaventex input.lean -o out.tex` | `out.tex` |
| `leaventex input.lean --stdout` | standard output |
| `leaventex -` | standard output |
| `leaventex - -o out.tex` | `out.tex` |
| any of these with `--check` | nowhere |

- The default output name replaces a final `.lean` with `.tex`. If the input name
  does not end in `.lean`, `.tex` is added to it.
- An existing output file is overwritten.
- `--stdout` overrides `-o`: no file is written when both are given.
- `--check` overrides both `-o` and `--stdout`. It stops before rendering, so it
  does not report unknown constants, even with `--fallback=error`.
- Lean messages, warnings, errors and the `Wrote <file>` line go to standard
  error. Standard output carries only the LaTeX, so it is safe to pipe.
- Source read from standard input is called `(stdin)` in messages and in the
  title of a `--standalone` document.

For example, this reads from a pipe and writes the LaTeX to standard output:

```sh
cat examples/Minimal.lean | lake exe leaventex -
```

## Fallback modes

`--fallback` decides what happens when the renderer meets a constant it does not
know. In `examples/Basic.lean`, the theorem `double_zero` uses a local definition
named `double`. Without `--definitions`, `double` is an unknown constant:

| Mode | LaTeX for `double 0 = 0` | Result |
| --- | --- | --- |
| `name` (default) | `\operatorname{LeaVenTexExamples.double}(0) = 0` | Warning, exit code 0 |
| `placeholder` | `\langle \operatorname{LeaVenTexExamples.double} \rangle = 0` | Warning, exit code 0 |
| `error` | none | Error, exit code 3 |

Each warning is printed on standard error and repeated as a `% WARNING` comment
in the LaTeX. With `error`, no LaTeX is written:

```sh
lake exe leaventex examples/Basic.lean --stdout --fallback=error
```

```text
error: unsupported constant 'LeaVenTexExamples.double'
error: unsupported constant 'LeaVenTexExamples.double'
error: rendering aborted because --fallback=error was selected.
```

The error appears twice because two theorems use `double`. To see which
declaration each error belongs to, use `--diagnostics=json`, which adds source
positions. See also
[Unknown constants and fallbacks](rendering.md#unknown-constants-and-fallbacks).

## Diagnostics formats

- `text` (default) prints human-readable messages.
- `json` prints a single JSON document instead, even when there is nothing to
  report. The `Wrote <file>` line is not printed.

Both formats use standard error and the same exit codes.

```sh
lake exe leaventex examples/Minimal.lean --check --diagnostics=json
```

```json
{"version": 1, "diagnostics": []}
```

The fields are described in [diagnostics.md](diagnostics.md).

## Exit codes

| Code | Meaning | Typical cause |
| --- | --- | --- |
| `0` | Success | LaTeX was written, or `--check`, `--help` or `--version` finished. Warnings do not change the code. |
| `1` | Usage error | Unknown option, missing or invalid option value, no input, or more than one input. |
| `2` | Lean parse or elaboration error | The input has a syntax error or a proof that fails. |
| `3` | Rendering error | An unknown constant with `--fallback=error`. |
| `4` | Input/output error | The input cannot be read or the output cannot be written. |

With codes 1, 2 and 3, no output file is created and an existing one is left
unchanged.

## More examples

Check a file without writing anything:

```sh
lake exe leaventex examples/Minimal.lean --check
```

Write a complete document with definitions and proofs:

```sh
lake exe leaventex examples/Basic.lean --definitions --include-proofs --standalone -o Basic.tex
```

Print a fragment without labels, grouped by namespace:

```sh
lake exe leaventex examples/Basic.lean --stdout --no-labels --group-namespaces
```
