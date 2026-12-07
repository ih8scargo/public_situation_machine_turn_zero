"""Reconcile the three pose-related registries from the inspected checkout."""

import json
from pathlib import Path


def read(path):
    return json.loads(path.read_bytes())


atlas = Path("docs/architecture/inspectioning/one-working-machine")
composition = read(atlas / "composition.json")
turn = read(atlas / "seventeenth-d-frozen-ledger.json")
operating = read(atlas / "operating-witness.json")
crosswalk = read(Path("priv/grounding/twentieth/lawful-relationings.json"))

selector = [pose["id"] for pose in composition["poses"]]
assert len(selector) == len(set(selector)) == 28
assert set(selector) == set(crosswalk["frozen"])
assert set(selector) == {pose for card in crosswalk["cards"] for pose in card["poses"]}
assert len(crosswalk["cards"]) == 20

separate = [pose["id"] for pose in turn["poses"]]
assert len(separate) == len(set(separate)) == 7
assert separate == [pose["id"] for pose in crosswalk["separateFrozen"]]
assert set(selector) & set(separate) == {"rest", "fashion"}
assert not turn["physicalReceipt"]

native = [pose["id"] for pose in operating["nativePoses"]]
relieved = [pose["id"] for pose in operating["poses"]]
assert len(native) == 45 and len(relieved) == 47
assert native == relieved[:45]
assert all(pose["receipt"] is None for pose in operating["nativePoses"] + operating["poses"])

print("28 ordinary frozen comparisons · 20 Card Faces · 7 separate TURN records")
print("45 native station addresses · 47 relieved readbacks · nil physical receipt")
