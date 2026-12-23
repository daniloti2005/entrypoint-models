```bash
#!/usr/bin/env bash
set -Eeuo pipefail

WORKSPACE_DIR="${WORKSPACE_DIR:-/workspace}"
mkdir -p "$WORKSPACE_DIR/logs" "$WORKSPACE_DIR/cache"
export HF_HOME="$WORKSPACE_DIR/cache/huggingface"
export XDG_CACHE_HOME="$WORKSPACE_DIR/cache"
LOG="$WORKSPACE_DIR/logs/muse-glimmer.log"
PIDFILE="$WORKSPACE_DIR/logs/muse-glimmer.pid"

# Caminho padrao das imagens oficiais do llama.cpp.
SERVER=/llama.cpp/bin/llama-server
if [ ! -x "$SERVER" ]; then
  SERVER=$(command -v llama-server || true)
fi
if [ -z "${SERVER:-}" ] || [ ! -x "$SERVER" ]; then
  echo "ERRO: llama-server nao encontrado na imagem Docker" >> "$LOG"
  exit 1
fi

if [ -f "$PIDFILE" ]; then
  OLD_PID=$(cat "$PIDFILE" 2>/dev/null || true)
  if [[ "$OLD_PID" =~ ^[0-9]+$ ]] && kill -0 "$OLD_PID" 2>/dev/null; then
    echo "Processo ja ativo: $OLD_PID" >> "$LOG"
    exit 0
  fi
  rm -f "$PIDFILE"
fi

# Se a porta ja estiver ocupada, nao iniciar outra instancia.
if command -v ss >/dev/null 2>&1 && ss -H -ltn 'sport = :18080' 2>/dev/null | grep -q .; then
  echo 'Porta 18080 ja esta ocupada' >> "$LOG"
  exit 1
fi

"$SERVER" \
  -hf ggml-org/Muse-Glimmer-1.5-30B-GGUF:Q4_K_M \
  --host 127.0.0.1 \
  --port 18080 \
  --ctx-size 65536 \
  --n-gpu-layers 99 \
  --parallel 1 \
  > "$LOG" 2>&1 < /dev/null &

SERVER_PID=$!
echo "$SERVER_PID" > "$PIDFILE"
echo "Muse Glimmer iniciado, PID $SERVER_PID; log: $LOG"

trap 'kill -TERM "$SERVER_PID" 2>/dev/null || true' TERM INT HUP
trap 'rm -f "$PIDFILE"' EXIT

set +e
wait "$SERVER_PID"
STATUS=$?
set -e

if [ "$STATUS" -ne 0 ]; then
  echo "Muse Glimmer encerrou com status $STATUS; log: $LOG" >> "$LOG"
fi

exit "$STATUS"
```