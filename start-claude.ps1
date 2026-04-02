# ============================================================
# Claude Code Unlocked Launcher
# ============================================================
# Integra o Claude Code CLI com o OmniRoute AI Gateway.
#
# Uso:
#   .\start-claude.ps1
#   .\start-claude.ps1 -Model "claude-safe-group" (Para combos)
#   .\start-claude.ps1 -ProjectDir "C:\MeuProjeto"
# ============================================================

param(
    [string]$ProjectDir = ".",
    [string]$Provider = "antigravity",
    [string]$Model = "claude-sonnet-4-6" # Ajuste para o combo ou modelo desejado
)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "     Claude Code Unlocked (OmniRoute)   " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Carregar arquivo .env (se existir)
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$envFile = Join-Path -Path $scriptDir -ChildPath ".env"

if (Test-Path $envFile) {
    Get-Content $envFile | Where-Object { $_ -match "^[^#]" -and $_ -match "=" } | ForEach-Object {
        $name, $value = $_.Split('=', 2)
        Set-Item -Path Env:\$name -Value $value.Trim()
    }
}

$OMNIROUTE_BASE = $env:OMNIROUTE_URL
if (-not $OMNIROUTE_BASE) {
    $OMNIROUTE_BASE = "http://localhost:20128"
}

$OMNIROUTE_KEY = $env:OMNIROUTE_API_KEY
if (-not $OMNIROUTE_KEY -or $OMNIROUTE_KEY -eq "sua_api_key_aqui") {
    Write-Host "  !! AVISO: OMNIROUTE_API_KEY nao configurada no arquivo .env" -ForegroundColor Red
    Write-Host "  Renomeie o arquivo .env.example para .env e coloque sua chave." -ForegroundColor Yellow
    exit 1
}

# O SDK Anthropic adiciona /v1/messages automaticamente
$OMNIROUTE_URL = $OMNIROUTE_BASE

# Testar se o OmniRoute está acessível
Write-Host "[1/3] Verificando conexao com OmniRoute..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$OMNIROUTE_BASE/v1/models" -TimeoutSec 5 -ErrorAction SilentlyContinue -UseBasicParsing
    Write-Host "  OK OmniRoute acessivel em $OMNIROUTE_BASE" -ForegroundColor Green
} catch {
    Write-Host "  !! OmniRoute NAO acessivel em $OMNIROUTE_BASE" -ForegroundColor Red
    $continue = Read-Host "Deseja continuar mesmo assim? (s/n)"
    if ($continue -ne "s") { exit 1 }
}

# --- Configurar variaveis de ambiente pro Claude ---
Write-Host "[2/3] Configurando variaveis de ambiente..." -ForegroundColor Yellow

$env:ANTHROPIC_BASE_URL = $OMNIROUTE_URL
$env:ANTHROPIC_API_KEY = $OMNIROUTE_KEY

Write-Host "  Provider         = $Provider" -ForegroundColor DarkGray
Write-Host "  ANTHROPIC_BASE_URL = $env:ANTHROPIC_BASE_URL" -ForegroundColor DarkGray
Write-Host "  ANTHROPIC_API_KEY  = [ PROTEGIDA / MASCARADA ]" -ForegroundColor Green
Write-Host "  OK Ambiente configurado" -ForegroundColor Green

# --- Iniciar Claude Code ---
Write-Host "[3/3] Iniciando Claude Code..." -ForegroundColor Yellow
Write-Host ""
Write-Host "  Dicas:" -ForegroundColor White
Write-Host "  - /help     = ver comandos" -ForegroundColor DarkGray
Write-Host "  - /model    = trocar modelo" -ForegroundColor DarkGray
Write-Host "  - Ctrl+C    = sair" -ForegroundColor DarkGray
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($ProjectDir -ne ".") {
    Set-Location $ProjectDir
}

claude --model $Model @args
