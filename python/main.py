import json
import os
import platform
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

port = int(os.environ.get("PORT", "18405"))
commit = Path("COMMIT").read_text().strip()
body = json.dumps(dict(status="ok", language="python", commit=commit,
                       runtime=platform.python_version())).encode() + b"\n"


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path.split("?", 1)[0] not in ("/", "/health", "/healthz"):
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    with ThreadingHTTPServer(("127.0.0.1", port), Handler) as server:
        print(f"python {commit} listening on 127.0.0.1:{port}", flush=True)
        server.serve_forever()
