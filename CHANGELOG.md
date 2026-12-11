# Changelog

All notable changes to LeaVenTex are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-11

### Added

- Lean 4 to LaTeX converter driven by Lean's own elaborator, with no regex
  rewriting and no LLM in the rendering path.
- Precedence-aware renderer for elaborated expressions: variables, applications,
  binders, propositions, arithmetic, powers, casts and common container types.
- Name-recognised rendering for sets, finset sums and products, filters,
  derivatives, integrals and matrices.
- Theorem, definition, axiom and opaque blocks with configurable unknown-constant
  fallback (`name`, `placeholder`, `error`).
- `--standalone` documents and `--include-proofs` listings with Unicode notation
  mapped for pdfLaTeX.
- Deterministic output and documented exit codes.
- Render test suite, example sources and a pdfLaTeX compile script.

### Notes

- Mathlib constructs are recognised by constant name, not verified against a
  Mathlib build. See the Limitations section in the README.
- Only pdfLaTeX on the bundled examples was verified.
