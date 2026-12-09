"""Summarize the private native browser evidence without printing credentials or IDs."""
import csv
import hashlib
import io
import json
import sys
from pathlib import Path

csv.field_size_limit(5_000_000)
private = Path(sys.argv[1])
main = json.loads((private / "replay.json").read_text())
restart = json.loads((private / "replay-recover-sixth.json").read_text())
held = json.loads((private / "restart.json").read_text())
assert main["build"] == restart["build"] == held["build"]
views = []
for view in main["viewports"]:
    width = view["width"]
    state = held["viewports"][str(width)]
    recovered = next(item for item in restart["viewports"] if item["width"] == width)
    assert recovered["exactSection"] == state["section"]
    assert recovered["exactCabinet"] == state["cabinet"]
    assert recovered["preceding"] == state["preceding"]
    assert recovered["censusDigest"] == state["censusDigest"]
    result = {
        key: view[key] for key in (
            "width", "height", "bounds", "door", "pocket", "address", "bearing",
            "turn", "reloadSameReceipt", "authenticatedReturnSameReceipt",
            "repeatSwipePreservedReceipt", "staleTokenRejected", "offFootprintRejected"
        )
    }
    result["authenticatedProcessRestart"] = {
        "exactSection": True, "exactCabinet": True, "predecessor": True,
        "cageCensusDigest": True, "sectionTurn": state["section"]["turn"],
        "precedingTurn": state["preceding"]["turn"], "acquiredTurn": state["acquired"]["turn"],
    }
    filings = {}
    for family in ("ordinaryDocuments", "contemporaryFiles"):
        for office, data in state[family].items():
            records = list(csv.DictReader(io.StringIO(data)))
            filings[office] = {
                "schema": sorted({row["schema"] for row in records}),
                "rows": len(records), "utf8Bytes": len(data.encode()),
                "sha256": hashlib.sha256(data.encode()).hexdigest(),
            }
    result["filings"] = filings
    views.append(result)
print(json.dumps({"build": main["build"], "viewports": views}, indent=2))
