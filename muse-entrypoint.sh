#!/usr/bin/env bash
set -Eeuo pipefail

WORKSPACE="${WORKSPACE:-/workspace}"
CUDA_VERSION=12.8
LLAMA_CPP_TAG="${LLAMA_CPP_TAG:-b13671}"
INSTALL_DIR="$WORKSPACE/llama.cpp/cuda-$CUDA_VERSION"
RELEASE_DIR="$INSTALL_DIR/llama-$LLAMA_CPP_TAG"

for command in curl tar find supervisorctl; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "ERRO: comando necessario nao encontrado: $command" >&2
    exit 1
  fi
done

if ! command -v ldconfig >/dev/null 2>&1; then
  echo "ERRO: ldconfig nao encontrado; nao foi possivel validar as bibliotecas CUDA" >&2
  exit 1
fi

if ! ldconfig -p | grep -F 'libcublas.so.12' >/dev/null; then
  if ! command -v apt-get >/dev/null 2>&1; then
    echo "ERRO: libcublas.so.12 ausente e apt-get nao esta disponivel" >&2
    exit 1
  fi
  apt-get update
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends libcublas-12-9
  ldconfig
fi

mkdir -p "$INSTALL_DIR"
SERVER=$(find "$RELEASE_DIR" -type f -name llama-server -print -quit 2>/dev/null || true)

if [ -z "$SERVER" ] || [ ! -x "$SERVER" ]; then
  ARCHIVE_NAME="llama-${LLAMA_CPP_TAG}-bin-ubuntu-cuda-${CUDA_VERSION}-x64.tar.gz"
  ARCHIVE_URL="https://github.com/ggml-org/llama.cpp/releases/download/${LLAMA_CPP_TAG}/${ARCHIVE_NAME}"
  TEMP_DIR=$(mktemp -d)
  trap 'rm -rf "$TEMP_DIR"' EXIT

  echo "Baixando llama.cpp CUDA ${CUDA_VERSION} (${LLAMA_CPP_TAG})..."
  curl --fail --location --retry 3 --silent --show-error \
    "$ARCHIVE_URL" -o "$TEMP_DIR/$ARCHIVE_NAME"
  tar -tzf "$TEMP_DIR/$ARCHIVE_NAME" >/dev/null
  tar -xzf "$TEMP_DIR/$ARCHIVE_NAME" -C "$INSTALL_DIR"

  SERVER=$(find "$RELEASE_DIR" -type f -name llama-server -print -quit || true)
fi

if [ -z "$SERVER" ] || [ ! -x "$SERVER" ]; then
  echo "ERRO: llama-server nao foi encontrado no pacote CUDA baixado" >&2
  exit 1
fi

mkdir -p "$WORKSPACE/cache/huggingface" /opt/supervisor-scripts /etc/supervisor/conf.d

cat > /opt/supervisor-scripts/muse-glimmer.sh <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail

WORKSPACE="${WORKSPACE:-/workspace}"
mkdir -p "$WORKSPACE/cache/huggingface"
export HF_HOME="$WORKSPACE/cache/huggingface"
export XDG_CACHE_HOME="$WORKSPACE/cache"

retry_delay=5
while true; do
  if "$MUSE_SERVER" \
    -hf ggml-org/Muse-Glimmer-1.5-30B-GGUF:Q4_K_M \
    --host 127.0.0.1 \
    --port 18080 \
    --ctx-size 65536 \
    --n-gpu-layers 99 \
    --parallel 1; then
    exit_code=0
  else
    exit_code=$?
  fi

  echo "llama-server exited with status ${exit_code}; retrying in ${retry_delay}s" >&2
  sleep "$retry_delay"
  if [ "$retry_delay" -lt 60 ]; then
    retry_delay=$((retry_delay * 2))
    if [ "$retry_delay" -gt 60 ]; then
      retry_delay=60
    fi
  fi
done
EOF
chmod 755 /opt/supervisor-scripts/muse-glimmer.sh

cat > /etc/supervisor/conf.d/muse-glimmer.conf <<EOF
[program:muse-glimmer]
environment=PROC_NAME="%(program_name)s",MUSE_SERVER="$SERVER"
command=/opt/supervisor-scripts/muse-glimmer.sh
autostart=true
autorestart=true
exitcodes=0
startsecs=0
stopasgroup=true
killasgroup=true
stopsignal=TERM
stopwaitsecs=10
stdout_logfile=/dev/stdout
redirect_stderr=true
stdout_events_enabled=true
stdout_logfile_maxbytes=0
stdout_logfile_backups=0
EOF

if supervisorctl status >/dev/null 2>&1; then
  supervisorctl reread
  supervisorctl update
  echo "Muse Glimmer configurado no Supervisor com $SERVER"
  exit 0
fi

BOOT_DEFAULT=/opt/instance-tools/bin/boot_default.sh
if [ ! -x "$BOOT_DEFAULT" ]; then
  echo "ERRO: boot padrao da imagem Vast nao encontrado: $BOOT_DEFAULT" >&2
  exit 1
fi

echo "Muse Glimmer configurado; iniciando o boot padrao da imagem Vast"
exec "$BOOT_DEFAULT" "$@"
