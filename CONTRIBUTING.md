# Contributing to LeaVenTex

Thanks for looking at LeaVenTex. It is a small Lean 4 package that elaborates a
Lean source file with Lean's own frontend and renders the declared types as
LaTeX. There is no LLM and no regex rewriting in the path: the statements come
from the elaborator.

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Start by running it

Read the [README](README.md) and follow the
[getting-started tutorial](docs/getting-started.md) first, then build and run
the tool on the bundled example:

```sh
lake build
lake exe leaventex examples/Minimal.lean --stdout
```

Write down what breaks, what confuses you, and what looks wrong in the output.
Then look at the
[`help wanted`](https://github.com/darshi1337/leaventex/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
and [`good first issue`](https://github.com/darshi1337/leaventex/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22)
lists. A useful issue names the files it touches and what "done" means.

## Your first contribution

New here? Start with the
[`first-timers-only`](https://github.com/darshi1337/leaventex/issues?q=is%3Aissue+is%3Aopen+label%3Afirst-timers-only)
list. Each one stays small. A maintainer will guide your first PR.

What the labels mean:

- **`first-timers-only`** — reserved for first-time contributors.
- **`good first issue`** — self-contained, about an evening of work.
- **`help wanted`** — real work that assumes some comfort with the codebase.
- **`lean`, `examples`, `tests`, `documentation`** — the main area the issue touches.
- **`github_actions`, `dependencies`** — narrower infrastructure areas.

### Claiming an issue

Comment on the issue. A maintainer assigns it to you, so two people do not
write the same patch. If seven days pass with no draft PR and no update, the
issue opens again. That judges nothing about you; it keeps a quiet claim from
blocking the next person. If you need more time, say so.

One issue per PR. Do not start work on an issue that another person owns.

If no issue fits, open a feature request first. This matters most for new
notation support: a renderer keyed by constant name needs a test with a local
stub, not just a mapping in `Render.lean`.

Stuck halfway? Open a draft PR and ask.

## Getting set up

You need [elan](https://github.com/leanprover/elan). The Lean version is pinned
in [`lean-toolchain`](lean-toolchain) (`v4.36.0`); elan downloads it on first
use. No Mathlib is required for the core examples.

```sh
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
lake --version
lake build
```

On Windows, run `elan-init.ps1` from the elan site and use PowerShell for the
helper scripts:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/check.ps1
```

### Using the VS Code Dev Container

You can use the provided Dev Container for a reproducible development
environment without installing Lean manually.

Requirements:
- Docker Desktop (or another compatible Docker runtime).
- Visual Studio Code with the Dev Containers extension.

Steps:
1. Open the repository in VS Code.
2. Run `Dev Containers: Reopen in Container` from the Command Palette.
3. Wait for the container to build and `lake build` to finish.
4. Open a terminal in the container and run the test suite:

   ```sh
   lake build render-tests
   lake exe render-tests
   ```

The container uses the version pinned in `lean-toolchain`.
TeX support is optional. To install the TeX packages, set
`INSTALL_TEX` to `true` in `.devcontainer/devcontainer.json`
under `build.args`.


A LaTeX engine (`pdflatex`, `xelatex`, …) is only needed if you want to compile
generated `.tex` files. It is not required to build or test LeaVenTex.

## Before opening a PR

Run these from the repository root:

```sh
lake build
lake build render-tests
lake exe render-tests
```

If you changed CLI behaviour or output, also run:

```sh
lake exe leaventex examples/Minimal.lean --stdout
```

If you changed generated LaTeX, compile a standalone document (needs a TeX
distribution):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/compile-example.ps1
```

To run the build, the test build and the tests in one command, use
`bash scripts/check.sh` on Linux and macOS, or `scripts/check.ps1` on Windows.
Both stop at the first failure.

### What CI runs

CI runs on Ubuntu with the pinned Lean toolchain:

- `lake build` for the library and CLI
- `lake build render-tests` and `lake exe render-tests`
- a CLI smoke test on `examples/Minimal.lean`
- `actionlint` and `zizmor` on the workflows
- CodeQL on the GitHub Actions workflows (CodeQL has no Lean extractor)
- dependency review, Gitleaks, OSV (report-only), OpenSSF Scorecard
- an offline markdown link check

The standalone example workflow installs TeX and runs `pdflatex` on pushes and pull requests that touch its [input paths](.github/workflows/pdflatex.yml).
If your change affects generated LaTeX, run `scripts/compile-example.ps1`
locally and say what you compiled in the PR text.

A maintainer merges only after the checks pass. On your first PR, CI may wait
for a maintainer to approve the run. A workflow that stays at "pending" is
normal. It is not a failure of your patch.

PRs also pass a star gate: the author must star the repository before the
`Author starred the repo` check turns green. Bot accounts are exempt. If the
check is red, star the repository, then push a commit or reopen the PR.

## Code style

- Lean code follows the layout of the existing modules in `LeaVenTex/`. The
  module map and data flow are described in
  [docs/architecture.md](docs/architecture.md). Keep
  `Cli.lean` as the only module that touches the filesystem or process state;
  `Render.lean` stays a pure library.
- Add a test to `Tests.lean` for every rendering rule you change. The suite
  checks exact LaTeX, so a precedence change must be deliberate.
- Do not add a comment that repeats what the code says. Add one only when the
  reason is not clear from the code.
- Keep changes narrow. A bug fix should not carry an unrelated refactor.
- Generated `.tex`, `.pdf` and build output are ignored for a reason. Do not
  commit them.
- Line endings and indentation are configured in [`.editorconfig`](.editorconfig)
  and [`.gitattributes`](.gitattributes) (`LF` for text files, `CRLF` for
  Windows scripts).

## Commit messages

Use a Conventional Commits subject:

```text
fix: insert parentheses around nested implications
feat: render Finset products by constant name
docs: explain the fallback modes
test: cover negated applications
```

The changelog sync reads `feat:`, `fix:`, `perf:` and `security:` commits.
Other types are welcome but stay out of the changelog. Use the body for details
and the issue reference. Keep the subject short and in the imperative mood.

Do not edit `CHANGELOG.md` in a normal PR. The `[Unreleased]` section is
generated and maintainers edit versioned sections at release time. Describe
the change in the PR text instead.

## AI-assisted contributions

AI tools are allowed. You are responsible for the patch you send.

- Say in the PR text which tool helped and what it changed. One line is enough.
- Run the checks yourself. Do not send code you cannot explain or debug.
- Review generated tests and docs like any other change.
- Do not let a tool add a dependency, a network call, a permission or a CI
  change without saying so.

## Reporting bugs and requesting features

Use the forms under [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE/bug_report.yml). The
bug form asks for your OS, the output of `lean --version` and the command you
ran. A small `.lean` input that reproduces the problem is the most useful thing
you can include.

For setup questions, use
[Q&A discussions](https://github.com/darshi1337/leaventex/discussions/categories/q-a).
For security reports, follow [SECURITY.md](SECURITY.md). Do not open a public
issue for a vulnerability.

## What gets reviewed

LeaVenTex welcomes contributions year-round. The same bar applies to all of
them:

- **Reviewed** — bug fixes, tests, new rendering rules with tests, documentation
  that adds a fact or fixes an error.
- **Closed without review** — whitespace-only reformatting, unasked dependency
  bumps, and README edits that reword working prose without adding facts.

Quality over count. One tested fix is worth more than four cosmetic PRs.

## Reviewer and maintainer ladder

Roles build on trust and a record of good work. There is no fixed count and no
application form. A maintainer invites you when the fit is clear.

| Role | What you do | How you get there |
| --- | --- | --- |
| Contributor | Send scoped PRs, report reproducible bugs, improve docs | A merged PR |
| Regular | Review other PRs, triage issues, answer questions | A few merged PRs and useful review comments |
| Reviewer | Approve or request changes in an area you know | Sustained, careful review as a Regular |
| Maintainer | Merge, cut releases, set direction, handle security reports | Invited by an existing maintainer |

Review the change, not the person. Say what blocks a merge and what is only a
suggestion.

Pull requests are automatically routed for review via
[`.github/CODEOWNERS`](.github/CODEOWNERS), covering workflows, security
configuration, documentation, and Lean source files.

Current maintainer: [@darshi1337](https://github.com/darshi1337).
