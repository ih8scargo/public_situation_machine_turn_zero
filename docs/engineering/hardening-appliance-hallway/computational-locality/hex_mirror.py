"""Pass public Hex downloads through the configured curl proxy."""
import http.server
import pathlib
import re
import subprocess
import sys


class HexRegistry(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if ".." in self.path or not re.fullmatch(
            r"/(?:packages/[a-z0-9_]+|tarballs/[a-zA-Z0-9_.+-]+\.tar|names|versions)",
            self.path,
        ):
            self.send_error(404)
            return
        result = subprocess.run(
            ["curl", "-fsSL", "--retry", "2", "--max-time", "35", "https://repo.hex.pm" + self.path],
            capture_output=True,
        )
        if result.returncode:
            self.log_error("Hex download failed for %s (curl %d)", self.path, result.returncode)
            self.send_error(502)
            return
        self.send_response(200)
        self.send_header("Content-Length", str(len(result.stdout)))
        self.end_headers()
        self.wfile.write(result.stdout)


with http.server.ThreadingHTTPServer(("127.0.0.1", 0), HexRegistry) as server:
    pathlib.Path(sys.argv[1]).write_text(str(server.server_port))
    server.serve_forever()
