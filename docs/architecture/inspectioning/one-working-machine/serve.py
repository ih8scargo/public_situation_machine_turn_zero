"""Serve the public Atlas witnesses on loopback without exposing the checkout."""

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
from urllib.parse import unquote, urlsplit

ATLAS = Path(__file__).resolve().parent
ROOT = ATLAS.parents[3]
ENTRY = "/" + str((ATLAS / "index.html").relative_to(ROOT))
SHARED_MODULES = {"bodyTransforms", "stockMath", "fold", "panel"}


class AtlasHandler(SimpleHTTPRequestHandler):
    def send_head(self):
        if unquote(urlsplit(self.path).path) not in self.server.atlas_public:
            self.send_error(404, "Outside the published Atlas surface")
            return None
        return super().send_head()

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        super().end_headers()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=4210)
    args = parser.parse_args()
    sources = json.loads((ATLAS / "sources.json").read_text())
    local = ("index.html", "atlas.css", "atlas.mjs", "model.mjs", "scene.mjs",
             "register.json", "sources.json", "refinement.mjs", "stock-clearance.mjs", "operating.mjs", "operating-scene.mjs", "operating-view.mjs", "schedule.json", "operating-witness.json", "operating.md", "README.md", "refurnishmenting.md")
    renewal = ("motor.mjs", "motor-view.mjs", "roundabout.mjs", "inheritance-view.mjs",
               "inheritance.json", "toy-box.json", "renewal.md", "circumambulationing.md",
               "verification.md", "motor-witness.json", "motor.svg")
    succession = ("bill-eleven.md", "viewer-requirements.md", "conjoint-build-plan.md",
                  "viewer-refusals.json")
    composition = ("composition.html", "composition-page.mjs", "composition-view.mjs", "registered-section.mjs", "inhabiting-stage.mjs", "composition.css",
                   "composition.json", "composition-return.md", "composition-ledger-view.mjs",
                   "architectural-inheritance.json", "second-composition-return.md")
    paths = {str((ATLAS / name).relative_to(ROOT)) for name in (*local, *renewal, *succession, *composition)}
    inventory = json.loads((ATLAS / "inheritance.json").read_text())
    # The generated public inventory lists explicit files. Keep historical activities and their local assets accessible.
    paths.update(path for path, _, kind, _ in inventory["entries"]
                 if "/one-working-machine/" not in path and kind in {
                     "Plate", "Figure", "Activity", "Executable", "Numerical witness"
                 })
    paths.update({"assets/js/workshop/coming_aboard_composition.js", "assets/js/panel_assembly.js", "assets/js/workshop/floatationing/renderer.js"})
    paths.update(source["path"] for key, source in sources.items()
                 if source["geometry"] or key in SHARED_MODULES)
    handler = partial(AtlasHandler, directory=ROOT)
    with ThreadingHTTPServer(("127.0.0.1", args.port), handler) as server:
        server.atlas_public = {"/" + path for path in paths}
        print(f"http://127.0.0.1:{server.server_port}{ENTRY}", flush=True)
        server.serve_forever()


if __name__ == "__main__":
    main()
