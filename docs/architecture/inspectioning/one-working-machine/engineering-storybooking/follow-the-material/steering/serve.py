"""Serve the isolated Steering witness and its retained sources on loopback."""

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[6]
ENTRY = HERE.relative_to(ROOT).as_posix()
ARCHITECTURE = "docs/architecture/"
DIORAMA = "assets/js/workshop/floatationing/"
FILES = {
    ENTRY + "/" + name for name in ("index.html", "model.mjs", "projectioning.mjs", "reservations.mjs", "assembly-comparison.mjs", "page.mjs", "footing-geometry.mjs", "restep.mjs",
        "prospective.mjs", "impression.mjs", "local-field-note.txt", "inhabit.mjs", "closure.mjs",
        "deformation.mjs", "orbit.mjs", "reciprocal.mjs", "computation.mjs", "mobile-computation.mjs", "computation.css", "harbor.mjs", "harbor-controls.mjs", "appliance.mjs", "appliance.css", "registration.json", "registration.mjs", "inspection-controls.mjs", "theatre.mjs", "theatre-controls.mjs", "embodied-geometry.mjs", "embodied-use.mjs", "embodied-interaction.mjs", "embodied-controls.mjs", "embodied-drawing.mjs", "complete-inspection.mjs")
} | {
    ARCHITECTURE + "constitutional-invariants/origin-registration.mjs",
    ARCHITECTURE + "constitutional-invariants/expectations.json",
    ARCHITECTURE + "constitutional-invariants/expectations-v2.json",
    ARCHITECTURE + "constitutional-invariants/native-inscription.json",
    ARCHITECTURE + "constitutional-invariants/pretend-registration.mjs",
    ARCHITECTURE + "inspectioning/machine-atlas/third/measurements.json",
    ARCHITECTURE + "inspectioning/machine-atlas/third/joints-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/operating-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/motor-witness.json",
    ARCHITECTURE + "geometry/diagrams/opening-slice-projection-v15-witness.json",
    ARCHITECTURE + "geometry/diagrams/cubical-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/stock-clearance.mjs",
    ARCHITECTURE + "inspectioning/machine-atlas/third/ninth-plates/measurements.json",
    ARCHITECTURE + "inspectioning/mixing-chamber-witness.json",
    ARCHITECTURE + "inspectioning/one-working-machine/composition.json",
} | {"assets/js/elementary_opening.js"} | {
    DIORAMA + name for name in ("renderer.js", "aperture.js", "inspection.js")
}


class WitnessHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, ".mjs": "text/javascript"}

    def send_head(self):
        request = urlsplit(self.path)
        path = request.path
        if path == "/":
            self.send_response(302)
            requested = parse_qs(request.query, keep_blank_values=True)
            flags = [key for key in ("at-rest", "engineering", "retained", "comparison", "witness", "registration-witness", "theatre-witness", "constitutional-pretend") if key in requested]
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
    args = parser.parse_args()
    with ThreadingHTTPServer(("127.0.0.1", args.port), partial(WitnessHandler, directory=ROOT)) as server:
        print(f"Steering witness at http://127.0.0.1:{server.server_port}/", flush=True)
        server.serve_forever()
