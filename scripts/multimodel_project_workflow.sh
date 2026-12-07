#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# 🏆 Multi-Model-Großprojekt-Workflow (Portfolio Dez 2026)
# ==============================================================================
#   1. @planner  -> Architektur & Planung      (strata/qwen3.8-flash-next, 125B IQ4_XS, 131k)
#   2. Haupt/Fast-> Qwen4 Allround & Edits     (strata/qwen4-35b-a3b, Balanced, Multimodal, 131k)
#   3. @coder    -> Repo-Fixes & Multi-File-Bau (strata/inkling-2-mini, SQv2-20, Vision, 131k)
#   4. @tester   -> Playwright- & Pytest-Tools  (ollama/qwen3-coder-speed, 74,6 t/s)
#   5. @reviewer -> Unabhängige 2. Modellfamilie (llama-speedup/llama3.3-70b-abliterated-speculative, :5002)
#
# Hinweis Speculative ≡ Abliterated: llama3.3-70b-speculative und
# llama3.3-70b-abliterated-speculative teilen Draft-Modell (Llama-3.2-1B Q4_K_M),
# ctx 32768 und spec-Parameter (draft-simple, n-max 8) — Unterschied sind nur die
# Basis-Gewichte (Instruct vs. abliterated). Beide laufen über Speedup :5002.
# ==============================================================================

export PATH="${HOME}/.opencode/bin:${HOME}/.local/bin:${PATH}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
LLM_ROOT="$(cd "${BASE_DIR}/.." && pwd)"
OPENCODE_CFG="${BASE_DIR}/configs/opencode.json"
AGENTS_DIR="${BASE_DIR}/configs/agents"

set_agent_model() {
    local agent_file="$1"
    local model_id="$2"
    python3 -c "
import re
path = '${agent_file}'
with open(path, 'r', encoding='utf-8') as f:
    content = f.read()

content = re.sub(r'^model:.*\n', '', content, flags=re.MULTILINE)

if '${model_id}':
    content = re.sub(r'^(mode:\s*all\s*\n)', r'\1model: ${model_id}\n', content, count=1, flags=re.MULTILINE)

with open(path, 'w', encoding='utf-8') as f:
    f.write(content)
"
}

enable_multimodel_agents() {
    local planner_model="${1:-strata/qwen3.8-flash-next}"
    echo "======================================================================"
    echo "🏆 Aktiviere Multi-Model-Spezialisten-Belegung (Strata-Portfolio Dez 2026)"
    echo "======================================================================"
    "${SCRIPT_DIR}/free_agent_vram.sh" --for-strata

    python3 -c "
import json
path = '${OPENCODE_CFG}'
with open(path, 'r', encoding='utf-8') as f:
    cfg = json.load(f)
cfg['model'] = 'strata/qwen4-35b-a3b'
cfg['small_model'] = 'strata/qwen4-35b-a3b'
with open(path, 'w', encoding='utf-8') as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
    f.write('\n')
"
    set_agent_model "${AGENTS_DIR}/planner.md"  "${planner_model}"
    set_agent_model "${AGENTS_DIR}/coder.md"    "strata/inkling-2-mini"
    set_agent_model "${AGENTS_DIR}/tester.md"   "ollama/qwen3-coder-speed"
    set_agent_model "${AGENTS_DIR}/reviewer.md" "llama-speedup/llama3.3-70b-abliterated-speculative"

    echo "  🧠 @planner  (Architektur)       -> ${planner_model} (Strata Basis Flash 125B)"
    echo "  👑 Hauptagent (Qwen4 Allround)   -> strata/qwen4-35b-a3b (Balanced, Multimodal, 131k)"
    echo "  🔁 @coder    (Repo-Fixes)        -> strata/inkling-2-mini (SQv2-20, Vision, 14,66 GB Experts)"
    echo "  🧪 @tester   (Tests/Playwright)  -> ollama/qwen3-coder-speed (74,6 t/s gemessen)"
    echo "  🔓 @reviewer (Vier-Augen-70B)    -> llama-speedup/llama3.3-70b-abliterated-speculative (:5002)"
    echo "  ℹ️  Strata-Modelle lädt der On-Demand-Proxy (:8080) je Bedarf — 30m Idle Auto-Unload."
    echo "======================================================================"
}

reset_to_single_model() {
    set_agent_model "${AGENTS_DIR}/planner.md"  ""
    set_agent_model "${AGENTS_DIR}/coder.md"    ""
    set_agent_model "${AGENTS_DIR}/tester.md"   ""
    set_agent_model "${AGENTS_DIR}/reviewer.md" ""
}

run_guided_4phase_pipeline() {
    echo "======================================================================"
    echo "🚀 Geführter 4-Phasen-Staffellauf für Großprojekte (Strata + Ollama + Speedup)"
    echo "======================================================================"
    echo "  [Phase 1] 🧨 Strata Basis Flash 125B — Architektur & PLAN.md (Port 8080, IQ4_XS)"
    echo "  [Phase 2] 🔁 Inkling 2 Mini SQv2-20 — Looped Multi-File-Bau & Repo-Fixes (Vision)"
    echo "  [Phase 3] 🚀 Qwen3-Coder-Speed — Feinschliff, Tests & Playwright (74,6 t/s)"
    echo "  [Phase 4] 🔓 Llama 3.3 70B Speculative — Unabhängiges Vier-Augen-Review (Port 5002)"
    echo "======================================================================"
    read -rp "Mit Phase 1 (Strata Flash 125B Architektur-Planung) starten? [J/n]: " confirm
    if [[ "${confirm:-J}" =~ ^[Nn]$ ]]; then
        exit 0
    fi

    echo -e "\n▶ [Phase 1/4] Starte Strata Basis Flash 125B (On-Demand-Proxy, Port 8080)..."
    reset_to_single_model
    "${SCRIPT_DIR}/free_agent_vram.sh" --for-strata
    if ! curl -sf --noproxy '*' -m 2 http://127.0.0.1:8080/v1/models >/dev/null 2>&1; then
        if systemctl --user cat strata-proxy.service >/dev/null 2>&1; then
            systemctl --user start strata-proxy.service
            for _ in {1..30}; do
                curl -sf --noproxy '*' -m 2 http://127.0.0.1:8080/v1/models >/dev/null 2>&1 && break
                sleep 1
            done
        else
            echo "⚠️ strata-proxy.service fehlt — bitte 'llm-optimierungen/scripts/strata-ondemand-proxy.py' einrichten."
        fi
    fi
    python3 -c "
import json
p='${OPENCODE_CFG}'; c=json.load(open(p))
c['model']='strata/qwen3.8-flash-next'
c['small_model']='strata/qwen3.8-flash-next'
json.dump(c,open(p,'w'),indent=2,ensure_ascii=False); open(p,'a').write('\n')
"
    read -rp "Drücke [Enter], um OpenCode für Phase 1 (Strata Flash 125B) zu öffnen (danach '/exit')..."
    (cd "${LLM_ROOT}" && opencode)

    echo -e "\n▶ [Phase 2/4] Wechsel auf Inkling 2 Mini (strata/inkling-2-mini, SQv2-20 + Vision)..."
    python3 -c "
import json
p='${OPENCODE_CFG}'; c=json.load(open(p))
c['model']='strata/inkling-2-mini'
c['small_model']='strata/inkling-2-mini'
json.dump(c,open(p,'w'),indent=2,ensure_ascii=False); open(p,'a').write('\n')
"
    read -rp "Drücke [Enter], um OpenCode für Phase 2 (Inkling 2 Mini) zu öffnen (danach '/exit')..."
    (cd "${LLM_ROOT}" && opencode)

    echo -e "\n▶ [Phase 3/4] Wechsel auf Qwen3-Coder-Speed & Tester (ollama/qwen3-coder-speed)..."
    "${SCRIPT_DIR}/free_agent_vram.sh" --for-ollama
    python3 -c "
import json
p='${OPENCODE_CFG}'; c=json.load(open(p))
c['model']='ollama/qwen3-coder-speed'
c['small_model']='ollama/qwen3-coder-speed'
json.dump(c,open(p,'w'),indent=2,ensure_ascii=False); open(p,'a').write('\n')
"
    read -rp "Drücke [Enter], um OpenCode für Phase 3 (Qwen3-Coder-Speed) zu öffnen (danach '/exit')..."
    (cd "${LLM_ROOT}" && opencode)

    echo -e "\n▶ [Phase 4/4] Wechsel auf 70B Vier-Augen-Auditor (llama3.3-70b-abliterated-speculative)..."
    "${SCRIPT_DIR}/free_agent_vram.sh" --for-speedup
    python3 -c "
import json
p='${OPENCODE_CFG}'; c=json.load(open(p))
c['model']='llama-speedup/llama3.3-70b-abliterated-speculative'
c['small_model']='llama-speedup/llama3.3-70b-abliterated-speculative'
json.dump(c,open(p,'w'),indent=2,ensure_ascii=False); open(p,'a').write('\n')
"
    read -rp "Drücke [Enter], um OpenCode für Phase 4 (70B Vier-Augen-Review) zu öffnen..."
    (cd "${LLM_ROOT}" && opencode)
}

ACTION="${1:-menu}"
case "$ACTION" in
    enable|enable-qwen-distill)
        enable_multimodel_agents "${2:-strata/qwen3.8-flash-next}"
        ;;
    reset)
        reset_to_single_model
        echo "✅ Alle @Subagents erben wieder das Einheits-Modell aus opencode.json (0s Wechselzeit)."
        ;;
    pipeline)
        run_guided_4phase_pipeline
        ;;
    *)
        echo "======================================================================"
        echo "🏆 Multi-Model-Workflow für Großprojekte (Portfolio Dez 2026)"
        echo "======================================================================"
        echo "  1) Multi-Model aktivieren (@planner=Flash-125B | Haupt=Qwen4 | @coder=Inkling 2 | @tester=Coder-Speed | @reviewer=70B-spec)"
        echo "  2) Geführter 4-Phasen-Staffellauf (Flash-125B -> Inkling 2 SQv2 -> Coder-Speed -> 70B Speculative Audit)"
        echo "  3) Zurücksetzen auf 1-Modell-pro-Modus (0s Wechselzeit)"
        echo "  4) Abbrechen"
        read -rp "Auswahl [1-4]: " mchoice
        case "$mchoice" in
            1) enable_multimodel_agents "strata/qwen3.8-flash-next" && cd "${LLM_ROOT}" && opencode ;;
            2) run_guided_4phase_pipeline ;;
            3) reset_to_single_model ;;
            *) exit 0 ;;
        esac
        ;;
esac
