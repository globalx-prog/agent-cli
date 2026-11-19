# ⚡ 13. Kompakt-Spickzettel, Laptop-Remote-Guide & 10 OpenCode Use-Cases

> **Zweck dieses Dokuments:**  
> 1. **Kompakter 1-Seiten-Spickzettel** über alle Funktionen (inkl. Wegweiser zu den bestehenden Detail-Dokus).  
> 2. **Schritt-für-Schritt-Anleitung für den Laptop-Zugriff** (inkl. Nextcloud-Sync-Kit für unterwegs).  
> 3. **10 konkrete Praxis-Use-Cases für OpenCode CLI** mit der jeweils besten Modell-, Tool- und Subagenten-Kombination.

---

## 📚 1. Wegweiser: Welche bestehenden Dokus gibt es bereits?

Im Hauptordner [`/home/clemi/Projekte/LLM/`](file:///home/clemi/Projekte/LLM/README.md) und in [`agent-cli/docs/`](file:///home/clemi/Projekte/LLM/agent-cli/docs/) liegen bereits diese spezialisierten Handbücher:

| Thema | Bestehende Dokumentation (Klickbarer Link) | Wann lesen? |
| :--- | :--- | :--- |
| **🗺️ Grafische Gesamtübersicht** | [`SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md`](file:///home/clemi/Projekte/LLM/SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md) | Visuelle Übersicht aller Schichten, Ports, 8 Sidecars & Roadmap |
| **🏗️ Neuaufbau „From Scratch"** | [`GESAMTDOKU_SETUP_VON_SCRATCH.md`](file:///home/clemi/Projekte/LLM/GESAMTDOKU_SETUP_VON_SCRATCH.md) | Komplett-Installation in 7 Phasen (Phase 0 bis 7) |
| **📅 Täglicher Workflow-Guide** | [`09_TAEGLICHER_PRAXIS_GUIDE_UND_TOOL_KOMBINATIONEN.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/09_TAEGLICHER_PRAXIS_GUIDE_UND_TOOL_KOMBINATIONEN.md) | Welches Tool für welche Aufgabe + Entscheidungsbaum |
| **🧠 Lokales Gedächtnis & Config** | [`10_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/10_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md) | Umgang mit `/merke`, `/erinnere`, `MEMORY.md` & Default-Profile |
| **📱💻 Laptop, Handy & Sidecars** | [`06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md) & [`08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md) | Große Projekte, Multi-Model-Pipeline, Android-Apps & 8 Sidecars |
| **📋 Copy-Paste Prompt-Vorlagen** | [`07_ANWENDUNGSBEISPIELE_UND_KOPIERVORLAGEN.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/07_ANWENDUNGSBEISPIELE_UND_KOPIERVORLAGEN.md) | Fertige Prompts zum Kopieren für den Alltag |

---

## ⚡ 2. Kompakt-Spickzettel (Alle Funktionen auf 1 Seite)

### A. Die 6 Start-Modi (`./agent-cli/scripts/start_agent_session.sh`)

| Taste | Modus | Modell & Backend | Speed | Max-Kontext | Beste Anwendung |
| :---: | :--- | :--- | :---: | :---: | :--- |
| **`1`** | **💻 Coding Quality** *(Standard)* | `ollama/qwen3-coder-quality` (`Q8_0`) | **62,7 t/s** | **`64k`** | 90 % aller täglichen Coding-, Bugfix- & Skript-Aufgaben (`0x` Entladen) |
| **`2`** | **⚡ Coding Speed** *(Ultra-Ctx)* | `ollama/qwen3-coder-speed` (`Q4_K_M`) | **80,6 t/s** | **`128k (!)`** | Riesige Repositories/Logfiles analysieren, schnelle Iteration (`0x` Entladen) |
| **`3`** | **🧠 Allround Distill** | `ollama/qwen3.8-35b-distill` (`Q6_K`) | **66,6 t/s** | **`96k`** | Architektur-Konzepte, Dokumentation, komplexe Analysen (`0x` Entladen) |
| **`4`** | **👑 72B Speculative** | `llama-speedup/qwen2.5-72b-speculative` | **33,6 t/s** | **`32k`** | Schwierigste System-Architektur & knifflige Logik auf Port `5002` |
| **`5`** | **🔓 70B Unzensiert** | `llama-speedup/llama3.3-70b-abliterated-speculative` | **30,0 t/s** | **`32k`** | Security-Audits, Red-Teaming, Pentest-Skripte auf Port `5002` |
| **`6`** | **🏆 Multi-Model-Profi** | `@planner`=70B, `Build`=128k, `@coder`=Q8, `@reviewer`=70B | **13–80 t/s** | **`32k–128k`** | Vier-Augen-Prinzip für große Software-Projekte (~12s Modellwechsel) |

---

### B. Alle Slash-Commands & `@Subagenten` im `opencode`-Chat

| Eingabe im Chat | Funktion |
| :--- | :--- |
| **`/plan <Aufgabe>`** *(oder `@planner`)* | Erstellt im **Read-Only-Modus** einen strukturierten 3-Punkte-Architekturplan (verändert garantiert keine Dateien). |
| **`@coder <Aufgabe>`** | Schreibt und editiert präzisen Produktions-Code (mit Diff-Vorschau vor dem Speichern). |
| **`/webtest <URL>`** *(oder `@tester`)* | Öffnet die URL mit dem lokalen **Playwright-Chromium-Browser**, klickt durch die UI und prüft DOM/Konsolenfehler. |
| **`/review <Datei>`** *(oder `@reviewer`)* | Führt im **Read-Only-Modus** ein Code- & Security-Audit durch. |
| **`/suche <Begriff>`** | Durchsucht anonym das Web über deinen lokalen **SearXNG-Server (`Port 8081`)**. |
| **`/merke <Fakt>`** | Speichert eine Regel/Entscheidung dauerhaft im lokalen **SQLite-Gedächtnis + `MEMORY.md` (`0 MB VRAM`)**. |
| **`/erinnere <Stichwort>`** | Durchsucht das lokale Langzeit-Gedächtnis (ohne Argument: listet alle Erinnerungen). |
| **`/gehirn <Stichwort>`** | Durchsucht oder ergänzt dein **Obsidian Digital-Twin-Gedächtnis (`obsidian-twin` MCP)**. |

---

### C. Die wichtigsten Terminal-Kurzbefehle

```bash
# 1. Hauptmenü starten:
/home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh

# 2. Alle 8 Sidecars verwalten (status | all-on | all-off | <1..8> {on|off|toggle}):
/home/clemi/Projekte/LLM/scripts/sidecar_manager.sh
# Beispiel: Sidecar 7 (Live Mermaid & Docs Viewer auf Port 4097, jetzt mit Smart-Sync ohne Scroll-Sprung!):
/home/clemi/Projekte/LLM/scripts/sidecar_manager.sh 7 off && /home/clemi/Projekte/LLM/scripts/sidecar_manager.sh 7 on

# 3. Lokales Gedächtnis im Terminal verwalten (list | add | search | delete | reset-defaults):
/home/clemi/Projekte/LLM/scripts/memory.sh list

# 4. Direkte Websuche im Terminal:
/home/clemi/Projekte/LLM/scripts/suche.sh "Suchbegriff"

# 5. GPU-Modus umschalten (230W Performance -24°C Hotspot vs. 200W Silent):
/home/clemi/Projekte/LLM/scripts/set-gpu-mode-performance.sh
/home/clemi/Projekte/LLM/scripts/set-gpu-mode-daily.sh
```

---

## 💻 3. Wie nutze ich OpenCode CLI vom Laptop aus? (Inkl. Nextcloud-Sync)

Die ausführliche Netzwerk- und Remote-Dokumentation liegt in:
* [`agent-cli/docs/04_NETZWERK_TAILSCALE_CLOUDFLARE_DATENSCHUTZ.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/04_NETZWERK_TAILSCALE_CLOUDFLARE_DATENSCHUTZ.md)
* [`agent-cli/docs/06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md)

Du hast vom Laptop aus **3 Wege** (Voraussetzung: Tailscale ist auf dem Laptop aktiv):

### Weg 1 (Empfohlen & schnellster Start): Per SSH/Tmux direkt auf `clemi-pc` arbeiten
* **Vorteil:** Du musst auf dem Laptop **nichts installieren** (0 % CPU/RAM/Akku-Verbrauch auf dem Laptop). Wenn du den Laptop zuklappst, arbeitet der Agent auf `clemi-pc` im Tmux-Fenster einfach weiter!
* **Befehl auf dem Laptop:**
  ```bash
  ssh clemi@<TAILSCALE_IP_VON_CLEMI_PC> -t "/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh tmux"
  ```

### Weg 2 (Beste IDE-Oberfläche auf dem Laptop): VS Code Remote-SSH
* Öffne **VS Code** auf deinem Laptop -> Installiere die Extension **`Remote - SSH`** -> Verbinde dich mit `clemi@<TAILSCALE_IP_VON_CLEMI_PC>` -> Öffne den Ordner `/home/clemi/Projekte/LLM`.
* Starte unten im integrierten VS-Code-Terminal `./agent-cli/scripts/start_agent_session.sh`. Du bedienst OpenCode im Terminal und siehst alle Datei-Diffs grafisch auf dem Laptop!

### Weg 3 (Lokale Projekte auf der Laptop-SSD bearbeiten + AMD W7800 auf `clemi-pc` als GPU nutzen!)
**Wie sinnvoll ist das?**  
**Extrem sinnvoll!** Wenn du ein Projekt direkt auf der SSD deines Laptops hast (z. B. ein eigenes Repo oder Skripte auf dem Laptop), willst du, dass OpenCode die **lokalen Dateien auf dem Laptop** liest/editiert und lokale Tests auf dem Laptop ausführt – aber die **Rechenarbeit (30B Q8 mit `64k`, Speed mit `128k` oder 72B Speculative mit `33,6 t/s`) komplett auf der AMD Radeon PRO W7800 (48 GB) von `clemi-pc`** stattfindet!

#### ☁️ Wie das neue Nextcloud-Remote-Kit (`sync_to_nextcloud.sh`) das komplett automatisiert:
Weil auf `clemi-pc` die Dienste `llama-speedup` (`Port 5002`) und `SearXNG` (`Port 8081`) aus Sicherheitsgründen nur an `127.0.0.1` gebunden sind, nutzt unser Laptop-Launcher (`laptop-local-opencode.sh`) einen **automatischen, verschlüsselten SSH-Port-Tunnel über Tailscale** (`11434`, `5002`, `8081`).
Dadurch stehen dir auf dem Laptop in jedem lokalen Ordner **1:1 alle 5 Modi, alle `@Subagenten`, die `72B Speculative`-Modelle, `/suche` (SearXNG) und `/merke` (Gedächtnis)** zur Verfügung!

1. **Einmalig auf `clemi-pc` im Terminal ausführen (kopiert das Kit inkl. deiner echten Tailscale-IP nach `~/Nextcloud/LLM-Remote-Kit/`):**
   ```bash
   /home/clemi/Projekte/LLM/scripts/sync_to_nextcloud.sh
   ```
2. **Einmalig auf deinem Laptop im synchronisierten Nextcloud-Ordner ausführen:**
   ```bash
   cd ~/Nextcloud/LLM-Remote-Kit
   ./install-on-laptop.sh
   ```
   *(Installiert OpenCode auf dem Laptop, richtet `@planner`, `@coder`, `@tester`, `@reviewer`, SearXNG-MCP, Memory-MCP und die `laptop-opencode.json` ein und legt den globalen Befehl **`opencode-laptop`** an).*
3. **Tägliche Nutzung auf dem Laptop (in jedem beliebigen lokalen Projektordner auf dem Laptop!):**
   ```bash
   cd ~/Projekte/mein-laptop-projekt
   opencode-laptop
   ```
   ➔ Baut im Hintergrund automatisch den Tunnel zur W7800 auf `clemi-pc` auf, lässt dich zwischen **Modus 1 (`64k Q8`) bis Modus 5 (`70B/72B Speculative`)** wählen und arbeitet direkt auf deinen lokalen Laptop-Dateien!

---

## 🎯 4. 10 konkrete Use-Cases für OpenCode CLI & wie man sie optimal anwendet

### Schnellübersicht: Die 10 wichtigsten Use-Cases auf einen Blick

| Nr. | Use-Case | Empfohlener Modus & Sidecar | Befehl / Vorgehen im `opencode`-Chat |
| :---: | :--- | :--- | :--- |
| **1** | **Neues Feature sauber planen & bauen** | Modus `1` (`64k Q8`) + Sidecar `7` (`:4097`) | Erst `/plan <Aufgabe>` (Read-Only 3-Punkte-Plan), danach `@coder Setze den Plan um` |
| **2** | **Riesige Codebasis / lange Logs analysieren** | Modus `2` (`128k Speed`, 80,6 t/s) | `Lies alle Dateien in @ordner/ und analysiere...` (nutzt volle `131.072` Tokens Kontext) |
| **3** | **TDD-Bugfixing bis alle Tests grün sind** | Modus `1` (`64k Q8`) + Sidecar `3` (`pytest`) | `@coder Schreibe einen Pytest-Test und behebe den Bug, bis pytest 0 Fehler meldet` |
| **4** | **Aktuelle Doku / Fehlermeldung im Web suchen** | Jeder Modus (`SearXNG MCP`) | `/suche <Fehlermeldung oder Bibliothek>` -> danach `@coder Wende die Lösung an` |
| **5** | **Lokale Web-App im echten Browser testen** | Modus `1`/`2` + optional Sidecar `5` | `/webtest http://127.0.0.1:4097 — Prüfe Navigation und Browser-Konsole auf Fehler` |
| **6** | **Security-Audit & Docker/Firewall-Härtung** | Modus `5` (`70B Unzensiert`, Port 5002) | `/review Prüfe @docker-compose.yml auf Sicherheitslücken und Port-Exponierung` |
| **7** | **Architektur-Regeln dauerhaft speichern** | Jeder Modus (`0 MB VRAM Memory`) | `/merke <Wichtige Regel/Port>` (Abruf jederzeit mit `/erinnere <Begriff>` oder `/gehirn`) |
| **8** | **Risikofreies Refactoring ohne `main`-Gefahr** | Modus `1` + Sidecar `2` (`git diff`) | `@coder Arbeite im isolierten Worktree @agent-cli/projects/worktrees/coding/...` |
| **9** | **Vier-Augen-Großprojekt (70B Plan -> Q8 Code -> 70B Audit)** | Modus `6` (`Multi-Model-Profi`) | `./agent-cli/scripts/multimodel_project_workflow.sh pipeline "<Aufgabe>"` |
| **10** | **Nahtloser Handoff Schreibtisch -> Laptop / Handy** | Modus `7` (`Tmux`) / Port `4096` | Am PC starten -> unterwegs per Laptop-SSH oder Handy-Browser (`:4096`) fortsetzen |

---

Hier sind die **10 wichtigsten Anwendungsfälle** im Detail – jeweils mit dem optimalen Modus, Werkzeug und fertigem Prompt-Muster:

### Use-Case 1: Neues Feature oder Modul sauber planen & umsetzen (Plan-First-Pattern)
* **Wann:** Du möchtest ein neues Skript, einen Service oder ein Feature bauen, ohne dass der Agent blind drauflos editiert.
* **Bester Modus:** **Modus `1` (`Coding Quality 64k`)** (oder **Modus `4` (`72B Speculative`)** bei sehr komplexer Architektur) + **Sidecar `7` (`Port 4097`)**.
* **Optimale Anwendung im Chat:**
  1. Schritt (Read-Only Plan erstellen):
     ```text
     /plan Analysiere @scripts/status.sh und erstelle einen 3-Punkte-Plan, um eine JSON-Export-Option (--json) zu ergänzen.
     ```
  2. Schritt (Umsetzung durch `@coder`):
     ```text
     @coder Setze die 3 Punkte aus dem Plan jetzt in scripts/status.sh um und teste das Skript mit --json.
     ```

### Use-Case 2: Riesiges Repository, Monorepo oder langes Logfile analysieren (`128k` Kontext)
* **Wann:** Ein Fehler steckt in tausenden Zeilen Code/Logs oder du willst ein ganzes Projekt auf einmal verstehen.
* **Bester Modus:** **Modus `2` (`Coding Speed 128k` — 80,6 t/s & 131.072 Tokens Kontext!)**.
* **Optimale Anwendung im Chat:**
  ```text
  Lies alle Dateien im Ordner @configs/ und @scripts/ ein und erstelle eine Übersicht aller verwendeten Umgebungsvariablen und Ports.
  ```

### Use-Case 3: Test-Driven Bugfixing mit Live-Pytest-Sidecar (TDD-Loop)
* **Wann:** Ein Python-Skript oder eine Funktion wirft Fehler und soll solange repariert werden, bis alle Unit-Tests grün sind.
* **Bester Modus:** **Modus `1` (`Coding Quality 64k`)** + **Sidecar `3` (`./scripts/sidecar_manager.sh 3 on`)**.
* **Optimale Anwendung im Chat:**
  ```text
  @coder Schreibe zuerst einen Pytest-Unit-Test für die Funktion parse_config inprojects/worktrees/testing/, führe pytest aus und behebe danach den Bug im Code, bis pytest 0 Fehler meldet.
  ```

### Use-Case 4: Aktuelle Bibliotheks-Dokus oder Fehlermeldungen anonym im Web recherchieren
* **Wann:** Du brauchst aktuelle Infos zu ROCm 6.4, Docker, Python 3.14 oder einer neuen API, die nicht im Trainingswissen des Modells sind.
* **Bester Modus:** Beliebiger Modus (`1`–`5`) über das integrierte **SearXNG MCP (`Port 8081`)**.
* **Optimale Anwendung im Chat:**
  ```text
  /suche PyTorch ROCm 6.4 Flash Attention RDNA3 W7800 environment variables
  ```
  *(Danach direkt im selben Chat: `@coder Übernimm die gefundenen Variablen in unser Startskript`).*

### Use-Case 5: Web-Oberflächen, Dashboards & Formulare automatisch im Browser testen
* **Wann:** Du hast eine lokale Web-App (FastAPI, Streamlit, Open WebUI, Sidecar) gebaut und willst prüfen, ob sie im echten Browser fehlerfrei lädt.
* **Bester Modus:** **Modus `1` oder `2`** + optional **Sidecar `5` (`./scripts/sidecar_manager.sh 5 on` für sichtbares Browserfenster)**.
* **Optimale Anwendung im Chat:**
  ```text
  /webtest http://127.0.0.1:4097 — Prüfe, ob die Navigation links alle Markdown-Dateien anzeigt und ob in der Browser-Konsole JavaScript-Fehler auftreten.
  ```

### Use-Case 6: Security-Audit, Firewall- & Konfigurations-Härtung (Red-Team-Check)
* **Wann:** Du willst Docker-Compose-Dateien, SSH-Configs, UFW-Regeln oder Skripte kompromisslos auf Sicherheitslücken prüfen lassen.
* **Bester Modus:** **Modus `5` (`70B Unzensiert — llama3.3-70b-abliterated-speculative`)**.
* **Optimale Anwendung im Chat:**
  ```text
  /review Prüfe @ollama-zugriff/open-webui/docker-compose.yml und @llm-optimierungen/spracheingabe-setup/docker-compose.yml auf Container-Breakout-Risiken, Port-Exponierung und fehlende Capabilities-Drops.
  ```

### Use-Case 7: Projektwissen & Architekturentscheidungen dauerhaft verankern
* **Wann:** Du triffst eine Entscheidung (z. B. Port-Vergabe, Datenbank-Pfad, Namenskonvention), die der Agent auch in 3 Wochen noch automatisch wissen muss.
* **Bester Modus:** Jeder Modus (nutzt das **0-MB-VRAM Dual-Gedächtnis** + optional `/gehirn` für Obsidian).
* **Optimale Anwendung im Chat:**
  ```text
  /merke Alle neuen Docker-Dienste im ai-network müssen an 127.0.0.1 gebunden werden und no-new-privileges:true setzen.
  ```

### Use-Case 8: Risiko-freies Refactoring im isolierten Git-Worktree
* **Wann:** Der Agent soll größere Umbauten an einem Projekt vornehmen, ohne deinen stabilen `main`-Branch zu gefährden.
* **Bester Modus:** **Modus `1` (`Coding Quality 64k`)** + **Sidecar `2` (`./scripts/sidecar_manager.sh 2 on` für Live-Git-Diff)**.
* **Optimale Anwendung im Chat:**
  ```text
  @coder Arbeite ausschließlich im isolierten Worktree @agent-cli/projects/worktrees/coding/. Refaktoriere dort die Fehlerbehandlung und zeige mir am Ende das git diff.
  ```

### Use-Case 9: Vollautomatische 4-Stufen-Großprojekt-Pipeline (Vier-Augen-Prinzip)
* **Wann:** Ein komplettes Modul soll von **DeepSeek 70B** geplant, von **Qwen3-Coder Q8** programmiert, getestet und von **Llama 3.3 70B** als unabhängigem Prüfer abgenommen werden.
* **Bester Modus:** **Modus `6` (`Multi-Model-Profi`)** oder direkt per Pipeline-Befehl im Terminal:
  ```bash
  /home/clemi/Projekte/LLM/agent-cli/scripts/multimodel_project_workflow.sh pipeline "Erstelle in projects/worktrees/coding/ ein Python-CLI-Tool zur Überwachung von Docker-Container-Healthchecks inkl. Unit-Tests"
  ```

### Use-Case 10: Unterwegs vom Smartphone oder Laptop aus weiterarbeiten (Handandoff)
* **Wann:** Du startest am Schreibtisch (`clemi-pc`) eine größere Aufgabe in Tmux (`Modus 7`) und möchtest unterwegs vom Sofa/Zug aus den Fortschritt prüfen oder den nächsten Befehl geben.
* **Optimale Anwendung:**
  * **Vom Laptop:** `ssh clemi@<TAILSCALE_IP> -t "/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh tmux"`
  * **Vom Android-Smartphone:** Im Browser **`http://<TAILSCALE_IP>:4096`** öffnen (oder ConnectBot/Termius-Shortcut antippen) -> Session auswählen -> Änderungen mit einem Fingertipp auf `Allow` freigeben!
