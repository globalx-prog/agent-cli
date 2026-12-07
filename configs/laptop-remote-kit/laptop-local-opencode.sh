#!/usr/bin/env bash
set -eo pipefail
# ==============================================================================
# 🚀 Lokale Projekte auf dem Laptop bearbeiten + AMD W7800 (48 GB) von clemi-pc nutzen
# ==============================================================================
export PATH="${HOME}/.opencode/bin:${HOME}/.local/bin:${PATH}"
CLEMI_HOST="${CLEMI_TAILSCALE_IP:-__TAILSCALE_IP__}"
OC_CFG="${HOME}/.config/opencode/opencode.json"
WORK_DIR="$(pwd)"

if [ "$CLEMI_HOST" = "100.x.y.z" ]; then
    read -rp "Bitte Tailscale-IP oder Hostname von clemi-pc eingeben (z.B. clemi-pc): " CLEMI_HOST
fi

# 1. Automatischer SSH-Tunnel im Hintergrund für Port 11434 (Ollama), 5002 (72B Speculative) & 8081 (SearXNG)
if ! curl -sf --noproxy '*' -m 1 http://127.0.0.1:11434/api/version >/dev/null 2>&1; then
    echo "🔗 Öffne verschlüsselten Tailscale-SSH-Tunnel zur W7800 auf ${CLEMI_HOST} (Ports 11434, 5002, 8081)..."
    ssh -fN -o ExitOnForwardFailure=no \
        -L 11434:127.0.0.1:11434 \
        -L 5002:127.0.0.1:5002 \
        -L 8081:127.0.0.1:8081 \
        "clemi@${CLEMI_HOST}"
    sleep 1
fi

set_laptop_model() {
    local m="$1"
    python3 -c "
import json
p = '${OC_CFG}'
with open(p, 'r') as f: cfg = json.load(f)
cfg['model'] = '${m}'
cfg['small_model'] = '${m}'
with open(p, 'w') as f: json.dump(cfg, f, indent=2, ensure_ascii=False); f.write('\n')
"
}

echo "======================================================================"
echo "💻🔥 LAPTOP LOKAL-PROJEKT + REMOTE AMD W7800 (48 GB VRAM)"
echo "📂 Aktuelles Laptop-Projekt: ${WORK_DIR}"
echo "======================================================================"
echo "  1) 👑 Qwen4 Allround 131k   -> strata/qwen4-35b-a3b (Strata :8080 | Balanced | Multimodal)"
echo "  2) 🔁 Inkling Repo-Fix 131k -> strata/inkling-2-mini (Strata :8080 | SQv2-20 | Vision)"
echo "  3) 🚀 Parallel Speed        -> ollama/qwen3-coder-speed (Q4_K | 74,6 t/s | 20,8 GB @32k)"
echo "  4) 🧨 Strata Basis Flash 125B-> strata/qwen3.8-flash-next (IQ4_XS | 54,0 t/s | nur mit Tunnel)"
echo "  5) 🔓 70B Speculative 32k   -> llama-speedup/llama3.3-70b-abliterated-speculative (16,7 t/s | Port 5002)"
read -rp "Modus wählen [1-5, Enter=1]: " mchoice

case "${mchoice:-1}" in
    1)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata" >/dev/null 2>&1 || true
        set_laptop_model "strata/qwen4-35b-a3b"
        ;;
    2)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata" >/dev/null 2>&1 || true
        set_laptop_model "strata/inkling-2-mini"
        ;;
    3)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-ollama" >/dev/null 2>&1 || true
        set_laptop_model "ollama/qwen3-coder-speed"
        ;;
    4)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata" >/dev/null 2>&1 || true
        set_laptop_model "strata/qwen3.8-flash-next"
        ;;
    5)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-speedup" >/dev/null 2>&1 || true
        set_laptop_model "llama-speedup/llama3.3-70b-abliterated-speculative"
        ;;
esac

cd "${WORK_DIR}"
exec opencode
