# ⚡ AMD Radeon PRO W7800 Hardware-, Modus- & VRAM-Strategie (48 GB)
## Single-Model-per-Mode Architektur: 1 Modell pro Modus = 0x Nachladen

> **Grafikkarte:** AMD Radeon PRO W7800 (48 GB GDDR6 VRAM, 384-Bit Speicherbus, 864 GB/s Bandbreite, gemessen 44,98 GiB, nutzbar ≤ 41 GiB)  
> **Architektur:** RDNA 3 (Navi 31 / `gfx1100`) mit ROCm 6.4 nativ  
> **Host-Ressourcen:** 16 CPU-Kerne | 64 GB DDR5 System-RAM | ~36,7 GB NVMe-Swap | Ubuntu Linux (Kernel 7.0.0-44)  
> **Goldenes Architektur-Prinzip:** **Jeder Modus weist exakt EIN Modell allen Rollen zu (`Build`, `small_model`, `@planner`, `@coder`, `@tester`, `@reviewer`).** Dadurch wird das Modell nur 1x beim Start in den VRAM geladen und während der gesamten Session **niemals** entladen!

---

## 🎯 1. Warum „1 Modell pro Modus“ auf 48 GB VRAM entscheidend ist

In `/etc/systemd/system/ollama.service` ist `OLLAMA_MAX_LOADED_MODELS=1` gesetzt (und große Modelle belegen 21–42 GB VRAM).  
Würden Hauptagent, `small_model` (für Chat-Titel) und `@planner` unterschiedliche Modelle verwenden, müsste die W7800 bei jedem Schritt 33–42 GB aus dem VRAM löschen und von der SSD neu einlesen (~12–18 Sekunden Pause pro Wechsel).

### Die Lösung in diesem Setup:
1. In [`planner.md`](file:///home/clemi/Projekte/LLM/agent-cli/configs/agents/planner.md), [`coder.md`](file:///home/clemi/Projekte/LLM/agent-cli/configs/agents/coder.md), [`tester.md`](file:///home/clemi/Projekte/LLM/agent-cli/configs/agents/tester.md) und [`reviewer.md`](file:///home/clemi/Projekte/LLM/agent-cli/configs/agents/reviewer.md) ist **kein festes Modell** mehr hartcodiert – alle Spezial-Agenten **erben automatisch** das aktive Modus-Modell aus [`opencode.json`](file:///home/clemi/Projekte/LLM/agent-cli/configs/opencode.json)!
2. Wenn du in [`scripts/start_agent_session.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/start_agent_session.sh) einen der **6 Modi** wählst, setzt das Startskript automatisch sowohl `"model"` als auch `"small_model"` auf dieses eine Modell und räumt vorab den anderen Port frei.
3. **Ergebnis:** **0,0 Sekunden Wechselzeit** zwischen `Build`, `/plan`, `/review`, `/webtest`, `@planner`, `@coder`, `@tester` und `@reviewer`!

---

## 📊 2. Die 6 Modi + Multi-Model im Überblick (Maximierter 100%-VRAM Default-Kontext pro Modus)

Dank `OLLAMA_KV_CACHE_TYPE=q4_0` (und `-ctk q4_0 -ctv q4_0` in `llama-speedup`) belegt der Kontextspeicher 75 % weniger VRAM als unter FP16. Dadurch sind alle Modi auf ihren **maximal sicheren 100%-VRAM-Kontext** (unter Wahrung der 41-GiB-Sicherheitsgrenze der W7800) voreingestellt:

| Modus in `start_agent_session.sh` | Zugewiesenes Modell | Backend & Port | VRAM-Bedarf (inkl. Max-KV) | Freier VRAM-Puffer | Maximierter Default-Kontext | Reale Speed (W7800) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **Modus 1: 👑 Qwen4 Allround 131k** *(Standard)* | `strata/qwen4-35b-a3b` *(Balanced + PLE Q8_0, multimodal)* | Strata-Proxy (`8080`) | **~27,4 GB** | **+~17 GB frei** | **`131k` (`131.072`)** | **91,9 t/s** |
| **Modus 2: 🔁 Repo-Fix 131k** | `strata/inkling-2-mini` *(SQv2-20 Looped MoE + Vision)* | Strata-Proxy (`8080`) | **~22,2 GB** | **+~22 GB frei** | **`131k` (`131.072`)** | **44,5 t/s** |
| **Modus 3: 🚀 Parallel Speed 64k** | `ollama/qwen3-coder-speed` *(30B-A3B MoE Q4_K_M)* | Ollama (`11434`) | **23,6 GB** *(@ 64k)* | **+~21 GB frei** | **`65.536`** *(nativ `262.144`)* | **74,6 t/s** *(1.892 t/s Prefill)* |
| **Modus 4: 🎯 Lightweight Coder 40k** | `ollama/qwen3_coder14b_16K` *(14B Q5_K_M)* | Ollama (`11434`) | **~10 GB** | **+~35 GB frei** | **`40.960`** | **30,6 t/s** *(993,6 t/s PF)* |
| **Modus 5: 🧨 Strata Basis Flash 131k** | `strata/qwen3.8-flash-next` *(125B IQ4_XS, ≡ Alias `strata/strata`)* | Strata-Proxy (`8080`) | **~44,2 GB** *(gemessen)* | **+~4 GB frei** | **`131k` (`131.072`)** | **57,0 t/s** *(1.847 t/s Prefill)* |
| **Modus 6: 🔓 70B Unzensiert 32k** | `llama-speedup/llama3.3-70b-abliterated-speculative` *(IQ4_XS + 1B Draft)* | `llama-speedup` (`5002`) | **41,6 GB** | **+~3 GB frei** | **`32k` (`32.768`)** *(100% VRAM-Max)* | **16,7 t/s** *(+78 % gemessen)* |
| **Modus 7: 🏆 Multi-Model-Profi** | `@planner`=`Flash-Next`(`131k`), Hauptagent=`qwen4-35b-a3b`(`131k`), `@coder`=`inkling-2-mini`(`131k`), `@tester`=`qwen3-coder-speed`(`64k`), `@reviewer`=`70B Speculative`(`32k`) | Strata-Proxy / Ollama / Speedup | **~22–42 GB** *(wechselt)* | **+3 bis +22 GB** | **`32k bis 131k`** *(je nach Phase)* | **16,7–91,9 t/s** |

> ✅ **Portfolio vollständig:** Ollama (`11434`) liefert `qwen3-coder-speed`, `qwen3_coder14b_16K`, `llama3.3-70b-abliterated-speed`, `qwen2.5vl:7b` und `bge-m3`. Die drei Strata-Modelle der Modi 1, 2 und 5 stehen als native Gewichte in `Strata-data/models/` bereit und werden on-demand über `strata-ondemand-proxy.py` (`systemd-user strata-proxy.service`, Port 8080, 30 min Idle Auto-Unload) geladen – kein `ollama create` nötig.

---

## 🚀 3. Warum `qwen3-coder-speed` ideal für große Kontexte (64k+) ist & `strata/qwen3.8-flash-next` die 70B/72B-Rolle übernommen hat

### A. Warum `qwen3-coder-speed` der Champion für große Kontexte (bis 64k) ist
* **Gewichte belegen nur ~23,6 GB VRAM (@ 64k):** Während Q8-Modelle (~30 GB) oder die 70B/125B-Klasse (40+ GB) den VRAM fast füllen, lässt `qwen3-coder-speed` (`Q4_K_M`) auf der 48 GB W7800 **über 20 GB VRAM frei für den KV-Cache (Kontextspeicher)**!
* **Blitzschneller MoE-Prefill (1.892 t/s):** Weil pro Token nur ~3B von 30B Parametern aktiv sind (30B-A3B MoE), liest es einen riesigen 65.536-Token-Kontext in wenigen Sekunden ein (während ein dichtes 70B-Modell dafür über 2 Minuten bräuchte).
* **Kontext: `262.144` nativ, `65.536` in `opencode.json` begrenzt:** [`scripts/fix_ollama_tool_templates.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/fix_ollama_tool_templates.sh) richtet die Tool-Vorlagen für `qwen3-coder-speed` ein; im Alltag arbeiten wir mit 64k, damit der KV-Cache sicher unter der 41-GiB-Grenze bleibt.

### B. `strata/qwen3.8-flash-next` (Modus 5) hat `Qwen3-Next-80B` (`next80b-32k`) und `DeepSeek-R1-70B` ersetzt
* **Das Problem mit dichten 70B-Modellen:** Dense 70B-Modelle (z. B. `deepseek-r1-70b-speed`, 13,1 t/s) erzeugten vor jedem Tool-Call lange `<think>`-Monologe, füllten den Kontext und verlangsamen JSON-Tool-Calls.
* **Heute läuft die Schwergewichts-Rolle über `strata/qwen3.8-flash-next` (Alias `strata/strata`) auf dem Strata-On-Demand-Proxy (`:8080`):**
  1. **125B-Wissensbasis bei Draft-Beschleunigung:** Qwen3.8-Flash-Next 125B in `IQ4_XS` mit DFlash2-Draft-Modell, **57,0 t/s** Generierung bei **1.847 t/s Prefill** und **`131.072` Kontext** (LiveCodeBench v6: 91,9 %).
  2. **Sauberes, natives Tool-Calling:** kein `<think>`-Loop, keine kaputten JSON-Tool-Calls.
  3. **Planung ohne `enable-next80b`:** Der Unterpunkt existiert nicht mehr. [`scripts/multimodel_project_workflow.sh`](file:///home/clemi/Projekte/LLM/agent-cli/scripts/multimodel_project_workflow.sh) setzt `@planner` jetzt über `enable [planner-modell]` auf `strata/qwen3.8-flash-next` (Standard).

---

## 🔄 3. Was passiert beim Start eines Modus automatisch?

```text
Auswahl in ./scripts/start_agent_session.sh:
  ├── Modus 1, 2 oder 5 gewählt (Strata-Proxy Port 8080):
  │     1. Entlädt automatisch Ollama + Speedup (free_agent_vram.sh --for-strata)
  │     2. Startet bei Bedarf den Strata-On-Demand-Proxy und schreibt das
  │        gewählte Modell in opencode.json ("model" + "small_model")
  │     3. Alle @Subagents erben dieses Modell -> 0x Entladen während der Arbeit!
  │
  ├── Modus 3 oder 4 gewählt (Ollama Port 11434):
  │     1. Entlädt automatisch Port 5002 + 8080 (free_agent_vram.sh --for-ollama)
  │     2. Schreibt gewähltes Modell in opencode.json ("model" + "small_model")
  │     3. Alle @Subagents erben dieses Modell -> 0x Entladen während der Arbeit!
  │
  └── Modus 6 gewählt (llama-speedup Port 5002):
        1. Entlädt automatisch Ollama + Strata (free_agent_vram.sh --for-speedup)
        2. Schreibt gewähltes 70B-Speculative-Modell in opencode.json
        3. Alle @Subagents erben dieses Modell -> 0x Entladen während der Arbeit!
```

> 💡 `free_agent_vram.sh` kennt die Zweige `--for-ollama` (Alias `--only-speedup`), `--for-strata`, `--for-speedup` (Alias `--only-ollama`) und `--all` (Taste `0` im Launcher: entlädt Ollama + Strata + Speedup + ComfyUI).

---

## ⚙️ 4. Thermik & Power-Limit Stellschrauben (Taste `9` im Launcher)

* **Auswahl `1` — Hochleistungs-Modus (`230W Uncapped` + 65 % Performance-Lüfter):**
  - Bringt **+18 % schnelleres Prompt-Processing (Prefill)** bei großen Codebasen.
  - Senkt die Hotspot-Temperatur unter Volllast von 98 °C auf **~74 °C (-24 °C)**.
* **Auswahl `2` — Tagesbetrieb (`200W` + Balanced Lüfter):**
  - Flüsterleise (~34–42 dB) für normale Coding-Sessions.
