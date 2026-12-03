#!/usr/bin/env python3
"""Run the reviewed Eighth Python transport with its private custody office off."""

from functools import partial
from hashlib import sha256
from http.server import ThreadingHTTPServer
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import sys
from threading import Thread

ENTRY = Path(
    "docs/architecture/inspectioning/one-working-machine/"
    "engineering-storybooking/follow-the-material/steering"
)
SOURCE = {
    "serve.py": "26a359e625eb4721c8b66029661d2051a8e17bf366942c89e0cc002f510e8573",
    "sixth_custody.py": "77f4be208370e288e884dab88d5617e260ba7be90b23f2421dabea611fb8f42f",
}


def approved_handler(archive, parent):
    origin = archive / ENTRY
    for name, expected in SOURCE.items():
        if sha256((origin / name).read_bytes()).hexdigest() != expected:
            raise ValueError("Historical Python transport differs from its reviewed source")
    sys.path.insert(0, str(origin))
    spec = spec_from_file_location("eighth_specimen_transport", origin / "serve.py")
    transport = module_from_spec(spec)
    spec.loader.exec_module(transport)

    class ReadOnlyRehearsal(transport.WitnessHandler):
        def do_PUT(self):
            self.send_error(405)

        def end_headers(self):
            self.send_header("Content-Security-Policy", (
                "default-src 'none'; script-src 'self'; style-src 'self' 'unsafe-inline'; "
                "connect-src 'self'; img-src 'self' data:; object-src 'none'; "
                f"form-action 'none'; frame-ancestors {parent}; base-uri 'none'"
            ))
            self.send_header("Referrer-Policy", "no-referrer")
            self.send_header("Permissions-Policy", "camera=(), microphone=(), geolocation=()")
            self.send_header("X-Content-Type-Options", "nosniff")
            super().end_headers()

        def send_head(self):
            if self.headers.get("Host") != f"localhost:{self.server.server_port}":
                self.send_error(404)
                return None
            return super().send_head()

        def log_message(self, *args):
            pass

    return ReadOnlyRehearsal


def main():
    archive = Path(sys.argv[1]).resolve(strict=True)
    port = int(sys.argv[2])
    if not 1024 <= port <= 65535:
        raise ValueError("The parent must use a configured local appliance port")
    parent = f"http://127.0.0.1:{port}"
    handler = partial(approved_handler(archive, parent), directory=archive)
    with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
        server.custody = None

        def stop_with_parent():
            sys.stdin.buffer.read()
            server.shutdown()

        Thread(target=stop_with_parent, daemon=True).start()
        print(f"READY {server.server_port}", flush=True)
        server.serve_forever()


if __name__ == "__main__":
    main()
