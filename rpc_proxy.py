#!/usr/bin/env python3
"""Local JSON-RPC forwarder: gnokey (Go HTTP client) cannot reach the
Gno RPC through this VM's egress, but curl can. This proxy accepts
gnokey's HTTP requests on 127.0.0.1 and forwards them with curl."""
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

UPSTREAM = "https://rpc.latest.testnets.gno.land:443"
UA = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/120.0 Safari/537.36"


class Handler(BaseHTTPRequestHandler):
    def _forward(self, method):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else b""
        url = UPSTREAM + self.path
        cmd = ["curl", "-s", "-m", "50", "-A", UA, "-X", method,
               "-H", "Content-Type: application/json",
               "-w", "\n%{http_code}", url]
        if body:
            cmd += ["--data-binary", "@-"]
        p = subprocess.run(cmd, input=body, capture_output=True)
        out = p.stdout
        code = 502
        if b"\n" in out:
            payload, _, code_s = out.rpartition(b"\n")
            try:
                code = int(code_s)
                out = payload
            except ValueError:
                pass
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        self.wfile.write(out)

    def do_POST(self):
        self._forward("POST")

    def do_GET(self):
        self._forward("GET")

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8899
    ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
