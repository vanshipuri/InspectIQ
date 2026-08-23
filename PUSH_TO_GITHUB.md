# Push to YOUR GitHub as `InspectIQ` — Step-by-Step

This guide takes the **ProspectIQ** project, applies the local compatibility fixes
(made so it runs on Python 3.13 + modern FastAPI/Starlette), and pushes it to
**your** GitHub account under the repo name **`InspectIQ`**.

> The compatibility fixes live as a patch file: **`compat-fixes.patch`**.
> Keep it next to this guide — it's what makes the project run on Python 3.13.

---

## What the patch fixes (already verified working)

| File | Problem | Fix |
|---|---|---|
| `ui_client/requirements.txt` | `pandas==2.1.4` has **no Python 3.13 wheels** → fails to compile from source | Unpinned to `pandas>=2.2.3` (package is unused in code anyway) |
| `ui_client/main.py` | Old `TemplateResponse(name=, context=)` API → **HTTP 500** on the dashboard under modern Starlette | Updated 3 call sites to the modern API (`request` as first positional arg) |
| runtime dep | Lead Manager silently fell back to a degraded mode (`No module named 'pytz'`) | `pytz` is now required for full A2A calendar utils |

---

## Prerequisites (on YOUR machine)

```bash
git --version          # any recent git
python3 --version      # 3.9+ recommended (3.13 works with the patch)
# Optional but easiest:
gh --version           # GitHub CLI  ->  https://cli.github.com/
```

---

## METHOD A — GitHub CLI (`gh`)  *(recommended, fastest)*

If you don't have `gh`: install it from https://cli.github.com/ and run `gh auth login`.

```bash
# 0. Put both files in an empty folder, then:
cd /folder/with/compat-fixes.patch

# 1. Clone the source
git clone https://github.com/Madhuram99/ProspectIQ.git InspectIQ
cd InspectIQ

# 2. Apply the compatibility patch
git apply ../compat-fixes.patch
git add -A
git commit -m "fix: Python 3.13 + modern Starlette/FastAPI compatibility"

# 3. Detach from the original (someone else's) repo
git remote remove origin

# 4. Create YOUR repo and push   (change --public to --private if you like)
gh repo create InspectIQ --public --source=. --remote=origin --push
```

> Or just run the bundled script:  `./inspectiq-push.sh <YOUR_GITHUB_USERNAME>`

When it finishes, your repo is live at **`https://github.com/<YOUR_GITHUB_USERNAME>/InspectIQ`**.

---

## METHOD B — Manual git  *(if you create the repo on github.com yourself)*

1. Go to **https://github.com/new**
2. Owner: **your account** · Repository name: **`InspectIQ`** · **Do NOT** initialize with README/license/gitignore (keeps history clean) → **Create repository**

3. Then in your terminal:

```bash
# Clone the source
git clone https://github.com/Madhuram99/ProspectIQ.git InspectIQ
cd InspectIQ

# Apply the compatibility patch (path to wherever you saved compat-fixes.patch)
git apply /path/to/compat-fixes.patch
git add -A
git commit -m "fix: Python 3.13 + modern Starlette/FastAPI compatibility"

# Point at YOUR repo and push
git remote remove origin
git remote add origin https://github.com/<YOUR_GITHUB_USERNAME>/InspectIQ.git
git branch -M main
git push -u origin main
```

---

## Run it locally (after you've cloned + patched)

```bash
cd InspectIQ

# 1. Python virtual environment
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate

# 2. Install dependencies
pip install -r requirements.txt

# 3. Configure your API keys
cp config.template .env
#   Edit .env and fill in real keys for the parts you want to use:
#     GOOGLE_API_KEY        (Gemini)            -> REQUIRED for LLM features
#     GOOGLE_MAPS_API_KEY   (Places API)        -> REQUIRED for lead finding
#     GOOGLE_CLOUD_PROJECT  + service account   -> REQUIRED for BigQuery storage
#     ELEVENLABS_*          -> OPTIONAL, for AI phone calls
#     EMAIL_USERNAME/PASSWORD (Gmail app pw)     -> OPTIONAL, for email outreach

# 4. Start all services (loads .env automatically)
./deploy_local.sh
#   Dashboard:  http://localhost:8000
```

**Service ports:** UI Client `8000` · Lead Finder `8081` · Lead Manager `8082` · Gmail `8083` · SDR `8084`.

> Without API keys the services still **boot and the dashboard renders** — they
> simply use mock fallbacks. Real lead-finding/research/outreach needs the keys above.

---

## Verifying it works (the 5 health checks)

```bash
curl -s -o /dev/null -w "Dashboard        HTTP %{http_code}\n" http://localhost:8000/
curl -s -o /dev/null -w "LeadFinder (8081) HTTP %{http_code}\n" http://localhost:8081/.well-known/agent.json
curl -s -o /dev/null -w "LeadMgr   (8082) HTTP %{http_code}\n" http://localhost:8082/.well-known/agent.json
curl -s -o /dev/null -w "SDR       (8084) HTTP %{http_code}\n" http://localhost:8084/.well-known/agent.json
```
All four should return **HTTP 200**.

---

## Notes
- `.env` and `.venv/` are in `.gitignore`, so your secrets and local env are **never** committed.
- The original 2 commits are preserved; your fix is added as a 3rd commit, then the repo is pushed under your name.
- Want the in-app title to say "InspectIQ" too? Edit `README.md` (line 1) and the `<title>` in `ui_client/templates/index.html` + `dashboard.html`.
