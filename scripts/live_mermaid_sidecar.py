#!/usr/bin/env python3
"""
📊 Sidecar 7: Live Markdown, PLAN.md & Mermaid.js Viewer (Port 4097)
Rendert PLAN.md, MEMORY.md sowie alle Handbücher in agent-cli/docs/ inkl. Mermaid-Diagrammen
im Dark-Mode.
Smart-Sync: Prüft im Hintergrund per /api/check den Datei-Zeitstempel (mtime) und aktualisiert
den Inhalt NUR bei tatsächlichen Dateiänderungen in-place OHNE Scroll-Reset!
"""
import html
import http.server
import json
import os
import socketserver
import urllib.parse
from pathlib import Path

PORT = int(os.environ.get("SIDECAR_DOCS_PORT", "4097"))
HOST = os.environ.get("SIDECAR_DOCS_HOST", "0.0.0.0")
BASE_DIR = Path(__file__).resolve().parent.parent
CODING_WT = BASE_DIR / "projects" / "worktrees" / "coding"
DOCS_DIR = BASE_DIR / "docs"

HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>📊 OpenCode Sidecar 7 — Live Plan & Mermaid Viewer</title>
<style>
  :root {{ --bg: #0d1117; --panel: #161b22; --text: #e6edf3; --accent: #58a6ff; --border: #30363d; }}
  body {{ margin: 0; font-family: system-ui, -apple-system, sans-serif; background: var(--bg); color: var(--text); display: flex; height: 100vh; }}
  nav {{ width: 290px; background: var(--panel); border-right: 1px solid var(--border); padding: 16px; overflow-y: auto; flex-shrink: 0; }}
  nav h3 {{ margin-top: 0; color: var(--accent); font-size: 1rem; }}
  nav a {{ display: block; color: var(--text); text-decoration: none; padding: 8px 10px; border-radius: 6px; margin-bottom: 4px; font-size: 0.86rem; word-break: break-all; }}
  nav a:hover, nav a.active {{ background: #1f2937; color: var(--accent); font-weight: 600; }}
  main {{ flex: 1; padding: 28px 40px; overflow-y: auto; scroll-behavior: auto; }}
  pre {{ background: var(--panel); padding: 14px; border-radius: 8px; border: 1px solid var(--border); overflow-x: auto; }}
  code {{ font-family: 'JetBrains Mono', monospace; font-size: 0.9rem; }}
  table {{ border-collapse: collapse; width: 100%; margin: 16px 0; }}
  th, td {{ border: 1px solid var(--border); padding: 8px 12px; text-align: left; }}
  th {{ background: var(--panel); }}
  .badge {{ display: inline-block; padding: 5px 10px; border-radius: 12px; background: #238636; color: #fff; font-size: 0.76rem; margin-bottom: 14px; cursor: pointer; user-select: none; border: none; }}
  .badge.paused {{ background: #6e7681; }}
  .mermaid {{ background: #161b22; padding: 16px; border-radius: 8px; border: 1px solid var(--border); margin: 16px 0; }}
</style>
<script type="module">
  import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs';
  mermaid.initialize({{ startOnLoad: true, theme: 'dark' }});
  window.mermaidInstance = mermaid;
</script>
<script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
</head>
<body>
  <nav>
    <h3>📊 Sidecar 7: Live-Docs</h3>
    <button id="sync-btn" class="badge" onclick="toggleSync()" title="Klicken zum Pausieren/Fortsetzen">
      🔄 Smart-Sync aktiv (kein Sprung)
    </button>
    {nav_links}
  </nav>
  <main id="main-scroll">
    <div id="content"></div>
    <script id="raw-md" type="text/plain">{raw_markdown}</script>
    <script>
      let currentMtime = {file_mtime};
      let currentFile = {selected_json};
      let syncEnabled = true;

      const renderer = new marked.Renderer();
      renderer.code = function(token) {{
        const text = typeof token === 'object' ? token.text : token;
        const lang = typeof token === 'object' ? token.lang : arguments[1];
        if (lang === 'mermaid') {{
          return '<div class="mermaid">' + text + '</div>';
        }}
        return '<pre><code>' + text.replace(/</g, '&lt;') + '</code></pre>';
      }};
      marked.setOptions({{ renderer }});

      function renderMarkdown(mdText) {{
        const mainEl = document.getElementById('main-scroll');
        const savedScroll = mainEl.scrollTop;
        document.getElementById('content').innerHTML = marked.parse(mdText);
        if (window.mermaidInstance) {{
          window.mermaidInstance.run({{ querySelector: '.mermaid' }}).then(() => {{
            mainEl.scrollTop = savedScroll;
          }}).catch(() => {{
            mainEl.scrollTop = savedScroll;
          }});
        }} else {{
          mainEl.scrollTop = savedScroll;
        }}
      }}

      function toggleSync() {{
        syncEnabled = !syncEnabled;
        const btn = document.getElementById('sync-btn');
        if (syncEnabled) {{
          btn.textContent = '🔄 Smart-Sync aktiv (kein Sprung)';
          btn.classList.remove('paused');
        }} else {{
          btn.textContent = '⏸️ Auto-Sync pausiert';
          btn.classList.add('paused');
        }}
      }}

      renderMarkdown(document.getElementById('raw-md').textContent);

      // Prüft alle 3 Sekunden im Hintergrund, ob sich die Datei auf der SSD geändert hat.
      // Kein Reload und kein Scroll-Sprung, solange die Datei unverändert ist!
      setInterval(async () => {{
        if (!syncEnabled) return;
        try {{
          const res = await fetch('/api/check?file=' + encodeURIComponent(currentFile));
          if (!res.ok) return;
          const data = await res.json();
          if (data.mtime && data.mtime !== currentMtime) {{
            currentMtime = data.mtime;
            renderMarkdown(data.content);
          }}
        }} catch (e) {{}}
      }}, 3000);
    </script>
  </main>
</body>
</html>
"""


def get_available_files():
    files = []
    plan_candidates = [
        ("📋 PLAN.md (Coding Worktree)", CODING_WT / "PLAN.md"),
        ("📋 PLAN.md (Hauptverzeichnis)", BASE_DIR / "PLAN.md"),
        ("🧠 MEMORY.md (Langzeit-Gedächtnis)", BASE_DIR / "configs" / "MEMORY.md"),
        ("📘 README.md (Dashboard)", BASE_DIR / "README.md"),
    ]
    for label, p in plan_candidates:
        files.append((label, str(p)))

    if DOCS_DIR.exists():
        for md in sorted(DOCS_DIR.glob("*.md")):
            files.append((f"📄 {md.name}", str(md)))
    return files


def resolve_target_file(selected: str):
    files = get_available_files()
    target_path = None
    for label, fpath in files:
        if selected in (label, fpath, Path(fpath).name):
            target_path = Path(fpath)
            break
    if target_path is None:
        target_path = BASE_DIR / "README.md"

    if target_path.exists():
        content = target_path.read_text(encoding="utf-8", errors="replace")
        mtime = round(target_path.stat().st_mtime, 3)
    else:
        content = (
            f"# ⏳ `{target_path.name}` existiert noch nicht\n\n"
            "Sobald `@planner` oder `@coder` eine `PLAN.md` im Coding-Worktree anlegt, "
            "erscheint sie hier automatisch in Echtzeit!\n\n"
            "Wähle links in der Seitenleiste ein Handbuch oder Architektur-Diagramm aus."
        )
        mtime = 0.0
    return files, target_path, content, mtime


class SidecarHandler(http.server.BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def do_HEAD(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()

    def do_GET(self):
        parsed = urllib.parse.urlparse(self.path)
        params = urllib.parse.parse_qs(parsed.query)
        selected = params.get("file", ["PLAN.md"])[0]

        if parsed.path == "/api/shutdown" and self.client_address[0] == "127.0.0.1":
            self.send_response(200)
            self.end_headers()
            self.wfile.write(b"shutting down")
            import threading
            threading.Thread(target=self.server.shutdown, daemon=True).start()
            return

        if parsed.path == "/api/check":
            _, target_path, content, mtime = resolve_target_file(selected)
            payload = json.dumps(
                {"file": target_path.name, "mtime": mtime, "content": content},
                ensure_ascii=False,
            ).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(payload)
            return

        files, target_path, content, mtime = resolve_target_file(selected)

        nav_html = []
        for label, fpath in files:
            fname = Path(fpath).name
            cls = "active" if target_path and Path(fpath) == target_path else ""
            nav_html.append(
                f'<a class="{cls}" href="/?file={urllib.parse.quote(fname)}">{html.escape(label)}</a>'
            )

        page = HTML_TEMPLATE.format(
            nav_links="\n".join(nav_html),
            raw_markdown=content.replace("</script>", "<\\/script>"),
            file_mtime=json.dumps(mtime),
            selected_json=json.dumps(target_path.name),
        )
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(page.encode("utf-8"))


if __name__ == "__main__":
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer((HOST, PORT), SidecarHandler) as httpd:
        print(f"📊 Sidecar 7 (Live Plan & Mermaid Viewer) läuft auf http://127.0.0.1:{PORT}")
        httpd.serve_forever()
