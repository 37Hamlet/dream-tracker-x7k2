# DREAM Tracker — PWA mobile

App web installabile sul telefono per consultare al volo lo stato del regime macro DREAM.

```
DREAM Strategy backtest (mensile, sul tuo PC)
            ↓
    dream_run.py
            ↓
    dream_output/
       ├─ dream_scores_full.csv
       └─ dream_dashboard_summary.json
            ↓
    push_dream.ps1   (1 comando)
            ↓
    GitHub Pages
            ↓
    PWA sul telefono  ← consulti qui
```

## Cosa contiene questa cartella

```
dream-tracker/
├── index.html                ← dashboard principale (mobile-first)
├── login.html                ← pagina password
├── manifest.json             ← config PWA per installazione
├── sw.js                     ← service worker (offline + cache)
├── icon-192.png              ← icona piccola
├── icon-512.png              ← icona grande
├── icon-maskable-512.png     ← icona maskable Android
├── setup_password.py         ← imposta la password (una tantum)
├── push_dream.ps1            ← script push mensile
├── data/                     ← CSV/JSON pushati dal backtest
│   ├── dream_scores_full.csv
│   ├── dream_regime_history.csv
│   └── dream_dashboard_summary.json
└── README.md                 ← questo file
```

## Setup iniziale (una sola volta, ~30 minuti)

### 1. Posiziona la cartella

Metti `dream-tracker/` **dentro** la cartella del progetto DREAM. Struttura risultante:

```
C:\Users\lopvit00\OneDrive\…\Desktop\Dream Strategy\
├── dream_strategy_v3.py
├── dream_monthly_dashboard.py
├── dream_run.py
├── dream_output/
│   └── …
└── dream-tracker/             ← QUESTA cartella
    ├── index.html
    └── …
```

Lo script `push_dream.ps1` si aspetta questa struttura per copiare automaticamente i CSV.

### 2. Imposta la password

```powershell
cd dream-tracker
python setup_password.py
```

Lo script chiede una password (min 6 caratteri), genera l'hash SHA-256 e lo inserisce in `login.html`.

> **NB sulla sicurezza**: l'hash è in JavaScript visibile. Chi sa cosa cercare nei devtools del browser può aggirarlo. La protezione è "no accidenti": scoraggia l'apertura casuale, non blocca attaccanti motivati. Per dati di consultazione macro pubblicati comunque su Substack/TradingView, è sufficiente.

### 3. Crea repo Git e pubblica su GitHub Pages

Hai due strade. Scegli una.

**Strada A — Repo privato + GitHub Pages (richiede account a pagamento per Pages privato)**

GitHub Pages su repo privati richiede GitHub Pro (4$/mese). Sconsigliato se non vuoi spendere.

**Strada B — Repo pubblico ma con cartella offuscata (gratis, raccomandato)**

L'URL della tua app sarà tipo `https://lopsvito.github.io/dream-tracker-x7k2/` — chi non conosce il nome esatto della repo non la trova. Combinato con la password JS, è abbastanza protetto per il caso d'uso.

```powershell
cd dream-tracker

# Inizializza git
git init
git branch -M main

# Crea .gitignore opzionale
@"
__pycache__/
*.pyc
.DS_Store
"@ | Out-File -Encoding utf8 .gitignore

git add .
git commit -m "Initial DREAM Tracker"

# Crea repo su GitHub (vai su github.com/new):
#   Nome: dream-tracker-XYZ (XYZ = qualcosa di non ovvio)
#   Public: ✓
#   No README/license/gitignore (li hai già)

# Collega remote (sostituisci USER e REPO_NAME)
git remote add origin https://github.com/USER/REPO_NAME.git
git push -u origin main
```

### 4. Abilita GitHub Pages

Sul sito GitHub:
1. Vai sul repo
2. Settings → Pages
3. Source: `Deploy from a branch`
4. Branch: `main`, folder: `/ (root)`
5. Save

GitHub ti dirà l'URL: tipo `https://USER.github.io/REPO_NAME/`. Aspetta ~1-2 minuti.

### 5. Installa la PWA sul telefono

Apri l'URL sul telefono:

**iOS (Safari)**:
1. Apri l'URL in Safari (NON Chrome)
2. Tocca il pulsante "Condividi" (quadrato con freccia ↑)
3. Scorri e tocca "Aggiungi alla schermata Home"
4. Tocca "Aggiungi"

L'icona DREAM appare sull'home come un'app vera. Apre senza barre del browser.

**Android (Chrome)**:
1. Apri l'URL in Chrome
2. Toccando l'app, Chrome propone "Aggiungi a schermata Home" — accetta
3. (Opzionale) Menu ⋮ → "Installa app"

## Workflow mensile (~30 secondi extra dopo il backtest)

```powershell
# 1. Backtest mensile come al solito (16-20 min)
cd "C:\Users\lopvit00\OneDrive\…\Desktop\Dream Strategy"
python dream_run.py

# 2. Push i dati nuovi sulla PWA (~10 secondi)
cd dream-tracker
.\push_dream.ps1
```

Lo script copia `dream_scores_full.csv`, `dream_regime_history.csv` e `dream_dashboard_summary.json` da `dream_output/` a `dream-tracker/data/`, fa `git add/commit/push` e ti dice quando ha finito.

GitHub Pages aggiorna in 30-60 secondi. La PWA sul telefono mostra i nuovi dati al prossimo refresh (anche dopo aver chiuso e riaperto l'app).

## Cambiare password

```powershell
cd dream-tracker
python setup_password.py
.\push_dream.ps1
```

## Troubleshooting

**"Errore caricamento dati" sulla PWA**
→ La cartella `data/` non contiene i CSV. Esegui `push_dream.ps1` dopo `dream_run.py`.

**Il push fallisce con errore credenziali**
→ Configura git credentials manager: `git config --global credential.helper manager-core`. Al primo push ti chiederà login GitHub.

**La PWA non si aggiorna sul telefono**
→ Chiudi completamente l'app (su iOS: swipe up). Riapri. Il service worker forza la fetch dei nuovi CSV.

**Voglio un dominio custom (es. dream.lopsvito.com)**
→ Su GitHub: Settings → Pages → Custom domain. Devi possedere il dominio e configurare un CNAME nel DNS.

**L'icona è sgranata**
→ Le icone sono in `icon-192.png` e `icon-512.png`. Sostituiscile con le tue se preferisci, mantenendo gli stessi nomi.

## Caratteristiche

- **Funziona offline**: il service worker mantiene in cache l'ultima versione dei dati
- **Installabile**: aggiungi all'home, diventa un'app
- **Dark mode nativo**: pensato per consultazione mobile in qualsiasi condizione di luce
- **Layout editoriale**: stile da magazine finanziario, non "AI default"
- **Auto-logout**: dopo 30 giorni di inattività richiede di nuovo la password

## Cosa la PWA mostra

1. **Hero regime corrente** — nome regime + fase + score + margine + mesi
2. **Intensità di regime** — i 5 score continui dal motore (Debasement 1.256, Reflation 0.962, ecc.)
3. **Stabilità** — gauge del margine 1°-2° con label semantica
4. **Pressioni di switch** — i 5 scenari del semaforo trigger (espandibili al tap)
5. **Storico 12 mesi** — regime e margine mese per mese

## Cosa NON c'è (per scelta)

- Login con servizio esterno (overkill per il caso d'uso)
- Notifiche push (rinviato a v2 — richiede backend)
- Editing dei dati (la PWA è read-only)
- Grafici complessi (l'app è "ai colpo d'occhio", per l'analisi profonda apri il PDF su PC)

## Eventuale evoluzione

- **v1.1**: pulsante "Esci" che cancella anche il service worker cache
- **v1.2**: notifiche push al cambio di regime/fase (richiede backend, es. Cloudflare Worker)
- **v2.0**: storico esteso 5 anni con mini-grafici
- **v2.1**: autenticazione vera tramite Netlify Identity / Cloudflare Access
