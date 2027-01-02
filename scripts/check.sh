#!/usr/bin/env bash
# Build the library, the CLI and the test suite, then run the tests.
# Usage: bash scripts/check.sh
set -euo pipefail
cd "$(dirname "$0")/.."

lake build
lake build render-tests
lake exe render-tests
