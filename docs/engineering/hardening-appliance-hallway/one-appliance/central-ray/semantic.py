"""Review-only CI and custody controls for the exact native witness. Starts no service."""
import argparse
import copy
import hashlib
import json
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
BUILD = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
DIGEST = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
APPOINTMENTS = {
    "6a80df5f548c9b88016e9e4a4df82629e64eb42e": "bill-sixteenth-central-ray-pittoning-recommissioning-2026-12-12.md",
    "8f328060b445958029e02b0d6313183fa47ab9e1": "bill-sixteenth-letter-bar-three-us-addendum-2026-12-12.md",
    "e42b583ef6810b03065ecb9e0b499fd37c3fd080": "bill-sixteenth-interim-tails-semantic-protectioning-addendum-2026-12-12.md",
}
CIVIC = "priv/grounding/eighteenth/civic-registration.json"
EXPECTED_PHRASES = ["THIS ONE MACHINE FOUR EVERY ONE", "THIS ONE MACHINE FOR EVERY ONE"]


def source(ref, name):
    return subprocess.check_output(["git", "show", f"{ref}:{name}"])


def read_source(name, ref=BUILD):
    return json.loads(source(ref, name))


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def reject_absent_mounted_operands(doc):
    require(not doc["integrated_refusals"], "finite integrated operands absent")
    require(doc["terminal_chain"]["mounted_terminal"] is not None
            and doc["terminal_chain"]["landing_receipt"] is not None, "mounted terminal or signed landing missing")
    phase = doc["phase"]["opened_yt_toward_yt"]
    require(all(phase.get(key) for key in ("moving_pan_polygon", "finite_forward_interval", "signed_assent")),
            "opened polygon, finite path or ASSENT missing")


def verify(doc, reference):
    require(doc["build"] == BUILD and doc["geometry"] == DIGEST, "foreign executable or geometry")
    expected = read_source(CIVIC)["registration"]["inscription"]["letters"]
    require(doc["native_letters"] == expected, "native letter identity, sample, interior trajectory or source differs")
    require(doc["source_literals"] == EXPECTED_PHRASES, "substituted inscription")
    require(len(doc["pretend_turns"]) == 2, "missing successor")
    for got, pinned in zip(doc["pretend_turns"], reference["pretend_turns"]):
        require(got["turn"] == pinned["turn"], "stale TURN")
        for key in ["authored_text", "piece", "source", "revision", "predecessor", "receiving", "road"]:
            require(got[key] == pinned[key], f"stale or foreign {key}")
        require(got["groundward_track"] == pinned["groundward_track"], "DIRT Track reservation substituted")
        require(got["reservation"] == pinned["reservation"], "reserved far Wall changed")
        require(got["head_tail"] == pinned["head_tail"] and got["protected_pin"] is None,
                "File Tail substituted or unsupported PINNING asserted")
        require(got["acquired"] == pinned["acquired"], "authored Tail or signed receipt substituted")
    require(doc["terminal_chain"] == reference["terminal_chain"], "directed terminal / succeeding Head changed")
    require(doc["ordinary"] == reference["ordinary"], "Eye, independent Light or Bar source substituted")
    require(doc["phase"] == reference["phase"], "opened or closed phase source substituted")
    require(doc["invalidity"] == reference["invalidity"], "synthetic result misrepresented as material passage")
    require(doc["integrated_refusals"] == reference["integrated_refusals"], "integrated finite refusal removed")


def control(doc, label, alter):
    changed = copy.deepcopy(doc)
    alter(changed)
    try:
        verify(changed, doc)
    except ValueError as error:
        return {"case": label, "result": "refused", "reason": str(error)}
    raise AssertionError(f"{label} passed")


def run(doc):
    verify(doc, doc)
    mutations = [
        ("EARLINE N18 interior purchase 1000",
         lambda d: d["native_letters"][17]["samples"][4].update(purchase=1000)),
        ("N18 shifted interior center",
         lambda d: d["native_letters"][17]["samples"][4]["point"].__setitem__(1, 1.001)),
        ("DIRT reservation substituted with acquired terminal",
         lambda d: d["pretend_turns"][0]["groundward_track"].update(tail=d["terminal_chain"]["charts"]["A"]["terminal"])),
        ("authored finite Tail substituted with the File reservation",
         lambda d: d["pretend_turns"][0]["acquired"]["headTail"]["tail"].update(point=[3, 2.4, -1])),
        ("unsupported File PINNING",
         lambda d: d["pretend_turns"][0].update(protected_pin=[3, 2.4, -1])),
        ("stale or foreign material digest",
         lambda d: d["pretend_turns"][1].update(revision=d["pretend_turns"][0]["revision"])),
        ("missing ordered 26-to-25 and opening evidence treated as clear",
         lambda d: d.update(integrated_refusals=[])),
        ("fixed Light substituted for seated Eye", lambda d: d["ordinary"].update(eye=d["ordinary"]["light"])),
        ("false located opening", lambda d: d["phase"]["opened_yt_toward_yt"].update(moving_pan_polygon=[])),
    ]
    try:
        reject_absent_mounted_operands(doc)
    except ValueError as error:
        held = str(error)
    else:
        raise AssertionError("unqualified release passed")
    return {
        "status": "candidate for Human review",
        "consumer": ["ProjectioningLaw.catalogue/1", "CardMotor.command/4", "CardMotor.groundward_track/3",
                     "HeadTailRegistration.read/3", "TerminalBearinging.read/1", "AtRestOnOn.instrument/1"],
        "exact_operative_source": BUILD,
        "geometry": DIGEST,
        "authorities": {ref: {"path": "docs/correspondencing/" + name,
                              "sha256": hashlib.sha256(source(ref, "docs/correspondencing/" + name)).hexdigest()}
                        for ref, name in APPOINTMENTS.items()},
        "native_witness_digest": hashlib.sha256((HERE / "native.json").read_bytes()).hexdigest(),
        "phase": "read-only native geometry and detached PRETEND TURNs 1 and 2",
        "positive": "exact trajectory, reservation, File Tail and issued predecessor retained",
        "adverse": [control(doc, label, alter) for label, alter in mutations],
        "custody_and_disposal": "in-memory synthetic strings, no Repository or Cabinet; inputs discarded at process exit",
        "integrated_release": "refused: " + held,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--packet", type=Path)
    parser.add_argument("--require-mounted", action="store_true")
    args = parser.parse_args()
    reference = json.loads((HERE / "native.json").read_text())
    packet = json.loads(args.packet.read_text()) if args.packet else reference
    verify(packet, reference)
    if args.require_mounted:
        reject_absent_mounted_operands(packet)
    print(json.dumps(run(reference), indent=2))
