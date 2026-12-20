#!/usr/bin/env bash
# Start the app container (Mac and Linux).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

docker build -t pm-app "$ROOT"
docker rm -f pm-app >/dev/null 2>&1 || true
docker run -d --name pm-app --env-file "$ROOT/.env" -p 8000:8000 -v pm-data:/app/data pm-app

echo "Running at http://localhost:8000"
