"""Summarize the private server and browser telemetry without exporting session data."""
import json
from pathlib import Path
import sys

server_log, browser_log = map(Path, sys.argv[1:3])
server = [json.loads(line) for line in server_log.read_text().splitlines()]
result = []
for line in browser_log.read_text().splitlines():
    if not line.startswith("BILL14 "):
        continue
    row = json.loads(line.removeprefix("BILL14 "))
    start, stop = row.pop("begin"), row.pop("end")
    if result and row["name"].startswith("Door election") and row["name"] not in ("Door election 01", "Door election 02"):
        continue
    window = [event for event in server if start <= event["time"] < stop]
    completed = [event for event in window if event["phase"] == "stop"]
    row["server_event_names"] = [
        event["event"] for event in completed if event["kind"] == "handle_event"
    ]
    for kind, name in [("handle_event", "server_handler_ms"), ("render", "server_render_ms")]:
        row[name] = round(sum(event["server_ms"] for event in completed if event["kind"] == kind), 3)
    if window:
        start_counts, end_counts = window[0]["counts"], window[-1]["counts"]
        row["sampled_owner_calls"] = {
            name.removeprefix("Elixir.PublicSituationMachineTurnZero.Architecture."):
            end_counts[name] - before
            for name, before in start_counts.items()
        }
    else:
        row["sampled_owner_calls"] = None
    result.append(row)
print(json.dumps(result, indent=2, sort_keys=True))
