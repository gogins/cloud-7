#!/usr/bin/env python3
"""Serve cloud-7 and write piece files into the root from settings."""

import json
import sys
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

PAGE_DIR = Path(__file__).resolve().parent
DEFAULT_ROOT = "~/cloud-7"
HOST = "127.0.0.1"
PORT = 8765


def resolve_root(raw):
    text = (raw or "").strip() or DEFAULT_ROOT
    path = Path(text).expanduser()
    if not path.is_absolute():
        path = PAGE_DIR / path
    return path.resolve()


def safe_child(root, *parts):
    path = root
    for part in parts:
        if not part or part in (".", "..") or "/" in part or "\\" in part:
            raise ValueError("bad path")
        path = path / part
    path = path.resolve()
    if path != root and root not in path.parents:
        raise ValueError("escapes root")
    return path


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(PAGE_DIR), **kwargs)

    def do_POST(self):
        if urlparse(self.path).path != "/api/pieces":
            self.send_error(404)
            return
        try:
            body = json.loads(self._body() or b"{}")
            root = resolve_root(body.get("root"))
            files = []
            if root.is_dir():
                for directory in sorted(p for p in root.iterdir() if p.is_dir()):
                    for file in sorted(p for p in directory.iterdir() if p.is_file()):
                        if file.suffix.lower() != ".csd":
                            continue
                        files.append({
                            "dir": directory.name,
                            "name": file.name,
                            "text": file.read_text(encoding="utf-8")
                        })
            self._json({"files": files})
        except Exception as error:
            sys.stderr.write("list failed: %s\n" % error)
            self.send_error(400)

    def do_PUT(self):
        path = urlparse(self.path).path
        try:
            raw = self._body()
            if path == "/api/settings":
                (PAGE_DIR / "settings.json").write_text(raw.decode("utf-8"), encoding="utf-8")
            elif path == "/api/pieces/file":
                body = json.loads(raw or b"{}")
                root = resolve_root(body.get("root"))
                filename = body.get("filename") or ""
                if not filename.lower().endswith(".csd"):
                    raise ValueError("name")
                directory = safe_child(root, body.get("title") or "")
                target = safe_child(root, body.get("title") or "", filename)
                directory.mkdir(parents=True, exist_ok=True)
                target.write_text(body.get("text") or "", encoding="utf-8")
            else:
                self.send_error(404)
                return
            self._json({"ok": True})
        except Exception as error:
            sys.stderr.write("write failed: %s\n" % error)
            self.send_error(400)

    def _body(self):
        length = int(self.headers.get("Content-Length", "0"))
        return self.rfile.read(length) if length else b""

    def _json(self, payload):
        data = json.dumps(payload).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


if __name__ == "__main__":
    ThreadingHTTPServer.allow_reuse_address = True
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print("cloud-7 http://%s:%s/" % (HOST, PORT), flush=True)
    server.serve_forever()
