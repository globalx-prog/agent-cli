# 🌳 Git Worktrees & Multi-Agenten-Workflow
## Konfliktfreie, parallele Softwareentwicklung durch isolierte Dateisystem-Branches

> **Grundsatz:** Mehrere KI-Agenten dürfen niemals gleichzeitig im selben Dateisystem-Verzeichnis dieselben Dateien bearbeiten.  
> **Lösung:** Git Worktrees koppeln getrennte Dateipfade an separate Git-Branches desselben Repositories.

---

## 🏛️ 1. Arbeitsbereich-Architektur

```text
/home/clemi/Projekte/LLM/agent-cli/
├── .git/                           ──► Haupt-Repository (Branch: main)
│
└── projects/
    ├── remote-backup.git/          ──► Lokales Bare-Remote Backup
    └── worktrees/
        ├── coding/                 ──► Branch: agent/coding   (@coder: Implementierung)
        ├── testing/                ──► Branch: agent/testing  (@tester: Pytest & Playwright)
        └── review/                 ──► Branch: agent/review   (@reviewer: Vier-Augen-Audit)
```

Jedes dieser Verzeichnisse ist ein eigenständiger Ordner auf deiner NVMe-SSD, teilt sich aber die identische `.git`-Objektdatenbank.

---

## 🚀 2. Automatisierte Einrichtung der Worktrees

Das Skript [`scripts/setup_worktrees.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/setup_worktrees.sh) richtet die Struktur automatisch ein:

```bash
cd /home/clemi/Projekte/LLM/agent-cli
./scripts/setup_worktrees.sh
```

---

## 🏆 3. Die zwei Großprojekt-Abläufe (Schnell vs. Maximale Qualität)

Du kannst jedes größere Projekt auf zwei Arten durch die Worktrees steuern:

### Variante A: Single-Model-Durchlauf (Modi 1–6 — 0s Wechselzeit)
* **Wann nutzen:** Für normale Features und schnelle Iterationen.
* **Modell-Empfehlung für großen Kontext:** **Modus 1 (`strata/qwen4-35b-a3b` mit `131k Kontext` & `91,9 t/s`)** oder **Modus 3 (`ollama/qwen3-coder-speed` mit `64k Kontext` & `74,6 t/s`)**.
* **Vorteil:** Alle Rollen (`@planner`, `@coder`, `@tester`, `@reviewer`) nutzen dasselbe Modell im VRAM – **0,0 Sekunden Wartezeit** beim Rollenwechsel!

---

### Variante B: Multi-Model-Großprojekt-Ablauf (Modus 7 / `multimodel_project_workflow.sh`)
* **Wann nutzen:** Für komplexe Großprojekte, neue Architekturen und sicherheitskritischen Code.
* **Prinzip:** Jede Projektphase nutzt das dafür stärkste Spezialmodell – und das abschließende Review erfolgt im **echten Vier-Augen-Prinzip durch eine zweite Modellfamilie (Llama 70B prüft Qwen-Code)**!
* **Pipeline-Reihenfolge (`pipeline`-Unterbefehl):** P1 `strata/qwen3.8-flash-next` (`:8080`) → P2 `strata/inkling-2-mini` (`:8080`) → P3 `ollama/qwen3-coder-speed` (`:11434`) → P4 `llama-speedup/llama3.3-70b-abliterated-speculative` (`:5002`); P1→P2 bleibt im Strata-Proxy, zwischen P2→P3 und P3→P4 räumt `free_agent_vram.sh --for-ollama` bzw. `--for-speedup` den VRAM frei.

#### 1-Klick-kopierbares ASCII-Ablaufdiagramm (Großprojekt-Pipeline)

```text
+===================================================================================+
| SCHRITT 1: ARCHITEKTUR & PLAN.md (@planner)                                       |
| Modell:    strata/qwen3.8-flash-next (125B | Port 8080 | 57,0 t/s)               |
| Aktion:    Analysiert Projektstruktur & schreibt modulare Checkliste in PLAN.md   |
+-----------------------------------------+-----------------------------------------+
                                          | (kein Backend-Wechsel: Strata-Proxy bleibt aktiv)
                                          v
+===================================================================================+
| SCHRITT 2: 131k GROSSKONTEXT-ANALYSE & GRUNDGERÜST (Build im coding/-Worktree)    |
| Modell:    strata/inkling-2-mini (SQv2-20 Looped MoE | 131.072 Ctx | Vision)    |
| Aktion:    Liest bis zu 131k Tokens Code ein & erstellt alle Module laut PLAN.md  |
+-----------------------------------------+-----------------------------------------+
                                          | (free_agent_vram.sh --for-ollama)
                                          v
+===================================================================================+
| SCHRITT 3: E2E-TESTS & FEINSCHLIFF (@tester & @coder)                            |
| Modell:    ollama/qwen3-coder-speed (74,6 t/s + Playwright E2E)                 |
| Aktion:    Feinschliff im coding/-Worktree + pytest & /webtest im testing/-Tree   |
+-----------------------------------------+-----------------------------------------+
                                          | (free_agent_vram.sh --for-speedup)
                                          v
+===================================================================================+
| SCHRITT 4: UNABHÄNGIGES 70B VIER-AUGEN-REVIEW (@reviewer im review/-Worktree)     |
| Modell:    llama3.3-70b-abliterated-spec (Llama 70B statt Qwen! | 16,7 t/s)       |
| Aktion:    Prüft git diff main..agent/coding unzensiert auf Bugs & Security       |
+-----------------------------------------+-----------------------------------------+
                                          |
                                          v
+===================================================================================+
| SCHRITT 5: MERGE & PUSH                                                           |
| Befehl:    git checkout main && git merge agent/coding && git push origin main    |
+===================================================================================+
```

#### Vertikales Mermaid-Diagramm (`flowchart TD`)

```mermaid
flowchart TD
    S1["1. Architektur & PLAN.md (@planner)<br/>Modell: strata/qwen3.8-flash-next (125B IQ4_XS, Proxy Port 8080, 57,0 t/s)"]
    S2["2. 131k Grosskontext & Geruest (Build)<br/>Modell: strata/inkling-2-mini (SQv2-20 Looped MoE, 131k Ctx)<br/>Worktree: projects/worktrees/coding"]
    S3["3. Playwright-Tests & Feinschliff (@tester / @coder)<br/>Modell: ollama/qwen3-coder-speed (74,6 t/s)<br/>Worktree: projects/worktrees/testing"]
    S4["4. Vier-Augen-Audit durch 2. Modellfamilie (@reviewer)<br/>Modell: Llama 3.3 70B Abliterated<br/>Worktree: projects/worktrees/review"]
    S5["5. Merge in main & Push zu Git-Remotes"]

    S1 -->|PLAN.md erstellt| S2
    S2 -->|Module angelegt| S3
    S3 -->|Pytest & Playwright gruen| S4
    S4 -->|Freigabe erteilt| S5
```

#### Startbefehle für den Großprojekt-Ablauf:
```bash
# Interaktives Menü für den Multi-Model-Großprojekt-Workflow:
./scripts/multimodel_project_workflow.sh

# Oder direkt den geführten 4-Phasen-Staffellauf starten:
./scripts/multimodel_project_workflow.sh pipeline
```

---

## 🧹 4. Bereinigung & Zurücksetzen

Nach Abschluss eines Features können die Worktrees schnell zurückgesetzt oder aufgeräumt werden:

```bash
# Aktive Worktrees anzeigen:
git worktree list

# Worktree entfernen (Dateien löschen, Repository bleibt intakt):
git worktree remove worktrees/coding
git worktree prune
```

