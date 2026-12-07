# 🗺️ Grafische System-Landkarte & Tool-Matrix (`clemi-pc` KI-Ökosystem)

> **Hardware-Basis:** AMD Radeon PRO W7800 (48 GB GDDR6 VRAM, gemessen 44,98 GiB, Sicherheitsgrenze $\le$ 41 GiB) | 16 Kerne | 64 GB RAM | ~36,7 GB NVMe-Swap | Ubuntu Linux (ROCm 6.4 nativ)  
> **Zweck dieses Dokuments:** Zentrale, grafische Gesamtübersicht über **alle bereits live umgesetzten Tools (`🟢 LIVE`)**, **installierten On-Demand-Module (`📦 BEREIT`)** und **möglichen zukünftigen Erweiterungen (`🔮 MÖGLICH`)** im gesamten `/home/clemi/Projekte/LLM`-Ökosystem.

---

## 🏛️ 1. Grafische Gesamt-Architektur (Alle Schichten im Zusammenspiel)

```mermaid
flowchart TD
    subgraph CLIENTS["📱 1. ENDGERÄTE & ZUGRIFFS-KANÄLE"]
        PC["🖥️ Haupt-PC (clemi-pc)<br/>Terminal + VS Code Hybrid"]
        LAPTOP["💻 Remote-Laptop<br/>SSH Tmux / Remote-IDE"]
        PHONE["📱 Android Smartphone<br/>Web-App :4096 & Termius SSH"]
        WEB_EXT["🌍 Browser weltweit<br/>openwebui.deine-domain.de"]
    end

    subgraph NET["🛡️ 2. ZERO-EGRESS NETZWERK & SICHERHEIT"]
        TS["🔒 Tailscale WireGuard Mesh<br/>(100.x.y.z | SSH Port 22 | Web :4096/:4097/:8090)"]
        CF["☁️ Cloudflare Zero Trust Tunnel<br/>(Nur Port 3000 Open WebUI | 0 offene Router-Ports)"]
    end

    subgraph CORE["🤖 3. AGENTEN-, ORCHESTRIERUNGS- & CHAT-SCHICHT"]
        OC["⚡ OpenCode CLI & Web-Server<br/>(7 Single-Model-Modi + Modus 8 Multi-Model)"]
        SUBS["🎭 4 Spezialisierte Subagenten<br/>@planner | @coder | @tester | @reviewer"]
        GOOSE["🪿 Goose CLI Orchestrator<br/>(Autonome Recipes & Batch-Jobs)"]
        OWUI["💬 Open WebUI (Port 3000)<br/>(Browser-Chat, RAG & Voice-Call)"]
    end

    subgraph TOOLS["🧰 4. GEDÄCHTNIS, MCP-TOOLS, WORKTREES & SIDECARS (0 MB VRAM)"]
        MEM["🧠 Lokales Dual-Gedächtnis<br/>(MEMORY.md Auto-Load + SQLite MCP)"]
        SEARX["🔍 SearXNG MCP Bridge<br/>(Anonyme Websuche Port 8081)"]
        PW["🌐 Playwright MCP<br/>(Headless/Headed Chromium Browser)"]
        WT["🌳 Git Worktree Isolation<br/>(worktrees/coding | testing | review)"]
        SC["🎛️ 8 Live-Sidecars (sidecar_manager.sh)<br/>1:GPU | 2:Git | 3:Pytest | 4:Logs | 5:Browser | 6:Plan | 7:Mermaid(:4097) | 8:App(:8090)"]
    end

    subgraph INFER["🔥 5. W7800 GPU- & CPU-INFERENZ-ENGINES"]
        OLLAMA["🦙 Ollama Server (Port 11434 | ROCm 6.4 | Neben-Portfolio)<br/>• Modus 3: qwen3-coder-speed Q4_K_M (64k konfig./262k nativ, 65,9 t/s)<br/>• Modus 4: qwen3_coder14b_16K Q5_K_M (40,9k nativ, ~30,6 t/s)<br/>• qwen2.5vl:7b Vision/OCR (32k) · bge-m3 Embeddings<br/>• llama3.3-70b-abliterated-speed IQ4_XS (32k)"]
        STRATA["🔥 Strata On-Demand-Proxy (Port 8080 | systemd strata-proxy, 30m Idle-Unload)<br/>• Modus 1: strata/qwen4-35b-a3b (131k, Multimodal, Daily Driver)<br/>• Modus 2: strata/inkling-2-mini (SQv2-20 Looped MoE + Vision, 131k)<br/>• Modus 5: strata/qwen3.8-flash-next 125B IQ4_XS (131k, 54,0 t/s) ≡ Alias strata/strata"]
        SPEEDUP["🚀 llama-speedup (Port 5002 | Speculative Decoding)<br/>• Modus 6: Llama 3.3 70B Abliterated + 1B Draft (32k, 16,7 t/s, +78%)"]
        COMFY["🎨 ComfyUI Studio (Port 8188 | ROCm)<br/>• Flux.1 / SDXL / Wan2.1 Video (On-Demand)"]
        VOICE["🎙️ Voice-Stack (CPU INT8 = 0 MB VRAM)<br/>• Faster-Whisper Large-v3-Turbo (Port 8000)<br/>• Piper TTS Thorsten (Port 10200) + Wayland-Diktat"]
    end

    PC --> OC
    LAPTOP --> TS
    PHONE --> TS
    WEB_EXT --> CF
    TS --> OC
    CF --> OWUI

    OC --> SUBS
    OC --> TOOLS
    GOOSE --> TOOLS
    SUBS --> WT

    OC --> OLLAMA
    OC --> SPEEDUP
    OC --> STRATA
    GOOSE --> OLLAMA
    OWUI --> OLLAMA
    OWUI --> VOICE
```

---

## 🔄 2. Visuelle Funktions-Landkarte (Mindmap aller Module)

```mermaid
flowchart LR
    ROOT(("🧠 LLM-Ökosystem<br/>clemi-pc (W7800 48GB)"))

    ROOT --> A["🤖 Agentic Coding<br/>(agent-cli)"]
    ROOT --> B["⚙️ LLM-Tuning & Speedup<br/>(llm-optimierungen)"]
    ROOT --> C["🌐 Web & Remote-Zugriff<br/>(ollama-zugriff)"]
    ROOT --> D["🎨 Bild, Video & Voice<br/>(image-video / spracheingabe)"]

    A --> A1["🟢 7 Single-Model-Modi (0s Wechsel)"]
    A --> A2["🟢 Modus 8: Multi-Model-Profi"]
    A --> A3["🟢 Lokales Gedächtnis (/merke & MEMORY.md)"]
    A --> A4["🟢 8 schaltbare Sidecars (sidecar_manager.sh)"]
    A --> A5["🟢 3 Git-Worktrees (coding/testing/review)"]
    A --> A6["🟢 MCP: SearXNG + Playwright + Memory"]

    B --> B1["🟢 Speculative Decoding (+78% auf 16,7 t/s)"]
    B --> B2["🟢 Maximierte Kontexte (262k / 131k / 96k / 32k)"]
    B --> B3["🟢 W7800 Lüfter- & Watt-Profile (200W / 230W)"]
    B --> B4["🟢 OOM-Schutz (56G Limit + 36G Swap + clearswap)"]
    B --> B5["🟢 Globale Pre-Commit & Secret-Scan Git-Hooks"]

    C --> C1["🟢 Open WebUI (Port 3000 + Cloudflare Tunnel)"]
    C --> C2["🟢 SearXNG Private Search (Port 8081)"]
    C --> C3["🟢 Tailscale SSH + Handy Web-App (Port 4096)"]
    C --> C4["🟢 Systemd Autostart (opencode-web & sshd)"]

    D --> D1["🟢 ComfyUI Studio (Flux, SDXL, Video Port 8188)"]
    D --> D2["📦 Whisper-STT CPU (Port 8000, 0 MB VRAM)"]
    D --> D3["📦 Piper-TTS (Port 10200) & Wayland Hotkey-Diktat"]
```

---

## 📊 3. Komplette Status-Matrix: Umgesetzte vs. Vorbereitete vs. Mögliche Funktionen

> **Legende:**  
> * 🟢 **LIVE & UMGESETZT:** Komplett installiert, konfiguriert, getestet und sofort einsatzbereit.  
> * 📦 **VORBEREITET (ON-DEMAND):** Skripte/Docker-Compose liegen fertig im Repo, wird nur bei Bedarf gestartet (verbraucht im Standby 0 Ressourcen).  
> * 🔮 **MÖGLICH (AUSBAU-OPTION):** Noch nicht installiert – sinnvolle zukünftige Erweiterung mit direktem Mehrwert.
> * 🔴 **DEFEKT / BLOCKIERT:** Im Startmenü vorhanden, aber aktuell nicht nutzbar – die Tabelle nennt den konkreten Fehler.

---

### Säule A: Agenten, Modi & Workflows ([`agent-cli/`](file:///home/clemi/Projekte/LLM/agent-cli/README.md))

| Tool / Funktion | Status | Kurzbeschreibung & Leistung | Startbefehl / Ort |
| :--- | :---: | :--- | :--- |
| **Modus 1: Qwen4 Allround (`131k`)** | 🟢 **LIVE** | `strata/qwen4-35b-a3b` (Balanced `qwen4exp_q4_lite`, Multimodal, ~42 GB), `131.072` Kontext – **Daily Driver / Hauptagent** | `./scripts/start_agent_session.sh` -> `1` |
| **Modus 2: Inkling Repo-Fix (`131k`)** | 🟢 **LIVE** | `strata/inkling-2-mini` (SQv2-20 Looped MoE + Vision, 20 GB, `--vram-experts-gb 14,66`), SWE-Verified 79,2 % | `./scripts/start_agent_session.sh` -> `2` |
| **Modus 3: Parallel Speed (`64k`)** | 🟢 **LIVE** | `ollama/qwen3-coder-speed` (`Q4_K_M`), **65,9 t/s @ 64k** (23,6 GB), `65.536` konfig. / `262.144` nativ – parallel zu ComfyUI | `./scripts/start_agent_session.sh` -> `3` |
| **Modus 4: Lightweight Coder (`40k`)** | 🟢 **LIVE** | `ollama/qwen3_coder14b_16K` (`Q5_K_M`, 14,8B, ~10 GB), ~30,6 t/s, `40.960` nativ – minimale Latenz | `./scripts/start_agent_session.sh` -> `4` |
| **Modus 5: Strata Basis Flash (`131k`)** | 🟢 **LIVE** | `strata/qwen3.8-flash-next` (`IQ4_XS` 125B, ~88 GB), **57,0 t/s** (1847 t/s Prefill); ≡ Alias `strata/strata` | `./scripts/start_agent_session.sh` -> `5` |
| **Modus 6: 70B Speculative (`32k`)** | 🟢 **LIVE** | `llama-speedup/llama3.3-70b-abliterated-speculative` (Port 5002), **16,7 t/s** (+78 % gemessen), Security/Red-Team | `./scripts/start_agent_session.sh` -> `6` |
| **Modus 7: Multi-Model-Profi** | 🟢 **LIVE** | `build`=`strata/qwen4-35b-a3b`, `plan`/`planner`=`strata/qwen3.8-flash-next`, `explore`/`tester`=`ollama/qwen3-coder-speed`, `coder`=`strata/inkling-2-mini`, `reviewer`/`security`=`llama3.3-70b-abliterated-speculative` | `./scripts/multimodel_project_workflow.sh` |
| **Vollautomatische 4-Stufen-Pipeline** | 🟢 **LIVE** | Führt Plan (`strata/qwen3.8-flash-next`) -> Multi-File-Bau (`strata/inkling-2-mini`) -> Test (`ollama/qwen3-coder-speed`) -> Audit (`llama3.3-70b-abliterated-speculative`) in Reihe aus | `./scripts/multimodel_project_workflow.sh pipeline "..."` |
| **Isolierte Git-Worktrees** | 🟢 **LIVE** | Getrennte Ordner `coding/`, `testing/`, `review/` gegen Datei-Konflikte | `./agent-cli/scripts/setup_worktrees.sh` |
| **Goose CLI Orchestrator** | 🟢 **LIVE** | Zweite Agenten-Runtime für automatisierte Recipes (`goose-config.yaml`) | `./scripts/start_agent_session.sh` -> `g` |
| **Planer-Profil umschalten (`enable`)** | 🟢 **LIVE** | Setzt `plan`/`@planner` auf ein beliebiges Planungsmodell (Standard `strata/qwen3.8-flash-next`, Alias `strata/strata`); `reset` stellt den Single-Model-Zustand wieder her | `./scripts/multimodel_project_workflow.sh enable [planner-modell]` / `reset` |

> ℹ️ **GB = GGUF-Gewichtsgröße auf der SSD** (gemessen: qwen4 42 GB, inkling 20 GB, flash-next 88 GB über 3 Shards); die reale VRAM-Belegung regelt der Strata-Proxy über `--resident-budget-gib 43`, `--kv int8`, `--kv-resident 32768` und `--vram-reserve-mib 1536`.

> ℹ️ **Portfolio-Stand 2026-12-07:** Ollama ist das **Neben-Portfolio** (`qwen3-coder-speed`, `qwen3_coder14b_16K`, `llama3.3-70b-abliterated-speed`, `qwen2.5vl:7b`, `bge-m3`). Die Daily-/Looped-/Flash-Rollen laufen als native Strata-Gewichte über den On-Demand-Proxy `:8080`. Ausgemustert: `qwen3.8-27b-daily`, `qwen3.8-35b-distill`, `inkling-2-mini-fast`, `caveling-2-mini-fast`, `qwen3-coder-quality`, `gemma4-31b-daily`, `mistral-large-123b`, `next80b-*`. Nachinstallieren bei Bedarf mit [`llm-optimierungen/scripts/portfolio-setup.sh`](file:///home/clemi/Projekte/LLM/llm-optimierungen/scripts/portfolio-setup.sh) (nur die 3 aktiven Modelfiles) bzw. `model-download-setup.sh`.

---

### Säule B: Lokales Gedächtnis & MCP-Werkzeuge (`0 MB VRAM`)

| Tool / Funktion | Status | Kurzbeschreibung & Nutzen | Befehl im Chat / Terminal |
| :--- | :---: | :--- | :--- |
| **Passives Auto-Gedächtnis (`MEMORY.md`)** | 🟢 **LIVE** | Lädt die 10 Goldenen Systemregeln automatisch bei jedem OpenCode-Start | Automatisch via [`configs/opencode.json`](file:///home/clemi/Projekte/LLM/agent-cli/configs/opencode.json) |
| **Aktives MCP-Gedächtnis (`local-memory`)** | 🟢 **LIVE** | Speichert & durchsucht Fakten persistent in SQLite (`agent_memory.db`) + Markdown | Chat: `/merke ...` & `/erinnere ...`<br/>CLI: [`./scripts/memory.sh`](file:///home/clemi/Projekte/LLM/scripts/memory.sh) |
| **Private Websuche (`local-searxng` MCP)** | 🟢 **LIVE** | Anonyme Echtzeit-Websuche über deinen lokalen SearXNG-Container (`Port 8081`) | Chat: `/suche ...`<br/>CLI: [`./scripts/suche.sh "..."`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/suche.sh) |
| **Browser-Automation (`playwright` MCP)** | 🟢 **LIVE** | Steuert echtes Chromium zum Prüfen von Web-UIs, DOM & Formularen | Chat: `/webtest http://...` |
| **CPU-Vektor-RAG / Dokumenten-Index** | 🔮 **MÖGLICH** | Lokale PDF-/Buch-Suche über `fastembed` (CPU) + SQLite-Vec ohne GPU-Reload | *Bei Bedarf als MCP-Modul ergänzbar* |
| **Datenbank-MCP (`sqlite` / `postgres`)** | 🔮 **MÖGLICH** | Direkter Read/Write-SQL-Zugriff für Agenten auf externe Projekt-Datenbanken | *Bei Bedarf in `opencode.json` aktivierbar* |

---

### Säule C: Die 8 Begleit-Sidecars ([`scripts/sidecar_manager.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh))

Alle 8 Sidecars sind **🟢 LIVE** implementiert und lassen sich einzeln mit `./scripts/sidecar_manager.sh <1..8> {on|off|toggle}` schalten:

```text
+---------------------------------------------------------------------------------------------------+
| 🎛️ SIDECAR-COCKPIT (Steuerung via ./scripts/sidecar_manager.sh oder Taste 's' im Startmenü)       |
+-------------------+-----------------------------------+-------------------------------------------+
| 1) 🌡️ gpu         | W7800 VRAM, Hotspot & Watt        | Tmux-Pane (@SC1_GPU)   | 0 MB VRAM        |
| 2) 🌳 git         | Live Git-Diff & Worktree-Radar    | Tmux-Pane (@SC2_GIT)   | 0 MB VRAM        |
| 3) 🧪 test        | Kontinuierlicher TDD-Pytest-Lauf  | Tmux-Pane (@SC3_TEST)  | 0 MB VRAM        |
| 4) 🚀 speed       | Token/s & Speculative-Logs (5002) | Tmux-Pane (@SC4_SPEED) | 0 MB VRAM        |
| 5) 🌐 browser     | Sichtbares Chromium-Fenster       | Headed-Toggle in JSON  | ~150 MB RAM      |
| 6) 📋 plan        | Live PLAN.md Checklisten-Tracker  | Tmux-Pane (@SC6_PLAN)  | 0 MB VRAM        |
| 7) 📊 docs        | Live Mermaid.js & MEMORY.md Web   | Port 4097 (Dark-Mode)  | 0 MB VRAM        |
| 8) 🔬 app         | Live Coding-Worktree Web-Preview  | Port 8090 (HTTP)       | 0 MB VRAM        |
+-------------------+-----------------------------------+-------------------------------------------+
```

---

### Säule D: Hardware-Tuning, Sicherheit & Multimedia ([`llm-optimierungen/`](file:///home/clemi/Projekte/LLM/llm-optimierungen/README.md), [`image-video-setup/`](file:///home/clemi/Projekte/LLM/image-video-setup/README.md))

| Tool / Funktion | Status | Kurzbeschreibung & Nutzen | Startbefehl / Skript |
| :--- | :---: | :--- | :--- |
| **W7800 230W Performance-Boost** | 🟢 **LIVE** | Hebt Power-Limit auf 230W + Lüfter auf 65% (**-24 °C GPU-Hotspot!**) | [`./scripts/set-gpu-mode-performance.sh`](file:///home/clemi/Projekte/LLM/scripts/set-gpu-mode-performance.sh) |
| **W7800 200W Daily-Silent-Modus** | 🟢 **LIVE** | Flüsterleiser Alltagsbetrieb mit automatischer Lüfterkurve | [`./scripts/set-gpu-mode-daily.sh`](file:///home/clemi/Projekte/LLM/scripts/set-gpu-mode-daily.sh) |
| **Gezielter VRAM-Flush** | 🟢 **LIVE** | Entlädt wahlweise nur Ollama, nur Port 5002 oder alle GPU-Prozesse | [`./agent-cli/scripts/free_agent_vram.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh) |
| **ROCm-sicheres Swap-Management** | 🟢 **LIVE** | 36 GB NVMe-Swap + `sudo clearswap` ohne ROCm-Speicher-Deadlock | `sudo clearswap` |
| **Globale Git-Sicherheits-Hooks** | 🟢 **LIVE** | Blockiert GGUF/Großdateien (>2 MB), geleakte Keys & prüft Commit-Format | [`./llm-optimierungen/setup/04-setup-global-hooks.sh`](file:///home/clemi/Projekte/LLM/llm-optimierungen/setup/04-setup-global-hooks.sh) |
| **Remote-Zugriff (Handy & Laptop)** | 🟢 **LIVE** | Persistenter SSH-Server (`Port 22`) + OpenCode Web-App (`Port 4096`) via Tailscale | [`./agent-cli/scripts/remote_agent.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh) |
| **ComfyUI Bild- & Video-Studio** | 🟢 **LIVE** | Lokale Bild-/Videogenerierung auf Port `8188` (ROCm nativ) | [`./image-video-setup/scripts/start_comfyui.sh`](file:///home/clemi/Projekte/LLM/image-video-setup/scripts/start_comfyui.sh) |
| **Lokaler Voice-Stack (Whisper + Piper)** | 📦 **BEREIT** | CPU-Spracheingabe (`Port 8000`, **0 MB VRAM**) + Sprachausgabe (`Port 10200`) + Wayland-Diktat | [`llm-optimierungen/spracheingabe-setup/`](file:///home/clemi/Projekte/LLM/llm-optimierungen/spracheingabe-setup/README.md) |

---

## 🔮 4. Roadmap: Welche möglichen Erweiterungen lohnen sich als Nächstes?

Wenn du dein System in Zukunft noch weiter ausbauen möchtest, sind diese **5 Erweiterungen** am besten für deine Architektur geeignet (alle mit **0 MB zusätzlichem GPU-VRAM** machbar!):

```mermaid
flowchart TD
    NEXT["🔮 Mögliche Ausbau-Stufen (0 MB VRAM Belastung)"]
    NEXT --> E1["1. Lokaler Voice-Stack aktivieren<br/>(Whisper CPU Port 8000 + Super+V Diktat in VS Code)"]
    NEXT --> E2["2. Lokales Dokumenten-RAG (PDF/Docs MCP)<br/>(CPU-Embeddings + SQLite-Vec für Handbücher & Bücher)"]
    NEXT --> E3["3. Automatisiertes Nightly-Review / Test-Cron<br/>(Goose Recipe prüft nachts Git-Branches mit 70B Abliterated)"]
    NEXT --> E4["4. GitHub / Gitea Remote-Backup Komplettierung<br/>(Repo agent-cli auf GitHub oder eigenem NAS-Gitea sichern)"]
    NEXT --> E5["5. CrowdSec / Firewall-Härtung<br/>(Intrusion Detection für den Cloudflare-Tunnel)"]
```

| Rang | Mögliche Funktion | Aufwand | Nutzen im Alltag |
| :---: | :--- | :---: | :--- |
| **1** | **🎙️ Voice-Stack live starten (`whisper-stt` + `Super+V`)** | **2 Min.** *(schon fertig im Repo!)* | Lange Architektur-Prompts in VS Code oder Terminal einfach per Mikrofon einsprechen (0 MB VRAM, da CPU INT8). |
| **2** | **📚 Lokales PDF- & Code-Wissensdatenbank-MCP (CPU-RAG)** | ~15 Min. | Eigene Fachbücher, PDFs und API-Spezifikationen lokal indizieren und per `/wissen <Frage>` durchsuchen (auf CPU, ohne Modell-Entladen). |
| **3** | **🌙 Nächtlicher Qualitäts- & Security-Lauf (Goose Cron)** | ~10 Min. | Ein Goose-Recipe lässt nachts um 03:00 Uhr `llama3.3-70b-abliterated-speed` oder `strata/strata` über neue Commits laufen und legt morgens einen Audit-Bericht in Sidecar 7 (`Port 4097`) ab. |
| **4** | **☁️ GitHub / NAS-Git-Sync für `agent-cli`** | **1 Min.** | Sobald das leere Repo `globalx-prog/agent-cli` auf GitHub angelegt ist: `git push -u origin main`. |
| **5** | **🐳 Sandbox-Container für Code-Ausführung (`Docker-Exec MCP`)** | ~15 Min. | Lässt `@tester` riskante oder unbekannte Skripte in einem Wegwerf-Docker-Container statt direkt auf dem Host ausführen. |

---

## 🌐 5. Zentrale Port- & Adress-Übersicht auf `clemi-pc`

| Port | Dienst / Funktion | Lokal (`clemi-pc`) | Tailscale (`Laptop / Handy`) | Öffentlich (`Cloudflare`) |
| :---: | :--- | :--- | :--- | :---: |
| **`11434`** | **Ollama GPU-Server** *(Modi 1–5)* | `http://127.0.0.1:11434` | `http://100.x.y.z:11434` | ❌ Blockiert |
| **`8080`** | **Strata On-Demand-Proxy** *(Modi 1/2/5: `qwen4-35b-a3b`, `inkling-2-mini`, `qwen3.8-flash-next`)* | `http://127.0.0.1:8080` | `http://100.x.y.z:8080` *(bei Bedarf)* | ❌ Blockiert |
| **`5002`** | **llama-speedup** *(Speculative Decoding, Modus 7)* | `http://127.0.0.1:5002` | `http://100.x.y.z:5002` *(bei Bedarf)* | ❌ Blockiert |
| **`4096`** | **OpenCode Web-UI** *(Touch-App für Handy/Browser)* | `http://127.0.0.1:4096` | **`http://100.x.y.z:4096`** | ❌ Blockiert |
| **`4097`** | **Sidecar 7: Live Mermaid, `PLAN.md` & `MEMORY.md`** | `http://127.0.0.1:4097` | **`http://100.x.y.z:4097`** | ❌ Blockiert |
| **`8090`** | **Sidecar 8: Live Worktree App-Preview** | `http://127.0.0.1:8090` | **`http://100.x.y.z:8090`** | ❌ Blockiert |
| **`8081`** | **SearXNG Private Websuche** *(MCP & Browser)* | `http://127.0.0.1:8081` | `http://100.x.y.z:8081` | ❌ Blockiert |
| **`8000`** | **Whisper STT Audio-API** *(CPU, On-Demand)* | `http://127.0.0.1:8000` | Intern (`ai-network`) | ❌ Blockiert |
| **`8188`** | **ComfyUI Studio** *(Bild & Video, On-Demand)* | `http://127.0.0.1:8188` | `http://100.x.y.z:8188` | ❌ Blockiert |
| **`3000`** | **Open WebUI** *(Browser-Chat)* | `http://127.0.0.1:3000` | `http://100.x.y.z:3000` | ✅ `openwebui.deine-domain.de` |
| **`3001`** | **KI-Cockpit (`Homepage`)** *(Zentrale Live-Übersicht & W7800-VRAM)* | `http://127.0.0.1:3001` | `http://100.x.y.z:3001` *(bei Bedarf)* | ❌ Blockiert |
| **`3003`** | **Auto-VRAM-Arbiter** *(1-Klick-VRAM-Schalter & 41-GiB-Kollisionswächter)* | `http://127.0.0.1:3003` | `http://100.x.y.z:3003` *(bei Bedarf)* | ❌ Blockiert |
| **`5001`** | **Dockge Stack-Manager** *(Container steuern & `docker-compose.yml` editieren)* | `http://127.0.0.1:5001` | `http://100.x.y.z:5001` *(bei Bedarf)* | ❌ Blockiert |
| **`5678`** | **n8n Workflow-Studio** *(Visuelle Multi-Modal-Pipelines & Automation)* | `http://127.0.0.1:5678` | `http://100.x.y.z:5678` *(bei Bedarf)* | ❌ Blockiert |
| **`22`** | **OpenSSH Server** *(Terminal, Termius & VS Code Remote)* | `localhost:22` | **`clemi@100.x.y.z:22`** | ❌ Blockiert |

---

## ⚡ 6. Die wichtigsten Befehle auf einen Blick

```bash
# 1. Haupt-Cockpit starten (Modi 1-8, Tmux-Studio, Sidecars, GPU-Power, VRAM-Flush):
/home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh

# 2. Alle 8 Sidecars verwalten (Interaktives Menü oder Direktbefehl):
/home/clemi/Projekte/LLM/scripts/sidecar_manager.sh
/home/clemi/Projekte/LLM/scripts/sidecar_manager.sh status
/home/clemi/Projekte/LLM/scripts/sidecar_manager.sh all-on

# 3. Lokales Langzeit-Gedächtnis verwalten (oder im Chat: /merke & /erinnere):
/home/clemi/Projekte/LLM/scripts/memory.sh list

# 4. Private Websuche direkt im Terminal (oder im Chat: /suche):
/home/clemi/Projekte/LLM/agent-cli/scripts/suche.sh "Suchbegriff"

# 5. Kompletten System-, GPU-, Temperatur- & Port-Status prüfen:
/home/clemi/Projekte/LLM/agent-cli/scripts/status.sh
```

