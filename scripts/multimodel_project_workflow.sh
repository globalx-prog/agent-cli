#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# 🏆 Multi-Model-Großprojekt-Workflow (Portfolio Dez 2026)
# ==============================================================================
#   1. @planner  -> Architektur & Planung (qwen3.8-35b-distill 96k oder strata/strata 125B)
#   2. Haupt/Fast-> Looped Repo-Agent & Edits (inkling-2-mini-fast, 128k Ctx, 79.2% SWE)
#   3. @coder    -> Verlustfreie Q8-Code-Generierung (qwen3.8-27b-daily, Q8_0, 90.3% LCB v6)
#   4. @tester   -> Präzises Playwright- & Pytest-Tool-Calling (qwen3.8-27b-daily, Q8_0)
#   5. @reviewer -> Unabhängige 2. Modellfamilie für Vier-Augen-Audit (llama3.3-70b-abliterated-speed)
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
    local planner_model="${1:-ollama/qwen3.8-35b-distill}"
    echo "======================================================================"
    echo "🏆 Aktiviere Multi-Model-Spezialisten-Belegung (Portfolio Dez 2026)"
    echo "======================================================================"
    "${SCRIPT_DIR}/free_agent_vram.sh" --for-ollama

    python3 -c "
import json
path = '${OPENCODE_CFG}'
with open(path, 'r', encoding='utf-8') as f:
    cfg = json.load(f)
cfg['model'] = 'ollama/inkling-2-mini-fast'
cfg['small_model'] = 'ollama/inkling-2-mini-fast'
with open(path, 'w', encoding='utf-8') as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
    f.write('\n')
"
    set_agent_model "${AGENTS_DIR}/planner.md"  "${planner_model}"
    set_agent_model "${AGENTS_DIR}/coder.md"    "ollama/qwen3.8-27b-daily"
    set_agent_model "${AGENTS_DIR}/tester.md"   "ollama/qwen3.8-27b-daily"
    set_agent_model "${AGENTS_DIR}/reviewer.md" "ollama/llama3.3-70b-abliterated-speed"

    echo "  🧠 @planner  (Architektur)       -> ${planner_model}"
    echo "  🔁 Hauptagent(Looped Repo-Edits) -> ollama/inkling-2-mini-fast (128k Ctx, 79.2% SWE)"
    echo "  👑 @coder    (Q8 Präzisionscode) -> ollama/qwen3.8-27b-daily (Q8_0, 90.3% LCB v6)"
    echo "  🧪 @tester   (Playwright/Pytest) -> ollama/qwen3.8-27b-daily (Q8_0)"
    echo "  🔓 @reviewer (Vier-Augen-70B)    -> ollama/llama3.3-70b-abliterated-speed (Llama 70B)"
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
    echo "  [Phase 1] 🔥 Hard Mode Architektur & PLAN.md mit Strata 125B (Port 8080, 91.9% LCB)"
    echo "  [Phase 2] 🔁 128k Looped Multi-File-Bau mit Inkling 2 Mini (79.2% SWE-Verified)"
    echo "  [Phase 3] 👑 Q8_0 Feinschliff & Tests mit Qwen3.8-27B Daily (90.3% LCB v6)"
    echo "  [Phase 4] 🔓 Unabhängiges 70B Vier-Augen-Review mit Llama 3.3 70B Speculative (Port 5002)"
    echo "======================================================================"
    read -rp "Mit Phase 1 (Strata 125B Architektur-Planung) starten? [J/n]: " confirm
    if [[ "${confirm:-J}" =~ ^[Nn]$ ]]; then
        exit 0
    fi

    echo -e "\n▶ [Phase 1/4] Starte Strata HIP 125B (Port 8080)..."
    reset_to_single_model
    "${SCRIPT_DIR}/free_agent_vram.sh" --for-strata
    if [ -x "${LLM_ROOT}/scripts/start-strata-hardmode.sh" ] && ! curl -sf -m 2 http://127.0.0.1:8080/health >/dev/null 2>&1; then
        nohup "${LLM_ROOT}/scripts/start-strata-hardmode.sh" >/tmp/strata-server.log 2>&1 &
        sleep 3
    fi
    python3 -c "
import json
p='${OPENCODE_CFG}'; c=json.load(open(p))
c['model']='strata/strata'
c['small_model']='strata/strata'
json.dump(c,open(p,'w'),indent=2,ensure_ascii=False); open(p,'a').write('\n')
"
    read -rp "Drücke [Enter], um OpenCode für Phase 1 (Strata 125B) zu öffnen (danach '/exit')..."
    (cd "${LLM_ROOT}" && opencode)

    echo -e "\n▶ [Phase 2/4] Wechsel auf 128k Looped Fast-Agent (ollama/inkling-2-mini-fast)..."
    "${SCRIPT_DIR}/free_agent_vram.sh" --for-ollama
    python3 -c "
import json
p='${OPENCODE_CFG}'; c=json.load(open(p))
c['model']='ollama/inkling-2-mini-fast'
c['small_model']='ollama/inkling-2-mini-fast'
json.dump(c,open(p,'w'),indent=2,ensure_ascii=False); open(p,'a').write('\n')
"
    read -rp "Drücke [Enter], um OpenCode für Phase 2 (Inkling 2 Mini) zu öffnen (danach '/exit')..."
    (cd "${LLM_ROOT}" && opencode)

    echo -e "\n▶ [Phase 3/4] Wechsel auf Q8_0 Daily Driver & Tester (ollama/qwen3.8-27b-daily)..."
    python3 -c "
import json
p='${OPENCODE_CFG}'; c=json.load(open(p))
c['model']='ollama/qwen3.8-27b-daily'
c['small_model']='ollama/qwen3.8-27b-daily'
json.dump(c,open(p,'w'),indent=2,ensure_ascii=False); open(p,'a').write('\n')
"
    read -rp "Drücke [Enter], um OpenCode für Phase 3 (Qwen3.8-27B Q8_0) zu öffnen (danach '/exit')..."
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
        enable_multimodel_agents "${2:-ollama/qwen3.8-35b-distill}"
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
        echo "  1) Ollama Multi-Model aktivieren (@planner=Distill 96k | Haupt=Inkling 2 | @coder=Qwen3.8-27B | @reviewer=70B)"
        echo "  2) Geführter 4-Phasen-Staffellauf (Strata 125B -> Inkling 2 Looped -> Qwen3.8-27B Q8 -> 70B Audit)"
        echo "  3) Zurücksetzen auf 1-Modell-pro-Modus (0s Wechselzeit)"
        echo "  4) Abbrechen"
        read -rp "Auswahl [1-4]: " mchoice
        case "$mchoice" in
            1) enable_multimodel_agents "ollama/qwen3.8-35b-distill" && cd "${LLM_ROOT}" && opencode ;;
            2) run_guided_4phase_pipeline ;;
            3) reset_to_single_model ;;
            *) exit 0 ;;
        esac
        ;;
esac
