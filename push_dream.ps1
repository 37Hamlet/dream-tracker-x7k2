# DREAM Tracker — Push automatico dopo backtest
# ===============================================
#
# Lancia questo script DOPO aver girato `python dream_run.py`
# per pubblicare i nuovi dati sulla PWA.
#
# Uso:
#     .\push_dream.ps1
#
# Cosa fa:
# 1. Copia dream_scores_full.csv e dream_dashboard_summary.json
#    da dream_output/ a dream-tracker/data/
# 2. Fa git add + commit + push
# 3. La PWA sul telefono pesca i nuovi dati al prossimo refresh

$ErrorActionPreference = 'Stop'

Write-Host ""
Write-Host "════════════════════════════════════════════════════════"
Write-Host "  DREAM Tracker — Push aggiornamento mensile"
Write-Host "════════════════════════════════════════════════════════"
Write-Host ""

# Path setup — ASSUNZIONE: dream-tracker è dentro la cartella DREAM Strategy
$BaseDir    = $PSScriptRoot                          # cartella dream-tracker
$ParentDir  = Split-Path $BaseDir -Parent            # cartella DREAM Strategy
$OutputDir  = Join-Path $ParentDir "dream_output"
$DataDir    = Join-Path $BaseDir "data"

# Verifica prerequisiti
if (-not (Test-Path $OutputDir)) {
    Write-Host "  ❌ ERRORE: dream_output/ non trovato in $ParentDir" -ForegroundColor Red
    Write-Host "     Verifica che dream-tracker/ sia DENTRO la cartella del progetto DREAM."
    Write-Host ""
    exit 1
}

$ScoresFile  = Join-Path $OutputDir "dream_scores_full.csv"
$RegimeFile  = Join-Path $OutputDir "dream_regime_history.csv"
$SummaryFile = Join-Path $OutputDir "dream_dashboard_summary.json"

if (-not (Test-Path $ScoresFile)) {
    Write-Host "  ❌ ERRORE: dream_scores_full.csv non trovato" -ForegroundColor Red
    Write-Host "     Esegui prima: python dream_run.py"
    Write-Host ""
    exit 1
}

# Crea data/ se non esiste
if (-not (Test-Path $DataDir)) {
    New-Item -ItemType Directory -Path $DataDir | Out-Null
}

# Copia i file dati
Write-Host "  📋 Copia dati..."
Copy-Item $ScoresFile  -Destination (Join-Path $DataDir "dream_scores_full.csv") -Force
Copy-Item $RegimeFile  -Destination (Join-Path $DataDir "dream_regime_history.csv") -Force
if (Test-Path $SummaryFile) {
    Copy-Item $SummaryFile -Destination (Join-Path $DataDir "dream_dashboard_summary.json") -Force
    Write-Host "     ✓ scores_full.csv + regime_history.csv + summary.json"
} else {
    Write-Host "     ✓ scores_full.csv + regime_history.csv"
    Write-Host "     ⚠ summary.json non trovato (semaforo trigger non disponibile sulla PWA)" -ForegroundColor Yellow
}

# Git operations
Push-Location $BaseDir
try {
    Write-Host ""
    Write-Host "  🔄 Git status..."
    $status = git status --porcelain 2>&1
    if (-not $status) {
        Write-Host "     Nessun cambiamento — niente da pushare." -ForegroundColor Yellow
        Write-Host ""
        exit 0
    }

    Write-Host "  📝 Commit..."
    $commitMsg = "Update DREAM data $(Get-Date -Format 'yyyy-MM-dd')"
    git add . | Out-Null
    git commit -m $commitMsg | Out-Null
    Write-Host "     ✓ $commitMsg"

    Write-Host "  ⬆  Push..."
    git push 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "     ❌ Push fallito — controlla credenziali git" -ForegroundColor Red
        exit 1
    }
    Write-Host "     ✓ Push completato"

    Write-Host ""
    Write-Host "  ✅ DREAM Tracker aggiornato online" -ForegroundColor Green
    Write-Host "     La PWA sul telefono mostrerà i nuovi dati al prossimo refresh."
    Write-Host ""
}
finally {
    Pop-Location
}
