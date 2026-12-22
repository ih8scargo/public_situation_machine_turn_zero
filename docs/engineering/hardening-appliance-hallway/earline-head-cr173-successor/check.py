"""Verify matched live browser records and draw the Head A successor plates."""
import importlib.util
import json
import math
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
BEFORE = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
AFTER = "0a829369257fc31626ce896aad16e120f4bae614"
HISTORY = ["Preview 0.00 → +0.10 EX-TENT", "PULL +0.10 → +0.05 EX-TENT",
           "PULL +0.05 → 0.00 EX-TENT"]
spec = importlib.util.spec_from_file_location(
    "round_one", HERE.parent / "earline-head-cr168-platings/generate.py")
BASE = importlib.util.module_from_spec(spec)
spec.loader.exec_module(BASE)


def read(name):
    return json.loads(Path(name).read_text())


def check(first, second, portrait_retry):
    assert first["build"] == BEFORE and first["baseline"]
    assert second["build"] == AFTER and not second["baseline"]
    assert len(first["results"]) == len(second["results"]) == 2
    for before, after in zip(first["results"], second["results"], strict=True):
        assert before["viewport"] == after["viewport"]
        assert before["surveyedDoorHiddenBeforeSwirl"] and before["direct"] is None
        direct = after["direct"]
        assert direct["history"] == HISTORY
        assert not direct["nativeCommands"]
        assert all(direct[key] for key in ("returnedFields", "generationAdvanced",
                    "understageRestoredCenterAndCorrections", "distinguishWithholdInverseResetWithdrawBack"))
        for key in ("pane", "leafPane"):
            assert after[key]["width"] <= after["viewport"]["width"]
            assert after[key]["scrollWidth"] <= after["viewport"]["width"]
        assert after["swirl"]["turn"] == 0
    assert portrait_retry["build"] == AFTER and not portrait_retry["baseline"]
    retry, = portrait_retry["results"]
    assert retry["viewport"]["width"] == 390
    assert retry["direct"]["history"] == HISTORY and not retry["direct"]["nativeCommands"]
    assert retry["swirl"]["doorExposed"] and retry["swirl"]["cameraReturned"]
    assert retry["swirl"]["nativeDoorRetained"] and retry["swirl"]["turn"] == 0
    eye, pointer, bore = (3,1.63,-3), (3,2.39615,-1.01), (6,3.02,-2)
    t = (bore[1]-eye[1])/(pointer[1]-eye[1])
    ray = [a+(b-a)*t for a,b in zip(eye,pointer)]
    gap = math.dist(ray,bore)-1.5
    assert abs(gap-2.476698872)<1e-9
    return {"baseline":first, "successor":second, "freshPortraitRetry":portrait_retry,
            "signedPointer":{"A":pointer,"boreA":bore,"separation":math.dist(pointer,bore),
                             "continuedRayCutA":ray,"t":t,"reverseT":1-t,"outsideRim":gap}}


class Sheet(BASE.Sheet):
    def card(self, top, height):
        self.rectangle(18, top, 354, height, "#fff", "#ccd8de", 8)

    def save(self, file):
        (HERE / file).write_text("\n".join([*self.elements, "</svg>"]) + "\n")


def ordinary(data):
    old, new = data["baseline"]["results"][1], data["successor"]["results"][1]
    sheet = Sheet("Door 1 before SWIRL", "Matched ordinary witness on desktop and portrait.", 737)
    sheet.text(22, 91, "Head A · independent ordinary replay", 14, BASE.MUTED)
    sheet.card(112, 161)
    sheet.text(30, 140, "Before · 93b55e5f", 16, BASE.RED, 680)
    sheet.paragraph(30, 169, "Seated Touch furnishes the Gallery packet. The surveyed Door button remains hidden until SWIRL.", 40)
    sheet.text(30, 246, "Same controlled, unfiled entry · TURN 0", 14, BASE.MUTED)
    sheet.card(287, 162)
    sheet.text(30, 315, "After · 0a829369", 16, BASE.TEAL, 680)
    sheet.paragraph(30, 344, "Direct Door TOUCH centers surveyed ROOMING/01 while still seated, before SWIRL.", 40)
    sheet.text(30, 423, "Desktop keyboard · portrait touch", 14)
    sheet.card(463, 126)
    sheet.text(30, 491, "Portrait · 390 CSS px viewport", 16, BASE.TEAL, 680)
    sheet.text(30, 519, f'Ordinary pane {old["pane"]["width"]:.0f} → {new["pane"]["width"]:.0f} px', 14)
    sheet.text(30, 545, f'Document {old["pane"]["document"]} → {new["pane"]["document"]} px', 14)
    sheet.paragraph(30, 623, "Direct BACK returned camera and selection. Portrait SWIRL was partial first and passed on a fresh repeat.", 40)
    sheet.save("ordinary.svg")


def correction(data):
    sheet = Sheet("Two ordinary corrections", "Signed Door-edge corrections and the held physical Pointer comparison.", 758)
    sheet.text(22, 91, "Prior Mark held · no material TURN", 14, BASE.MUTED)
    sheet.card(112, 218)
    sheet.text(30, 141, "Same local furnishing", 16, BASE.TEAL, 680)
    direct = data["successor"]["results"][0]["direct"]
    for idx, step in enumerate(direct["history"]):
        sheet.text(30, 179+30*idx, step, 14)
    sheet.paragraph(30, 275, "Original Door center and standing COB Mark stay available through both PULLs.", 40)
    sheet.card(345, 171)
    sheet.text(30, 374, "Different operations, different effects", 16, BASE.TEAL, 680)
    sheet.paragraph(30, 401, "Understage parks the proposal. Return recovers it. Withhold holds it. Inverse, reset, withdrawal and BACK stay separate.", 40)
    sheet.card(531, 175)
    sheet.text(30, 560, "XXV finite comparison carried", 16, BASE.RED, 680)
    p = data["signedPointer"]
    sheet.text(30, 591, f'Pointer → bore: {p["separation"]:.9f}', 14)
    sheet.text(30, 617, f'Continued ray beyond rim: {p["outsideRim"]:.9f}', 14)
    sheet.paragraph(30, 646, "EX-TENTS. Supported Pointer-to-Wrist and loaded Cloth receiving remain open.", 40)
    sheet.save("correction.svg")


if __name__ == "__main__":
    payload = check(read(sys.argv[1]), read(sys.argv[2]), read(sys.argv[3]))
    (HERE / "evidence.json").write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n")
    ordinary(payload)
    correction(payload)
