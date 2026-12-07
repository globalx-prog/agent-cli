#!/usr/bin/env python3
"""
Lokaler MCP-Server für ComfyUI Hunyuan3D 2.1 (Image-to-3D .glb auf AMD ROCm W7800).
Prüft Modell-Bereitschaft, räumt automatisch VRAM über vram-arbiter (:3003) frei
und listet erzeugte .glb-Meshes auf.
"""

import json
import os
import sys
import urllib.request

CAD_HUB_URLS = [os.environ.get("OPENSCAD_STUDIO_URL", "http://openscad-studio:3005"), "http://127.0.0.1:3005"]
ARBITER_URLS = ["http://vram-arbiter:3003", "http://127.0.0.1:3003"]
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def http_call(urls: list[str], path: str, method: str = "GET") -> dict:
    for base in urls:
        try:
            req = urllib.request.Request(f"{base}{path}", method=method)
            with OPENER.open(req, timeout=15) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except Exception:
            continue
    return {"error": f"Endpunkt {path} nicht erreichbar"}


TOOLS = [
    {
        "name": "hunyuan3d_status",
        "description": "Prüft Status von ComfyUI (:8188), dem nativen Hunyuan3D-2.1-Checkpoint, dem 3D-Workflow und listet vorhandene .glb-Modelle.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "hunyuan3d_prepare_vram",
        "description": "Räumt über den Auto-VRAM-Arbiter (:3003) den W7800-VRAM (Ollama, Strata, llama-speedup) für eine ComfyUI Hunyuan3D-2.1 3D-Generierung frei.",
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
                        "serverInfo": {"name": "comfyui-hunyuan3d-mcp", "version": "1.0.0"},
                    },
                }
            elif method == "ping":
                res = {"jsonrpc": "2.0", "id": rid, "result": {}}
            elif method == "tools/list":
                res = {"jsonrpc": "2.0", "id": rid, "result": {"tools": TOOLS}}
            elif method == "tools/call":
                nm = (req.get("params") or {}).get("name")
                if nm == "hunyuan3d_status":
                    st = http_call(CAD_HUB_URLS, "/api/status", "GET")
                    assets = http_call(CAD_HUB_URLS, "/api/assets", "GET")
                    glbs = [a for a in assets if isinstance(a, dict) and a.get("format") == "glb"] if isinstance(assets, list) else []
                    out = {"status": st, "glb_models": glbs}
                elif nm == "hunyuan3d_prepare_vram":
                    out = http_call(ARBITER_URLS, "/api/prepare/comfyui", "POST")
                else:
                    res = {"jsonrpc": "2.0", "id": rid, "error": {"code": -32601, "message": f"Unknown tool: {nm}"}}
                    sys.stdout.write(json.dumps(res) + "\n")
                    sys.stdout.flush()
                    continue
                res = {
                    "jsonrpc": "2.0",
                    "id": rid,
                    "result": {"content": [{"type": "text", "text": json.dumps(out, indent=2, ensure_ascii=False)}], "isError": False},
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
