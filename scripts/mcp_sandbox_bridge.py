#!/usr/bin/env python3
"""
Lokaler MCP-Server für die isolierte Zero-Internet Python-Code-Sandbox (JSON-RPC 2.0 / MCP 2024-11-05).
Funktioniert identisch:
  1. Innerhalb von mcpo (:9000) -> spricht direkt http://python-sandbox:8095 im isolierten Netz an.
  2. Direkt vom Host (OpenCode / Goose CLI) -> nutzt den lokalen mcpo-Proxy auf http://127.0.0.1:9000/python-sandbox.
"""

import json
import os
import sys
import urllib.error
import urllib.request

DIRECT_SANDBOX_URL = os.environ.get("SANDBOX_URL", "http://python-sandbox:8095")
HOST_MCPO_FALLBACK = os.environ.get("MCPO_SANDBOX_URL", "http://127.0.0.1:9000/python-sandbox")
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def call_sandbox_execute(code: str, timeout_seconds: int = 15, stdin_data: str = "") -> tuple[dict, bool]:
    payload = {
        "code": code,
        "timeout_seconds": max(1, min(60, int(timeout_seconds))),
        "stdin_data": stdin_data,
    }
    raw_data = json.dumps(payload).encode("utf-8")

    # 1. Versuch: Direkt im isolierten Docker-Netz (wenn innerhalb von mcpo ausgeführt)
    req = urllib.request.Request(
        f"{DIRECT_SANDBOX_URL}/execute",
        data=raw_data,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with OPENER.open(req, timeout=payload["timeout_seconds"] + 5) as resp:
            res = json.loads(resp.read().decode("utf-8"))
            return res, not bool(res.get("ok", False))
    except Exception:
        pass

    # 2. Versuch: Vom Host (OpenCode CLI) über den lokalen Loopback-Endpunkt von mcpo (:9000)
    req_host = urllib.request.Request(
        f"{HOST_MCPO_FALLBACK}/sandbox_run_python",
        data=raw_data,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with OPENER.open(req_host, timeout=payload["timeout_seconds"] + 5) as resp:
            mcpo_res = json.loads(resp.read().decode("utf-8"))
            if isinstance(mcpo_res, str):
                try:
                    parsed = json.loads(mcpo_res)
                    return parsed, not bool(parsed.get("ok", False))
                except Exception:
                    return {"output": mcpo_res}, False
            return mcpo_res, False
    except Exception as exc:
        return {
            "error": f"Python-Sandbox weder intern ({DIRECT_SANDBOX_URL}) noch via mcpo ({HOST_MCPO_FALLBACK}) erreichbar: {exc}"
        }, True


def call_sandbox_info() -> tuple[dict, bool]:
    try:
        with OPENER.open(f"{DIRECT_SANDBOX_URL}/info", timeout=3) as resp:
            return json.loads(resp.read().decode("utf-8")), False
    except Exception:
        pass
    try:
        req = urllib.request.Request(
            f"{HOST_MCPO_FALLBACK}/sandbox_info",
            data=b"{}",
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        with OPENER.open(req, timeout=4) as resp:
            out = json.loads(resp.read().decode("utf-8"))
            return (json.loads(out) if isinstance(out, str) else out), False
    except Exception as exc:
        return {"error": f"Sandbox-Info nicht abrufbar: {exc}"}, True


TOOLS_SCHEMA = [
    {
        "name": "sandbox_run_python",
        "description": (
            "Führt Python-3.12-Code komplett isoliert in einem abgeschotteten Zero-Internet-Container aus "
            "(User nobody, Read-Only-Root, 0 Internet, 0 Host-Zugriff, 0 MB VRAM, frisches /tmp-Verzeichnis). "
            "Ideal für Berechnungen, Algorithmen-Tests, Daten-/CSV-/JSON-Auswertungen und untrusted Code."
        ),
        "inputSchema": {
            "type": "object",
            "properties": {
                "code": {
                    "type": "string",
                    "description": "Vollständiger Python-3-Quelltext (Ausgaben via print() erscheinen in stdout).",
                },
                "timeout_seconds": {
                    "type": "integer",
                    "description": "Maximale Laufzeit in Sekunden (1–60, Standard: 15).",
                    "default": 15,
                },
                "stdin_data": {
                    "type": "string",
                    "description": "Optionale Eingabedaten (z. B. CSV/JSON-Text), die über sys.stdin eingelesen werden.",
                    "default": "",
                },
            },
            "required": ["code"],
        },
    },
    {
        "name": "sandbox_info",
        "description": "Zeigt Sicherheitsgrenzen, Python-Version, RAM-/Timeout-Limits und Isolationsstatus der Python-Sandbox an.",
        "inputSchema": {
            "type": "object",
            "properties": {},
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
            method = req.get("method", "")
            if "id" not in req or req.get("id") is None:
                continue
            req_id = req["id"]

            if method == "initialize":
                res = {
                    "jsonrpc": "2.0",
                    "id": req_id,
                    "result": {
                        "protocolVersion": "2024-11-05",
                        "capabilities": {"tools": {}},
                        "serverInfo": {"name": "isolated-python-sandbox-mcp", "version": "1.0.0"},
                    },
                }
            elif method == "ping":
                res = {"jsonrpc": "2.0", "id": req_id, "result": {}}
            elif method == "tools/list":
                res = {"jsonrpc": "2.0", "id": req_id, "result": {"tools": TOOLS_SCHEMA}}
            elif method == "tools/call":
                params = req.get("params", {})
                name = params.get("name")
                args = params.get("arguments", {}) or {}
                if name == "sandbox_run_python":
                    data, is_err = call_sandbox_execute(
                        code=str(args.get("code", "")),
                        timeout_seconds=int(args.get("timeout_seconds", 15)),
                        stdin_data=str(args.get("stdin_data", "")),
                    )
                    res = {
                        "jsonrpc": "2.0",
                        "id": req_id,
                        "result": {
                            "content": [{"type": "text", "text": json.dumps(data, indent=2, ensure_ascii=False)}],
                            "isError": is_err,
                        },
                    }
                elif name == "sandbox_info":
                    data, is_err = call_sandbox_info()
                    res = {
                        "jsonrpc": "2.0",
                        "id": req_id,
                        "result": {
                            "content": [{"type": "text", "text": json.dumps(data, indent=2, ensure_ascii=False)}],
                            "isError": is_err,
                        },
                    }
                else:
                    res = {"jsonrpc": "2.0", "id": req_id, "error": {"code": -32601, "message": f"Unknown tool: {name}"}}
            else:
                res = {"jsonrpc": "2.0", "id": req_id, "error": {"code": -32601, "message": f"Unknown method: {method}"}}

            sys.stdout.write(json.dumps(res) + "\n")
            sys.stdout.flush()
        except Exception as exc:
            err_res = {"jsonrpc": "2.0", "id": None, "error": {"code": -32700, "message": f"Internal error: {exc}"}}
            sys.stdout.write(json.dumps(err_res) + "\n")
            sys.stdout.flush()


if __name__ == "__main__":
    main()
