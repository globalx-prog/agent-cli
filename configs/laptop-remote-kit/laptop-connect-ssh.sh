#!/usr/bin/env bash
set -eo pipefail
CLEMI_HOST="${CLEMI_TAILSCALE_IP:-__TAILSCALE_IP__}"
echo "🔗 Verbinde über Tailscale mit Multi-Agent-Studio auf ${CLEMI_HOST}..."
exec ssh -t "clemi@${CLEMI_HOST}" "/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh tmux"
