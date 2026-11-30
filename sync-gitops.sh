#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# zero. GITOPS SYNC — humans.banszky.men (VM1 tenant: oameni · port 3066)
# Zero Direct File Copy · GitHub Single Source
# ==============================================================================

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

echo "=================================================================="
echo "🚀 [GitOps Sync] Inițiere sincronizare pentru humans.banszky.men"
echo "=================================================================="

for req_file in "index.html" "robots.txt"; do
    if [[ ! -f "$req_file" ]]; then
        echo "❌ [EROARE CRITICĂ] Fișierul obligatoriu '$req_file' lipsește!"
        exit 1
    fi
done

COMMIT_MSG="${1:-chore(gitops): sync humans.banszky.men release}"

git add -A
if ! git diff --cached --quiet; then
    git commit -m "$COMMIT_MSG"
    echo "✅ [Git] Commit creat: $COMMIT_MSG"
else
    echo "ℹ️  [Git] Nicio modificare locală nouă de comis."
fi

if git remote get-url origin >/dev/null 2>&1; then
    echo "⬆️  [GitHub] Trimitere către origin/main..."
    git push -u origin main || echo "⚠️  GitHub push skipped / remote unready"
fi

if ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=no antigravity@192.168.57.51 "mkdir -p /home/antigravity/tenants/oameni/source && cd /home/antigravity/tenants/oameni/source && if [ ! -d .git ]; then git init -b main; fi" 2>/dev/null; then
    echo "🔄 [Git Graph] Actualizare branch main pe nodul VM1..."
    git push -f ssh://antigravity@192.168.57.51/home/antigravity/tenants/oameni/source main:main || echo "⚠️  VM1 push pending"
fi

echo "✅ [GitOps Sync] Sincronizare finalizată cu succes!"

