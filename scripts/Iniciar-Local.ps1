$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

if (-not (Test-Path ".env")) {
    throw ".env nao encontrado. Rode primeiro .\scripts\Preparar-Local.ps1"
}

Write-Host "Subindo PostgreSQL..." -ForegroundColor Cyan
docker compose up -d db
if ($LASTEXITCODE -ne 0) { throw "Falha ao subir PostgreSQL." }

Write-Host "Aguardando PostgreSQL..." -ForegroundColor Cyan
$ready = $false
for ($i = 1; $i -le 30; $i++) {
    docker compose exec -T db pg_isready -U postgres -d postgres *> $null
    if ($LASTEXITCODE -eq 0) {
        $ready = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $ready) { throw "PostgreSQL nao ficou pronto." }

Write-Host "Aplicando migrations pendentes..." -ForegroundColor Cyan
cargo sqlx migrate run
if ($LASTEXITCODE -ne 0) { throw "Falha nas migrations." }

Write-Host "`nServidor sera iniciado em http://localhost:3000" -ForegroundColor Green
Write-Host "Use Ctrl+C para parar o servidor Rust.`n" -ForegroundColor Yellow
cargo run
