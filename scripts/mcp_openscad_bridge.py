#!/usr/bin/env python3
"""
Lokaler MCP-Server für OpenSCAD 3D-CAD & STL-Generierung (JSON-RPC 2.0 / MCP 2024-11-05).
Spricht intern (aus mcpo) http://openscad-studio:3005 oder vom Host (OpenCode) http://127.0.0.1:3005 an.
"""

import json
import os
import sys
import urllib.request

URLS = [
    os.environ.get("OPENSCAD_STUDIO_URL", "http://openscad-studio:3005"),
    "http://127.0.0.1:3005",
]
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def request_studio(path: str, method: str = "GET", payload: dict | None = None) -> tuple[dict | list, bool]:
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    last_err = ""
    for base in URLS:
        req = urllib.request.Request(
            f"{base}{path}",
            data=data,
            headers={"Content-Type": "application/json"} if data else {},
            method=method,
        )
        try:
            with OPENER.open(req, timeout=95) as resp:
                parsed = json.loads(resp.read().decode("utf-8"))
                is_err = isinstance(parsed, dict) and parsed.get("ok") is False
                return parsed, is_err
        except urllib.error.HTTPError as he:
            try:
                return json.loads(he.read().decode("utf-8")), True
            except Exception:
                last_err = str(he)
        except Exception as exc:
            last_err = str(exc)
    return {"error": f"OpenSCAD-Studio (:3005) nicht erreichbar: {last_err}"}, True


TOOLS = [
    {
        "name": "openscad_compile_stl",
        "description": (
            "Kompiliert parametrischen OpenSCAD-Quellcode (.scad) lokal auf der CPU (0 MB VRAM) in eine "
            "druckfertige 3D-Druck-Datei (.stl) + Vorschaubild (.png) und stellt sie im interaktiven 3D-Viewer (:3005) bereit."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "name": {"type": "string", "description": "Dateiname ohne Endung (z. B. 'raspberry_gehaeuse')"},
                "code": {"type": "string", "description": "Vollständiger, gültiger OpenSCAD-Quellcode (Maße in mm)"},
            },
            "required": ["name", "code"],
        },
    },
    {
        "name": "openscad_list_models",
        "description": "Listet alle lokal erzeugten 3D-Modelle (.stl aus OpenSCAD sowie .glb aus Blender & ComfyUI Hunyuan3D) auf.",
        "inputSchema": {"type": "object", "properties": {}},
    },
]


def main():
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            req = json.loads(line)
            if "id" not in req or req.get("id") is None:
                continue
            rid = req["id"]
            method = req.get("method", "")

            if method == "initialize":
                res = {
                    "jsonrpc": "2.0",
                    "id": rid,
                    "result": {
                        "protocolVersion": "2024-11-05",
                        "capabilities": {"tools": {}},
                        "serverInfo": {"name": "openscad-cad-mcp", "version": "1.0.0"},
                    },
                }
            elif method == "ping":
                res = {"jsonrpc": "2.0", "id": rid, "result": {}}
            elif method == "tools/list":
                res = {"jsonrpc": "2.0", "id": rid, "result": {"tools": TOOLS}}
            elif method == "tools/call":
                p = req.get("params", {})
                nm = p.get("name")
                args = p.get("arguments", {}) or {}
                if nm == "openscad_compile_stl":
                    out, err = request_studio("/api/compile", "POST", {"name": args.get("name", "bauteil"), "code": args.get("code", "")})
                elif nm == "openscad_list_models":
                    out, err = request_studio("/api/assets", "GET")
                else:
                    res = {"jsonrpc": "2.0", "id": rid, "error": {"code": -32601, "message": f"Unknown tool: {nm}"}}
                    sys.stdout.write(json.dumps(res) + "\n")
                    sys.stdout.flush()
                    continue
                res = {
                    "jsonrpc": "2.0",
                    "id": rid,
                    "result": {"content": [{"type": "text", "text": json.dumps(out, indent=2, ensure_ascii=False)}], "isError": err},
                }
            else:
                res = {"jsonrpc": "2.0", "id": rid, "error": {"code": -32601, "message": f"Unknown method: {method}"}}
            sys.stdout.write(json.dumps(res) + "\n")
            sys.stdout.flush()
        except Exception as exc:
            sys.stdout.write(json.dumps({"jsonrpc": "2.0", "id": None, "error": {"code": -32700, "message": str(exc)}}) + "\n")
            sys.stdout.flush()


if __name__ == "__main__":
    main()
