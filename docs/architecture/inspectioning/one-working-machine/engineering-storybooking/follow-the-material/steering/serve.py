"""Serve the isolated Steering witness and its retained sources on loopback."""

import argparse
import json
import os
import sys
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

sys.dont_write_bytecode = True

from sixth_custody import CustodyRefusal, MAX_STANDING_BYTES, SixthCustody, encode

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[6]
ENTRY = HERE.relative_to(ROOT).as_posix()
ARCHITECTURE = "docs/architecture/"
CUSTODY = "/sixth-custody"
DIORAMA = "assets/js/workshop/floatationing/"
FILES = {
    ENTRY + "/" + name for name in ("index.html", "model.mjs", "projectioning.mjs", "reservations.mjs", "assembly-comparison.mjs", "page.mjs", "footing-geometry.mjs", "restep.mjs",
        "prospective.mjs", "impression.mjs", "local-field-note.txt", "inhabit.mjs", "closure.mjs",
        "deformation.mjs", "orbit.mjs", "reciprocal.mjs", "computation.mjs", "mobile-computation.mjs", "computation.css", "harbor.mjs", "harbor-controls.mjs", "appliance.mjs", "appliance.css", "registration.json", "registration.mjs", "inspection-controls.mjs", "theatre.mjs", "theatre-controls.mjs", "embodied-geometry.mjs", "embodied-use.mjs", "embodied-interaction.mjs", "embodied-controls.mjs", "embodied-drawing.mjs", "complete-inspection.mjs", "sixth-custody.mjs", "sixth-geometry.mjs", "sixth-ordinary.mjs", "seventh-regarding.mjs", "seventh-embodiment.mjs", "seventh-lanterning.mjs", "eighth-geometry.mjs", "eighth-netting.mjs", "ninth-geometry.mjs", "ninth-material.mjs")
} | {
    ARCHITECTURE + "constitutional-invariants/origin-registration.mjs",
    ARCHITECTURE + "constitutional-invariants/expectations.json",
    ARCHITECTURE + "constitutional-invariants/expectations-v2.json",
    ARCHITECTURE + "constitutional-invariants/native-inscription.json",
    ARCHITECTURE + "constitutional-invariants/pretend-registration.mjs",
    ARCHITECTURE + "inspectioning/machine-atlas/third/measurements.json",
    ARCHITECTURE + "inspectioning/machine-atlas/third/joints-witness.json",
    ARCHITECTURE + "inspectioning/machine-atlas/third/human/body-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/operating-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/motor-witness.json",
    ARCHITECTURE + "geometry/diagrams/opening-slice-projection-v15-witness.json",
    ARCHITECTURE + "geometry/diagrams/cubical-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/stock-clearance.mjs",
    ARCHITECTURE + "inspectioning/machine-atlas/third/ninth-plates/measurements.json",
    ARCHITECTURE + "inspectioning/machine-atlas/third/perch-plates/measurements.json",
    ARCHITECTURE + "inspectioning/mixing-chamber-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/composition.json",
} | {"assets/js/elementary_opening.js", "priv/floatationing/lanterning.json"} | {
    DIORAMA + name for name in ("renderer.js", "aperture.js", "inspection.js", "lanterning.js")
}


class WitnessHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, ".mjs": "text/javascript"}

    def do_GET(self):
        if self.path == CUSTODY:
            self.custody_request("read")
        else:
            super().do_GET()

    def do_PUT(self):
        if self.path == CUSTODY:
            self.custody_request("commit")
        else:
            self.send_error(405)

    def custody_request(self, operation):
        custody = self.server.custody
        if custody is None:
            self.send_error(404)
            return
        port = self.server.server_port
        loopback = (f"127.0.0.1:{port}", f"localhost:{port}")
        host = self.headers.get("Host")
        origin = self.headers.get("Origin")
        try:
            if host not in loopback or origin not in (None, f"http://{host}"):
                raise CustodyRefusal(403)
            identity = custody.authorize(self.headers.get("Authorization"))
            if operation == "commit":
                if self.headers.get_content_type() != "application/json":
                    raise CustodyRefusal(415)
                length = int(self.headers.get("Content-Length", "0"))
                if not 0 < length <= MAX_STANDING_BYTES:
                    raise CustodyRefusal(413)
                result = custody.commit(identity, json.loads(self.rfile.read(length)))
            else:
                result = custody.read(identity)
        except CustodyRefusal as error:
            self.send_error(error.status)
            return
        except (KeyError, TypeError, ValueError, AttributeError, IndexError):
            self.send_error(422)
            return
        payload = encode(result).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def send_head(self):
        request = urlsplit(self.path)
        path = request.path
        if path == "/":
            self.send_response(302)
            requested = parse_qs(request.query, keep_blank_values=True)
            flags = [key for key in ("at-rest", "engineering", "retained", "comparison", "witness", "registration-witness", "theatre-witness", "constitutional-pretend") if key in requested]
            ordinary = not any(key in flags for key in (
                "engineering", "comparison", "witness", "registration-witness", "theatre-witness", "constitutional-pretend"
            ))
            if ordinary and self.server.custody:
                flags.append("sixth-custody")
            query = "?" + "&".join(flags) if flags else ""
            self.send_header("Location", "/" + ENTRY + "/index.html" + query)
            self.end_headers()
            return None
        if path.removeprefix("/") not in FILES:
            self.send_error(404)
            return None
        return super().send_head()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=4216)
    parser.add_argument("--custody-directory", type=Path, default=os.environ.get("PSM_SIXTH_CUSTODY_DIRECTORY"))
    args = parser.parse_args()
    custody_directory = args.custody_directory.resolve() if args.custody_directory else None
    if custody_directory and custody_directory.is_relative_to(ROOT):
        parser.error("Keep disposable custody outside the repository.")
    custody = SixthCustody(custody_directory) if custody_directory else None
    with ThreadingHTTPServer(("127.0.0.1", args.port), partial(WitnessHandler, directory=ROOT)) as server:
        server.custody = custody
        print(f"Steering witness at http://127.0.0.1:{server.server_port}/", flush=True)
        server.serve_forever()
