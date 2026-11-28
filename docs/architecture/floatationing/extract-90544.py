"""Project the verified Engineering Hall returns into the first-stop appliance."""
import hashlib
import json
import sys
from pathlib import Path

source, destination = map(Path, sys.argv[1:])


def read(name, expected=None):
    data = (source / name).read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if expected is not None and digest != expected:
        raise ValueError(f"{name}: {digest} is not the reviewed source digest")
    return json.loads(data), digest


review, review_digest = read(
    "Candidate geometry and signed checks.json",
    "d8214acbe8d511ecff063530fc5322aa89f7e124ea4da288400c83b53db81fb1",
)
pipe, pipe_digest = read(
    "Native YT pipe stock.json",
    "f515fbd28c0b09defcc662b6f56bd3e44c9020ba9a41e87533c2c47f6733180a",
)
native, native_digest = read(
    "90543 - Native geometry witness.json",
    "501d44fd9ec3bd6759922e945edb50f21f448f83e7fd97000fb16df8a33749d2",
)
world, world_digest = read("Corrective Round ONE World.json")
held_string, held_digest = read("Inherited held String.json")
frozen_value = [world["six"], world["fixed"]["post"], world["fixed"]["zero_one"], held_string]
preimage = json.dumps(frozen_value, sort_keys=True, separators=(",", ":"))
assert world["digest"] == review["world_digest"]
assert hashlib.sha256(preimage.encode()).hexdigest() == review["frozen_replay_digest"]

keys = (
    "world_digest", "post", "standing_partition", "standings", "roundabout", "section",
    "roof", "outer_stock", "outer_stock_section", "gallery", "transverse", "planes",
    "plane_intersections", "lighting", "NAV", "native_default",
)
record = {name: review[name] for name in keys}
record["next_square"] = review["stick"]["NEXT"]
record["pipe"] = pipe
record["seams"] = native["seams"]
record["frozen_pose"] = {
    "digest": review["frozen_replay_digest"], "preimage": preimage,
    "STAGING_FOR_STANDING": review["STAGING_FOR_STANDING"],
    "native_state_transition": review["native_state_transition"],
}
record["sources"] = {
    "Candidate geometry and signed checks.json": review_digest,
    "Native YT pipe stock.json": pipe_digest,
    "90543 - Native geometry witness.json": native_digest,
    "Corrective Round ONE World.json": world_digest,
    "Inherited held String.json": held_digest,
}
destination.write_text(json.dumps(record, ensure_ascii=False, separators=(",", ":")) + "\n")
