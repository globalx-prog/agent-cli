#!/usr/bin/env python3
"""
Lokaler MCP-Server für Blender + BlenderMCP (Port 9876, JSON-RPC 2.0 / MCP 2024-11-05).
Verbindet sich automatisch mit:
  1. Browser-Blender im Container (blender-studio:9876) oder
  2. Nativem Desktop-Blender auf dem Host (host.docker.internal:9876 / 127.0.0.1:9876).
"""

import json
import os
import socket
import sys

CANDIDATE_HOSTS = [
    os.environ.get("BLENDER_HOST", "blender-studio"),
    "host.docker.internal",
    "127.0.0.1",
]
BLENDER_PORT = int(os.environ.get("BLENDER_PORT", "9876"))


def send_blender_cmd(cmd_type: str, params: dict | None = None) -> tuple[dict, bool]:
    payload = json.dumps({"type": cmd_type, "params": params or {}}).encode("utf-8")
    for host in CANDIDATE_HOSTS:
        try:
            with socket.create_connection((host, BLENDER_PORT), timeout=2.0) as sock:
                sock.settimeout(90.0)
                sock.sendall(payload)
                chunks = []
                while True:
                    data = sock.recv(32768)
                    if not data:
                        break
                    chunks.append(data)
                    try:
                        parsed = json.loads(b"".join(chunks).decode("utf-8"))
                        is_err = parsed.get("status") == "error"
                        return parsed, is_err
                    except json.JSONDecodeError:
                        continue
        except Exception:
            continue

    return {
        "status": "offline",
        "hint": (
            "Blender (:9876) ist aktuell nicht geöffnet. Starte entweder den On-Demand Stack 'blender-studio' "
            "in Dockge (:5001 -> Web-GUI auf http://127.0.0.1:3006) oder Desktop-Blender mit aktiviertem BlenderMCP-Addon."
        ),
    }, True


TOOLS = [
    {
        "name": "blender_get_scene_info",
        "description": "Liest alle Objekte, Maße, Positionen, Materialien und Kamera-/Render-Einstellungen der offenen Blender-Szene aus.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "blender_execute_code",
        "description": (
            "Führt Python-Code (bpy) live in Blender aus, um 3D-Objekte, Meshes, Materialien, Lichter und Kameras zu erzeugen oder zu ändern."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "code": {"type": "string", "description": "Gültiger Blender-Python-Code (import bpy ist bereits vorhanden)"}
            },
            "required": ["code"],
        },
    },
    {
        "name": "blender_export_glb",
        "description": "Exportiert die aktuelle Blender-3D-Szene als .glb-Datei direkt in die 3D-Galerie des CAD-Hubs (:3005).",
        "inputSchema": {
            "type": "object",
            "properties": {
                "name": {"type": "string", "description": "Dateiname ohne .glb (z. B. 'sci_fi_kiste')", "default": "blender_scene"}
            },
        },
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
                        "serverInfo": {"name": "local-blender-mcp", "version": "1.1.0"},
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
                if nm == "blender_get_scene_info":
                    out, err = send_blender_cmd("get_scene_info")
                elif nm == "blender_execute_code":
                    out, err = send_blender_cmd("execute_code", {"code": args.get("code", "")})
                elif nm == "blender_export_glb":
                    out, err = send_blender_cmd("export_glb", {"name": args.get("name", "blender_scene")})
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
