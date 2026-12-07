# ⚡ 13. Kompakt-Spickzettel, Laptop-/Handy-Remote-Guide & 10 OpenCode Use-Cases

> **Zweck dieses Dokuments:**
> 1. **Kompakter 1-Seiten-Spickzettel** über alle Funktionen (inkl. Wegweiser zu den Detail-Dokus).
> 2. **Kanonzentrale Schritt-für-Schritt-Anleitung für Laptop & Smartphone** (inkl. Nextcloud-Sync-Kit).
> 3. **10 konkrete Praxis-Use-Cases** mit der jeweils besten Modell-, Tool- und Subagenten-Kombination.
>
> **Host:** `clemi-pc` (`100.x.y.z` im Tailscale-WireGuard-Mesh) | AMD Radeon PRO W7800 (48 GB / 44,98 GiB netto) | 64 GB RAM

---

## 📚 1. Wegweiser: Welche bestehenden Dokus gibt es bereits?

| Thema | Bestehende Dokumentation | Wann lesen? |
| :--- | :--- | :--- |
| **🗺️ Grafische Gesamtübersicht** | [`SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md`](file:///home/clemi/Projekte/LLM/SYSTEM_LANDKARTE_UND_TOOL_MATRIX.md) | Visuelle Übersicht aller Schichten, Ports, 8 Sidecars & Roadmap |
| **🏗️ Neuaufbau „From Scratch"** | [`GESAMTDOKU_SETUP_VON_SCRATCH.md`](file:///home/clemi/Projekte/LLM/GESAMTDOKU_SETUP_VON_SCRATCH.md) | Komplett-Installation in 7 Phasen (Phase 0 bis 7) |
| **🏆 Kompletthandbuch (Befehle, Modelle, Pipeline, Sidecars, Autostart)** | [`08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md) | Alle Copy-Paste-Prompts, Multi-Model-Pipeline, 16 Skripte |
| **📅 Täglicher Workflow-Guide** | [`09_TAEGLICHER_PRAXIS_GUIDE_UND_TOOL_KOMBINATIONEN.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/09_TAEGLICHER_PRAXIS_GUIDE_UND_TOOL_KOMBINATIONEN.md) | Welches Tool für welche Aufgabe + Entscheidungsbaum |
| **🧠 Lokales Gedächtnis & Config** | [`10_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/10_LOKALES_GEDAECHTNIS_UND_DEFAULT_CONFIG.md) | `/merke`, `/erinnere`, `MEMORY.md` & Default-Profile |
| **🏗️ Große Projekte & Kontext-Strategie** | [`06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/06_PRAXIS_LEITFADEN_GROSSE_PROJEKTE_UND_BEDIENUNG.md) | 5 goldene Regeln, 32k/128k-Strategie, Stärken & Grenzen |
| **🔌 mcpo Gateway & OpenAPI-Tools** | [`mcpo-gateway-handbuch.md`](file:///home/clemi/Projekte/LLM/llm-optimierungen/docs/mcpo-gateway-handbuch.md) | REST-APIs als MCP-Tools (`127.0.0.1:9000`) |
| **🌐 Netzwerk, Tailscale & Cloudflare** | [`04_NETZWERK_TAILSCALE_CLOUDFLARE_DATENSCHUTZ.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/04_NETZWERK_TAILSCALE_CLOUDFLARE_DATENSCHUTZ.md) | Ports, Firewalls, Tunnel, Datenschutz |

---

## ⚡ 2. Kompakt-Spickzettel (Alle Funktionen auf 1 Seite)

### A. Aktuelles Modell-Portfolio: Vorhandene Ollama-Modelle, 3 Strata-Modelle & Port 5002

*(Alle Messwerte live auf der AMD Radeon PRO W7800 im Groß-Kontext-Benchmark ~13k Prefill verifiziert — siehe [`BENCHMARK_RESULTS.md`](file:///home/clemi/Projekte/LLM/llm-optimierungen/docs/BENCHMARK_RESULTS.md) & [`MODELLWAHL.md`](file:///home/clemi/Projekte/LLM/MODELLWAHL.md))*

| Engine / Kanal | Modell-ID in OpenCode | Architektur & Quantisierung | Speed (W7800)* | VRAM & Kontext | Primäre Stärke & Rolle |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **🧨 Strata 1 (`:8080`)** | **`strata/qwen3.8-flash-next`** *(alias `strata/strata`)* | 125B MoE (`UD-IQ4_XS`) + DFlash2 + Vision | **57,0 t/s** *(1.847 t/s PF)* | 44,2 GB · `128k` | **👑 Hard-Mode Flaggschiff:** Schwerste Architektur (`/plan`), komplexe Logik & Code-Review (LCB v6 91,9 %) |
| **🧨 Strata 2 (`:8080`)** | **`strata/qwen4-35b-a3b`** | 35B-A3B (`Balanced.strata` + PLE `Q8_0` + MTP + Engram) | **High-Speed HIP** | ~23–28 GB · `128k–1M` | **⚡ Strata Daily-Agent:** Schnelles Feature-Coding, Multimodal & riesige Kontexte mit minimalem VRAM |
| **🧨 Strata 3 (`:8080`)** | **`strata/inkling-2-mini`** | 26,4B 3x-Looped MoE (`SQ-20` + DFlash2) | **DFlash2-Turbo** | ~24 GB · `128k` *(1M)* | **🔁 Autonomer Repo-Fixer:** Mehrstufige TDD-/Pytest-Bugfix-Loops ohne endlose Think-Ketten (SWE 79,2 %) |
| **🦙 Ollama (`:11434`)** | **`ollama/qwen3_coder14b_16K`** *(Modus 4)* | 14,8B Dense (`Q5_K_M`) | **~30,6 t/s** *(993,6 t/s PF)*\*\* | 12,7 GB @ 16k · `40.960` nativ | **🎯 Lightweight Coder:** Minimale Latenz bei engem VRAM-Budget, `explore`-Alternative |
| **🦙 Ollama (`:11434`)** | **`ollama/llama3.3-70b-abliterated-speed`** | 70B Dense (`IQ4_XS`) | *Basisgewicht von Modus 6* | ~37 GB · `32k` | **🛡️ Unzensierte Zweitmeinung ohne Speculative** (Speculative-Variante auf `:5002` misst 16,7 t/s) |
| **🦙 Ollama (`:11434`)** | **`ollama/qwen3-coder-speed`** *(`small_model`/`explore`)* | 30B-A3B MoE (`Q4_K_M`) | **65,9–74,6 t/s** *(1.963 PF)* | 20,8–23,6 GB · `64k` | **🚀 Roh-Speed & Parallelbetrieb:** Schnelles Repo-Scannen & Coding **parallel zu ComfyUI** (~24 GB frei!) |
| **🦙 Ollama (`:11434`)** | **`ollama/qwen2.5vl:7b`** | 7B Vision-Language (`Q4_K_M`) | **61,7–64,7 t/s** *(1.881 PF)* | 8,9–9,8 GB · `32k` | **👁️ Leichtgewicht Vision/OCR:** UI-Screenshots, Fehlermeldungen, Beleg-/PDF-OCR neben anderen Tools |
| **🦙 Ollama (`:11434`)** | **`ollama/bge-m3`** | Embedding-Modell (`F16`) | *Vektor-Index* | ~1,2 GB · `8k` | **📚 Lokales RAG & Wissen:** Semantische Suche für Obsidian (`/gehirn`) & Open WebUI |
\*\* Die CSV-Zeile [`vergleichsmatrix_portfolio_2026.csv`](file:///home/clemi/Projekte/LLM/llm-optimierungen/docs/vergleichsmatrix_portfolio_2026.csv) nennt für `qwen3_coder14b_16K` noch `Q4_K_M` @ 16k – aktuell installiert ist `Q5_K_M` mit 40.960 Kontext (`ollama show`). Der Messwert stammt aus dem alten Q4_K_M-Stand.

| **🔓 Speedup (`:5002`)** | **`llama-speedup/llama3.3-70b-abliterated-speculative`** | 70B Dense (`IQ4_XS`) + 1B Speculative Draft | **14,3–16,7 t/s** *(+78 %)* | 41,6–42,5 GB · `32k` | **🛡️ Unzensiert & 2. Familie:** Pentesting, Red-Team-Audits (`@security`) & Vier-Augen-Review (Llama statt Qwen) |

> 💡 **Schnellsteuerung über [`./agent-cli/scripts/start_agent_session.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh) & `/models`:**  
> Im Launcher wählst du direkt deinen Single-Model-Modus (`0 s` Wechselzeit), das **Multi-Model-Profil (`7`)**, das **`Tmux Split-Studio` (`t`)**, den **`Sidecar-Manager` (`s`)**, **`Goose CLI` (`g`)**, **GPU-Boost (`9`)** oder **VRAM-Flush (`0`)**. Innerhalb einer laufenden OpenCode-Session schaltest du jederzeit per **`/models`** zwischen allen Ollama- und allen **3 Strata-Modellen** um (der `strata-ondemand-proxy.py` entlädt Ollama bei Anforderung eines Strata-Modells automatisch!).

### B. Alle Slash-Commands & `@Subagenten` im `opencode`-Chat

| Eingabe im Chat | Funktion |
| :--- | :--- |
| **`/plan <Aufgabe>`** *(oder `@planner`)* | Erstellt im **Read-Only-Modus** einen strukturierten 3-Punkte-Architekturplan (verändert garantiert keine Dateien). |
| **`@coder <Aufgabe>`** | Schreibt und editiert präzisen Produktions-Code (mit Diff-Vorschau vor dem Speichern). |
| **`/webtest <URL>`** *(oder `@tester`)* | Öffnet die URL mit dem lokalen **Playwright-Chromium**, klickt durch die UI und prüft DOM/Konsolenfehler. |
| **`/review <Datei>`** *(oder `@reviewer`)* | Führt im **Read-Only-Modus** ein Code- & Security-Audit durch (2. Modellfamilie). |
| **`/suche <Begriff>`** | Durchsucht anonym das Web über deinen lokalen **SearXNG-Server (`Port 8081`)**. |
| **`/merke <Fakt>`** | Speichert eine Regel/Entscheidung dauerhaft im **SQLite-Gedächtnis + `MEMORY.md` (`0 MB VRAM`)**. |
| **`/erinnere <Stichwort>`** | Durchsucht das lokale Langzeitgedächtnis (ohne Argument: alle Erinnerungen). |
| **`/gehirn <Stichwort>`** | Durchsucht/ergänzt dein **Obsidian Digital-Twin-Gedächtnis (`obsidian-twin` MCP)**. |
| **`/init` · `/compact` · `/undo` · `/export`** | `AGENTS.md` anlegen · Chat komprimieren · Änderung zurückrollen · sauberes Markdown ohne TUI-Rahmen. |
| **`Tab` / `@datei`** | Agenten-Rolle wechseln · Datei gezielt in den Prompt holen (spart Kontext). |

### C. Die wichtigsten Terminal-Kurzbefehle

```bash
# 1. Hauptmenü (Modi 1-8, t/s/g, GPU-Boost, VRAM-Flush):
/home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh

# 2. Großprojekt-Pipeline (Rollen-Spezialisierung oder 4-Phasen-Staffellauf):
/home/clemi/Projekte/LLM/agent-cli/scripts/multimodel_project_workflow.sh

# 3. Alle 8 Sidecars (status | all-on | all-off | <1..8> {on|off|toggle}):
/home/clemi/Projekte/LLM/agent-cli/scripts/sidecar_manager.sh status

# 4. Lokales Gedächtnis im Terminal (list | add | search | delete | reset-defaults):
/home/clemi/Projekte/LLM/agent-cli/scripts/memory.sh list

# 5. Direkte anonyme Websuche im Terminal (ohne LLM):
/home/clemi/Projekte/LLM/agent-cli/scripts/suche.sh "ROCm 6.4 Flash Attention RDNA3"

# 6. Thermik-, VRAM- & Port-Dashboard:
/home/clemi/Projekte/LLM/agent-cli/scripts/status.sh

# 7. VRAM gezielt freiräumen (--only-* sind Aliase: siebehalten genau ein Backend):
/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-ollama     # -> Ollama (11434) bekommt alles
/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-strata      # -> Strata HIP (:8080) bekommt alles
/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --for-speedup     # -> llama-speedup (:5002) bekommt alles
/home/clemi/Projekte/LLM/agent-cli/scripts/free_agent_vram.sh --all             # Komplett-Reset

# 8. GPU-Modus (230W Performance: +18 % Prefill, Hotspot -24 °C vs. 200W Silent):
/home/clemi/Projekte/LLM/scripts/set-gpu-mode-performance.sh
/home/clemi/Projekte/LLM/scripts/set-gpu-mode-daily.sh
```
> Die Skripte `sidecar_manager.sh`, `memory.sh`, `sync_to_nextcloud.sh`, `gpu-*/set-gpu-*` und `suche.sh` liegen zusätzlich als Symlink-Farm im Workspace-Root [`scripts/`](file:///home/clemi/Projekte/LLM/scripts/).

### D. Text aus OpenCode kopieren
1. **Maus im Terminal:** `Shift` gedrückt halten, markieren, `Strg + Shift + C` (umgeht den Maus-Scroll-Modus der TUI).
2. **Sauberer Markdown-Export ohne `┃`-Rahmen:** `/export`.
3. **Im Tmux-Studio:** `Strg + B` dann `[` (Copy-Modus, mit `q` beenden).
4. **Im Handy-/Laptop-Browser (`:4096`):** 1-Klick-Copy-Button über jedem Codeblock.

---

## 💻 3. Remote-Zugriff: Laptop & Smartphone (Kanon-Anleitung)

Es gibt **vier praxiserprobte Wege** – alle **100 % Ende-zu-Ende-verschlüsselt über Tailscale (`100.x.y.z`)**, ohne offene Router-Ports. Netzwerk-Details: [`04_NETZWERK_TAILSCALE_CLOUDFLARE_DATENSCHUTZ.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/04_NETZWERK_TAILSCALE_CLOUDFLARE_DATENSCHUTZ.md).

### Weg A (Empfohlen & schnellster Start): SSH + Tmux direkt auf `clemi-pc`
Deine W7800, Repositories und MCP-Server laufen auf `clemi-pc`. Vom Laptop genügt **ein Befehl** in eine persistente Tmux-Sitzung – du installierst **nichts** auf dem Laptop (0 % CPU/RAM/Akku):

```bash
# Auf dem Laptop (Terminal / PowerShell / iTerm2) bei aktivem Tailscale:
ssh clemi@100.x.y.z -t "/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh tmux"
```
* **Der Clou:** Laptop zugeklappt oder WLAN im Zug weg → OpenCode arbeitet auf `clemi-pc` **einfach weiter**; beim nächsten Attach siehst du das Ergebnis.

### Weg B (Beste IDE-Oberfläche): VS Code Remote-SSH
VS Code → Extension **`Remote - SSH`** → `clemi@100.x.y.z` → Ordner `/home/clemi/Projekte/LLM` öffnen → im integrierten Terminal `./agent-cli/scripts/start_agent_session.sh`. Du bedienst OpenCode im Terminal und siehst alle Datei-Diffs grafisch auf dem Laptop. *(Tipp: `code --disable-gpu` starten, damit VS Code 0 MB VRAM belegt.)*

### Weg C (Laptop-SSD als Arbeitsverzeichnis, W7800 als Gehirn) + Nextcloud-Remote-Kit
Der Quellcode liegt auf dem Laptop, die Rechenarbeit (30B/35B MoE mit bis zu 131k Kontext) soll auf der W7800 passieren?

Weil `llama-speedup` (`:5002`) und `SearXNG` (`:8081)` aus Sicherheitsgründen nur an `127.0.0.1` gebunden sind, baut der Laptop-Launcher `laptop-local-opencode.sh` automatisch einen **verschlüsselten SSH-Port-Tunnel über Tailscale** (`11434`, `5002`, `8081`). Dadurch hast du in **jedem** lokalen Laptop-Ordner alle Modi, alle `@Subagenten`, `/suche` und `/merke`.

1. **Einmalig auf `clemi-pc`** (kopiert das Kit inkl. deiner echten Tailscale-IP nach `~/Nextcloud/LLM-Remote-Kit/`):
   ```bash
   /home/clemi/Projekte/LLM/agent-cli/scripts/sync_to_nextcloud.sh
   ```
2. **Einmalig auf dem Laptop** im synchronisierten Nextcloud-Ordner:
   ```bash
   cd ~/Nextcloud/LLM-Remote-Kit && ./install-on-laptop.sh
   ```
   *(Installiert OpenCode, die Agenten `@planner`/`@coder`/`@tester`/`@reviewer`, SearXNG-MCP, Memory-MCP, `laptop-opencode.json` und den globalen Befehl **`opencode-laptop`**.)*
3. **Täglich auf dem Laptop** – in jedem beliebigen lokalen Projektordner:
   ```bash
   cd ~/Projekte/mein-laptop-projekt && opencode-laptop
   ```
* **Nur die Inferenz anzapfen** (ganz ohne Kit) geht auch: in `~/.config/opencode/opencode.json` **auf dem Laptop** `"baseURL": "http://100.x.y.z:11434/v1"` eintragen.

### Weg D (Smartphone): Browser, PWA oder SSH-App
**1. Browser / Android-PWA (bequemste Touch-Bedienung):**
```bash
# Einmalig auf clemi-pc (oder per SSH vom Handy):
/home/clemi/Projekte/LLM/agent-cli/scripts/remote_agent.sh web
# Dauerhaft beim Booten aktivieren:
/home/clemi/Projekte/LLM/agent-cli/scripts/autostart_remote_service.sh enable
sudo loginctl enable-linger clemi     # optional, damit der Dienst vor dem Login läuft
```
→ Auf dem Handy (Tailscale-App an) **`http://100.x.y.z:4096`** öffnen. Für Vollbild wie eine native App: Chrome-Menü (`⋮`) → **„Zum Startbildschirm hinzufügen"**.

**2. Vier erstklassige Android-Lösungen für 1-Tap-Zugriff:**

| Android-App / Methode | Besonderer Vorteil | Einrichtung für 1-Tap-Start |
| :--- | :--- | :--- |
| **1. OpenCode Web als PWA** *(Chrome / Brave)* | Touch-App ohne Terminal-Schrift; echte `Allow`/`Deny`-Buttons, 1-Klick-Copy | `http://100.x.y.z:4096` → Menü → „Zum Startbildschirm hinzufügen" |
| **2. ConnectBot / JuiceSSH** *(Play Store / F-Droid)* | Echte **Homescreen-Shortcuts (1-Tap-Icons)** | Host `clemi@100.x.y.z` + Startbefehl `.../remote_agent.sh tmux` → Widget auf Homescreen |
| **3. Termius** *(Play Store)* | Beste Spezial-Tasten (`Tab`, `Esc`, `Strg`, `/`, `@`), SFTP, Fingerabdruck-Login | Host `100.x.y.z`, User `clemi`, *Startup Snippet:* `.../remote_agent.sh tmux` |
| **4. Termux + Termux:Widget** *(F-Droid)* | Eigene Homescreen-Button-Leiste für OpenCode, VRAM-Flush, GPU-Boost | Skript nach `~/.shortcuts/` legen und als Widget ziehen |

### Troubleshooting: `Connection refused` vom Laptop / Smartphone
* **Ursache 1 (SSH, Port 22):** `openssh-server` fehlt auf `clemi-pc`:
  ```bash
  sudo apt update && sudo apt install -y openssh-server && sudo systemctl enable --now ssh
  ```
* **Ursache 2 (Web-UI, Port 4096):** `opencode web` läuft noch nicht → `autostart_remote_service.sh enable` (Status: `systemctl --user status opencode-web.service`).
* **Ursache 3 (Tailscale):** `tailscale status | grep clemi-pc` – ohne Mesh-Route ist `100.x.y.z` nicht erreichbar.

### Architektur-Diagramm (kopierbar)

```text
+===================================================================================+
| 1. REMOTE-GERÄTE (Unterwegs: Smartphone, Tablet, Laptop)                          |
|  [Smartphone Browser]        [Smartphone SSH-App]           [Remote-Laptop]       |
|  http://100.x.y.z:4096       1-Tap SSH + Tmux Attach        SSH+Tmux / VS Code    |
+--------------------+-------------------+--------------------------+--------------+
                     +-------------------+--------------------------+
                                         v
+===================================================================================+
| 2. TAILSCALE WIREGUARD MESH VPN (E2E verschlüsselt, 0 offene Router-Ports)        |
|    Ziel-Knoten: clemi-pc (100.x.y.z) | Optional: openwebui.deine-domain.de        |
+-------------------------------------------+---------------------------------------+
                        | (Port 4096)                  | (Port 22 SSH)
                        v                              v
+===================================================================================+
| 3. WORKSTATION CLEMI-PC (AMD Radeon PRO W7800 - 44,98 GiB VRAM)                   |
|  [OpenCode Web-Server (systemd Autostart)]     [Persistente Tmux-Session]         |
|                        \                       /                                  |
|                         +----------+----------+                                   |
|                                    v                                              |
|          [OpenCode Core + Subagents (@planner / @coder / @tester / @reviewer)]     |
|              | (Inferenz 14-75 t/s)                             | (Edits)         |
|              v                                                   v                 |
|  [Ollama :11434 · Strata HIP :8080 · llama-speedup :5002]  [Git Worktrees]        |
|  - Ollama: qwen3-coder-speed · qwen3_coder14b_16K          - worktrees/coding/     |
|            qwen2.5vl:7b · bge-m3 · 70b-abliterated-speed   - worktrees/testing/    |
|  - 3x Strata: qwen3.8-flash-next (125B) · qwen4 · inkling  - worktrees/review/     |
|  - Port 5002: llama3.3-70b-abliterated-speculative                                 |
+------------------------------------------------------------------------+----------+
                                                                         | git push
+===================================================================================+
| 4. GIT BACKUP & GERÄTE-SYNC: projects/remote-backup.git · GitHub · Nextcloud      |
+===================================================================================+
```

---

## 🎯 4. Aktualisierte Use-Cases-Tabelle (Vorhandene Ollama- & 3 Strata-Modelle)

### Schnellübersicht: Welches Modell & Tool für welchen Use-Case?

| Nr. | Use-Case | 🥇 Beste Wahl (Primär-Modell) | 🔄 Alternative (Ollama ⇄ Strata) | Sidecar | Befehl / Vorgehen im Chat |
| :---: | :--- | :--- | :--- | :---: | :--- |
| **1** | **Schwere System-Architektur, Algorithmen & `/plan`** | **`strata/qwen3.8-flash-next`** *(Strata 1 · 125B · 57,0 t/s · 128k)* | `strata/qwen4-35b-a3b` *(gleiches Backend, kein VRAM-Reload)* | Sidecar `7` (`:4097`) | `/plan <Aufgabe>` *(läuft automatisch über `strata/strata`)* → danach `@coder` |
| **2** | **Tägliches Feature-Coding, Build & Tool-Calling** | **`strata/qwen4-35b-a3b`** *(Modus 1 · Balanced + PLE `Q8_0` + MTP + Engram · Multimodal)* | **`ollama/qwen3-coder-speed`** *(74,6 t/s · 20,8 GB @ 32k · parallel zu ComfyUI)* | Sidecar `1` + `2` (`t`) | Direkt im `build`-Agenten coden oder `@coder Setze Feature X um` |
| **3** | **Autonome Multi-Step Repo-Bugfixes & TDD-Pytest-Loop** | **`strata/inkling-2-mini`** *(Strata 3 · SQ-20 + DFlash2 · SWE 79,2%)* | **`ollama/qwen3-coder-speed`** *(schneller TDD-Loop, native 262k)* | Sidecar `3` (`pytest`) | `/models` → Inkling wählen → `Schreibe Pytest-Test und fixe den Bug bis 0 Fehler` |
| **4** | **Riesige Codebasen / Monorepos & 128k–1M Langkontext** | **`strata/qwen4-35b-a3b`** *(MTP + Engram, 131k)* | `strata/qwen3.8-flash-next` *(131k bei schwerer Logik)* | — | `Lies alle Dateien in @ordner/ ein und erstelle eine Abhängigkeits-Analyse …` |
| **5** | **Schnelles Repo-Scannen (`explore`) & Coding parallel zu ComfyUI** | **`ollama/qwen3-coder-speed`** *(65,9–74,6 t/s · nur ~21–23,6 GB VRAM!)* | `ollama/qwen2.5vl:7b` *(9,8 GB VRAM bei reinem OCR/Chat)* | Sidecar `1` (`gpu`) | Lässt ~24 GB VRAM auf der W7800 frei für parallele Bildgenerierung in ComfyUI! |
| **6** | **UI-Screenshots, Visuelles Debugging & PDF-/Beleg-OCR** | **`ollama/qwen2.5vl:7b`** *(64,7 t/s · nur 8,9 GB VRAM · schnellstes OCR)* | `strata/qwen4-35b-a3b` *(multimodal)* oder `strata/qwen3.8-flash-next` *(tiefere Bild-Logik)* | Sidecar `8` (`:8090`) | Screenshot/Bild übergeben: `Analysiere diesen UI-Fehler / extrahiere Tabelle als JSON` |
| **7** | **Lokale Web-Apps im echten Browser testen (Playwright)** | **`ollama/qwen3-coder-speed`** *(`@tester`/`explore`-Default · stabiles Tool-Calling)* | `strata/qwen4-35b-a3b` | Sidecar `5` (`browser`) | `/webtest http://127.0.0.1:4097 — Prüfe Navigation und Browser-Konsole` |
| **8** | **Anonyme Web-Recherche zu aktuellen APIs / ROCm / Docs** | **Aktives Arbeitsmodell** *(z. B. `strata/qwen4-35b-a3b` + SearXNG MCP)* | `ollama/qwen3-coder-speed` *(74,6 t/s Schnellzusammenfassung)* | — | `/suche <Fehlermeldung/API>` *(oder im Terminal `./scripts/suche.sh "..."`)* |
| **9** | **Lokales Wissen, Obsidian Digital-Twin & Vektor-RAG** | **`ollama/bge-m3`** *(Embeddings, 1,2 GB)* + **`strata/qwen4-35b-a3b`** | SQLite Zero-VRAM Memory (`MEMORY.md`, `0 MB VRAM`) | Sidecar `7` (`:4097`) | `/gehirn <Thema>` *(Obsidian 3-Ebenen-Suche)* · `/merke <Regel>` · `/erinnere` |
| **10** | **Unzensiertes Security-Audit, Pentesting & Red-Teaming** | **`llama-speedup/llama3.3-70b-abliterated-speculative`** *(`:5002` · 16,7 t/s)* | `@security` Subagent *(nutzt automatisch Port 5002 Speculative)* | Sidecar `4` (`speed`) | `@security Prüfe @docker-compose.yml auf Container-Breakout & offene Sockets` |
| **11** | **Vier-Augen-Großprojekt (Alle Spezialisten kombiniert)** | **`strata/qwen3.8-flash-next`** (Plan) → **`inkling-2-mini`** / **`qwen4`** (Code) → **`qwen3-coder-speed`** (Code/Tests) → **`llama3.3-70b-spec`** (Audit) | Modus `7` (`multimodel_project_workflow.sh`) | Sidecar `2` + `7` | Plan (125B) → Multi-File-Bau im `coding/`-Worktree → unabhängiges 70B-Llama-Audit |
| **12** | **Nahtloser Geräte-Handoff (Schreibtisch → Laptop / Handy)** | **`strata/qwen4-35b-a3b`** *(läuft auf `clemi-pc` weiter)* | `ollama/qwen3-coder-speed` *(maximale Antwortgeschwindigkeit mobil)* | Port `4096` Web-UI | Am PC in Tmux (`t`) starten → per Laptop (`opencode-laptop` / SSH) oder Handy (`:4096`) steuern |

---

### Details & Copy-Paste-Prompt-Muster zu den wichtigsten Workflows

**1 · Hard-Mode Plan-First-Pattern (`strata/qwen3.8-flash-next` 125B → `strata/qwen4-35b-a3b`)**
```text
/plan Analysiere @agent-cli/scripts/status.sh und erstelle einen 3-Punkte-Plan, um eine JSON-Export-Option (--json) zu ergänzen.
@coder Setze die 3 Punkte aus dem Plan jetzt in scripts/status.sh um und teste das Skript mit --json.
```
*(In `configs/opencode.json` nutzt `/plan` automatisch `strata/qwen3.8-flash-next` – Alias `strata/strata`, 125B Flash-Next – und `build` dein `strata/qwen4-35b-a3b`; `@coder` bekommt im Multi-Model-Modus `strata/inkling-2-mini`.)*

**2 · Autonomer TDD-Bugfix-Loop mit Inkling 2 Mini (`strata/inkling-2-mini`)** (`./scripts/sidecar_manager.sh 3 on`)
```text
@coder Schreibe zuerst einen Pytest-Unit-Test für parse_config in projects/worktrees/testing/, führe pytest aus und behebe danach den Bug im Code iterativ, bis pytest 0 Fehler meldet.
```

**3 · Riesiges Repository / langes Logfile (`strata/qwen4-35b-a3b` mit 131k Kontext)**
```text
Lies alle Dateien in @configs/ und @scripts/ ein und erstelle eine vollständige Matrix aller verwendeten Umgebungsvariablen, Ports und Abhängigkeiten.
```

**4 · Schnelles Coding parallel zu ComfyUI (`ollama/qwen3-coder-speed` @ ~21–23,6 GB VRAM)**
```text
/models   (-> ollama/qwen3-coder-speed wählen, lässt ~24 GB VRAM für ComfyUI frei)
Optimiere das Batch-Skript @image-video-setup/scripts/folder_images_to_videos.py für sauberes Fehler-Logging.
```

**5 · Screenshot- & OCR-Analyse (`ollama/qwen2.5vl:7b` oder multimodal mit `strata/qwen4-35b-a3b`)**
```text
Analysiere den Screenshot @fehler_ui.png, lies alle Fehlermeldungen exakt per OCR aus und zeige die passende Korrektur im Frontend-Code.
```

**6 · Anonyme Web-Recherche + Umsetzung (`SearXNG MCP` Port 8081)**
```text
/suche PyTorch ROCm HIP gfx1100 Flash Attention environment variables 2026
```

**7 · Browser-Test lokaler Web-Apps (`@tester` mit `ollama/qwen3-coder-speed` + Playwright)** (`./scripts/sidecar_manager.sh 5 on` für sichtbares Fenster)
```text
/webtest http://127.0.0.1:4097 — Prüfe, ob die Navigation alle Markdown-Dateien anzeigt und ob JavaScript-Fehler in der Konsole auftreten.
```

**8 · Unzensiertes Red-Team-/Security-Audit (`@security` mit `llama3.3-70b-abliterated-speculative` auf Port 5002)**
```text
@security Prüfe @ollama-zugriff/open-webui/docker-compose.yml und @llm-optimierungen/docker-compose.mcpo.yml aus Angreifersicht auf Container-Breakout-Risiken, Port-Exponierung und fehlende Capabilities-Drops.
```

**9 · Wissen dauerhaft speichern & Obsidian-Gehirn abfragen (`local-memory` + `obsidian-twin` + `bge-m3`)**
```text
/merke Alle neuen Docker-Dienste im ai-network müssen an 127.0.0.1 gebunden werden und no-new-privileges:true setzen.
/gehirn Docker Sicherheit und Port-Architektur
```

**10 · Vier-Augen-Großprojekt im isolierten Git-Worktree (`Flash-125B` → `Inkling 2 Mini` → `Qwen3-Coder-Speed` → `Llama 70B`)**
```bash
/home/clemi/Projekte/LLM/agent-cli/scripts/multimodel_project_workflow.sh pipeline
```
Ablauf: Phase 1 `@planner` (`strata/qwen3.8-flash-next` 125B) → Phase 2 Multi-File-Bau (`strata/inkling-2-mini`) → Phase 3 Tests (`@tester` auf `ollama/qwen3-coder-speed`) → Phase 4 unabhängiges Vier-Augen-Audit (`llama3.3-70b-abliterated-speculative`, 2. Modellfamilie Llama). Details in [`08_KOMPLETTHANDBUCH_…`](file:///home/clemi/Projekte/LLM/agent-cli/docs/08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md).
