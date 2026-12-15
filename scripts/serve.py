#!/usr/bin/env python3
"""Multi-threaded static HTTP server for craft-showcase with Range (206) support."""
import argparse
import functools
import logging
import os
import re
import sys
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from logging.handlers import RotatingFileHandler
from pathlib import Path


_WASM_BUNDLE = re.compile(r"craft-showcase-wasm-[0-9a-fA-F]+(?:_bg)?\.(?:js|wasm)$")


# Must stay outside web/, otherwise the server would publish its own log.
DEFAULT_ACCESS_LOG = Path(__file__).resolve().parent.parent / "logs" / "access.log"

_access_log = logging.getLogger("craft-showcase.access")
_access_log.propagate = False
_access_log.addHandler(logging.NullHandler())


def _clean(value: str, limit: int = 300) -> str:
    """Escape control and non-ASCII characters so a request cannot forge log lines."""
    return value[:limit].encode("unicode_escape").decode("ascii").replace('"', '\\"')


def enable_access_log(path: Path) -> None:
    """Log to a rotating file, at most about 20 MB in total. Keep serving if that fails."""
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
        handler = RotatingFileHandler(path, maxBytes=5_000_000, backupCount=3, encoding="utf-8")
    except OSError as error:
        print(f"WARNING: no access log, cannot open {path}: {error}", file=sys.stderr, flush=True)
        return
    handler.setFormatter(logging.Formatter("%(asctime)s %(message)s", "%Y-%m-%dT%H:%M:%S%z"))
    _access_log.addHandler(handler)
    _access_log.setLevel(logging.INFO)


class QuietRangeHandler(SimpleHTTPRequestHandler):
    """Quiet on the console; requests go to the access log file."""

    def log_request(self, code: int | str = "-", size: int | str = "-") -> None:
        status = int(code) if isinstance(code, int) else code
        self._write_log(f'"{_clean(self.requestline, 600)}" {status}')

    def log_message(self, format: str, *args: object) -> None:
        self._write_log(_clean(format % args, 600))

    def _write_log(self, event: str) -> None:
        peer = self.client_address[0]
        headers = getattr(self, "headers", None)
        forwarded = agent = ""
        if headers is not None:
            agent = headers.get("User-Agent", "")
            # Only a local proxy (tailscaled) may name the real client.
            if peer in ("127.0.0.1", "::1"):
                forwarded = headers.get("X-Forwarded-For", "")
        client = _clean(forwarded or peer, 100)
        _access_log.info('%s %s agent="%s"', client, event, _clean(agent))

    def translate_path(self, path: str) -> str:
        """Serve Trunk bundles from wasm/ when a page still requests them at /."""
        translated = super().translate_path(path)
        if os.path.isfile(translated):
            return translated
        raw = path.split("?", 1)[0].split("#", 1)[0]
        name = os.path.basename(raw)
        if _WASM_BUNDLE.fullmatch(name):
            candidate = os.path.join(self.directory, "wasm", name)
            if os.path.isfile(candidate):
                return candidate
        return translated

    def handle_one_request(self) -> None:
        try:
            super().handle_one_request()
        except (BrokenPipeError, ConnectionResetError, ConnectionAbortedError):
            self.close_connection = True

    def send_head(self):
        path = self.translate_path(self.path)
        if os.path.isdir(path) or not os.path.isfile(path):
            return super().send_head()
        range_header = self.headers.get("Range")
        if not range_header:
            self._range = None
            return super().send_head()
        m = re.match(r"bytes=(\d*)-(\d*)", range_header.strip())
        if not m:
            self._range = None
            return super().send_head()
        size = os.path.getsize(path)
        start_str, end_str = m.group(1), m.group(2)
        if start_str == "" and end_str == "":
            self._range = None
            return super().send_head()
        if start_str == "":
            length = int(end_str)
            start = max(0, size - length)
            end = size - 1
        else:
            start = int(start_str)
            end = int(end_str) if end_str else size - 1
        if start >= size or end < start:
            self.send_error(416, "Requested Range Not Satisfiable")
            return None
        end = min(end, size - 1)
        f = open(path, "rb")
        f.seek(start)
        self._range = (start, end)
        ctype = self.guess_type(path)
        self.send_response(206)
        self.send_header("Content-type", ctype)
        self.send_header("Accept-Ranges", "bytes")
        self.send_header("Content-Range", f"bytes {start}-{end}/{size}")
        self.send_header("Content-Length", str(end - start + 1))
        self.send_header("Last-Modified", self.date_time_string(os.path.getmtime(path)))
        self.end_headers()
        return f

    def copyfile(self, source, outputfile):
        rng = getattr(self, "_range", None)
        if rng is None:
            return super().copyfile(source, outputfile)
        remaining = rng[1] - rng[0] + 1
        bufsize = 64 * 1024
        while remaining > 0:
            chunk = source.read(min(bufsize, remaining))
            if not chunk:
                break
            outputfile.write(chunk)
            remaining -= len(chunk)


def main() -> None:
    parser = argparse.ArgumentParser(description="Multi-threaded craft-showcase server")
    parser.add_argument("--port", type=int, default=11270)
    parser.add_argument("--bind", default="127.0.0.1")
    parser.add_argument("--directory", default="web")
    parser.add_argument("--access-log", type=Path, default=DEFAULT_ACCESS_LOG)
    args = parser.parse_args()
    enable_access_log(args.access_log.resolve())

    os.chdir(args.directory)
    handler = functools.partial(QuietRangeHandler, directory=os.getcwd())
    server = ThreadingHTTPServer((args.bind, args.port), handler)
    server.daemon_threads = True
    print(f"craft-showcase ThreadingHTTPServer listening on http://{args.bind}:{args.port}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
