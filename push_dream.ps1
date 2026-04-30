$ErrorActionPreference = 'Stop'
Write-Host ''
Write-Host 'DREAM Tracker - Push mensile'
Write-Host ''
$BaseDir = $PSScriptRoot
$ParentDir = Split-Path $BaseDir -Parent
$OutputDir = Join-Path $ParentDir 'dream_output'
$DataDir = Join-Path $BaseDir 'data'
$ScoresFile = Join-Path $OutputDir 'dream_scores_full.csv'
$RegimeFile = Join-Path $OutputDir 'dream_regime_history.csv'
$SummaryFile = Join-Path $OutputDir 'dream_dashboard_summary.json'
if (-not (Test-Path $ScoresFile)) { Write-Host '[ERRORE] dream_scores_full.csv non trovato' -ForegroundColor Red; exit 1 }
if (-not (Test-Path $DataDir)) { New-Item -ItemType Directory -Path $DataDir | Out-Null }
Write-Host 'Copia dati...'
Copy-Item $ScoresFile -Destination (Join-Path $DataDir 'dream_scores_full.csv') -Force
Copy-Item $RegimeFile -Destination (Join-Path $DataDir 'dream_regime_history.csv') -Force
if (Test-Path $SummaryFile) { Copy-Item $SummaryFile -Destination (Join-Path $DataDir 'dream_dashboard_summary.json') -Force; Write-Host 'OK: scores + regime + summary' } else { Write-Host 'OK: scores + regime (no summary)' }
Push-Location $BaseDir
try {
  $status = git status --porcelain 2>&1
  if (-not $status) { Write-Host 'Nessun cambiamento' -ForegroundColor Yellow; exit 0 }
  $commitMsg = 'Update DREAM data ' + (Get-Date -Format 'yyyy-MM-dd')
  git add .
  git commit -m $commitMsg
  git push
  if ($LASTEXITCODE -ne 0) { Write-Host '[ERRORE] Push fallito' -ForegroundColor Red; exit 1 }
  Write-Host ''
  Write-Host 'DREAM Tracker aggiornato online' -ForegroundColor Green
  Write-Host ''
} finally { Pop-Location }
