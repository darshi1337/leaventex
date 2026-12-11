# Generate a standalone document for an example and compile it with pdfLaTeX.
# Usage: powershell -ExecutionPolicy Bypass -File scripts/compile-example.ps1 [-InputFile examples/Basic.lean]

param(
    [string]$InputFile = "examples/Basic.lean"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $pdflatex = (Get-Command pdflatex -ErrorAction SilentlyContinue).Source
    if (-not $pdflatex) {
        $candidates = @(
            "$env:LOCALAPPDATA\Programs\MiKTeX\miktex\bin\x64\pdflatex.exe",
            "C:\Program Files\MiKTeX\miktex\bin\x64\pdflatex.exe"
        )
        $pdflatex = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    }
    if (-not $pdflatex) {
        Write-Error "pdflatex was not found. Install a TeX distribution or add it to PATH."
        exit 1
    }

    lake build
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $outDir = Join-Path $env:TEMP "leaventex-compile"
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    $tex = Join-Path $outDir "example.tex"

    lake exe leaventex $InputFile --definitions --include-proofs --standalone -o $tex
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Push-Location $outDir
    try {
        & $pdflatex -interaction=nonstopmode -halt-on-error "example.tex"
        $code = $LASTEXITCODE
        if ($code -eq 0) {
            Write-Host "Compiled $outDir\example.pdf"
        }
        exit $code
    } finally {
        Pop-Location
    }
} finally {
    Pop-Location
}
