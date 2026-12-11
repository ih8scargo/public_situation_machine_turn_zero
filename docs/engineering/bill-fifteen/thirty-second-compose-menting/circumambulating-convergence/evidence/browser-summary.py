"""Reduce the private synthetic browser replay to publishable source and assertion outcomes."""
import json
from pathlib import Path
import sys

browser, recovery = (json.loads(Path(name).read_text()) for name in sys.argv[1:])
assert browser["build"] == recovery["build"]
summary = []
for view in browser["viewports"]:
    state = recovery["viewports"][str(view["width"])]
    tunnel = next(row for row in state["ordinaryContext"] if row["id"] == "tunnel")["forward"]
    source = tunnel["filedResource"]
    assert tunnel["resource"] == source and source["id"] == "garden-notes"
    assert state["section"]["turn"] == tunnel["acquiredTurn"] == 3
    assert state["headTail"]["acquired"]["acquisition"] == "qualified computational"
    assert state["headTail"]["acquired"]["seam"]["commonPoint"] is None
    assert view["authenticatedReturnSameReceipt"] and view["staleTokenRejected"]
    assert state["originatingStanding"]["table"]["mount"] is None
    assert state["originatingStanding"]["volumes"]["seatedSection"]["mountedSupport"] is None
    summary.append({
        "viewport": [view["width"], view["height"]],
        "native_iii_authenticated_return": view["authenticatedReturnSameReceipt"],
        "stale_native_iii_token_refused": view["staleTokenRejected"],
        "exact_resource": {key: source[key] for key in ["id", "folder", "source", "revision", "scope"]},
        "resource_filed_at_turn": state["section"]["turn"],
        "preceding_turn": state["headTail"]["acquired"]["predecessor"]["turn"],
        "verified_cabinet_file": state["cabinet"]["reference"].startswith("cabinet/") or
            bool(state["cabinet"]["digest"]),
        "contemporary_return_offices": list(state["contemporaryFiles"]),
        "seam_common_point": None,
        "table_mount": None,
        "seated_support_mount": None
    })
print(json.dumps({"executable": browser["build"], "profile": "eighteenth/integration/originating",
                  "viewports": summary}, indent=2))
