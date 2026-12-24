"""Check CR-211 public archived coordinates from the repository root."""
import json
import math
import subprocess

HALL = "docs/engineering/hardening-appliance-hallway"
TAIL = "c66a8687b59728c9e57cb728ba8938cf72344264"
SERVED = "45e0837b512e430260ade6f780f2e1d4a2a17000"
BUILDER = "e62201118012fa8067a6cae7b12d9a41579f4613"
TOLERANCE = 1e-9  # ContinuityProduction.retained_course/2 interval check.


def pinned_json(commit, path):
    return json.loads(subprocess.check_output(["git", "show", f"{commit}:{path}"]))


def delta(first, second):
    return tuple(b - a for a, b in zip(first, second, strict=True))


def close(left, right):
    assert math.dist(left, right) <= TOLERANCE, (left, right)


chart = pinned_json(SERVED, "priv/grounding/twentieth/lawful-relationings.json")["chart"]
a_origin, b_origin, basis = chart["native"], chart["table"], chart["basis"]


def direction(vector):
    return tuple(math.fsum(a * b for a, b in zip(row, vector, strict=True))
                 for row in zip(*basis, strict=True))


def to_b(point):
    return tuple(a + b for a, b in zip(b_origin, direction(delta(a_origin, point)), strict=True))


def from_b(point):
    offset = delta(b_origin, point)
    return tuple(a + math.fsum(b * c for b, c in zip(axis, offset, strict=True))
                 for a, axis in zip(a_origin, basis, strict=True))


past = pinned_json(TAIL, HALL + "/earline-tail-cr209-replay.json")
a, b = (past["charts"][chart] for chart in ("A", "B"))
start, end = b["retained"]["signed_course"]
a_start, a_end = a["retained"]["signed_course"]
for native, signed in [(a_start, start), (a_end, end),
                       (a["cob"]["tail"], b["cob"]["tail"]),
                       (a["terminal"]["from"]["endpoints"][-1],
                        b["terminal"]["from"]["endpoints"][-1])]:
    close(to_b(native), signed)
    close(from_b(signed), native)

span = b["retained"]["interval"][-1]
chord = math.dist(start, end)
assert abs(chord - span) <= TOLERANCE
tangent = tuple(value / chord for value in delta(start, end))
reverse = tuple(value / chord for value in delta(end, start))
close(reverse, tuple(-value for value in tangent))
close(direction(delta(a_start, a_end)), delta(start, end))
e25 = b["terminal"]["from"]["endpoints"][-1]
tail = b["cob"]["tail"]
pin = b["cob"]["pin"]
close(start, pin)
close(b["cob"]["acquired_yt"][0], tail)
close(b["terminal"]["turning"]["endpoints"][0], e25)
assert b["terminal"]["turning"]["reverse_endpoints"] == b["terminal"]["turning"]["endpoints"][::-1]
assert abs(math.dist(e25, tail) - b["terminal"]["e25_to_yt_start"]) <= TOLERANCE
assert abs(math.dist(e25, pin) - b["terminal"]["e25_to_pin"]) <= TOLERANCE
assert b["retained"]["supported_return"] is None and b["retained"]["second_pin"] is None
assert past["prepared"]["compatible_two"] is False
assert (past["retained_hailing"]["issuer_turn"], past["retained_hailing"]["recipient_turn"]) == (1, 0)
for key in ("water_table", "reverse_water_table"):
    assert b["retained"][key]["cuts"] == []

rows = pinned_json(BUILDER, HALL + "/gobbs-groundward-standing/cr209/evidence.json")
owners = {row["side"]: row["charts"] for row in rows["connected"]}
owner_a_b = owners["a"]["B"]
owner_b_a, owner_b_b = (owners["b"][chart] for chart in ("A", "B"))
for key in ("pin", "tail", "interval"):
    close(owner_a_b["recorded"][key], owner_b_b["recorded"][key])
assert owner_a_b["account"]["mark_reservation"]["count"] == 55
assert owner_b_b["account"]["mark_reservation"]["count"] == 74
for views in owners.values():
    for row in views.values():
        recorded, prepared = row["recorded"], row["prepared"]
        close(recorded["tail"], prepared["section"]["tail"][-1])
        assert row["distinctTerms"] and recorded["turn"] == prepared["preceding_turn"] == 1
        assert prepared["next_turn"] == 2 and prepared["phase"] != recorded["phase"]
        assert row["finiteTransition"]["occupied_profile"] is None
        assert row["finiteTransition"]["lower_signed"] < 0

twice = to_b(end)
assert math.dist(twice, end) > TOLERANCE
assert abs(math.dist(to_b(start), twice) - chord) <= TOLERANCE
close(from_b(twice), end)
assert math.dist(delta(end, twice), delta(start, to_b(start))) > TOLERANCE
norm = owner_b_b["finiteTransition"]["normal"]
close(direction(owner_b_a["finiteTransition"]["normal"]), norm)
assert abs(math.dist(a_start, a_end) - chord) <= TOLERANCE
finite = owner_b_a["finiteTransition"]
highest_prefix = max(point[1] for point in a["retained"]["signed_course"])
highest_whole = max(point[1] for point in a["acquired_native"])
upper_plane = finite["highest_knot"][1] - finite["upper_signed"]
lower_plane = finite["highest_knot"][1] - finite["lower_signed"]
assert abs(highest_prefix - lower_plane - finite["lower_signed"]) <= TOLERANCE
assert abs(highest_whole - lower_plane - (-0.3407622784293776)) <= TOLERANCE
assert abs(highest_whole - upper_plane - (-0.3807622784293776)) <= TOLERANCE
filed = owner_b_b["account"]["filed_developed"]
assert abs(filed - span - owner_b_b["account"]["geometric_suffix"]) <= TOLERANCE

print(f"PIN {tuple(pin)}; retained end {tuple(end)}; Tail {tuple(tail)}")
print(f"Forward unit {tangent}; reverse unit {reverse}")
print(f"Prefix {span:.12f}; filed {filed:.12f}; suffix {filed - span:.12f}")
print(f"E25 to acquired YT start {math.dist(e25, tail):.12f}; to PIN {math.dist(e25, pin):.12f}")
print(f"Double-chart prefix-end error {math.dist(twice, end):.12f}; chord unchanged")
print(f"Whole Road plane gaps {highest_whole - upper_plane:.12f} / {highest_whole - lower_plane:.12f}")
print("Four equal acquired/prepared Tail coordinates retained distinct TERM and phase; owner Marks 55/74.")
