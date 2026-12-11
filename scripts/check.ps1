# Build the library, the CLI and the test suite, then run the tests.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/check.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    lake build
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    lake build render-tests
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    lake exe render-tests
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
