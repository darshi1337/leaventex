#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

engines=(xelatex lualatex)
for engine in "${engines[@]}"; do
  command -v "$engine" >/dev/null || { echo "Missing $engine on PATH" >&2; exit 1; }
done

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
lake build
lake exe leaventex examples/Basic.lean --definitions --include-proofs --standalone -o "$out/example.tex"
cd "$out"
for engine in "${engines[@]}"; do
  echo "Compiling Basic with $engine"
  "$engine" -interaction=nonstopmode -halt-on-error -file-line-error -jobname="$engine" example.tex
  test -s "$engine.pdf"
done
