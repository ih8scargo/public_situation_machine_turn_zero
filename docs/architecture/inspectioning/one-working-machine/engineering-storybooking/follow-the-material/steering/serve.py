"""Serve the isolated Steering witness and its retained sources on loopback."""

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[6]
ENTRY = HERE.relative_to(ROOT).as_posix()
ARCHITECTURE = "docs/architecture/"
DIORAMA = "assets/js/workshop/floatationing/"
FILES = {
    ENTRY + "/" + name for name in ("index.html", "model.mjs", "page.mjs")
} | {
    ARCHITECTURE + "inspectioning/machine-atlas/third/measurements.json",
    ARCHITECTURE + "inspectioning/machine-atlas/third/joints-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/operating-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/motor-witness.json",
    ARCHITECTURE + "geometry/diagrams/opening-slice-projection-v15-witness.json",
} | {
    DIORAMA + name for name in ("renderer.js", "aperture.js", "inspection.js")
}


class WitnessHandler(SimpleHTTPRequestHandler):
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, ".mjs": "text/javascript"}

    def send_head(self):
        path = urlsplit(self.path).path
        if path == "/":
            self.send_response(302)
            self.send_header("Location", "/" + ENTRY + "/index.html")
            self.end_headers()
            return None
        if path.removeprefix("/") not in FILES:
            self.send_error(404)
            return None
        return super().send_head()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=4216)
    args = parser.parse_args()
    with ThreadingHTTPServer(("127.0.0.1", args.port), partial(WitnessHandler, directory=ROOT)) as server:
        print(f"Steering witness at http://127.0.0.1:{server.server_port}/", flush=True)
        server.serve_forever()
