# ProspectIQ → InspectIQ: Clone to VS Code, Run Locally, Push to GitHub

A beginner-friendly, copy-paste walkthrough. Follow the steps in order.

> 📌 You will be cloning the original **ProspectIQ** repo, applying a small
> compatibility patch (so it runs on Python 3.13 / modern libraries), running it,
> then pushing it to **your** GitHub as **`InspectIQ`**.

---

## 0. Prerequisites (install once)

| Tool | Why | Get it |
|---|---|---|
| **Git** | Clone & push code | https://git-scm.com/downloads |
| **Python 3.9+** (3.13 OK) | Run the app | https://www.python.org/downloads/ |
| **VS Code** | Your editor | https://code.visualstudio.com/ |
| **GitHub CLI (gh)** *(optional but easiest)* | Create your repo + push in one go | https://cli.github.com/ |

After installing `gh`, run this once to log in:
```bash
gh auth login
```

---

## STEP 1 — Clone the project into VS Code

1. Open **VS Code**.
2. Open the **integrated terminal**: top menu **Terminal → New Terminal** (`Ctrl + ` `).
3. Navigate to where you want the project (e.g. your Documents folder):
   ```bash
   cd ~/Documents        # Windows: cd %USERPROFILE%\Documents
   ```
4. Clone the repo (this names the folder `InspectIQ`):
   ```bash
   git clone https://github.com/Madhuram99/ProspectIQ.git InspectIQ
   ```
5. Open the folder in VS Code:
   ```bash
   code InspectIQ
   ```
   *(or in VS Code: **File → Open Folder → select the `InspectIQ` folder**)*

---

## STEP 2 — Apply the compatibility patch

The original repo won't run on Python 3.13 out of the box. A small patch fixes it.

1. **Download `compat-fixes.patch`** from this workspace and **save it inside** your `InspectIQ` folder (the same folder as `requirements.txt`).
2. In the VS Code terminal (make sure you're inside `InspectIQ`):
   ```bash
   git apply compat-fixes.patch
   git add -A
   git commit -m "fix: Python 3.13 + modern Starlette/FastAPI compatibility"
   ```

✅ If `git apply` runs with no output, it worked.
❌ If you see an error, the file isn't in the right folder — move it next to `requirements.txt` and retry.

**What the patch does:** fixes a `pandas` build failure, fixes a dashboard HTTP 500 error, and enables the Lead Manager's full agent mode.

---

## STEP 3 — Set up the Python environment

In the VS Code terminal:

```bash
# 1) Create a virtual environment
python -m venv .venv          # Windows may need:  python -m venv .venv

# 2) Activate it
source .venv/bin/activate     # macOS / Linux
# .venv\Scripts\activate      # Windows (PowerShell)
# .venv\Scripts\activate.bat  # Windows (cmd)

# 3) (Recommended) tell VS Code to use this interpreter:
#    Ctrl/Cmd + Shift + P  →  "Python: Select Interpreter"  →  pick the .venv one

# 4) Install all dependencies
pip install -r requirements.txt
```
*(This installs Google ADK, FastAPI, ElevenLabs, etc. It takes a few minutes.)*

---

## STEP 4 — Add your API keys

```bash
cp config.template .env       # Windows: copy config.template .env
```
Then **open `.env` in VS Code** and replace the placeholder values with your real keys for the features you want:

| Variable | Needed for |
|---|---|
| `GOOGLE_API_KEY` (Gemini) | **Required** — AI research & proposals |
| `GOOGLE_MAPS_API_KEY` | **Required** — finding business leads |
| `GOOGLE_CLOUD_PROJECT` (+ service account JSON) | Storing leads in BigQuery |
| `ELEVENLABS_API_KEY` / `AGENT_ID` / `PHONE_NUMBER_ID` | AI phone calls |
| `EMAIL_USERNAME` / `EMAIL_PASSWORD` (Gmail app password) | Email outreach |

> 💡 The services still **boot and the dashboard opens** even without keys — they
> just use mock data. Add keys when you're ready for real lead-finding/calls.

---

## STEP 5 — Run it locally 🚀

With the venv still active:

```bash
./deploy_local.sh             # starts all services (macOS / Linux)
```
*(Windows: use Git Bash, or start services individually — see below)*

Open your browser → **http://localhost:8000** 🎉

**If the script doesn't run on Windows**, start each service in its own terminal instead:
```bash
python -m lead_finder
python -m lead_manager --port 8082
python -m sdr
python -m ui_client          # dashboard → http://localhost:8000
```

**To stop:** `Ctrl + C` in each terminal.

---

## STEP 6 — Push to YOUR GitHub repository (`InspectIQ`)

First, detach from the original author's repo:
```bash
git remote remove origin
```

### ✅ Option A — With GitHub CLI (recommended)
```bash
gh repo create InspectIQ --public --source=. --remote=origin --push
```
*(change `--public` to `--private` for a private repo)*

### ✅ Option B — Without GitHub CLI
1. Go to **https://github.com/new**
2. **Repository name:** `InspectIQ` · **Do NOT** tick "Add a README" → **Create repository**
3. Back in VS Code:
   ```bash
   git remote add origin https://github.com/YOUR_USERNAME/InspectIQ.git
   git branch -M main
   git push -u origin main
   ```

✅ Done — your repo is now at **`https://github.com/YOUR_USERNAME/InspectIQ`**

---

## Quick troubleshooting

| Problem | Fix |
|---|---|
| `python` not found | Try `python3` instead (Mac/Linux) |
| `pip install` fails on pandas | Make sure you applied the patch in Step 2 |
| Dashboard shows HTTP 500 | Confirm the patch applied: `git log` should show the compat commit |
| Port already in use | Stop other services or change the port (`python -m ui_client --port 8001`) |
| `gh` command not found | Use **Option B** (manual git) instead |
| Push rejected (auth) | Run `gh auth login`, or use a Personal Access Token as your password |

---

## One-line recap
```bash
git clone https://github.com/Madhuram99/ProspectIQ.git InspectIQ
cd InspectIQ
# ↓ apply compat-fixes.patch (Step 2)
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp config.template .env      # edit with your keys
./deploy_local.sh            # → http://localhost:8000
# then: git remote remove origin && gh repo create InspectIQ --public --source=. --remote=origin --push
```
