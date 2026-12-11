## Summary

<!-- What does this PR change, and why? -->

## Related issue

<!-- Use "Closes #123" when the PR resolves an issue. -->

## Type of change

- [ ] Bug fix
- [ ] New renderer or notation support
- [ ] Extraction / Lean frontend change
- [ ] CLI or document generation change
- [ ] Example or test change
- [ ] Documentation or tooling
- [ ] CI or dependency update

## Test plan

Check the boxes you actually ran. Do not mark a check you skipped.

- [ ] `lake build`
- [ ] `lake build render-tests`
- [ ] `lake exe render-tests`
- [ ] `lake exe leaventex examples/Minimal.lean --stdout` (required for CLI changes)
- [ ] `powershell -ExecutionPolicy Bypass -File scripts/compile-example.ps1` (required for LaTeX output changes; needs pdflatex)
- [ ] `powershell -ExecutionPolicy Bypass -File scripts/check.ps1` (all of the above in one command)

Checks I did not run, and why:

## Honesty check

- [ ] This PR does not claim rendering support that is only name-recognised without a test.
- [ ] This PR does not commit generated `.tex`, `.pdf` or build output.
- [ ] New or changed commands in the docs were run, or are marked as untested.

## AI assistance

<!-- Delete this section if no AI tool helped. -->

- Tool and what it changed:
- [ ] I reviewed and tested the output myself.

## Notes for the reviewer

<!-- Anything that needs a decision, a follow-up issue, or a tricky part of the diff. -->
