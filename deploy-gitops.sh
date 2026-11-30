#!/usr/bin/env bash
set -euo pipefail

TENANT_DIR="/home/antigravity/tenants/oameni"
SOURCE_DIR="${TENANT_DIR}/source"

echo "⬇️  [GitOps] Preluare ultimul commit pentru humans.banszky.men (tenant: oameni)..."
cd "${SOURCE_DIR}"
if git fetch origin main 2>/dev/null; then
  git reset --hard origin/main
else
  echo "⚠️  [GitOps] git fetch origin main indisponibil (repo/Deploy Key GitHub neconfigurat); folosesc branch-ul local main."
  git checkout main 2>/dev/null || git checkout -b main
fi

cd "${TENANT_DIR}"
echo "🔨 Building container image oameni:latest..."
docker build -t oameni:latest .

echo "🔄 Deploying container originzero-tenant-oameni..."
docker compose down --remove-orphans || true
docker rm -f originzero-tenant-oameni 2>/dev/null || true
docker compose up -d

echo "🩺 Validating container health (/api/health)..."
MAX_ATTEMPTS=20
ATTEMPT=0
HEALTHY=false

while [ $ATTEMPT -lt $MAX_ATTEMPTS ]; do
  STATUS=$(docker inspect --format '{{.State.Health.Status}}' originzero-tenant-oameni 2>/dev/null || echo "unknown")
  if [ "$STATUS" = "healthy" ]; then
    HEALTHY=true
    break
  fi
  ATTEMPT=$((ATTEMPT + 1))
  sleep 2
done

if [ "$HEALTHY" = true ]; then
  echo "✅ [SUCCESS] originzero-tenant-oameni is HEALTHY on port 3066!"
else
  echo "❌ [ERROR] Healthcheck failed (Status: $STATUS)!"
  exit 1
fi

