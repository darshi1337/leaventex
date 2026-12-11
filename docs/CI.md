# CI/CD reference

This repository uses the same GitHub automation layout as
[apogee](https://github.com/darshi1337/apogee) and
[chopstick-rl](https://github.com/darshi1337/chopstick-rl), adapted to a Lean 4
package. All workflows live in [`.github/workflows/`](../.github/workflows/ci.yml).
The default branch is `master`.

## Running the same checks locally

```sh
lake build                 # library and CLI
lake build render-tests    # test runner
lake exe render-tests      # render suite
lake exe leaventex examples/Minimal.lean --stdout
```

On Windows, one command runs the build, test build and tests:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/check.ps1
```

To compile a generated standalone document (requires a TeX distribution):

```powershell
powershell -ExecutionPolicy Bypass -File scripts/compile-example.ps1
```

## Workflows

### Required checks on pull requests

| Workflow | Job | What it does |
| --- | --- | --- |
| `ci.yml` | `build-and-test` | Installs elan, builds the library and CLI, builds and runs `render-tests`, smoke-tests the CLI on `examples/Minimal.lean`. |
| `consistency.yml` | `versions` | Checks that the version in `lakefile.lean` matches the latest released section of `CHANGELOG.md`, and that `lean-toolchain` matches the version quoted in `README.md`. |
| `consistency.yml` | `actionlint`, `zizmor` | Lints the workflows. `zizmor.yml` pins every action by SHA except OpenSSF Scorecard. |
| `consistency.yml` | `pr-title` | Warn-only check that the PR title looks like `type: summary`. |
| `star-gate.yml` | `starred` | Requires the PR author to star the repository. Bots and organisations are exempt. |
| `codeql.yml` | `analyze` | CodeQL over `.github/workflows/**`. CodeQL has no Lean extractor, so Lean sources are covered by CI instead. |
| `security.yml` | `gitleaks` | Blocking secret scan of history and working tree. |
| `security.yml` | `vulns` | OSV scan, report-only. The report is uploaded as an artifact. |

### Informational / triage workflows

| Workflow | Trigger | Purpose |
| --- | --- | --- |
| `docs.yml` | Push/PR touching markdown | Offline relative-link check with lychee. External links are skipped. |
| `dependency-review.yml` | Pull request | Fails on high-severity dependency advisories. |
| `labeler.yml` | Pull request | Applies path-based labels from `.github/labeler.yml`. |
| `welcome.yml` | First issue / PR | Posts a welcome comment. |
| `stale.yml` | Daily schedule | Marks and closes abandoned issues and PRs; protects newcomer and security labels. |
| `auto-merge.yml` | Pull request | Enables auto-merge for patch/minor Dependabot PRs from the same repo. |
| `scorecard.yml` | Weekly, push, branch protection | Publishes OpenSSF Scorecard results. |

### Automation that writes to the repository

| Workflow | Secret | Purpose |
| --- | --- | --- |
| `changelog-sync.yml` | `SYNC_TOKEN` | Regenerates the `[Unreleased]` section from conventional commits using `git-cliff` (config in `cliff.toml`) and opens a PR. Skips with a notice when the token is absent. |
| `contributors.yml` | `SYNC_TOKEN` | Regenerates the contributor wall between the markers in `README.md` and opens a PR. Skips when the token is absent. |

Both open a PR with a fine-grained PAT because `GITHUB_TOKEN` cannot push to a
protected branch and PRs created with it do not trigger CI. The PR is then
auto-merged once the required checks pass, using
[`scripts/sync-automation-pr.sh`](../scripts/sync-automation-pr.sh).

`SYNC_TOKEN` needs **Contents** and **Pull requests** write access.

### Releases

`release.yml` runs on a `v*` tag:

```sh
git tag v0.1.0
git push origin v0.1.0
```

It builds with the pinned toolchain, runs the tests, then uploads:

- `leaventex-vX.Y.Z-linux-x86_64.tar.gz` — the built CLI
- `leaventex-vX.Y.Z-source.tar.gz` — a source archive
- `SHA256SUMS.txt`

The GitHub release is created with generated notes.

## Installing the toolchain in CI

Workflows install elan with `--default-toolchain none` so only the version in
`lean-toolchain` is downloaded:

```sh
curl --proto '=https' --tlsv1.2 -sSf https://elan.lean-lang.org/elan-init.sh \
  | sh -s -- -y --no-modify-path --default-toolchain none
echo "$HOME/.elan/bin" >> "$GITHUB_PATH"
```

`lake` then reads `lean-toolchain` and fetches Lean v4.36.0 on first use.

## Secrets

| Secret | Used by | Needed for |
| --- | --- | --- |
| `GITHUB_TOKEN` | most workflows | Provided automatically by GitHub Actions. |
| `SYNC_TOKEN` | `changelog-sync.yml`, `contributors.yml` | Optional. Fine-grained PAT with Contents and Pull requests write access. |

No other secret is required. Workflows that do not need write access set
`permissions` explicitly and use `persist-credentials: false` on checkout.

## If a workflow is red

- **Star gate**: star the repository, then push a commit or reopen the PR.
- **Consistency versions**: update `lakefile.lean`, `CHANGELOG.md`,
  `lean-toolchain` and `README.md` together; see the `versions` job output.
- **CI**: reproduce locally with `scripts/check.ps1`. A toolchain mismatch
  usually means `lean-toolchain` changed without updating `Extract.lean`.
- **docs**: the lychee check is offline; it only reports broken relative links.

See [CONTRIBUTING.md](../CONTRIBUTING.md) for the contribution process and
[SECURITY.md](../SECURITY.md) for private vulnerability reporting.
