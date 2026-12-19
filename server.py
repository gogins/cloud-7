#!/usr/bin/env python3
"""Serve cloud-7 and write piece files into the page directory."""

import base64
import json
import shutil
import subprocess
import sys
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

PAGE_DIR = Path(__file__).resolve().parent
HOST = "127.0.0.1"
PORT = 8765
SKIP_DIRS = {"deps", "pieces"}


def resolve_root(raw=None):
    return PAGE_DIR


def piece_file(body, suffix):
    root = resolve_root()
    title = body.get("title") or ""
    return safe_child(root, title, title + suffix)


def midi_path(body):
    return piece_file(body, ".mid")


def soundfile_path(body):
    return piece_file(body, ".wav")


def resolve_helper(helper):
    text = str(helper or "").strip()
    if not text or len(text) > 240 or any(ord(char) < 32 for char in text):
        raise ValueError("helper")
    direct = Path(text).expanduser()
    if direct.suffix.lower() == ".app" and direct.is_dir():
        return str(direct)
    roots = [Path("/Applications"), Path.home() / "Applications", Path("/System/Applications")]
    stem = text[:-4] if text.lower().endswith(".app") else text
    exact = [text if text.lower().endswith(".app") else text + ".app"]
    for root in roots:
        if not root.is_dir():
            continue
        for name in exact:
            found = root / name
            if found.is_dir():
                return str(found)
    matches = []
    for root in roots:
        if not root.is_dir():
            continue
        try:
            children = list(root.iterdir())
        except OSError:
            continue
        for child in children:
            if not child.is_dir() or child.suffix.lower() != ".app":
                continue
            if child.stem == stem or child.stem.startswith(stem + " "):
                matches.append(child)
    if matches:
        matches.sort(key=lambda path: (len(path.stem), path.name))
        return str(matches[0])
    return text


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

    def redirect_page(self):
        path = urlparse(self.path).path
        if path not in ("/", "/index.html"):
            return False
        self.send_response(302)
        self.send_header("Location", "cloud-7.html")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        return True

    def do_GET(self):
        if self.redirect_page():
            return
        super().do_GET()

    def do_HEAD(self):
        if self.redirect_page():
            return
        super().do_HEAD()

    def do_POST(self):
        path = urlparse(self.path).path
        if path == "/api/pieces/midi/open":
            self._open_with_helper(midi_path, "No MIDI file", "MIDI helper could not open the file")
            return
        if path == "/api/pieces/soundfile/open":
            self._open_with_helper(soundfile_path, "No soundfile", "Soundfile helper could not open the file")
            return
        if path != "/api/pieces":
            self.send_error(404)
            return
        try:
            body = json.loads(self._body() or b"{}")
            root = resolve_root()
            files = []
            if root.is_dir():
                for directory in sorted(p for p in root.iterdir() if p.is_dir()):
                    if directory.name.startswith(".") or directory.name in SKIP_DIRS:
                        continue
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
                data = json.loads(raw.decode("utf-8") or "{}")
                if not isinstance(data, dict):
                    raise ValueError("settings")
                data.pop("apiKey", None)
                data.pop("githubToken", None)
                data.pop("githubRepo", None)
                data.pop("piecesStore", None)
                text = json.dumps(data, indent=2) + "\n"
                (PAGE_DIR / "cloud-7.json").write_text(text, encoding="utf-8")
            elif path == "/api/preamble":
                (PAGE_DIR / "cloud-7-preamble.md").write_text(raw.decode("utf-8"), encoding="utf-8")
            elif path == "/api/pieces/file":
                body = json.loads(raw or b"{}")
                root = resolve_root()
                filename = body.get("filename") or ""
                title = body.get("title") or ""
                if title in SKIP_DIRS or title.startswith("."):
                    raise ValueError("name")
                if not filename.lower().endswith(".csd"):
                    raise ValueError("name")
                directory = safe_child(root, title)
                target = safe_child(root, title, filename)
                directory.mkdir(parents=True, exist_ok=True)
                target.write_text(body.get("text") or "", encoding="utf-8")
            elif path == "/api/pieces/midi":
                body = json.loads(raw or b"{}")
                target = midi_path(body)
                data = base64.b64decode(body.get("data") or "", validate=True)
                if len(data) > 8_000_000 or data[:4] != b"MThd":
                    raise ValueError("midi")
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
            elif path == "/api/pieces/soundfile":
                body = json.loads(raw or b"{}")
                target = soundfile_path(body)
                data = base64.b64decode(body.get("data") or "", validate=True)
                if len(data) < 44 or len(data) > 256_000_000 or data[:4] != b"RIFF" or data[8:12] != b"WAVE":
                    raise ValueError("wav")
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
            else:
                self.send_error(404)
                return
            self._json({"ok": True})
        except Exception as error:
            sys.stderr.write("write failed: %s\n" % error)
            self.send_error(400)

    def do_DELETE(self):
        path = urlparse(self.path).path
        if path == "/api/pieces":
            self._delete_piece_directory()
            return
        if path != "/api/pieces/file":
            self.send_error(404)
            return
        try:
            body = json.loads(self._body() or b"{}")
            root = resolve_root()
            filename = body.get("filename") or ""
            title = body.get("title") or ""
            if title in SKIP_DIRS or title.startswith("."):
                raise ValueError("name")
            if not filename.lower().endswith(".csd"):
                raise ValueError("name")
            target = safe_child(root, title, filename)
            if target.is_file():
                target.unlink()
            self._json({"ok": True})
        except Exception as error:
            sys.stderr.write("delete failed: %s\n" % error)
            self.send_error(400)

    def _delete_piece_directory(self):
        try:
            body = json.loads(self._body() or b"{}")
            root = resolve_root()
            title = body.get("title") or ""
            if not title or title in (".", "..") or "/" in title or "\\" in title:
                raise ValueError("bad path")
            if title in SKIP_DIRS or title.startswith("."):
                raise ValueError("directory")
            child = root / title
            if child.is_symlink():
                raise ValueError("directory")
            directory = safe_child(root, title)
            if directory == root or directory == PAGE_DIR:
                raise ValueError("directory")
            if directory.exists() and not directory.is_dir():
                raise ValueError("directory")
            if directory.is_dir():
                shutil.rmtree(directory)
            self._json({"ok": True})
        except Exception as error:
            sys.stderr.write("delete failed: %s\n" % error)
            self.send_error(400)

    def _open_with_helper(self, path_for, missing, failed):
        try:
            body = json.loads(self._body() or b"{}")
            target = path_for(body)
            app = resolve_helper(body.get("helper"))
            if not target.is_file():
                self._json({"ok": False, "error": missing}, 404)
                return
            if sys.platform != "darwin":
                raise ValueError("helper")
            completed = subprocess.run(
                ["open", "-a", app, str(target)],
                capture_output=True,
                text=True,
                timeout=15,
                check=False
            )
            if completed.returncode != 0:
                detail = (completed.stderr or completed.stdout or "").strip()
                sys.stderr.write("open helper failed: %s\n" % detail)
                raise ValueError("open")
            self._json({"ok": True})
        except Exception as error:
            sys.stderr.write("open helper failed: %s\n" % error)
            self._json({"ok": False, "error": failed}, 400)

    def _body(self):
        length = int(self.headers.get("Content-Length", "0"))
        return self.rfile.read(length) if length else b""

    def _json(self, payload, status=200):
        data = json.dumps(payload).encode("utf-8")
        self.send_response(status)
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
