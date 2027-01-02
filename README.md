<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo.svg" alt="LeaVenTex — an open-source Lean 4 to LaTeX converter" width="820">
  </picture>
</p>

<h1 align="center">Welcome to LeaVenTex</h1>

<p align="center"><em>Turn real, machine-checked Lean&nbsp;4 proofs into beautiful LaTeX mathematics.</em></p>

<p align="center">
  <a href="https://github.com/darshi1337/leaventex/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/darshi1337/leaventex/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/darshi1337/leaventex/actions/workflows/consistency.yml"><img alt="Consistency" src="https://github.com/darshi1337/leaventex/actions/workflows/consistency.yml/badge.svg"></a>
  <a href="https://github.com/darshi1337/leaventex/actions/workflows/security.yml"><img alt="Security" src="https://github.com/darshi1337/leaventex/actions/workflows/security.yml/badge.svg"></a>
</p>

---

## Hello, and welcome! 👋

Thank you for stopping by. LeaVenTex is a small, open-source project with a simple
goal: let you write mathematics in **Lean 4** and publish it as **LaTeX**.

Whether you are a mathematician curious about formal proofs, a student learning Lean,
or someone who simply enjoys well-typeset documents, you are in the right place.

## What is LeaVenTex?

Lean is wonderful for checking that a proof is correct, but its syntax is not meant for
a journal page. LeaVenTex bridges that gap. It reads a Lean source file, asks Lean's own
elaborator what each theorem actually says, and then re-draws those statements as
proper mathematical notation.

Because the statements come from the elaborator rather than from smart pattern
matching, what you see in the PDF is what Lean actually checked — not a guess.

## What makes it nice

- **Faithful, not fancy.** Theorem statements are rendered from the elaborated types,
  so implicit arguments, coercions and binder structure are respected.
- **Readable mathematics.** Parentheses appear only where the mathematics needs them,
  and quantifiers are grouped naturally.
- **Familiar notation.** Arithmetic, equality, logic, sets, sums, limits, derivatives,
  integrals and matrices all have dedicated rendering.
- **Clear provenance.** Theorems, definitions and axioms are rendered from their
  elaborated types. Inductive types, structures, classes and named instances are
  included as Lean source listings, preserving their constructors and fields.
  Proofs can be attached as clearly-labelled listings when you want them.
- **Deterministic output.** The same input always produces the same document, which
  makes it pleasant to keep in version control.
- **Honest about limits.** Unknown notation is flagged with a warning instead of being
  silently mis-rendered.

## Who it is for

- Authors who keep formal proofs in Lean but want a paper, thesis or lecture note in LaTeX.
- Teachers who would like checked theorems to appear as clean mathematics.
- Anyone exploring how formalisation and typesetting can meet.

## Project status

The first milestone is complete: a real Lean file with mathematical declarations
produces a valid LaTeX fragment or a complete, compilable document. The project is
young and growing, and thoughtful contributions, bug reports and ideas are very welcome.

LeaVenTex is built with Lean `v4.36.0` and needs no Mathlib for its core examples.
Inductive types, structures, classes and named instances are included as source
listings; anonymous instances and unsupported command forms are not emitted as
separate declarations. See [the rendering reference](docs/rendering.md) for the
current coverage and limitations.

## Getting involved

You do not need to be a Lean expert to help. Documentation fixes, clearer wording,
extra examples and friendly bug reports are all valuable.

- **[docs/getting-started.md](docs/getting-started.md)** — a step-by-step first run, from install to a compiled PDF.
- **[docs/cli.md](docs/cli.md)** — every command-line option, its default, and the exit codes.
- **[docs/troubleshooting.md](docs/troubleshooting.md)** — common setup, Lean and LaTeX errors, and how to fix them.
- **[docs/comparison.md](docs/comparison.md)** — how LeaVenTeX differs from related tools.
- **[CONTRIBUTING.md](CONTRIBUTING.md)** — how to set up the project, run the checks and
  send a change.
- **[docs/CI.md](docs/CI.md)** — how the build, tests and security checks work.
- **[docs/architecture.md](docs/architecture.md)** — the modules and how a Lean file becomes LaTeX.
- **[docs/rendering.md](docs/rendering.md)** — which Lean constructs have dedicated LaTeX and what falls back.
- **[docs/library.md](docs/library.md)** — importing the library and rendering declarations from Lean code.
- **[SECURITY.md](SECURITY.md)** — how to report a vulnerability privately.
- **[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)** — the kind of community we want to be.
- **[SUPPORT.md](SUPPORT.md)** — where to ask a question or find help.
- **[CHANGELOG.md](CHANGELOG.md)** — what has changed so far.

## Contributors

Thank you to everyone who has helped LeaVenTex grow. 💙

<!-- contributors:start -->
<!-- contributors:end -->

## License

LeaVenTex is released under the MIT License. See [LICENSE](LICENSE).
