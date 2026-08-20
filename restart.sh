#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

set -a
[[ -f .env ]] && source .env
[[ -f .secrets ]] && source .secrets
set +a

PORT="${PORT:-3038}"
PID_FILE="$ROOT/logs/vite-3038.pid"

echo "==> Stopping existing GPU Cluster Simulator on port ${PORT}..."

# Stop by recorded PID if exists
if [[ -f "$PID_FILE" ]]; then
    OLD_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
    if [[ -n "$OLD_PID" ]] && kill -0 "$OLD_PID" 2>/dev/null; then
        echo "Killing process PID $OLD_PID..."
        kill "$OLD_PID" 2>/dev/null || true
        sleep 1
        if kill -0 "$OLD_PID" 2>/dev/null; then
            kill -9 "$OLD_PID" 2>/dev/null || true
        fi
    fi
    rm -f "$PID_FILE"
fi

# Kill any remaining listeners on the port
if command -v fuser >/dev/null 2>&1; then
    fuser -k "${PORT}/tcp" >/dev/null 2>&1 || true
fi
if command -v lsof >/dev/null 2>&1; then
    lsof -t -i:"${PORT}" -sTCP:LISTEN 2>/dev/null | xargs -r kill -9 2>/dev/null || true
fi

sleep 1

echo "==> Starting GPU Cluster Simulator in background..."
./run-3038.sh

sleep 2

if [[ -f "$PID_FILE" ]]; then
    NEW_PID="$(cat "$PID_FILE" 2>/dev/null || true)"
    echo "==> Successfully restarted! PID: ${NEW_PID}, listening on http://localhost:${PORT}"
else
    echo "==> Restart initiated on http://localhost:${PORT}"
fi
