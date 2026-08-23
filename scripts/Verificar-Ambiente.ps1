$ErrorActionPreference = "Stop"

Write-Host "=== Carteira Rust - Verificacao do ambiente ===" -ForegroundColor Cyan

function Test-Command {
    param([Parameter(Mandatory=$true)][string]$Name)
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($null -eq $cmd) {
        Write-Host "[FALTA] $Name" -ForegroundColor Red
        return $false
    }
    Write-Host "[OK] $Name -> $($cmd.Source)" -ForegroundColor Green
    return $true
}

$ok = $true
$ok = (Test-Command "rustc") -and $ok
$ok = (Test-Command "cargo") -and $ok
$ok = (Test-Command "docker") -and $ok

if (Get-Command rustc -ErrorAction SilentlyContinue) { rustc --version }
if (Get-Command cargo -ErrorAction SilentlyContinue) { cargo --version }
if (Get-Command docker -ErrorAction SilentlyContinue) {
    docker --version
    docker compose version
    if ($LASTEXITCODE -ne 0) { $ok = $false }
}

if (-not $ok) {
    Write-Host "`nInstale os componentes ausentes antes de continuar. Veja o README.md." -ForegroundColor Yellow
    exit 1
}

Write-Host "`nAmbiente basico encontrado." -ForegroundColor Green
