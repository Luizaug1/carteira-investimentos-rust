$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

Write-Host "=== Preparando Carteira de Investimentos Rust ===" -ForegroundColor Cyan

foreach ($cmd in @("rustc", "cargo", "docker")) {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        throw "Comando '$cmd' nao encontrado. Veja as instrucoes no README.md."
    }
}

docker compose version | Out-Host
if ($LASTEXITCODE -ne 0) {
    throw "Docker Compose nao esta disponivel."
}

function New-RandomSecret {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
        return [Convert]::ToBase64String($bytes)
    } finally {
        $rng.Dispose()
    }
}

if (-not (Test-Path ".env")) {
    $envContent = Get-Content ".env.example" -Raw
    $envContent = $envContent.Replace("ADMIN_SECRET_KEY=CHANGE_ME", "ADMIN_SECRET_KEY=$(New-RandomSecret)")
    $envContent = $envContent.Replace("JWT_SECRET_KEY=CHANGE_ME", "JWT_SECRET_KEY=$(New-RandomSecret)")
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $ProjectRoot ".env"), $envContent, $utf8NoBom)
    Write-Host "[OK] .env criado com segredos locais aleatorios" -ForegroundColor Green
} else {
    Write-Host "[OK] .env ja existe; nao foi sobrescrito" -ForegroundColor Green
}

Write-Host "Subindo PostgreSQL..." -ForegroundColor Cyan
docker compose up -d db
if ($LASTEXITCODE -ne 0) { throw "Falha ao subir o PostgreSQL." }

Write-Host "Aguardando PostgreSQL ficar pronto..." -ForegroundColor Cyan
$ready = $false
for ($i = 1; $i -le 30; $i++) {
    docker compose exec -T db pg_isready -U postgres -d postgres *> $null
    if ($LASTEXITCODE -eq 0) {
        $ready = $true
        break
    }
    Start-Sleep -Seconds 2
}
if (-not $ready) {
    throw "PostgreSQL nao ficou pronto dentro do tempo esperado. Rode 'docker compose logs db'."
}
Write-Host "[OK] PostgreSQL pronto" -ForegroundColor Green

$hasSqlx = $null -ne (Get-Command sqlx -ErrorAction SilentlyContinue)
if (-not $hasSqlx) {
    Write-Host "SQLx CLI nao encontrado. Instalando..." -ForegroundColor Yellow
    cargo install sqlx-cli --no-default-features --features native-tls,postgres
    if ($LASTEXITCODE -ne 0) { throw "Falha ao instalar sqlx-cli." }
}

Write-Host "Aplicando migrations..." -ForegroundColor Cyan
cargo sqlx migrate run
if ($LASTEXITCODE -ne 0) { throw "Falha ao aplicar migrations." }

Write-Host "Executando cargo check..." -ForegroundColor Cyan
cargo check
if ($LASTEXITCODE -ne 0) { throw "cargo check falhou." }

Write-Host "`nPreparacao concluida." -ForegroundColor Green
Write-Host "Agora execute: powershell -ExecutionPolicy Bypass -File .\scripts\Iniciar-Local.ps1" -ForegroundColor Cyan
