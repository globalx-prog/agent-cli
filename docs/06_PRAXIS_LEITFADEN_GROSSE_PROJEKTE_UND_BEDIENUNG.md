# 🏗️ Praxis-Leitfaden: Große Projekte – Kontextstrategie, Multi-Model-Ablauf & Systemgrenzen

> **Host:** `clemi-pc` (`100.x.y.z` im Tailscale-WireGuard-Mesh) | AMD Radeon PRO W7800 (48 GB / **44,98 GiB** netto) | 64 GB RAM
> **Zweck:** Dieses Dokument behandelt ausschließlich **große Software-Projekte & Kontext-Strategie**. Alle **Remote-Zugriffe (Laptop/Handy)** sind kanonisch in [`13_KOMPAKT_SPICKZETTEL_USE_CASES_UND_LAPTOP_REMOTE.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/13_KOMPAKT_SPICKZETTEL_USE_CASES_UND_LAPTOP_REMOTE.md) zusammengefasst, alle **Befehle & Copy-Paste-Prompts** in [`08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md).

---

## 🏗️ 1. Die 5 goldenen Regeln für große Repositories

1. **Kontext-Bandbreite nach Aufgabe wählen:** `qwen3-coder-speed` (`Q4_K_M`, 30B-A3B MoE) belegt nur ~20,8 GB VRAM bei 32k und liefert **74,6 t/s** – dadurch bleibt genug Spiel für sehr große Kontextfenster (konfiguriert bis `262.144`, praxisnah **128k**). Für Q8-Präzision stattdessen `qwen3.8-27b-daily` (`Q8_0`, 131k, 14,2 t/s).
2. **Subagenten isolieren den Kontext automatisch:** Jeder Aufruf von `@planner`, `@coder`, `@tester` oder `@reviewer` startet ein **eigenes, leeres Kontextfenster**. Liest ein Subagent 15.000 Tokens an Dateien, werden sie nach der Antwort verworfen – dein Haupt-Chat erhält nur die kompakte Zusammenfassung.
3. **`/init` & `AGENTS.md` nutzen:** Einmalig `/init` im Projekt ausführen. Die erzeugte `AGENTS.md` dient als permanente Architektur-Landkarte auf der SSD und spart bei jeder Folgeaufgabe tausende Tokens.
4. **`PLAN.md` als externes Gedächtnis:** Lass `@planner` größere Aufgaben in eine `PLAN.md` mit Checkboxen (`- [ ] Modul 1`) schreiben und nach jedem Schritt abhaken – so überlebt der Fortschritt auch einen Kontext-Reset.
5. **`/compact` nach jedem Meilenstein:** Sobald ein Teil-Feature fertig ist, `/compact` tippen (komprimiert ~25k Chat-Tokens auf ~1k).

### Kontext-Dimensionierung auf 44,98 GiB VRAM

| Ziel | Modus / Modell | Kontext | Gemessenes Tempo | Footprint (GGUF auf SSD / VRAM) |
| :--- | :--- | :---: | :---: | :--- |
| Monorepo / Riesen-Logs scannen | `3` `qwen3-coder-speed` (`Q4_K_M`) | 64k konfig. (262k nativ) | **65,9 t/s** @ 64k (74,6 t/s @ 32k) | 23,6 GB @ 64k (KV `q8_0`) |
| Tagesarbeit & multimodale Aufgaben | `1` `strata/qwen4-35b-a3b` (Balanced) | 131k | Strata-On-Demand (High-Speed HIP) | 42 GB Gewichte (gemessen) |
| Leichtgewichtig / minimale Latenz | `4` `qwen3_coder14b_16K` (`Q5_K_M`) | 40k nativ | **~30,6 t/s** (993 t/s Prefill) | 10 GB Gewichte |
| Schwerste Logik & Algorithmen | `5` `strata/qwen3.8-flash-next` (`IQ4_XS` 125B, ≡ `strata/strata`) | 131k | **57,0 t/s** (1847 t/s Prefill) | 88 GB Gewichte (3 Shards) |
| Security-Audit (unzensiert) | `6` `llama3.3-70b-abliterated-speculative` | 32k | **16,7 t/s** (+78 % durch Speculative) | 41,6 GB |

> **Gewichtsgröße ≠ VRAM-Belegung:** Die GB-Werte für `strata/qwen4-35b-a3b` (42 GB), `strata/inkling-2-mini` (20 GB) und `strata/qwen3.8-flash-next` (88 GB über 3 Shards) sind gemessene GGUF-Größen auf der SSD (`du -sh Strata-data/models/...`). Wie viel davon tatsächlich im VRAM liegt, steuert der On-Demand-Proxy über `--resident-budget-gib 43`, `--kv int8`, `--kv-resident 32768` und `--vram-reserve-mib 1536` (Expert-Caching `auto`).

> **KV-Cache nicht vergessen:** `OLLAMA_KV_CACHE_TYPE=q8_0` in `ollama.service` halbiert den Kontext-Speicher gegenüber `f16`; `OLLAMA_MAX_LOADED_MODELS=1` hält den VRAM frei. Details in [`02_HARDWARE_UND_VRAM_STRATEGIE_W7800.md`](file:///home/clemi/Projekte/LLM/agent-cli/docs/02_HARDWARE_UND_VRAM_STRATEGIE_W7800.md).

---

## 🔄 2. Der 4-Phasen-Ablauf mit unterschiedlichen Spezialmodellen

Für maximale Ergebnisqualität statt „ein Modell für alles" → **Modus `7`** in `start_agent_session.sh` oder direkt [`multimodel_project_workflow.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/multimodel_project_workflow.sh):

| Phase | Modell | Aufgabe |
| :--- | :--- | :--- |
| **1 – Architektur** | `strata/qwen3.8-flash-next` *(125B, Strata-Proxy `:8080`)* | Entwirft `PLAN.md` mit Modul-Schnittstellen (Read-Only) |
| **2 – 131k Multi-File-Gerüst** | `strata/inkling-2-mini` (SQv2-20 Looped MoE + Vision, SWE 79,2 %) | Liest große Dateibäume, baut die Grundstruktur im `coding/`-Worktree |
| **3 – Präzisions-Coding & Tests** | `ollama/qwen3-coder-speed` (Rolle `@tester`, native 262k) | Feinschliff, `pytest`, Playwright-Browsertests (`/webtest`) |
| **4 – Vier-Augen-Audit** | `llama3.3-70b-abliterated-speculative` (`:5002`) | Unabhängige **zweite Modellfamilie** prüft das Git-Diff |

**Warum das besser ist:**
* **Kein Self-Bias:** Ein Llama-70B-Modell findet im Qwen-Coder-Code deutlich mehr Edge-Cases als das Schreib-Modell selbst.
* **Arbeitsteilung nach Hardware-Stärke:** Kontext-Breite (Planung) ⇄ Logik-Tiefe (Architektur) ⇄ Präzision (Code/Tests).
* **Kosten:** Jeder Phasenwechsel lädt ein anderes GGUF nach (~10–15 s von der SSD) – deshalb für Alltagsaufgaben bei den Single-Model-Modi `1`–`6` bleiben (0 s Reload dank `small_model`-Gleichheit).

Copy-Paste-Prompte für alle 4 Phasen: [`08_KOMPLETTHANDBUCH_…`, Abschnitt 4](file:///home/clemi/Projekte/LLM/agent-cli/docs/08_KOMPLETTHANDBUCH_WORKFLOWS_MODELLE_UND_ERWEITERUNGEN.md).

---

## ⚖️ 3. Stärken vs. Verzicht (Zusammenfassung)

### ✅ Was ist richtig stark?
* **100 % Datenschutz & Zero-Egress:** Kein Byte Quellcode oder `.env`-Secret verlässt dein System (`webfetch: deny`, Websuche nur über lokales SearXNG).
* **0,00 € laufende API-Kosten:** Unbegrenzte Agenten-Läufe, Refactorings und Test-Schleifen.
* **Zensurfreie Security-Audits:** Jederzeit umschaltbar auf `llama3.3-70b-abliterated-speculative` (Modus `6`).
* **Hohe MoE-Geschwindigkeit:** `65,9–74,6 t/s` (`qwen3-coder-speed`) bzw. `57,0 t/s` (`strata/qwen3.8-flash-next`, 125B) bei großen Kontexten.
* **Lokales Playwright & SearXNG:** Testet interne Web-Apps (`127.0.0.1`) und sucht anonym über den eigenen Container (`:8081`).
* **Isolierte Git-Worktrees:** `coding/`, `testing/`, `review/` schützen den `main`-Branch.

### ❌ Worauf musst du verzichten?
* **Kein 1M-Token-Kontext:** Nicht 50 Dateien ungefiltert auf einmal in den Chat – Arbeiten in Teilaufgaben + `/compact` ist Pflicht.
* **Langsamerer Prefill als Cloud-Flash:** 16k Tokens Einlesen dauern ~9 s (schnelles MoE), ~13 s (Strata 125B) und bei dichten großen Modellen deutlich länger; Cloud-Modelle liegen hier unter 1 s.
* **Immer nur 1 großes Modell gleichzeitig im VRAM:** Bei 44,98 GiB und `OLLAMA_MAX_LOADED_MODELS=1` kostet ein Wechsel auf eine andere Quantisierung ~10–15 s (Ausnahme: Rollen innerhalb eines Modus → 0 s).
* **Qualitätsgrenze gegenüber Cloud-Flaggschiffen:** Bei manchen Reasoning-Benchmarks liegen GPT/Claude-Flaggschiffe vorn – dafür bleiben Daten und Kosten lokal (Vergleich: [`02b_LOKALE_TOP5_VS_CLOUD_FLAGGSCHIFFE.md`](file:///home/clemi/Projekte/LLM/llm-optimierungen/docs/LOKALE_TOP5_VS_CLOUD_FLAGGSCHIFFE.md)).
