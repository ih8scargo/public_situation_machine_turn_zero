"""Regenerate the exact-path test and provenance index from a named Git revision."""
import csv
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REVISION = sys.argv[1] if len(sys.argv) > 1 else "c5099a8c3d40ff0de10b539af502f2031cfdcf60"
WORKFLOW = ".github/workflows/constitutional-gate.yml"


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


def read(path):
    return git("show", f"{REVISION}:{path}")


def normalize(text):
    return re.sub(r"\s+", " ", text).strip()


def test_family(path, workflow_mentions):
    name = Path(path).stem.removesuffix("_test").removesuffix("_live")
    if name in {"morphological_inspectioning", "inaugural_inspectioning", "eleventh_morphology", "seventeenth_e_morphology"}:
        return "V1", "RETAIN", "Exact names, recognized deformation and IA-01/02/03 refusal, with independent source recordings."
    if name in {"thirtieth_at_rest", "thirtieth_inscriptioning"}:
        return "V2", "CONSOLIDATE", "Share setup and duplicate exact canvas/TURN assertions only; retain distinct placement, refusal and reconnect controls."
    if name in {"thirtieth_co_hostmenting", "thirtieth_table_gauge", "at_rest_scene", "at_rest", "inscription_placement", "outreadings", "thing_navigation"}:
        return "V2", "RE-FURNISH", "Keep signed source and presentation controls; add quiet remount and sign-to-Thing activation on the current aperture."
    if name in {"cob_alongside", "traversal_course", "traversaling_purchase", "located_regards", "reserved_regarding", "regarding_wheel"}:
        return "V3", "RE-FURNISH", "Retain deterministic NAV, view independence and signed guards; apply to ordered actual support only when qualified."
    if path in {"test/browser/inaugural.mjs", "test/browser/witnesses/first_puffing.mjs"}:
        return "V4", "SUPERSEDE", "Historical obligatory opening/appointment sequence as ordinary acceptance only; preserve exact rehearsal and native POOF/PUFF boundaries."
    if path in {"test/browser/elementary_opening.mjs", "test/browser/witnesses/elementary_round_one.mjs", "test/browser/witnesses/diorama_round_three.mjs"}:
        return "V4", "ARCHIVE", "Retain executable and fixture in historical route custody; do not reuse layout/selectors as the next ordinary acceptance."
    if re.search(r"(coming_aboard|gobs_inaugural|first_puffing|eighteenth_(arrival|opening|responsive|civic|machine)|direct_arrival|responsive_approach|inaugural|card_threshold|seat_equalization)", name):
        return "V4", "RE-FURNISH", "Retain distinct native arrival and refusal, rev testing through the next ordinary entrance; hold historical fixtures in place."
    if re.search(r"(sound|sensory|eighteenth_filing|asset|section|manifold)", name):
        return "V5", "RETAIN", "Retain the source or package contract, native signed section, or sensory generation and quiet/unavailable controls."
    if re.search(r"(profile|cabinet|custody|grounding|groundward_return|steering_account|instrumentation|refolding|card_motor|theatre_standing|originating_standing|clasped|ribbon_closure|draft|two_arrows|head_tail|authorization)", name):
        return "V6", "RETAIN", "Protect exact native state, ownership, custody, staged/clasped boundaries or durable return."
    if re.search(r"(error_(html|json)|page_controller)", name):
        return "V7", "RETAIN", "HTTP error and landing availability for the routes in the current test."
    if re.search(r"(^[a-z_]*(fifteenth|fourteenth|seventeenth|sixteenth|twentieth|twenty_first|twenty_second|twenty_third|twenty_fourth|twenty_fifth|twenty_sixth|tenth|thirteenth|twelfth|nineteenth)|registration|conjoint|volumetric|standing|pinning|janusite)", name):
        return "V8", "RETAIN", "Retain versioned mathematical or operational contracts; source identity, finite negative and reciprocal charts require independent scopes."
    if path.startswith("test/browser/") and not workflow_mentions and not path.startswith("test/browser/witnesses/"):
        return "V9", "YELLOW", "Workshop or older route consumer needs a per-assertion comparison before any active-gate retirement."
    return "V9", "YELLOW", "Historical or shared geometry/Workshop assertions remain active where invoked; review each boundary before migration."


manifest = git("ls-tree", "-r", "--full-tree", REVISION).splitlines()
object_ids = {line.split("\t", 1)[1]: line.split()[2] for line in manifest}
workflow = read(WORKFLOW)
with (ROOT / "test-inventory.tsv").open("w", newline="") as file:
    writer = csv.writer(file, delimiter="\t", lineterminator="\n")
    writer.writerow(["path", "blob", "kind", "family", "proposed_disposition", "workflow_literal_references",
                     "explicit_test_names", "source_or_consumer_clues", "basis_and_required_protection"])
    for path, blob in object_ids.items():
        if path.startswith("test/") and path.endswith("_test.exs"):
            kind = "LiveView/controller ExUnit" if "_web/" in path else "native ExUnit"
        elif path.startswith("test/js/") and path.endswith(".mjs"):
            kind = "JavaScript"
        elif path.startswith("test/browser/") and path.endswith(".mjs"):
            kind = "connected browser/helper"
        elif path.startswith("docs/") and Path(path).name.startswith("browser-") and path.endswith(".mjs"):
            kind = "constitutional browser"
        else:
            continue
        source = read(path)
        mentions = workflow.count(path)
        family, disposition, obligation = test_family(path, mentions)
        if kind == "constitutional browser":
            family, disposition, obligation = ("V10", "RETAIN",
                "Exact named constitutional witness with deliberate negative or mutation preserved in its operating scope.")
        names = re.findall(r"""^\s*test\s*(?:\(\s*)?["']([^"']+)["']""", source, re.M)
        names += re.findall(r"""^\s*describe\s+["']([^"']+)["']""", source, re.M)
        clues = re.findall(r"""from\s+["']([^"']+)["']|\balias\s+([^\n]+)|\b(?:visit|live|goto)\(.*?["'](/[^"']+)""", source)
        detail = " | ".join(dict.fromkeys(normalize("".join(group)) for group in clues))
        writer.writerow([path, blob, kind, family, disposition, mentions, " | ".join(map(normalize, names)), detail, obligation])

with (ROOT / "verification-sources.tsv").open("w", newline="") as file:
    writer = csv.writer(file, delimiter="\t", lineterminator="\n")
    writer.writerow(["path", "blob", "office", "proposed_disposition", "workflow_literal_references"])
    for path, blob in object_ids.items():
        name = Path(path).name
        if path.startswith(".github/workflows/"):
            office, disposition = "Hosted trigger and dependency gate", "RE-FURNISH"
        elif path.startswith("test/fixtures/") or name.upper() in {"SHA256SUMS", "MANIFEST.SHA256"} or name.endswith("-sha256.txt"):
            office, disposition = "Frozen fixture or collection seal", "RETAIN"
        elif name.endswith("conformity.mjs") or name in {"verify-constitution.mjs", "constructioning-gate.mjs"}:
            office, disposition = "Conformity and deliberate refusal", "RETAIN"
        elif (path.startswith("docs/architecture/constitutional-invariants/") and
              re.search(r"(-sources|-register|expectations|morphology|cross-reference).*\.json$", name)):
            office, disposition = "Named exact source/protection inventory", "RETAIN"
        elif path.startswith(("docs/architecture/", "docs/engineering/")) and (
              re.search(r"(witness|verification|manifest|archive|changed-sources)", name, re.I) and
              path.endswith((".mjs", ".exs", ".json", ".tsv", ".sha256"))):
            office, disposition = "Filed native, browser or archive evidence", "RETAIN"
        elif path.startswith(("docs/visual-witnesses/", "test/fixtures/")) and (
              re.search(r"(verification|witness|sha256|contract)", name, re.I) and
              path.endswith((".mjs", ".exs", ".json", ".txt"))):
            office, disposition = "Published historical witness metadata", "RETAIN"
        elif path in {"mix.exs", "test/test_helper.exs", "test/support/conn_case.ex", "config/test.exs",
                    "assets/package.json", "assets/package-lock.json", "assets/manifold-service/package.json",
                    "assets/manifold-service/package-lock.json", "assets/manifold-service/read-axle-section.js",
                    "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md", "giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md"}:
            office, disposition = "Execution, library or protected morphology input", "RETAIN"
        elif path.startswith("scripts/") and path.endswith((".exs", ".py")):
            office, disposition = "Exact launch or historical replay recipe", "RETAIN"
        else:
            continue
        writer.writerow([path, blob, office, disposition, workflow.count(path)])
