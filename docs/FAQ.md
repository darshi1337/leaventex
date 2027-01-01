# Frequently Asked Questions

## 1. Does LeaVenTex require Mathlib?

No. LeaVenTex's core examples do not require Mathlib. It is built with Lean 4.36.0.

If your Lean file imports Mathlib or another package, that dependency must be available in the Lean environment used to run LeaVenTex. LeaVenTex does not install external dependencies for you.

See the [README](../README.md) and [Contributing Guide](../CONTRIBUTING.md).

## 2. Does LeaVenTex prove theorems?

No. LeaVenTex does not create or prove new theorems. Lean checks the input proofs, and LeaVenTex uses Lean's elaborator to extract and render the declarations' mathematical statements.

Use the `--include-proofs` option to include the original Lean proof code as a labelled listing. Proofs are not converted into natural-language explanations.

See the [README](../README.md).

## 3. Which TeX engine should I use?

LeaVenTex generates LaTeX output. Its bundled PDF compilation script, `scripts/compile-example.ps1`, uses **pdfLaTeX**.

The CLI does not provide a TeX engine selection option. `scripts/check-tex-engines.sh` compiles `examples/Basic.lean` with XeLaTeX and LuaLaTeX, and `scripts/compile-example.ps1` uses pdfLaTeX. CI compiles only `examples/Basic.lean` with pdfLaTeX, and only when a change touches the [PDF workflow's input paths](../.github/workflows/pdflatex.yml). Other engines are not verified.

See the [CI documentation](CI.md).

## 4. What happens when LeaVenTex encounters unknown notation?

LeaVenTex provides three fallback modes:

- `name` (default): Renders the unknown constant using its name and displays a warning.
- `placeholder`: Renders a visible placeholder and displays a warning.
- `error`: Stops rendering and reports an error instead of producing output.

Choose a mode using `--fallback`, for example:

```bash
leaventex input.lean --fallback placeholder
```

See the [command-line reference](cli.md#fallback-modes) and the [README](../README.md).

## 5. Can I include definitions and proofs in the output?

Yes. Use these CLI options:

- `--definitions`: Includes definitions, axioms and opaque declarations.
- `--include-proofs`: Includes original Lean proof code as labelled listings and appends a Lean sources appendix.
- `--group-namespaces`: Groups declarations under `\section*{<namespace>}` headings, using the full prefix for nested namespaces such as `Outer.Inner`. Disabled by default.
- `--standalone`: Generates a complete LaTeX document with a preamble.
- `--stdout`: Prints the generated LaTeX to standard output.

See the [command-line reference](cli.md) for every option, and the [README](../README.md).

## 6. What if my Lean file has errors?

The input file must parse and elaborate successfully in Lean. If Lean reports errors, fix them and ensure that all required imports and dependencies are available before running LeaVenTex.

For common errors and their fixes, see [Troubleshooting](troubleshooting.md). For setup and help, see the [Contributing Guide](../CONTRIBUTING.md) and [Support](../SUPPORT.md).

## 7. Where can I find more information?

- [README](../README.md) – Project overview and usage.
- [Command-line reference](cli.md) – Options, defaults and exit codes.
- [Troubleshooting](troubleshooting.md) – Common errors and how to fix them.
- [Contributing Guide](../CONTRIBUTING.md) – Setup and contribution instructions.
- [CI Documentation](CI.md) – Build, test and documentation checks.
- [Support](../SUPPORT.md) – Getting help.
- [Minimal Example](../examples/Minimal.lean) – A basic Lean input example.

## 8. How do I cross-reference a theorem?

Each declaration gets a deterministic label of the form
`\label{leaventex:<kind>:<encoded name>}`, for example
`\label{leaventex:thm:foo}` or
`\label{leaventex:thm:LeaVenTexExamples.mem_00005funion}` for
`LeaVenTexExamples.mem_union`. The kind is `thm`, `def`, `ax` or `op`; dots are
kept and other non-alphanumeric characters are encoded as `_` plus a six-digit
hexadecimal code point, so different names cannot collide.

Use `\ref{leaventex:thm:foo}` in your document. Pass `--no-labels` if you do not
want labels emitted. See the [rendering reference](rendering.md#known-gaps-and-limitations).
