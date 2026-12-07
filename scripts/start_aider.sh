#!/usr/bin/env bash
set -eo pipefail

# ==============================================================================
# ⚡ Aider Launcher — Standard: qwen3-coder-speed
# ==============================================================================
# Startet Aider mit dem lokalen Ollama-Backend und bindet qwen3-coder-speed
# als Standard-Modell ein (Nachfolger des ausgemusterten qwen3.8-35b-distill).
# ==============================================================================

export PATH="${HOME}/.local/bin:${HOME}/.opencode/bin:${PATH}"
export OLLAMA_API_BASE="${OLLAMA_API_BASE:-http://127.0.0.1:11434}"

# Standard-Modell: qwen3-coder-speed (installiert; Distill-Modell gibt es nicht mehr).
# Alternative für harte Code-Chirurgie: strata/qwen4-35b-a3b via
#   OPENAI_API_BASE=http://127.0.0.1:8080/v1 aider --model openai/qwen4-35b-a3b
DEFAULT_MODEL="ollama/qwen3-coder-speed"

# Falls das erste Argument ein Flag ist oder leer, nutze DEFAULT_MODEL:
if [ -z "$1" ] || [[ "$1" == -* ]]; then
    MODEL="${DEFAULT_MODEL}"
    ARGS=("$@")
else
    # Falls der Nutzer ein anderes Modell explizit angibt:
    MODEL="$1"
    shift
    ARGS=("$@")
fi

echo "======================================================================"
echo "⚡ Aider CLI — Lokales Pair-Programming"
echo "======================================================================"
echo "  Modell:   ${MODEL}"
echo "  Backend:  ${OLLAMA_API_BASE}"
echo "======================================================================"

exec aider --model "${MODEL}" "${ARGS[@]}"
