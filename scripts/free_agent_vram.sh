#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# 🧹 Zentrale VRAM- & Backend-Bereinigung (Arbiter-Client + Host-Fallback)
# ==============================================================================
# Nutzt primär den zentralen Auto-VRAM-Arbiter (http://127.0.0.1:3003), damit
# CLI-Skripte, Multi-Agent-Pipelines, SSH-Remote-Hooks und das KI-Cockpit
# exakt dieselbe Logik & dasselbe Live-Protokoll teilen.
#
# Deckt zusätzlich 3 Host-Randfälle lückenlos ab:
#   1. Direkt gestartete Strata-Prozesse (ohne On-Demand-Proxy) via pkill.
#   2. Voller System-/Swap-/DPM-Reset bei --all über image-video-setup/free_vram.sh.
#   3. Automatischer Offline-Fallback, falls Docker / ki-cockpit mal gestoppt ist.
#
# Optionen (100 % abwärtskompatibel zu allen 25+ Aufrufern):
#   --for-ollama / --only-speedup  Macht Platz für Ollama (entlädt Strata, Speedup, ComfyUI-Cache)
#   --for-strata                   Macht Platz für Strata (entlädt Ollama, Speedup, ComfyUI-Cache)
#   --for-speedup / --only-ollama  Macht Platz für Speedup (entlädt Ollama, Strata, ComfyUI-Cache)
#   --for-comfyui                  Macht Platz für ComfyUI (entlädt Ollama, Strata, Speedup)
#   --all                          Vollständige Bereinigung aller 4 Engines + Host-Swap/DPM
# ==============================================================================

ARBITER_URL="http://127.0.0.1:3003"
MODE="all"

for arg in "$@"; do
    case "$arg" in
        --for-ollama|--only-speedup)  MODE="for-ollama" ;;
        --for-strata)                 MODE="for-strata" ;;
        --for-speedup|--only-ollama)  MODE="for-speedup" ;;
        --for-comfyui)                MODE="for-comfyui" ;;
        --all)                        MODE="all" ;;
        -h|--help)
            echo "Nutzung: $0 [--for-ollama | --for-strata | --for-speedup | --for-comfyui | --all]"
            exit 0
            ;;
    esac
done

echo "=========================================================="
echo "🛡️ Agent VRAM-Management via Arbiter (Modus: ${MODE})"
echo "=========================================================="

# Hilfsfunktion: Direkt gestartetes Strata (ohne Proxy) auf dem Host stoppen
stop_direct_strata_if_needed() {
    local pattern="/Strata/terminal/(serve/server\.py|engine/strata)|strata-server|strata launch"
    if pgrep -f "$pattern" >/dev/null 2>&1; then
        # Nur direkt killen, falls der Proxy es nicht schon per /admin/unload beendet hat
        if pgrep -f "$pattern" >/dev/null 2>&1; then
            echo "▶ [Host-Guard] Beende direkt gestarteten Strata-Engine-Prozess..."
            pkill -TERM -f "$pattern" 2>/dev/null || true
            for _ in 1 2 3 4 5; do
                pgrep -f "$pattern" >/dev/null 2>&1 || break
                sleep 1
            done
        fi
    fi
}

# Offline-Fallback, falls der Arbiter-Container (:3003) nicht läuft
fallback_unload() {
    local target="$1"
    echo "ℹ️  VRAM-Arbiter (:3003) nicht erreichbar — nutze direkten Host-Fallback..."

    if [ "$target" != "ollama" ] && command -v ollama &>/dev/null; then
        local ts_ip
        ts_ip="$(tailscale ip -4 2>/dev/null || echo '127.0.0.1')"
        for host in "http://127.0.0.1:11434" "http://${ts_ip}:11434"; do
            ACTIVE_MODELS=$(OLLAMA_HOST="$host" timeout 3 ollama ps 2>/dev/null | awk 'NR>1 {print $1}' || true)
            for model in $ACTIVE_MODELS; do
                echo "  -> Stoppe Ollama-Modell ($host): $model"
                OLLAMA_HOST="$host" timeout 6 ollama stop "$model" 2>/dev/null || true
            done
        done
    fi

    if [ "$target" != "speedup" ]; then
        curl --noproxy '*' -s -m 4 http://127.0.0.1:5002/unload >/dev/null 2>&1 || true
    fi

    if [ "$target" != "strata" ]; then
        curl --noproxy '*' -s -m 12 -X POST http://127.0.0.1:8080/admin/unload >/dev/null 2>&1 || true
        stop_direct_strata_if_needed
    fi

    if [ "$target" != "comfyui" ]; then
        if ! curl --noproxy '*' -s -m 2 http://127.0.0.1:8188/queue 2>/dev/null | grep -q '"queue_running": \[\['; then
            curl --noproxy '*' -s -m 4 -X POST http://127.0.0.1:8188/free \
                -H "Content-Type: application/json" \
                -d '{"unload_models": true, "free_memory": true}' >/dev/null 2>&1 || true
        fi
    fi
}

call_arbiter_prepare() {
    local target="$1"
    local resp
    if resp=$(curl --noproxy '*' -sf -m 20 -X POST "${ARBITER_URL}/api/prepare/${target}" 2>/dev/null); then
        echo "  ✓ Zentraler VRAM-Arbiter (:3003) hat Platz für '${target}' geschaffen."
        if [ "$target" != "strata" ]; then
            stop_direct_strata_if_needed
        fi
    else
        fallback_unload "$target"
    fi
}

case "$MODE" in
    for-ollama)
        call_arbiter_prepare "ollama"
        ;;
    for-strata)
        call_arbiter_prepare "strata"
        ;;
    for-speedup)
        call_arbiter_prepare "speedup"
        ;;
    for-comfyui)
        call_arbiter_prepare "comfyui"
        ;;
    *)
        curl --noproxy '*' -sf -m 20 -X POST "${ARBITER_URL}/api/free-all" >/dev/null 2>&1 || fallback_unload "none"
        stop_direct_strata_if_needed
        MASTER_FREE="/home/clemi/Projekte/LLM/image-video-setup/scripts/free_vram.sh"
        if [ -x "$MASTER_FREE" ]; then
            echo "▶ Rufe tiefes Host-Bereinigungsskript (RAM/Swap/DPM) auf..."
            "$MASTER_FREE"
            exit 0
        fi
        ;;
esac

echo -e "\n✅ Bereinigung abgeschlossen. Aktueller Hardware-Status:"
if [ -x "/home/clemi/Projekte/LLM/scripts/gpu-status.sh" ]; then
    /home/clemi/Projekte/LLM/scripts/gpu-status.sh
elif command -v rocm-smi &>/dev/null; then
    rocm-smi --showmeminfo vram || true
fi
