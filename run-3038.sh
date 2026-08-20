#!/usr/bin/env bash
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"; cd "$R"; ulimit -n 1048576 2>/dev/null||ulimit -n 65536 2>/dev/null||true
set -a; [[ -f .env ]]&&source .env; [[ -f .secrets ]]&&source .secrets; set +a
P="${PORT:-3038}"; A="$R/gpu-cluster-simulation"; L="$R/logs/vite-3038.log"
if command -v fuser >/dev/null 2>&1;then fuser -k "${P}/tcp" >/dev/null 2>&1||true; fi
command -v lsof >/dev/null&&lsof -t -i:"${P}" -sTCP:LISTEN | xargs -r kill 2>/dev/null || true
[[ -d "$A/node_modules" && -z "${REINSTALL:-}" ]]||"$R/install.sh"
mkdir -p "$R/logs"; cd "$A"; setsid -f ./node_modules/.bin/vite --host=0.0.0.0 --port="$P" < /dev/null >> "$L" 2>&1; cd "$R"; sleep 1; PID="$(lsof -t -i:"${P}" -sTCP:LISTEN 2>/dev/null | head -n 1 || true)"; if [[ -n "$PID" ]]; then echo "$PID" > "$R/logs/vite-3038.pid"; echo "PID $PID log $L"; else echo "Started in background, log: $L"; fi
