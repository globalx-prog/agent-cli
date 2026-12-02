#!/usr/bin/env bash
set -eo pipefail
# ==============================================================================
# 🚀 Lokale Projekte auf dem Laptop bearbeiten + AMD W7800 (48 GB) von clemi-pc nutzen
# ==============================================================================
export PATH="${HOME}/.opencode/bin:${HOME}/.local/bin:${PATH}"
CLEMI_HOST="${CLEMI_TAILSCALE_IP:-__TAILSCALE_IP__}"
OC_CFG="${HOME}/.config/opencode/opencode.json"
WORK_DIR="$(pwd)"

if [ "$CLEMI_HOST" = "100.x.y.z" ] || [ "$CLEMI_HOST" = "__TAILSCALE_IP__" ]; then
    read -rp "Bitte Tailscale-IP oder Hostname von clemi-pc eingeben (z.B. clemi-pc): " CLEMI_HOST
fi

# 1. Automatischer SSH-Tunnel für Port 11434 (Ollama), 8080 (Strata HIP), 5002 (Speedup) & 8081 (SearXNG)
if ! curl -sf --noproxy '*' -m 1 http://127.0.0.1:11434/api/version >/dev/null 2>&1; then
    echo "🔗 Öffne verschlüsselten Tailscale-SSH-Tunnel zur W7800 auf ${CLEMI_HOST} (Ports 11434, 8080, 5002, 8081)..."
    ssh -fN -o ExitOnForwardFailure=no \
        -L 11434:127.0.0.1:11434 \
        -L 8080:127.0.0.1:8080 \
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
echo "💻🔥 LAPTOP LOKAL-PROJEKT + REMOTE AMD W7800 (Portfolio Dez 2026)"
echo "📂 Aktuelles Laptop-Projekt: ${WORK_DIR}"
echo "======================================================================"
echo "  1) 👑 Daily Driver 128k    -> ollama/qwen3.8-27b-daily   (Q8_0 | ~52 t/s | LCB 90.3%)"
echo "  2) 🔁 Looped Fast-Agent    -> ollama/inkling-2-mini-fast (Q6_K | 3x Loop | SWE 79.2%)"
echo "  3) ⚡ Parallel Speed 128k  -> ollama/qwen3-coder-speed   (Q4_K | 78.9 t/s | ~21 GB VRAM)"
echo "  4) 🎯 Allround Distill 96k -> ollama/qwen3.8-35b-distill (Q6_K | 66.6 t/s | 96k Ctx)"
echo "  5) 🔥 Hard Mode 125B (HIP) -> strata/strata              (Port 8080 | IQ3_S | LCB 91.9%)"
echo "  6) 🔓 70B Unzensiert 32k   -> llama-speedup/llama3.3-70b-abliterated-speculative (Port 5002)"
read -rp "Modus wählen [1-6, Enter=1]: " mchoice

case "${mchoice:-1}" in
    1)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-ollama" >/dev/null 2>&1 || true
        set_laptop_model "ollama/qwen3.8-27b-daily"
        ;;
    2)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-ollama" >/dev/null 2>&1 || true
        set_laptop_model "ollama/inkling-2-mini-fast"
        ;;
    3)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-ollama" >/dev/null 2>&1 || true
        set_laptop_model "ollama/qwen3-coder-speed"
        ;;
    4)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-ollama" >/dev/null 2>&1 || true
        set_laptop_model "ollama/qwen3.8-35b-distill"
        ;;
    5)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata && nohup /home/clemi/Projekte/LLM/scripts/start-strata-hardmode.sh >/tmp/strata-server.log 2>&1 &" >/dev/null 2>&1 || true
        set_laptop_model "strata/strata"
        ;;
    6)
        ssh "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-speedup" >/dev/null 2>&1 || true
        set_laptop_model "llama-speedup/llama3.3-70b-abliterated-speculative"
        ;;
esac

cd "${WORK_DIR}"
exec opencode
