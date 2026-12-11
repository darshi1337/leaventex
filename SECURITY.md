# Security Policy

## Reporting a Vulnerability

**Do not open a public issue for a security or privacy vulnerability.**

Report it privately. Either channel works:

- Use GitHub [private vulnerability reporting](https://github.com/darshi1337/leaventex/security/advisories/new)
  (Security tab, then "Report a vulnerability"). We prefer this channel.
- Send email to **annupamp1337@gmail.com**.

One person maintains LeaVenTex in spare time. Expect a first reply within about
one week, not within hours. You will get an acknowledgement. We will assess
whether the report is reproducible and give a fix timeline.

If you want credit in the release notes and the advisory, say so. Tell us the
name to use.

## What Counts

LeaVenTex elaborates an untrusted `.lean` file with Lean's frontend and writes
a `.tex` file to a path chosen on the command line. The trust boundary is the
input file and the output path.

Examples of reports that count:

- A committed credential, token or private key.
- An input file that makes the CLI read or write outside the requested paths.
- Path traversal or unsafe output-path handling in `LeaVenTex/Cli.lean`.
- A command-injection vector in the CLI or in `scripts/*.ps1`.
- A workflow that exposes secrets to fork PRs or to untrusted PR content.
- A rendering path that emits executable LaTeX payloads from an input file
  when `--include-proofs` was not requested.
- A mismatch between the documented behaviour and the code, including exit
  codes and fallback modes.

Please report a documentation mismatch even if nothing is exploitable yet.
Drift between the docs and the code becomes a real problem later.

## What Does Not Count

- A theorem that renders with wrong notation or bad parentheses. That is a
  correctness bug, not a vulnerability; open an issue.
- Unsupported syntax that falls back to `\operatorname{...}`. That is the
  documented fallback policy.
- Vulnerabilities in Lean, Lake, elan or a TeX distribution, unless this
  repository uses them in an unsafe way. Report those upstream first.
- An attack that needs local access or an unlocked machine.
- Automated scanner output with no working proof of concept.

## Supported Versions

LeaVenTex is pre-1.0. Only the `master` branch gets fixes. There is no
supported release line yet.
