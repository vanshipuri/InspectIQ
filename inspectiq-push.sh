#!/usr/bin/env bash
#
# inspectiq-push.sh — Clone ProspectIQ, apply local compatibility fixes,
#                     and push to YOUR GitHub repo "InspectIQ".
#
# Requires:  git, and the GitHub CLI (gh) installed & authenticated (gh auth login).
# Usage:     ./inspectiq-push.sh <YOUR_GITHUB_USERNAME>
#
#   e.g.     ./inspectiq-push.sh johndoe
#
set -euo pipefail

# ---- Config -----------------------------------------------------------------
USERNAME="${1:-}"
REPO_NAME="InspectIQ"
SOURCE_REPO="https://github.com/Madhuram99/ProspectIQ.git"
PATCH_FILE="compat-fixes.patch"

# ---- Checks -----------------------------------------------------------------
if [ -z "$USERNAME" ]; then
  echo "ERROR: pass your GitHub username as the first argument."
  echo "  Usage: $0 <YOUR_GITHUB_USERNAME>"
  exit 1
fi
if [ ! -f "$PATCH_FILE" ]; then
  echo "ERROR: '$PATCH_FILE' not found. It must sit next to this script."
  echo "  Download it from the workspace and place it in this folder."
  exit 1
fi
if ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: GitHub CLI (gh) is not installed. Install: https://cli.github.com/"
  echo "       Then run: gh auth login"
  exit 1
fi

# ---- 1. Clone the source ----------------------------------------------------
echo "==> Cloning source repo into ./$REPO_NAME ..."
rm -rf "$REPO_NAME"
git clone "$SOURCE_REPO" "$REPO_NAME"
cd "$REPO_NAME"

# ---- 2. Apply compatibility fixes (Python 3.13 + modern Starlette) ----------
echo "==> Applying compatibility patch ..."
git apply "../$PATCH_FILE"
git add -A
git commit -m "fix: Python 3.13 + modern Starlette/FastAPI compatibility

- ui_client/requirements.txt: unpin pandas (2.1.4 had no Py3.13 wheels and
  failed to build from source; the package is unused in the code anyway)
- ui_client/main.py: update TemplateResponse() calls to the modern Starlette
  API (pass 'request' as the first positional argument) — fixes HTTP 500
  on the dashboard
- runtime: pytz is required for Lead Manager's full A2A calendar utils"

# ---- 3. Detach from the original (someone else's) repository ----------------
echo "==> Re-pointing remote from original repo to YOUR new repo ..."
git remote remove origin 2>/dev/null || true

# ---- 4. Create YOUR repo and push ------------------------------------------
echo "==> Creating $USERNAME/$REPO_NAME on GitHub and pushing ..."
# Change --public to --private if you want a private repo.
gh repo create "$USERNAME/$REPO_NAME" --public --source=. --remote=origin --push

echo ""
echo "============================================================"
echo " Done!  Your repo: https://github.com/$USERNAME/$REPO_NAME"
echo "============================================================"
