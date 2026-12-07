#!/usr/bin/env bash
set -eo pipefail

export PATH="${HOME}/.opencode/bin:${HOME}/.local/bin:${PATH}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LLM_ROOT="$(cd "${BASE_DIR}/.." && pwd)"
OPENCODE_CFG="${BASE_DIR}/configs/opencode.json"
SESSION_NAME="agent-workspace"

# Setzt model UND small_model in opencode.json einheitlich auf genau 1 Modell
# -> Garantiert 0x Modell-Entladen während der gesamten Session!
set_single_model_mode() {
    local target_model="$1"
    "${SCRIPT_DIR}/multimodel_project_workflow.sh" reset >/dev/null 2>&1 || true
    python3 -c "
import json
path = '${OPENCODE_CFG}'
with open(path, 'r', encoding='utf-8') as f:
    cfg = json.load(f)
cfg['model'] = '${target_model}'
cfg['small_model'] = '${target_model}'
with open(path, 'w', encoding='utf-8') as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
    f.write('\n')
"
    echo "✅ Modus-Modell fest zugewiesen (Hauptagent + small_model + alle @Subagents): ${target_model}"
}

# Strata läuft als On-Demand-Proxy (systemd: strata-proxy.service, Port 8080).
# Der Proxy wählt das Profil erst beim ersten Request und entlädt nach 30m Idle.
# Deshalb wird HIER nie ein zweiter Server auf 8080 gestartet (Port-Konflikt!).
ensure_strata_proxy() {
    if curl -sf --noproxy '*' -m 2 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
        echo "✅ Strata-Proxy antwortet bereits auf Port 8080."
        return 0
    fi
    if systemctl --user cat strata-proxy.service >/dev/null 2>&1; then
        echo "▶ Starte Strata On-Demand-Proxy (systemd --user strata-proxy.service)..."
        systemctl --user start strata-proxy.service
        for _ in {1..30}; do
            if curl -sf --noproxy '*' -m 2 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
                echo "✅ Strata-Proxy bereit: http://127.0.0.1:8080/v1"
                echo "ℹ️ Gewichte laden beim ersten Request (Proxy-Log: journalctl --user -u strata-proxy.service -f)"
                return 0
            fi
            sleep 1
        done
        echo "⚠️ Proxy startet noch – siehe 'journalctl --user -u strata-proxy.service -n 20'"
        return 0
    fi
    echo "⚠️ strata-proxy.service nicht gefunden. Fallback: ./scripts/start-strata-hardmode.sh (nur 125B IQ4_XS!)"
}

echo "======================================================================"
echo "🚀 Multi-Agent CLI Launcher — Portfolio Dez 2026 (0s Wechselzeit)"
echo "======================================================================"

TS_IP="$(tailscale ip -4 2>/dev/null || echo '127.0.0.1')"
if curl -sf --noproxy '*' -m 2 http://127.0.0.1:11434/api/version >/dev/null 2>&1 || curl -sf --noproxy '*' -m 2 "http://${TS_IP}:11434/api/version" >/dev/null 2>&1; then
    echo "✅ [Port 11434] Ollama ist bereit."
else
    echo "⚠️ [Port 11434] Ollama antwortet nicht (Start via: sudo systemctl start ollama)"
fi

if curl -sf --noproxy '*' -m 2 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
    SMODELS=$(curl -sf --noproxy '*' -m 2 http://127.0.0.1:8080/v1/models | python3 -c "import json,sys; print(', '.join(m['id'] for m in json.load(sys.stdin)['data']))" 2>/dev/null || echo "?")
    echo "✅ [Port 8080]  Strata On-Demand-Proxy aktiv — Modelle: ${SMODELS}"
else
    echo "ℹ️ [Port 8080]  Strata-Proxy im Standby (wird bei Modus 1/2/5 automatisch gestartet)."
fi

if curl -sf --noproxy '*' -m 2 http://127.0.0.1:5002/running >/dev/null 2>&1; then
    echo "✅ [Port 5002]  llama-speedup (Speculative Decoding) ist aktiv."
else
    echo "ℹ️ [Port 5002]  llama-speedup im Standby."
fi

if curl -sf --noproxy '*' -m 2 http://127.0.0.1:8081 >/dev/null 2>&1; then
    echo "✅ [Port 8081]  Lokale SearXNG Privatsuche ist aktiv."
else
    echo "ℹ️ [Port 8081]  SearXNG nicht erreichbar (Websuche eingeschränkt)."
fi

if [ ! -L "${HOME}/.config/opencode/opencode.json" ] && [ ! -f "${HOME}/.config/opencode/opencode.json" ]; then
    "${BASE_DIR}/setup/03-link-agent-configs.sh"
fi

CURRENT_MODEL=$(python3 -c "import json; print(json.load(open('${OPENCODE_CFG}'))['model'])" 2>/dev/null || echo "strata/qwen4-35b-a3b")
echo -e "📌 Aktuell gesetztes Haupt-Modell: \033[1;36m${CURRENT_MODEL}\033[0m"

echo -e "\nWähle deinen Modus (Single-Model pro Modus = 0x VRAM-Reload):"
echo "  --- STRATA BASIS (Port 8080, On-Demand-Proxy, 30m Idle Auto-Unload) ---"
echo "  1) 👑 Qwen4 Allround 131k    -> strata/qwen4-35b-a3b        (Balanced | Multimodal | Daily Driver)"
echo "  2) 🔁 Inkling Repo-Fix 131k  -> strata/inkling-2-mini       (SQv2-20 | Vision | Looped MoE | 14,66 GB Experts)"
echo "  5) 🧨 Strata Basis Flash 125B-> strata/qwen3.8-flash-next   (IQ4_XS | 54,0 t/s | Hard Mode | ≡ Alias 'strata/strata')"
echo ""
echo "  --- OLLAMA NEBEN-PARTFOLIO (Port 11434, nur installierte Modelle) ---"
echo "  3) 🚀 Parallel Speed         -> ollama/qwen3-coder-speed    (Q4_K | 74,6 t/s gemessen | ~18 GB | neben ComfyUI)"
echo "  4) 🎯 Lightweight Coder 40k  -> ollama/qwen3_coder14b_16K   (Q5_K_M | 10 GB | 40960 Ctx | minimale Latenz)"
echo ""
echo "  --- SPEEDUP & MULTI-MODEL ---"
echo "  6) 🔓 70B Speculative 32k    -> llama-speedup/llama3.3-70b-abliterated-speculative (Port 5002 | draft-simple | 16,7 t/s)"
echo "  7) 🏆 Multi-Model-Profi     -> @build=qwen4 | @plan=Flash-125B | @coder=inkling | @explore/@tester=coder-speed | @reviewer/@security=70B-spec"
echo ""
echo "  --- STUDIO & HARDWARE ---"
echo "  t) 🖥️ Tmux Split-Studio     -> Aktuellen Modus (${CURRENT_MODEL}) + Sidecar 1 (GPU) & 2 (Git) starten"
echo "  s) 🎛️ Sidecar-Manager (1-8) -> Alle 8 Sidecars ein/aus"
echo "  g) 🪿 Goose CLI             -> Orchestrator Session starten"
echo "  9) 🔥 GPU-Boost / ❄️ Daily  -> Umschalten zwischen 230W Performance & 200W Silent"
echo "  0) 🧹 VRAM-Flush            -> Alle Modelle (Ollama + Strata + Speedup + ComfyUI) entladen"
read -rp "Auswahl [0-9/s/g/t]: " choice

case "$choice" in
    1)
        "${SCRIPT_DIR}/free_agent_vram.sh" --for-strata
        ensure_strata_proxy
        set_single_model_mode "strata/qwen4-35b-a3b"
        cd "${LLM_ROOT}" && opencode
        ;;
    2)
        "${SCRIPT_DIR}/free_agent_vram.sh" --for-strata
        ensure_strata_proxy
        set_single_model_mode "strata/inkling-2-mini"
        cd "${LLM_ROOT}" && opencode
        ;;
    3)
        "${SCRIPT_DIR}/free_agent_vram.sh" --for-ollama
        set_single_model_mode "ollama/qwen3-coder-speed"
        cd "${LLM_ROOT}" && opencode
        ;;
    4)
        "${SCRIPT_DIR}/free_agent_vram.sh" --for-ollama
        set_single_model_mode "ollama/qwen3_coder14b_16K"
        cd "${LLM_ROOT}" && opencode
        ;;
    5)
        "${SCRIPT_DIR}/free_agent_vram.sh" --for-strata
        ensure_strata_proxy
        set_single_model_mode "strata/qwen3.8-flash-next"
        cd "${LLM_ROOT}" && opencode
        ;;
    6)
        "${SCRIPT_DIR}/free_agent_vram.sh" --for-speedup
        set_single_model_mode "llama-speedup/llama3.3-70b-abliterated-speculative"
        cd "${LLM_ROOT}" && opencode
        ;;
    7)
        "${SCRIPT_DIR}/multimodel_project_workflow.sh"
        ;;
    t|T)
        echo -e "\n▶ Starte Tmux Sidecar-Studio '${SESSION_NAME}' mit ${CURRENT_MODEL}..."
        tmux kill-session -t "${SESSION_NAME}" 2>/dev/null || true
        tmux new-session -d -s "${SESSION_NAME}" -n "Studio" "cd '${LLM_ROOT}' && opencode"
        "${SCRIPT_DIR}/sidecar_manager.sh" 1 on
        "${SCRIPT_DIR}/sidecar_manager.sh" 2 on
        tmux select-pane -t "${SESSION_NAME}:Studio.0"
        tmux attach-session -t "${SESSION_NAME}"
        ;;
    s|S)
        "${SCRIPT_DIR}/sidecar_manager.sh" menu
        ;;
    g|G)
        cd "${LLM_ROOT}" && goose session
        ;;
    9)
        echo "1) 🔥 230W Performance + 65% Lüfter (-24°C Hotspot)"
        echo "2) ❄️ 200W Silent/Daily"
        read -rp "GPU-Modus [1-2]: " gchoice
        if [ "$gchoice" = "1" ]; then
            "${LLM_ROOT}/scripts/set-gpu-mode-performance.sh"
        else
            "${LLM_ROOT}/scripts/set-gpu-mode-daily.sh"
        fi
        ;;
    0)
        "${SCRIPT_DIR}/free_agent_vram.sh" --all
        ;;
    *)
        echo "Abgebrochen."
        exit 0
        ;;
esac
