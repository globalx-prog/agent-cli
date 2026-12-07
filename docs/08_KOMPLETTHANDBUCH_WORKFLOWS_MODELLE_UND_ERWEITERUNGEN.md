# 🏆 Kompletthandbuch: Befehle, Copy-Paste-Vorlagen, Modelle, Multi-Model-Pipeline, Websuche, Sidecars & Autostart

> **System:** `clemi-pc` | AMD Radeon PRO W7800 (48 GB GDDR6 / 44,98 GiB netto) | 64 GB RAM | Tailscale `100.x.y.z`  
> **Zweck:** Zentrales Nachschlagewerk – alle Befehle, Kopiervorlagen, Agenten-Steuerung, Großprojekt-Pipeline, Websuche, Sidecars und Autostart.  
> **Stand:** Dezember 2026 (geführt aus [`scripts/start_agent_session.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh) & [`configs/opencode.json`](file:///home/clemi/Projekte/LLM/agent-cli/configs/opencode.json))  
> **Zahlenquelle für Modell-Tempi/VRAM:** [`vergleichsmatrix_portfolio_2026.csv`](file:///home/clemi/Projekte/LLM/llm-optimierungen/docs/vergleichsmatrix_portfolio_2026.csv)

---

## ⌨️ 1. Spickzettel: Befehle, Shortcuts & Profi-Tipps

### A. In der OpenCode CLI / Web-Oberfläche
| Befehl / Taste | Funktion | Profi-Tipp für den Alltag |
| :--- | :--- | :--- |
| **`/init`** | Analysiert das Projekt und erstellt eine `AGENTS.md` | **Immer als Erstes** in einem neuen Projekt ausführen – spart tausende Kontext-Tokens! |
| **`/compact`** | Komprimiert den bisherigen Chat-Verlauf auf die Kernfakten | Nach jedem abgeschlossenen Teil-Feature tippen, damit das Kontextfenster frisch bleibt. |
| **`/undo`** / **`/redo`** | Macht die letzte Datei-Änderung des Agenten sofort rückgängig | Nutzt intern Git-Snapshots – du kannst gefahrlos experimentieren. |
| **`/models`** | Modell mitten in der Sitzung wechseln | Schnellster Schalter: `qwen3-coder-speed` (schnelles Lesen) ⇄ `strata/strata` (harte Logik). |
| **`/plan <Aufgabe>`** | Startet `@planner` (Read-Only) für einen 3-Punkte-Plan | Verhindert voreiliges Ändern von Dateien bei komplexen Fragen. |
| **`/suche <Begriff>`** | Erzwingt sofortige anonyme Websuche über lokales SearXNG (`:8081`) | Holt aktuelle Doku, Release-Notes oder Fehlermeldungen ins Kontextfenster. |
| **`/webtest <URL>`** | Startet `@tester` mit lokalem Headless-Playwright-Chromium | Prüft laufende Web-Apps (`http://127.0.0.1:3000`, `:8081`) live im DOM. |
| **`/review <Pfad>`** | Startet `@reviewer` (Read-Only) für Security- & Bug-Audit | Im Multi-Model-Modus prüft hier das 70B-Llama-Modell deinen Qwen-Code! |
| **`/export`** | Sauberer Markdown-Export ohne TUI-Rahmen (`┃`) | Perfekt zum Weitergeben von Plänen & Reviews. |
| **`/merke` / `/erinnere`** | Lokales Langzeitgedächtnis (SQLite, 0 MB VRAM) | Architekturentscheidungen & Ports dauerhaft verankern (`/gehirn` für die Übersicht). |
| **`Tab`-Taste** | Wechselt unten links den primären Agenten (`Build` ↔ `Plan` ↔ `Coder`) | Schneller als `@coder` einzutippen, wenn du länger in einer Rolle bleibst. |
| **`@dateiname`** | Fügt eine bestimmte Datei gezielt in den Prompt ein | Viel sparsamer für den Kontext als den Agenten erst 20 Dateien suchen zu lassen. |

### B. Die 4 eigenen Kurzbefehle (in `configs/opencode.json` hinterlegt)

**Beispiel 1A: Anonyme Websuche über lokales SearXNG (`Port 8081`)**
```text
/suche ROCm 6.4 AMD Radeon PRO W7800 release notes
/suche Python FastAPI async SQLAlchemy connection pool best practices
```
* **Was passiert:** Ruft sofort [`mcp_searxng_bridge.py`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/mcp_searxng_bridge.py) auf, durchsucht deine lokale Docker-SearXNG-Instanz und liefert eine Zusammenfassung mit Links – ohne Google-Tracking.

**Beispiel 1B: Read-Only Architektur- & Aufgabenplanung (`/plan`)**
```text
/plan agent-cli/scripts/ für ein neues Monitoring-Skript healthcheck.py im Coding-Worktree
```
* **Was passiert:** Schaltet automatisch in den `planner`-Agent (`write: false`, `edit: false`, `bash: false`), liest die Skripte ein und gibt einen 3-Punkte-Implementierungsplan aus, ohne Dateien zu verändern.

**Beispiel 1C: Lokale Webseiten & WebUIs mit Playwright testen (`/webtest`)**
```text
/webtest http://127.0.0.1:8081
/webtest http://127.0.0.1:3000
```
* **Was passiert:** Schaltet in den `tester`-Agent, startet das lokale Chromium (`/home/clemi/.cache/ms-playwright/...`) headless, öffnet die URL, prüft DOM-Baum/Seitentitel und gibt einen Testbericht aus.

**Beispiel 1D: Unabhängiges Code- & Sicherheits-Review (`/review`)**
```text
/review agent-cli/projects/worktrees/coding/vram_check.py
```
* **Was passiert:** Schaltet in den `reviewer`-Agent (Read-Only) und prüft auf fehlendes Error-Handling (`FileNotFoundError`, `PermissionError`), Sicherheitslücken und Clean Code.

### C. Spezialisierte Agenten gezielt steuern (`Tab` oder `@agent`)

**Beispiel 2A: `@coder` — Code im isolierten Worktree erstellen & testen**
```text
@coder Erstelle im Worktree agent-cli/projects/worktrees/coding/ eine Datei namens vram_check.py, die per Python die GPU-Auslastung aus /sys/class/drm/card1/device/gpu_busy_percent und die Temperatur aus /sys/class/drm/card1/device/hwmon/*/temp2_input ausliest, sauber mit try/except abfängt und formatiert ausgibt. Führe das Skript danach einmal mit python3 aus.
```
* **Ergebnis:** OpenCode zeigt dir das Datei-Diff zur Bestätigung (`edit: ask`) und fragt vor dem Start von `python3` um Freigabe (`bash: ask`).

**Beispiel 2B: `@tester` — Unit-Tests schreiben & Playwright-Screenshot speichern**
```text
@tester Schreibe im Worktree agent-cli/projects/worktrees/testing/ einen pytest-Unit-Test test_vram_check.py für die Datei ../coding/vram_check.py und führe pytest aus. Öffne zusätzlich mit Playwright http://127.0.0.1:8081 und speichere einen Screenshot unter agent-cli/projects/worktrees/testing/searxng_ui.png.
```

**Beispiel 2C: `@reviewer` — Git-Diff vor dem Merge auditieren**
```text
@reviewer Analysiere alle Änderungen im Verzeichnis agent-cli/projects/worktrees/coding/ und erstelle eine kurze Checkliste, ob der Code sicher in den main-Branch gemerged werden kann.
```

### D. End-to-End: Ein komplettes Feature in 5 Schritten

| Schritt | Befehl / Prompt | Effekt |
| :---: | :--- | :--- |
| **1** | `/init` | Erzeugt `AGENTS.md` als dauerhaftes Architektur-Gedächtnis auf der SSD (einmalig pro Projekt). |
| **2** | `Erstelle eine Datei PLAN.md im Coding-Worktree mit einer 4-Schritte-Checkliste (- [ ] Schritt 1...), um ein CLI-Dashboard für unsere lokalen Docker-Container (open-webui, searxng, cloudflared, llama-speedup) in Python zu bauen.` | Plan landet als externe Checkliste auf der SSD – nicht nur im Chat. |
| **3** | `Lies PLAN.md im Coding-Worktree, setze jetzt NUR Schritt 1 und 2 um, teste sie kurz und hake sie in PLAN.md als [x] ab.` → danach `/compact` | Abarbeiten in Teilstücken; `/compact` dampft den Chat auf ~500 Tokens zusammen. |
| **4** | `Lies PLAN.md, setze Schritt 3 und 4 um und lass @reviewer das fertige Skript prüfen.` | Restliche Schritte + Vier-Augen-Audit. |
| **5** | `/undo` | Rollt eine misslungene Datei-Änderung sofort zurück. |

### E. Terminal-Direktbefehle (außerhalb von OpenCode, aus `agent-cli/`)
```bash
# 1. Haupt-Launcher (Modi 1-7 Single-Model | 8 Multi-Model | t/s/g Studio & Sidecars)
./scripts/start_agent_session.sh

# 2. Multi-Model-Großprojekt-Workflow (Rollen-Spezialisierung oder 4-Phasen-Pipeline)
./scripts/multimodel_project_workflow.sh

# 3. Remote-Zugriff für Laptop (tmux) oder Handy-Browser (Port 4096)
./scripts/remote_agent.sh tmux
./scripts/remote_agent.sh web

# 4. Autostart-Status prüfen & Handy-Webserver (Port 4096) als Systemstart-Dienst aktivieren
./scripts/autostart_remote_service.sh status
./scripts/autostart_remote_service.sh enable

# 5. Direkte SearXNG-Websuche im Terminal ohne LLM-Wartezeit
./scripts/suche.sh "ROCm 6.4 Flash Attention RDNA3"

# 6. System-, Thermik-, Lüfter- & Port-Status prüfen
./scripts/status.sh

# 7. VRAM gezielt freiräumen (Wechsel zwischen Ollama, Strata & Port 5002)
./scripts/free_agent_vram.sh --for-ollama      # llama-speedup + Strata raus -> Ollama bekommt alles
./scripts/free_agent_vram.sh --for-strata      # Ollama + llama-speedup raus -> Strata HIP (:8080) alles
./scripts/free_agent_vram.sh --for-speedup     # Ollama + Strata raus -> Port 5002 hat alles frei
./scripts/free_agent_vram.sh --all             # Komplett-Reset (Ollama + Strata + Speedup + ComfyUI + Swap)

# 8. W7800 GPU-Boost für lange Multi-Agent-Sessions (230W + 65% Lüfter)
/home/clemi/Projekte/LLM/scripts/set-gpu-mode-performance.sh   # +18% Prefill, Hotspot -24°C
/home/clemi/Projekte/LLM/scripts/set-gpu-mode-daily.sh         # zurück auf 200W Silent
```

### F. Unzensierte Security- & Pentesting-Analysen
Wenn du eigene Server, Docker-Container, Firewall-Regeln oder Skripte auf Schwachstellen prüfen willst, ohne dass ein Cloud-Filter blockiert:

1. Starte **Modus 7** (`llama-speedup/llama3.3-70b-abliterated-speculative`, Port `5002`, 32k) – oder wähle in OpenCode `/models`.
2. Beispiel-Prompt:
   ```text
   Prüfe unsere Docker-Compose-Dateien in ollama-zugriff/ und llm-optimierungen/llm-speedup/ aus Sicht eines Angreifers (Red-Team-Audit): Welche Container-Ausbruchsrisiken, offenen Sockets oder Privilegien-Schwachstellen existieren und wie härten wir sie ab?
   ```

---

## 🛠️ 2. Der Launcher: `start_agent_session.sh` & alle 16 Skripte

### A. Was passiert beim Start? (Ablaufdiagramm)

```text
+===================================================================================+
| AUFRUF: ./scripts/start_agent_session.sh                                          |
+-----------------------------------------+-----------------------------------------+
                                          |
                                          v
+===================================================================================+
| 1. AUTOMATISCHE PRE-FLIGHT-CHECKS (vor dem Auswahlmenü)                           |
|  - Setzt PATH auf ~/.opencode/bin & ~/.local/bin                                  |
|  - Prüft Ports 11434 (Ollama), 8080 (Strata HIP), 5002 (llama-speedup),           |
|    8081 (SearXNG)                                                                 |
|  - Prüft Symlinks in ~/.config/opencode (sonst 03-link-agent-configs.sh)          |
|  - Prüft Tool-Template-Patch (sonst fix_ollama_tool_templates.sh)                 |
|  - Liest aktuelles Hauptmodell aus configs/opencode.json                          |
+-----------------------------------------+-----------------------------------------+
                                          |
                                          v
+===================================================================================+
| 2. INTERAKTIVES MENÜ                                                              |
|  Modi 1-5 : Ollama-Portfolio (Port 11434)      -> je 1 Modell, 0x VRAM-Reload     |
|  Modi 6-7 : Strata HIP (8080) / 70B Spec (5002)                                    |
|  Modus 8  : Multi-Model-Profi  -> multimodel_project_workflow.sh                  |
|  t        : Tmux Split-Studio  -> OpenCode + Sidecar 1 (GPU) + 2 (Git)            |
|  s        : Sidecar-Manager    -> alle 8 Sidecars ein/aus                         |
|  g        : Goose CLI          -> Orchestrator-Session                            |
|  9        : GPU 230W Boost / 200W Daily                                           |
|  0        : VRAM-Flush (--all: Ollama + Strata + Speedup + ComfyUI)               |
+===================================================================================+
```

```mermaid
flowchart TD
    START["Aufruf: ./scripts/start_agent_session.sh"]
    PRE["1. Pre-Flight Checks<br/>- Ports 11434 / 8080 / 5002 / 8081 pruefen<br/>- Symlinks ~/.config/opencode pruefen<br/>- Tool-Template-Patch prüfen"]
    MENU["2. Interaktives Menue"]

    M15["Modi 1-5: Ollama-Portfolio<br/>1) Daily Driver 128k<br/>2) Looped Repo-Fixer<br/>3) Looped Fast-Edits<br/>4) Parallel Speed 128k<br/>5) Allround Distill 96k"]
    M67["Modi 6-7: Spezial-Inferenz<br/>6) Hard Mode 125B (Strata HIP :8080)<br/>7) 70B Unzensiert Speculative (:5002)"]
    M8["Modus 8: Multi-Model-Profi<br/>multimodel_project_workflow.sh"]
    MISC["t) Tmux Split-Studio<br/>s) Sidecar-Manager (1-8)<br/>g) Goose CLI<br/>9) GPU 230W / 200W<br/>0) VRAM-Flush (--all)"]

    START --> PRE --> MENU
    MENU --> M15
    MENU --> M67
    MENU --> M8
    MENU --> MISC
```

> **Single-Model-Regel:** In den Modi 1–7 setzen Launcher **und** `small_model` auf dasselbe Modell – dadurch bleibt das gleiche GGUF im VRAM und ein Rollenwechsel kostet 0 s Ladezeit.

### B. Referenz-Tabelle aller Skripte in `agent-cli/scripts/`

| Skript | Hauptfunktion & Parameter | Wann wird es aufgerufen? |
| :--- | :--- | :--- |
| **[`start_agent_session.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh)** | Zentraler Launcher: Pre-Flight-Checks, `set_single_model_mode()`, VRAM-Kollisionsschutz, Modi `1`–`9` + `t`/`s`/`g`/`0`. | Täglicher Einstiegspunkt am PC oder per SSH. |
| **[`multimodel_project_workflow.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/multimodel_project_workflow.sh)** | Großprojekt-Modus: weist jeder Rolle (`@planner`, Build, `@coder`, `@tester`, `@reviewer`) ihr Spezialmodell zu oder führt den 4-Phasen-Staffellauf. | Bei Großprojekten (Modus `8`). |
| **[`free_agent_vram.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh)** | Gezieltes Entladen: `--only-ollama`, `--only-speedup`, `--for-strata`, `--all` (+ ComfyUI + Swap). | Automatisch beim Moduswechsel, manuell über Taste `0`. |
| **[`fix_ollama_tool_templates.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/fix_ollama_tool_templates.sh)** | Patcht die Qwen3-Modelle in Ollama mit dem JSON-`<tool_call>`-Template und setzt die Max-Kontexte. | Automatisch beim ersten Start (oder nach Modell-Updates). |
| **[`remote_agent.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh)** | Fernzugriff über Tailscale: `tmux` (persistente SSH-Session) oder `web` (`opencode web`, Port `4096`). | Vom Laptop per SSH / für Smartphone-Zugriff. |
| **[`autostart_remote_service.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/autostart_remote_service.sh)** | `status` / `enable` / `disable` des `systemd --user` Dienstes `opencode-web.service`. | Einmalig für den Handy-Webserver beim Booten. |
| **[`sidecar_manager.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh)** | Verwaltet alle 8 Sidecars: `<1..8> {on\|off\|toggle}`, `status`, `all-on`, `all-off`, `menu`. | Fürs Schreibtisch-Cockpit (Modus `t` startet 1+2 automatisch). |
| **[`live_mermaid_sidecar.py`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/live_mermaid_sidecar.py)** | Markdown-/Mermaid-Live-Viewer auf Port `4097` (Sidecar 7) mit Smart-Sync ohne Scroll-Sprung. | Bei `PLAN.md`-Arbeit und Diagramm-Reviews. |
| **[`mcp_searxng_bridge.py`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/mcp_searxng_bridge.py)** | JSON-RPC-2.0-MCP-Server (`stdio`), leitet `local-searxng_searxng_web_search` an SearXNG (`:8081`) weiter. | Vollautomatisch im Hintergrund (OpenCode & Goose). |
| **[`mcp_memory_bridge.py`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/mcp_memory_bridge.py)** | MCP-Server für das lokale Langzeitgedächtnis (SQLite) – speichert/lädt Architekturentscheidungen. | Automatisch via `mcp`-Block; auch über `/merke`, `/erinnere`, `/gehirn`. |
| **[`memory.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/memory.sh)** | Gedächtnis im Terminal pflegen: `list`, `add`, `search`, `delete`, `reset-defaults`. | Wenn du Fakten ohne laufende Session dokumentieren willst. |
| **[`suche.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/suche.sh)** | Schnelle Kommandozeilen-Websuche über SearXNG mit farbiger Titel-/URL-Ausgabe. | Direkt im Terminal. |
| **[`status.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/status.sh)** | Status-Dashboard: W7800-Thermik, Lüfter, VRAM, Ports, Ollama-Modelle. | Schnelle Systemdiagnose. |
| **[`setup_worktrees.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/setup_worktrees.sh)** | Legt die isolierten Branches (`coding/`, `testing/`, `review/`) als Git Worktrees an. | Bei Projekt-Initialisierung. |
| **[`start_aider.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/start_aider.sh)** | Aider-Launcher (Standard: `ollama/qwen3-coder-speed`) als alternativem Pair-Programmer. | Wenn du zeilenweise im Terminal pairen willst. |
| **[`sync_to_nextcloud.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/sync_to_nextcloud.sh)** | Nextcloud-Remote-Kit-Sync (Laptop-Projekte + W7800 als Remote-GPU). | Geräte-Handoff Laptop ⇄ `clemi-pc`. |

---

## 🧠 3. Modell-Portfolio & VRAM-Strategie (Stand Dezember 2026)

### A. Die 7 Modi im Überblick

| Modus | Modell (`opencode.json`) | Endpunkt | Gewichte / Architektur | Kontext | Anmerkung |
| :---: | :--- | :--- | :--- | :---: | :--- |
| **1** | `strata/qwen4-35b-a3b` | Strata `:8080` | Balanced (`qwen4exp_q4_lite`), Multimodal, 42 GB | `131.072` | **Daily Driver / Hauptagent** |
| **2** | `strata/inkling-2-mini` | Strata `:8080` | SQv2-20 Looped MoE + Vision, 20 GB, `--vram-experts-gb 14,66` | `131.072` | **Repo-Fix / Multi-File-Bau** |
| **5** | `strata/qwen3.8-flash-next` | Strata `:8080` | `IQ4_XS` (Flash-Next 125B), 88 GB | `131.072` | **57,0 t/s** (1847 t/s Prefill); ≡ Alias `strata/strata` |
| **3** | `ollama/qwen3-coder-speed` | Ollama `:11434` | `Q4_K_M` (30B-A3B MoE), 18 GB | `65.536` konfig. (262.144 nativ) | **65,9 t/s** @ 64k, 23,6 GB VRAM |
| **4** | `ollama/qwen3_coder14b_16K` | Ollama `:11434` | `Q5_K_M` (14B), 10 GB | `40.960` nativ | Lightweight Coder, minimale Latenz |
| **6** | `llama-speedup/llama3.3-70b-abliterated-speculative` | llama-speedup `:5002` | `IQ4_XS` + Llama-3.2-1B-Draft, 37 GB | `32.768` | **16,7 t/s** (+78 % vs. ohne Speculative) |
| **7** | Multi-Model-Profi | alle drei Backends | Rollen-Spezialisierung (siehe Abschnitt 4) | pro Rolle | 4-Phasen-Pipeline |

Die GB-Angaben in der Spalte Gewichte/Architektur sind **gemessene GGUF-Größen auf der SSD** (`du -sh Strata-data/models/...`: qwen4 = 42 GB, inkling = 20 GB, flash-next = 88 GB über 3 Shards), nicht die VRAM-Belegung – Letztere steuert der Proxy über `--resident-budget-gib 43`, `--kv int8` und `--vram-reserve-mib 1536`.

\* Messwerte aus [`vergleichsmatrix_portfolio_2026.csv`](file:///home/clemi/Projekte/LLM/llm-optimierungen/docs/vergleichsmatrix_portfolio_2026.csv); in `configs/opencode.json` stehen teils optimistischere Hersteller-/Zielwerte. Die Modi 1, 2 und 5 laufen über den **On-Demand-Proxy** `strata-ondemand-proxy.py` (systemd-user `strata-proxy.service`, 30 min Idle Auto-Unload) – der Launcher startet ihn per `systemctl`, nie einen zweiten Server auf `:8080`.

**Zusätzlich in Ollama registriert:** `ollama/qwen2.5vl:7b` (Vision/OCR, 32k, ~8,9 GB), `ollama/llama3.3-70b-abliterated-speed` (IQ4_XS, 37 GB, 32k) und `ollama/bge-m3` (Embeddings, 1,2 GB).

### B. VRAM-Hydraulik auf 44,98 GiB
1. **Modellgewichte und KV-Cache konkurrieren um dieselben 41 GiB** (nach Abzug von ~4 GiB für GNOME/Wayland).
2. **MoE schlägt Dense:** Ein 30B-A3B-Modell rechnet nur ~3,3 Mrd. Parameter pro Token – daher 74 t/s bei 20,8 GB statt 14 t/s bei 30 GB.
3. **KV-Cache komprimieren:** `OLLAMA_KV_CACHE_TYPE=q8_0` (gesetzt in `ollama.service`) halbiert den Kontext-Speicher gegenüber `f16`.
4. **Ein Grobes Modell pro Port:** `OLLAMA_MAX_LOADED_MODELS=1` – für den Parallelbetrieb laufen Ollama (`:11434`), Strata HIP (`:8080`) und llama-speedup (`:5002`) als getrennte Prozesse.
5. **Kollisionsregel:** Vor `--for-strata` oder Modus 7 immer `free_agent_vram.sh` nutzen; Details in [`02_HARDWARE_UND_VRAM_STRATEGIE_W7800.md`](02_HARDWARE_UND_VRAM_STRATEGIE_W7800.md).

### C. Portfolio-Umstellung auf Strata (Dezember 2026, behoben)
`ollama list` enthält aktuell **nur** `qwen3-coder-speed`, `qwen3_coder14b_16K`, `llama3.3-70b-abliterated-speed`, `qwen2.5vl:7b` und `bge-m3`. Ollama ist damit das **Neben-Portfolio**; Daily Driver, Repo-Fix und Basis-Flash laufen als native Strata-Gewichte über den On-Demand-Proxy `:8080`.

* **Ausgemustert und nicht mehr installiert:** `qwen3.8-27b-daily`, `qwen3.8-27b-fast`, `qwen3.8-35b-distill`, `qwen3.6-35b-a3b-fast`, `caveling-2-mini-fast`, `inkling-2-mini-fast`, `inkling-2-mini-fast-max`, `qwen3-coder-quality`, `gemma4-31b-daily`, `mistral-large-123b`, `next80b-*`. Die zugehörigen Modelfiles liegen in `llm-optimierungen/modelfiles/archiv/` (bleiben als historische Vorlage, werden nicht mehr installiert).
* **Ersetzt durch:** `qwen3.8-27b-daily`/`qwen3.8-35b-distill` → `strata/qwen4-35b-a3b`; `inkling-2-mini-fast`/`caveling-2-mini-fast` → `strata/inkling-2-mini`; `strata/strata` ist ein **Alias** für `strata/qwen3.8-flash-next` (dasselbe Profil `strata-unsloth-ud-iq4_xs.json`).
* **`qwen4:35b-a3b` gibt es in Ollama nicht mehr** – qwen4 ist ausschließlich ein Strata-Modell (`Strata-data/models/qwen4-35b-a3b`, Profil `strata-q4-lite` in der VRAM-Liste).
* **Installers repariert (2026-12-07):** `portfolio-setup.sh` und `model-download-setup.sh` bieten nur noch die drei aktiven Modelfiles (`qwen3-coder-speed`, `qwen2.5vl-7b`, `llama3.3-70b-abliterated-speed`) plus einen Strata-Hinweis-Block; `sync_opencode_config()` schreibt das Strata-Portfolio in `opencode.json`.

---

## 🏗️ 4. Großprojekt mit UNTERSCHIEDLICHEN Modellen (Multi-Model Quality Pipeline)

Für schnelle Alltagsaufgaben nutzt du **Modus 1–7** (1 Modell für alle Rollen = 0 s Ladezeit). Für **große, anspruchsvolle Projekte** liefert der **Multi-Model-Workflow** das beste Ergebnis – jeder Phasenwechsel kostet ~10–15 s Nachladen.

### Warum liefert Multi-Model bessere Ergebnisse?
1. **Kein „Self-Bias" (Vier-Augen-Prinzip Qwen ⇄ Llama):** Prüft ein 70B-Llama-Modell (`@reviewer`) den Code des Qwen-Coders, findet es deutlich mehr Edge-Cases als das Schreib-Modell selbst.
2. **Arbeitsteilung nach Hardware-Stärke:**
   * **Kontext-Breite** (`strata/qwen4-35b-a3b` bzw. `strata/qwen3.8-flash-next` je 131k) fürs Einlesen großer Dateibäume.
   * **Logik-Tiefe** (`strata/qwen3.8-flash-next` 125B, LCB v6 91,9 %) für die Architektur in `PLAN.md`.
   * **Präzision & Tool-Calling** (`ollama/qwen3-coder-speed`, nativ 262k) für fehlerfreien Code & Playwright-Tests.
3. **Rollenzuordnung durch `multimodel_project_workflow.sh`:**

| Rolle | Modell (verdrahtet in `enable_multimodel_agents` und `configs/opencode.json`) | Grund |
| :--- | :--- | :--- |
| `@planner` / `plan` | `strata/qwen3.8-flash-next` (131k, ≡ Alias `strata/strata`) | Weites Fenster + Logik-Tiefe für die Architektur |
| Hauptagent `build` (`model`) | `strata/qwen4-35b-a3b` | Daily Driver, Multimodal, 0 s Nachladen in Modo 1 |
| `@coder` | `strata/inkling-2-mini` (SQv2-20, Looped MoE + Vision) | Iterative Multi-File-Fixes, große Dateibäume |
| `@tester` / `explore` | `ollama/qwen3-coder-speed` (nativ 262k) | Schnelles Tool-Calling, stabiler Test-Loop |
| `@reviewer` / `security` | `llama-speedup/llama3.3-70b-abliterated-speculative` | Zweite Modellfamilie (Llama) + Speculative |

> ℹ️ **Stand 2026-12-07 – behoben:** Der frühere Defekt (Hauptagent/`@coder` zeigten auf das crashende `ollama/caveling-2-mini-fast`) ist erledigt: `caveling-2-mini-fast` ist ausgemustert, der Multi-Model-Modus ist **Modus 7** und läuft über `strata/qwen4-35b-a3b` (build), `strata/inkling-2-mini` (coder) und `ollama/qwen3-coder-speed` (tester). `speculative` und `abliterated` haben identisches Serving (gleicher 1B-Draft, gleiches Template, `-c 32768`) – sie unterscheiden sich nur in den Gewichten.

### Architektur des 4-Phasen-Workflows

```text
+===================================================================================+
| PHASE 1: ARCHITEKTUR & DEEP PLANNING (@planner)                                   |
| Modell:  strata/qwen3.8-flash-next (Strata :8080, IQ4_XS 125B) | Flush: --for-strata  |
| Output:  Schreibt modulare Architektur & Checkliste in 'PLAN.md' auf die SSD      |
+-----------------------------------------+-----------------------------------------+
                                          | (VRAM-Switch ~12s)
                                          v
+===================================================================================+
| PHASE 2: 131k LOOPED MULTI-FILE-BAU (@coder)                                      |
| Modell:  strata/inkling-2-mini (SQv2-20, Vision)                 | --for-strata    |
| Output:  Liest große Dateibäume & baut das Modul-Gerüst im coding/ Worktree       |
+-----------------------------------------+-----------------------------------------+
                                          | (gleiches Backend -> kein Flush nötig)
                                          v
+===================================================================================+
| PHASE 3: PRÄZISIONS-CODING & AUTOMATISIERTE TESTS (@tester)                       |
| Modell:  ollama/qwen3-coder-speed (Q4_K_M, nativ 262k)  | Flush: --for-ollama|
| Output:  Feinschliff der Algorithmen, führt pytest & Browser-Tests (/webtest) aus |
+-----------------------------------------+-----------------------------------------+
                                          | (VRAM-Switch ~14s)
                                          v
+===================================================================================+
| PHASE 4: UNABHÄNGIGES 70B VIER-AUGEN-AUDIT (@reviewer)                            |
| Modell:  llama3.3-70b-abliterated-speculative (Port 5002) | --for-speedup    |
| Output:  Unzensiertes Security- & Logik-Review des Git-Diffs vor dem Merge        |
+===================================================================================+
```

```mermaid
flowchart TD
    P1["Phase 1: Architektur & PLAN.md<br/>Modell: strata/qwen3.8-flash-next (125B, Port 8080)"]
    P2["Phase 2: 131k Looped Multi-File-Bau<br/>Modell: strata/inkling-2-mini (SQv2-20)"]
    P3["Phase 3: Praezisions-Code & Playwright-Tests<br/>Modell: ollama/qwen3-coder-speed"]
    P4["Phase 4: Vier-Augen-Security- & Code-Audit<br/>Modell: llama3.3-70b-abliterated-speculative (2. Modellfamilie)"]
    MERGE["Git Merge in main & Push zu Remote"]

    P1 -->|PLAN.md auf SSD gespeichert| P2
    P2 -->|Grundgeruest im Coding-Worktree| P3
    P3 -->|Tests gruen im Testing-Worktree| P4
    P4 -->|Audit bestanden| MERGE
```

### Starten
```bash
# Entweder über das Hauptmenü (Modus 7):
./scripts/start_agent_session.sh

# Oder direkt über das Workflow-Skript:
./scripts/multimodel_project_workflow.sh
```
Dort hast du die Wahl zwischen:
1. **Automatische Rollen-Spezialisierung in einer OpenCode-Session** (`enable`): `@planner` bekommt das Planungsmodell (Flash-125B), Hauptagent/`build` das Daily-Modell (qwen4), `@coder` das Looped-Modell (Inkling 2 Mini), `@tester` den Speed-Coder und `@reviewer` die 70B-Zweitmeinung (Tabelle oben).
2. **Geführter 4-Phasen-Staffellauf** (`pipeline`): Wechselt nacheinander zwischen Strata (`:8080`, Phasen 1–2), Ollama (`:11434`, Phase 3) und llama-speedup (`:5002`, Phase 4) – inkl. sauberem VRAM-Flush vor jeder Phase.

| Unterbefehl des Skripts | Wirkung |
| :--- | :--- |
| `multimodel_project_workflow.sh` | Interaktives Menü (1–4) |
| `multimodel_project_workflow.sh enable [planner-modell]` | Rollen-Spezialisierung; Standard-Planer `strata/qwen3.8-flash-next` |
| `multimodel_project_workflow.sh pipeline` | 4-Phasen-Staffellauf (Flash-125B → Inkling 2 Mini → Qwen3-Coder-Speed → 70B-Audit) |
| `multimodel_project_workflow.sh reset` | Alle `@Subagents` löschen ihre `model:`-Zeile → sie erben wieder das Einheits-Modell (0 s Wechselzeit) |

### Die 4 Phasen-Prompts zum Kopieren
```text
# Phase 1 – Architektur & PLAN.md (Strata 125B)
@planner Analysiere die bestehende Struktur in agent-cli/scripts/ und erstelle eine modulare Architektur-Spezifikation mit einer 4-Punkte-Checkliste für ein neues System-Health-Dashboard. Fass die Punkte präzise zusammen.
```
```text
# Phase 2 – 128k Multi-File-Grundgerüst (Inkling 2 Mini, danach /compact)
Lies alle relevanten Skripte in agent-cli/scripts/ ein, erstelle im Worktree agent-cli/projects/worktrees/coding/ eine PLAN.md mit den 4 Schritten und implementiere direkt das Grundgerüst von Schritt 1 und 2.
```
```text
# Phase 3 – Präzisions-Coding & Tests
@coder Vervollständige Schritt 3 und 4 aus agent-cli/projects/worktrees/coding/PLAN.md mit sauberem Type-Hinting und Error-Handling.
@tester Schreibe im Worktree agent-cli/projects/worktrees/testing/ passende pytest-Tests für die neuen Module aus ../coding/ und führe pytest aus.
```
```text
# Phase 4 – Vier-Augen-Audit
/review agent-cli/projects/worktrees/coding/
```

---

## 🔍 5. Wie ist die Websuche implementiert? Muss ich sie immer manuell anfragen?

### A. Technische Implementierung (100 % lokal & anonym)
1. **Such-Engine:** Dein lokaler Docker-Container **`searxng`** läuft isoliert auf `127.0.0.1:8081` (Metasuchmaschine ohne Tracking-Cookies oder Nutzerprofil).
2. **MCP-Brücke:** [`scripts/mcp_searxng_bridge.py`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/mcp_searxng_bridge.py) wird von OpenCode beim Start als lokaler MCP-Server (`local-searxng`) per `stdio` JSON-RPC 2.0 gestartet.
3. **Tool-Registrierung:** Das Skript stellt das Werkzeug `local-searxng_searxng_web_search` bereit. Ruft das Modell es auf, fragt die Bridge `http://127.0.0.1:8081/search?format=json` ab und liefert Titel, URL und Textauszug zurück.

### B. Muss ich die Websuche immer explizit anfragen?
**Nein!** Du hast **3 Möglichkeiten**:
1. **Vollautomatisch durch den Agenten:** Da das MCP-Tool global aktiv und in [`planner.md`](file:///home/clemi/Projekte/LLM/agent-cli/configs/agents/planner.md) / [`coder.md`](file:///home/clemi/Projekte/LLM/agent-cli/configs/agents/coder.md) verankert ist, sucht das Modell bei unbekannten APIs oder Fehlermeldungen **selbstständig**.
2. **Erzwungen per Slash-Command:** `/suche Dein Suchbegriff`
3. **Ohne LLM im Terminal:** `./scripts/suche.sh "Qwen3.8 Flash Next GGUF"`

---

## 🖥️ 6. Kann man eine grafische IDE oder Sidecars nachimplementieren / erweitern?

**Ja, problemlos!** Die Infrastruktur besteht aus offenen Standards (**OpenAI-kompatible Ports `11434`, `8080`, `5002`**, **MCP-Protokoll**, **Git Worktrees**).

### A. Grafische IDEs anbinden & Vergleich

| Arbeitsweise | Größte Stärken auf deinem W7800-System | Wann wählen? |
| :--- | :--- | :--- |
| **1. Reine Agent-CLI (`OpenCode` / `Tmux`)** | **0 MB GPU-VRAM-Verbrauch** (volle 48 GB für 70B/125B & 128k Kontext), extrem kleiner System-Prompt (~2k statt 15k Tokens bei Cline), isolierte Subagenten-Kontexte, 100 % persistent über SSH & Handy (`:4096`). | Große Agenten-Läufe, Multi-Model-Pipelines, Refactorings, Playwright-Tests, Remote-Arbeit. |
| **2. Grafischer Editor (`VS Code`)** | Visuelle Kontrolle: Side-by-Side Git-Diffs, `F12` Go-to-Definition, Breakpoint-Debugging, Dateibaum & Mermaid-Vorschau. | Manuelles Feintuning, tiefes Debugging, visuelle Endkontrolle vor dem Merge. |
| **3. Profi-Hybrid (`OpenCode` IM `VS-Code`-Terminal)** | Oben live Diffs sehen, unten `opencode` mit schlankem Prompt & Subagenten. | **Beste Kombination am Schreibtisch & Laptop!** *(Lokal `code --disable-gpu` starten, damit VS Code 0 MB VRAM belegt.)* |

**Optionen zur IDE-Anbindung:**
1. **VS Code / VSCodium / Cursor / Windsurf:** Profi-Hybrid (`code --disable-gpu /home/clemi/Projekte/LLM` bzw. Remote-SSH auf `clemi@100.x.y.z`) oder per Extension (Continue.dev, Cline, Roo Code) mit Provider `http://127.0.0.1:11434/v1` (bzw. `:8080/v1`, `:5002/v1`) und demselben MCP-Server.
2. **Zed Editor:** Nativ Ollama-Modelle, OpenAI-Endpunkte und MCP-Server.
3. **OpenCode Web-UI (`http://100.x.y.z:4096`):** Grafische Browser-Oberfläche mit klickbaren Sessions, Diffs und Tool-Freigaben.

### B. Die 8 Sidecars (`sidecar_manager.sh`)

Ein **Sidecar** ist ein Zusatzfenster neben dem Haupt-Agenten, das Live-Zustände (Hardware, Diffs, Browser, Tests, Diagramme) anzeigt, ohne den Chat zu überladen.

```bash
/home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh           # interaktives Menü
/home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh status    # Live-Status
/home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh all-on    # alle 8 an
/home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh all-off   # alle aus
```

| Nr. | Kurzname | Sidecar | Aktivieren | Deaktivieren |
| :---: | :---: | :--- | :--- | :--- |
| **1** | `gpu` | 🌡️ W7800 GPU-, VRAM- & Thermik-Monitor (Tmux-Pane `@SC1_GPU`) | `./scripts/sidecar_manager.sh 1 on` | `./scripts/sidecar_manager.sh 1 off` |
| **2** | `git` | 🌳 Live-Git-Diff & Worktree-Radar (`@SC2_GIT`) | `./scripts/sidecar_manager.sh 2 on` | `./scripts/sidecar_manager.sh 2 off` |
| **3** | `test` | 🧪 Kontinuierlicher TDD-Pytest-Runner (`@SC3_TEST`) | `./scripts/sidecar_manager.sh 3 on` | `./scripts/sidecar_manager.sh 3 off` |
| **4** | `speed` | 🚀 Token-Speed & Speculative-Logs, `Port 5002` (`@SC4_SPEED`) | `./scripts/sidecar_manager.sh 4 on` | `./scripts/sidecar_manager.sh 4 off` |
| **5** | `browser` | 🌐 Sichtbares Playwright-Browser-Fenster (Headed Mode) | `./scripts/sidecar_manager.sh 5 on` | `./scripts/sidecar_manager.sh 5 off` |
| **6** | `plan` | 📋 Live-`PLAN.md`-Checklisten-Tracker (`@SC6_PLAN`) | `./scripts/sidecar_manager.sh 6 on` | `./scripts/sidecar_manager.sh 6 off` |
| **7** | `docs` | 📊 Live Mermaid & Markdown Web-Viewer (`Port 4097`) | `./scripts/sidecar_manager.sh 7 on` | `./scripts/sidecar_manager.sh 7 off` |
| **8** | `app` | 🔬 Live Worktree Web-Preview Server (`Port 8090`) | `./scripts/sidecar_manager.sh 8 on` | `./scripts/sidecar_manager.sh 8 off` |

**Architektur des Tmux-Sidecar-Cockpits** (Modus `t` = OpenCode + Sidecar 1 + 2):

```text
+================================================+====================================+
|                                                | SIDECAR 1: W7800 GPU & VRAM (Oben) |
|                                                | - Hotspot: 71°C | Lüfter: 65%      |
|   HAUPTFENSTER (Links, 62% Breite):            | - VRAM: 35.5 / 48.0 GB             |
|   OpenCode CLI & Subagents                     | - Power: 215W / 230W               |
|   (@planner / @coder / @tester / @reviewer)    +------------------------------------+
|                                                | SIDECAR 2: LIVE GIT & WORKTREES    |
|   Prompt > /plan ...                           | ## agent/coding                    |
|   Prompt > @coder ...                          |  M healthcheck.py  | 42 ++++++--   |
+================================================+====================================+
```

---

## 🌐 7. Alle Zugriffsmethoden im Überblick

| Zugriffsmethode | Endgerät | Ziel-Adresse / Befehl | Verschlüsselung | Was wird gesteuert? |
| :--- | :--- | :--- | :--- | :--- |
| **1. Lokal am Haupt-PC** | `clemi-pc` | `./scripts/start_agent_session.sh` | Lokal (`127.0.0.1`) | Volles Multi-Agent-Setup, Tmux-Studio, GPU-Steuerung |
| **2. Smartphone Web-UI** | Handy / Tablet | **`http://100.x.y.z:4096`** | Tailscale WireGuard | Grafische OpenCode Touch-Oberfläche |
| **3. Smartphone SSH-App** | Handy (Termius) | `100.x.y.z` → `remote_agent.sh tmux` | Tailscale + SSH | Persistente Terminal-Session |
| **4. Remote-Laptop SSH** | Laptop | `ssh clemi@100.x.y.z -t ".../remote_agent.sh tmux"` | Tailscale + SSH | Volle CLI-Steuerung auf `clemi-pc` |
| **5. Laptop-IDE + Remote-GPU** | Laptop | `baseURL: http://100.x.y.z:11434/v1` | Tailscale WireGuard | Laptop-Dateien bearbeiten, W7800 als Gehirn |
| **6. Cloudflare Web-Chat** | Beliebiges Gerät | `https://openwebui.deine-domain.de` | Cloudflare Zero Trust | Browser-Chat (Open WebUI), ohne Dateisystem |

> **Schritt-für-Schritt-Anleitungen** (SSH/Tmux, VS Code Remote-SSH, Nextcloud-Sync, Android-PWA) stehen in [`13_KOMPAKT_SPICKZETTEL_USE_CASES_UND_LAPTOP_REMOTE.md`](13_KOMPAKT_SPICKZETTEL_USE_CASES_UND_LAPTOP_REMOTE.md).

**Projekte auf anderen Geräten?** Auf `clemi-pc` siehst du vom Handy aus **jedes** Projektverzeichnis. Für Laptop/NAS gilt: entweder **Git-Sync** (pushen → am Laptop `git pull`) oder **Tailscale-Direktzugriff** (NFS/SMB/SSHFS-Mounts unter `/home/clemi/Projekte/…`).

---

## 🔄 8. Starten diese Funktionen automatisch mit dem System?

| Komponente / Funktion | Autostart? | Mechanismus |
| :--- | :---: | :--- |
| **Tailscale VPN (`100.x.y.z`)** | ✅ JA | `systemd` (`tailscaled.service` = enabled) |
| **Ollama GPU-Server (`:11434`)** | ✅ JA | `systemd` (`ollama.service` = enabled) |
| **Docker Engine** | ✅ JA | `systemd` (`docker.service` = enabled) |
| **SearXNG Websuche (`:8081`)** | ✅ JA | Docker-Container `restart: unless-stopped` |
| **llama-speedup (`:5002`)** | ✅ JA | Docker-Container `restart: unless-stopped` (lädt erst bei Anfrage) |
| **Strata HIP (`:8080`)** | ⚙️ Bedingt | Wird von Modus `6` bei Bedarf automatisch hochgefahren (`start-strata-hardmode.sh`) |
| **SSH-Fernzugriff (`:22`)** | ✅ JA | System-SSH-Socket |
| **OpenCode Handy-Webserver (`:4096`)** | ⚙️ 1 Befehl | `scripts/autostart_remote_service.sh enable` (`opencode-web.service`) |

```bash
/home/clemi/Projekte/LLM/agent-cli/scripts/autostart_remote_service.sh enable
# Optional, damit der Dienst auch vor dem Login läuft:
sudo loginctl enable-linger clemi
```
Danach ist **`http://100.x.y.z:4096`** nach jedem Neustart auf dem Smartphone erreichbar.
