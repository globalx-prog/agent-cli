# 🤖 Lokales Multi-Agent-Ökosystem & CLI-Setup (AMD Radeon PRO W7800 48 GB)

> **Hardware:** AMD Radeon PRO W7800 (48 GB GDDR6 VRAM, 384-Bit Bus, netto **44,98 GiB**) | 16 Kerne | **64 GB RAM** | Ubuntu Linux (ROCm 6.4 nativ)  
> **Netzwerk & Schutz:** Tailscale VPN (`100.x.y.z`), Cloudflare Zero Trust (`openwebui.deine-domain.de`), Loopback (`127.0.0.1`)  
> **Kern-Runtimes:** OpenCode CLI (Coding-Agent & Subagents), Goose CLI (Orchestrator & Recipes), Ollama (Port 11434), Strata-Proxy (Port 8080, on-demand) & `llama-speedup` (Port 5002 Speculative Decoding)  
> **Ziel:** Vollständige lokale Replizierung moderner Agentic CLIs (wie Google Antigravity) mit 100 % Datenschutz, Zero-Data-Egress und nativer GPU-Beschleunigung.

---

## 🏛️ System- & Service-Architektur

```text
                                [ CLIENT-ZUGRIFF ]
                                         │
                    ┌────────────────────┴────────────────────┐
                    ▼                                         ▼
          Cloudflare Zero Trust                       Tailscale WireGuard
       (openwebui.deine-domain.de)                   (100.x.y.z Mesh)
                    │                                         │
           (Nur WebUI Ingress)                        (Remote CLI & SSH)
                    │                                         │
  ══════════════════╪═════════════════════════════════════════╪══════════════════════
                    │                                         │
                    ▼                                         ▼
           Open WebUI (Port 3000)                   OpenCode / Goose CLI
                    │                                         │
                    │                    ┌────────────────────┼────────────────────┐
                    │                    ▼                    ▼                    ▼
                     │               📐 Planner           💻 Coder             🧪 Tester
                     │             (Flash-Next 125B,     (inkling-2-mini     (qwen3-coder-speed
                     │              131k, read-only)      SQv2-20, 131k)      74 t/s + Playwright)
                     │                    │                    │                    │
                     │                    └──────────────┬─────┴────────────────────┘
                     ▼                                   ▼
         ┌────────────────────────────────────────────────────────────────────────┐
         │            Lokale Inferenz-Ebene (W7800 - 44,98 GiB VRAM)              │
         │   • Ollama Server (Port 11434 / Flash Attention / q8_0 KV-Cache)       │
          │   • Strata-Proxy (Port 8080 / on-demand: qwen4 · inkling · Flash-Next) │
         │   • llama-speedup (Port 5002 / Speculative Decoding +78 % Speedup)     │
         │   • SearXNG Private Search (Port 8081 / Docker ai-network)             │
         └────────────────────────────────────────────────────────────────────────┘
```

---

## 📁 4-Säulen-Verzeichnisstruktur (NAS-Standard)

```text
agent-cli/
├── README.md                            # Dieses Dokument (Übersicht & Schnellstart)
│
├── configs/                             # 1. Konfigurationen & Agentenprofile
│   ├── opencode.json                    # OpenCode Master-Config (Ollama + llama-speedup Port 5002 + Auto-Memory)
│   ├── MEMORY.md                        # Menschenlesbares Langzeit-Gedächtnis (wird automatisch geladen)
│   ├── agent_memory.db                  # Lokale SQLite-Gedächtnis-Datenbank (0 MB VRAM)
│   ├── goose-config.yaml                # Goose Orchestrator-Config (Recipes, 32k Context)
│   ├── mcp-servers.json                 # Standardisierte MCP-Server-Definitionen
│   ├── tailscale-remote.env             # Remote-CLI & Endpunkt-Definitionen für Tailscale
│   └── agents/                          # Spezialisierte Subagenten-Definitionen
│       ├── planner.md                   # Deep Architecture & Planer (erbt Modus-Modell; Multi: strata/qwen3.8-flash-next, read-only)
│       ├── coder.md                     # High-Precision Implementation (erbt Modus-Modell; Multi: strata/inkling-2-mini)
│       ├── reviewer.md                  # Security- & Quality-Auditor (erbt Modus-Modell; Multi: llama3.3-70b-abliterated-speculative, read-only)
│       └── tester.md                    # QA & Playwright-Browser-Tester (erbt Modus-Modell; Multi: ollama/qwen3-coder-speed + MCP)
│
├── docs/                                # 2. Dokumentation & Architektur-Leitfäden
│   ├── 01_ARCHITEKTUR_UND_TOOL_INTERAKTION.md # Detaillierte Mermaid-Diagramme & Tool-Interaktion
│   ├── 02_HARDWARE_UND_VRAM_STRATEGIE_W7800.md # Reale Benchmarks, 128k Speed, 125B Strata & Thermik
│   ├── 03_VERGLEICH_ANTIGRAVITY_VS_LOCAL_STACK.md # Feature-Matrix: Sind alle Antigravity-Funktionen da?
│   ├── 04_NETZWERK_TAILSCALE_CLOUDFLARE_DATENSCHUTZ.md # Zero-Egress, Tailscale Mesh vs. Cloudflare
│   ├── 05_WORKTREE_UND_MULTI_AGENTEN_WORKFLOW.md # Git Worktree Isolierung für parallele Agenten
│   ├── 06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md # Kontext-Strategie (32k-262k), Multi-Model-Ablauf, Systemgrenzen
│   ├── 08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md # Copy-Paste-Katalog, Modi-Matrix, Multi-Model-Pipeline, Websuche, Sidecars & Autostart
│   ├── 09_TAEGLICHER_PRAXIS_GUIDE_UND_TOOL_KOMBINATIONEN.md # Täglicher Workflow-Guide & beste Tool-Kombinationen
│   ├── 10_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md # Lokales Dual-Gedächtnis (MEMORY.md + MCP) & Default-Profile
│   ├── 11_SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md # Grafische System-Landkarte aller umgesetzten & möglichen Tools
│   ├── 12_GESAMTDOKU_SETUP_VON_SCRATCH.md   # Masterplan für kompletten Neuaufbau (Phase 0 bis 7)
│   └── 13_KOMPAKT_SPICKZETTEL_USE_CASES_UND_LAPTOP_REMOTE.md # Kompakt-Spickzettel, Laptop-/Handy-Remote & 10 Use-Cases
│
├── scripts/                             # 3. Tägliche Betriebs-Skripte
│   ├── start_agent_session.sh           # Interaktiver Launcher (6 Single-Model Modi, 7 Multi-Model, t/s/g, GPU & VRAM)
│   ├── sidecar_manager.sh               # Zentraler Sidecar-Manager (alle 8 Sidecars einzeln/kombiniert on/off/toggle)
│   ├── live_mermaid_sidecar.py          # Dark-Mode Web-Sidecar (Port 4097) mit Smart-Sync ohne Scroll-Reset
│   ├── sync_to_nextcloud.sh             # Kopiert Dokus & Laptop-Remote-Kit nach ~/Nextcloud/LLM-Remote-Kit/
│   ├── memory.sh                        # CLI-Steuerung für das lokale Langzeit-Gedächtnis (list/add/search/delete)
│   ├── mcp_memory_bridge.py             # JSON-RPC 2.0 MCP-Server für lokales SQLite + MEMORY.md Gedächtnis
│   ├── multimodel_project_workflow.sh   # Großprojekt-Workflow (125B Planer -> Inkling-Bau -> Speed-Test -> 70B Audit)
│   ├── remote_agent.sh                  # Remote-Launcher für Laptop (SSH/Tmux) & Handy (Web-UI Port 4096)
│   ├── autostart_remote_service.sh      # Prüft Boot-Autostart & aktiviert systemd-Service für Port 4096
│   ├── suche.sh                         # Direkte SearXNG-Schnellsuche fürs Linux-Terminal
│   ├── fix_ollama_tool_templates.sh     # Patcht Qwen3 Tool-Template & setzt die Max-Kontexte (262k / 131k / 40k)
│   ├── setup_worktrees.sh               # Sichere Initialisierung isolierter Git-Worktrees
│   ├── status.sh                        # Status-Dashboard (W7800 Thermik, Ports 11434/8080/5002/8081)
│   ├── free_agent_vram.sh               # Gezielter VRAM-Flush (--for-ollama / --for-strata / --for-speedup / --all)
│   ├── start_aider.sh                   # Aider-Launcher (Pair-Programming, Standard: ollama/qwen3-coder-speed)
│   └── mcp_searxng_bridge.py            # JSON-RPC 2.0 konformer MCP-Server für SearXNG (Port 8081)
│
├── setup/                               # 4. Nummerierte Installations-Skripte
│   ├── 01-install-cli-tools.sh          # Installation von OpenCode CLI & Goose
│   ├── 02-install-mcp-playwright.sh     # Installation von Playwright MCP & Chromium
│   ├── 03-link-agent-configs.sh         # Automatische Verlinkung nach ~/.config/opencode
│   └── 04-verify-amd-rocm-inference.sh  # Hardware-, ROCm- & MCP-Protokoll-Selbsttest
│
└── projects/                            # Isolierte Git-Arbeitsbereiche (via setup_worktrees.sh)
    ├── main/                            # Branch: main (Sauberes Basis-Repo)
    └── worktrees/
        ├── coding/                      # Branch: agent/coding (Coder Subagent)
        ├── testing/                     # Branch: agent/testing (Tester Subagent)
        └── review/                      # Branch: agent/review (Reviewer Subagent)
```

---

## ⚡ Schnellstart & Tägliche Befehle

### 1. Einmalige Installation & Verlinkung:
```bash
cd /home/clemi/Projekte/LLM/agent-cli
./setup/01-install-cli-tools.sh
./setup/02-install-mcp-playwright.sh
./setup/03-link-agent-configs.sh
./scripts/setup_worktrees.sh
```

### 2. System-, VRAM- & MCP-Selbsttest ausführen:
```bash
./setup/04-verify-amd-rocm-inference.sh
./scripts/status.sh
```

### 3. Agenten-Session im gewünschten Modus starten (1 Modell pro Modus = 0x Entladen):
```bash
./scripts/start_agent_session.sh
```
*Die 6 Single-Model-Modi im Startmenü (alle Subagenten `@planner`, `@coder`, `@tester`, `@reviewer` erben automatisch das Modus-Modell – dadurch 0,0s Wechselzeit ohne VRAM-Reload!):*

| Taste | Modus-Name | Modell-Zuweisung | Backend | Speed & VRAM* | Max-Default-Kontext |
| :---: | :--- | :--- | :---: | :---: | :---: |
| **`1`** | **👑 Qwen4 Allround (Strata Daily)** | `strata/qwen4-35b-a3b` *(Balanced + PLE Q8_0, multimodal)* | Strata-Proxy `8080` | **91,9 t/s** (`~27,4 GB`) | **`131k` (`131.072`)** |
| **`2`** | **🔁 Repo-Fix (Strata Looped MoE)** | `strata/inkling-2-mini` *(SQv2-20 Looped MoE + Vision)* | Strata-Proxy `8080` | **44,5 t/s** (`~22,2 GB`, Experts `14,66 GB`) | **`131k` (`131.072`)** |
| **`3`** | **🚀 Parallel Speed** | `ollama/qwen3-coder-speed` *(Q4_K_M MoE, 0x Entladen)* | Ollama `11434` | **74,6 t/s** (`23,6 GB @ 64k`) | **`65.536`** *(nativ `262.144`)* |
| **`4`** | **🎯 Lightweight Coder** | `ollama/qwen3_coder14b_16K` *(Q5_K_M, 0x Entladen)* | Ollama `11434` | **26,2 t/s** (`~10 GB`) | **`40.960`** |
| **`5`** | **🧨 Strata Basis Flash (Hard Mode)** | `strata/qwen3.8-flash-next` *(125B IQ4_XS, ≡ Alias `strata/strata`)* | Strata-Proxy `8080` | **54,0 t/s** (`~40 GB`) | **`131k` (`131.072`)** |
| **`6`** | **🔓 Unzensiert / Security** | `llama-speedup/llama3.3-70b-abliterated-speculative` | Port `5002` | **16,7 t/s** (`41,6 GB`) | **`32k` (`32.768`)** |
| **`7`** | **🏆 Multi-Model Großprojekt-Workflow** | `@planner`=Flash-Next(131k), Hauptagent=`qwen4-35b-a3b`(131k), `@coder`=`inkling-2-mini`(131k), `@tester`=`qwen3-coder-speed`(64k), `@reviewer`=70B(32k) | Hybrid | **14,2–91,9 t/s** *(Spezialisten)* | **`32k–131k`** |
| **`t`** | **🖥️ Tmux Split-Studio** | Startet den aktiven Modus links + Sidecar 1 (GPU) & Sidecar 2 (Git) rechts | - | - | - |
| **`s`** | **🎛️ Sidecar-Manager (1–8)** | Öffnet [`scripts/sidecar_manager.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh) (alle 8 Sidecars einzeln `on`/`off`/`toggle`) | - | - | - |
| **`g`** | **🪿 Goose CLI** | Startet eine interaktive Goose-Orchestrator-Session | Ollama `11434` | - | `32k` |
| **`9`** | **🔥/❄️ GPU Power-Profil** | Schaltet zwischen `230W Performance (65% Lüfter)` und `200W Daily Silent` um | - | - | - |
| **`0`** | **🧹 VRAM-Flush** | Entlädt sofort alle Modelle (Ollama + Strata-Proxy + Port 5002 + ComfyUI + Swap) | - | - | - |

\* Gemessene Werte aus [`vergleichsmatrix_portfolio_2026.csv`](file:///home/clemi/Projekte/LLM/llm-optimierungen/docs/vergleichsmatrix_portfolio_2026.csv) und [`MODELLWAHL.md`](file:///home/clemi/Projekte/LLM/MODELLWAHL.md). **Strata-Modelle (Modi 1, 2, 5) laufen über den On-Demand-Proxy** `strata-ondemand-proxy.py` (`systemd-user strata-proxy.service`, Port 8080, 30 min Idle Auto-Unload); das Ollama-Portfolio (Modi 3–4) umfasst `qwen3-coder-speed`, `qwen3_coder14b_16K`, `llama3.3-70b-abliterated-speed`, `qwen2.5vl:7b` & `bge-m3`.

---

## ⚙️ Was macht `start_agent_session.sh` im Hintergrund? (Alle Funktionen im Detail)

Beim Aufruf von [`./scripts/start_agent_session.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh) laufen vor dem Menü automatisch **5 Sicherheits- & Pre-Flight-Funktionen** ab:

1. **`PATH`-Initialisierung:** Bindet `~/.opencode/bin` und `~/.local/bin` automatisch ein, damit OpenCode & Goose ohne Snap-Konflikte gefunden werden.
2. **Pre-Flight-Portcheck:** Prüft live per `curl`, ob **Ollama (`11434`)**, **Strata-Proxy (`8080`)**, **`llama-speedup` (`5002`)** und **SearXNG (`8081`)** antworten, und meldet Standby-Server (Strata-Proxy & Speedup starten bei Bedarf automatisch).
3. **Symlink-Selbstheilung:** Prüft, ob `~/.config/opencode/opencode.json` verlinkt ist – falls nicht, führt es automatisch [`setup/03-link-agent-configs.sh`](file:///home/clemi/Projekte/LLM/agent-cli/setup/03-link-agent-configs.sh) aus.
4. **Auto-Template- & Kontext-Patch `v4`:** Prüft die Marker-Datei `/tmp/.qwen3_tool_template_patched_v4` und führt bei Bedarf einmalig [`scripts/fix_ollama_tool_templates.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/fix_ollama_tool_templates.sh) aus (repariert Multi-Turn JSON-Tool-Calls und setzt die maximierten Kontexte `262k` / `131k` / `40k`).
5. **Interne Funktion `set_single_model_mode(target_model)` (bei Auswahl `1`–`6`):**
   - Setzt etwaige Multi-Model-Einträge in `configs/agents/*.md` via `multimodel_project_workflow.sh reset` zurück.
   - Räumt die jeweils anderen Backend-Ports frei (`--for-ollama` bei den Ollama-Modi `3`–`4`, `--for-strata` bei den Strata-Modi `1`, `2` & `5`, `--for-speedup` bei Modus `6`).
   - Schreibt das gewählte Modell gleichzeitig in `"model"` **und** `"small_model"` der [`configs/opencode.json`](file:///home/clemi/Projekte/LLM/agent-cli/configs/opencode.json), sodass während der gesamten Session **0x entladen** werden muss!
