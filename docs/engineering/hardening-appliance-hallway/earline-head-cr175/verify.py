"""Replay the exact Gallery reader and recover bounded PRETEND references."""
import argparse
import json
import math
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
NATIVE = "ed7687086aa3a02ca5edbce42a83fad18980f74b"
ATLAS = "12d3678249dbca46c084e4e367c5eaba2fde0c53"
A29 = "docs/architecture/inspectioning/one-working-machine/round-one/cr173-eight-bars.json"
GOBBS = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing"
MARBLE = f"{GOBBS}/hailing-marble-cr166-a-b.json"
BELLOWS = f"{GOBBS}/groundward-gallery-cr164-a-b.json"
GALLERY = "assets/js/at-rest-gallery-plan.mjs"
BARS = "assets/js/at-rest-bars.js"


def read(revision, path):
    return subprocess.check_output(["git", "show", f"{revision}:{path}"], text=True)


def gallery(atlas):
    fixture = {}
    for address, row in atlas["bugs"].items():
        x, _, z = row["selection"]["foot"]["A"]
        fixture[address] = {"id": address, "registration": {"bearing": [x - 3, 0, z + 3]}}
    script = """
import assert from "node:assert/strict"
import fs from "node:fs"
const {source, bars, fixture, states} = JSON.parse(fs.readFileSync(0, "utf8"))
const load = code => import("data:text/javascript;base64," + Buffer.from(code).toString("base64"))
const {registerDoors, position} = await load(source)
const {lantern, across, inverse} = await load(bars)
const things = new Map(Object.entries(fixture).reverse())
const serialize = rows => rows.map(row => [
  row.door.id, row.regular, row.survey, lantern(row, [6,3,-2], [3,2.4,-1])
])
const expected = serialize(registerDoors(things))
for (const [,,, bug] of expected) {
  for (const point of [bug.T, bug.W]) {
    assert.ok(Math.hypot(...inverse(across(point)).map((value, i) => value - point[i])) < 1e-12)
  }
}
for (const fraction of [0, .25, .5, .75, 1]) {
  const angles = registerDoors(things).map(row => position(row, fraction).angle)
  assert.ok(angles.every((angle, i) => i === 0 || angle > angles[i - 1]))
}
for (const state of states) {
  const decorated = new Map([...things, ["PRETEND overlay", state]])
  assert.deepEqual(serialize(registerDoors(decorated)), expected)
}
const incomplete = new Map(things)
incomplete.delete("ROOMING/07")
assert.equal(registerDoors(incomplete), null)
const swapped = new Map(things)
swapped.set("ROOMING/06", fixture["ROOMING/07"])
swapped.set("ROOMING/07", fixture["ROOMING/06"])
assert.equal(registerDoors(swapped), null)
process.stdout.write(JSON.stringify(expected))
"""
    states = [
        "quiet", "current Hailing", "prospective projection",
        "unavailable", "foreign", "withdrawn before selection", "returned to quiet",
    ]
    run = subprocess.run(
        ["node", "--input-type=module", "-e", script],
        input=json.dumps({
            "source": read(NATIVE, GALLERY), "bars": read(NATIVE, BARS), "fixture": fixture,
            "states": states,
        }),
        capture_output=True, text=True, check=True,
    )
    rows = []
    for address, regular, surveyed, bug in json.loads(run.stdout):
        row = atlas["bugs"][address]
        assert math.isclose(surveyed, row["selection"]["relative"], abs_tol=1e-9), address
        for ring in ("T", "W"):
            assert math.dist(bug[ring], row[ring]["head"]["A"]) < 1e-12, (address, ring)
        door = [sum(vertex["A"][axis] for vertex in row["door"]) / 4 for axis in range(3)]
        rows.append({
            "address": address, "regular_deg": regular, "survey_deg": round(surveyed, 9),
            "bug_address": bug["id"],
            "door_A": door,
            "T_head_A": row["T"]["head"]["A"], "W_head_A": row["W"]["head"]["A"],
            "T_foot_A": row["T"]["foot"]["A"], "W_foot_A": row["W"]["foot"]["A"],
            "installed_direction": row["installed_direction"], "mount": row["mount"],
        })
    return rows, states


def build_evidence():
    atlas = json.loads(read(ATLAS, A29))
    rows, states = gallery(atlas)
    assert [row["address"] for row in rows] == [f"ROOMING/{n:02}" for n in range(1, 9)]
    box = atlas["native"]["eight"]
    outside = []
    for row in rows:
        for ring in ("T", "W"):
            point = row[f"{ring}_head_A"]
            excess = max(max(lo - v, v - hi) for v, lo, hi in zip(point, *box))
            if excess > 1e-9:
                outside.append([ring + row["address"][-2:], round(excess, 9)])
    assert sorted(outside) == [["T07", .5], ["W01", .5], ["W03", .5]]

    hailing = json.loads(read(NATIVE, MARBLE))
    for lane in hailing["ordinary"].values():
        assert lane["wrongRecipientRefused"] and lane["withdrawnSelectionRefused"] and lane["exactReload"]
        assert all(row["exactReturn"] and row["repeatNoReceipt"] for row in lane["evidence"])
    charts = hailing["native"]["marble"]["charts"]
    fifth = charts["A"]["fifth"]
    assert "Purchasing Surfacing 8, 4.414213562, -0.585786438" in (
        hailing["ordinary"]["without_saved_two"]["evidence"][0]["aRead"]
    )

    ground = json.loads(read(NATIVE, BELLOWS))["native_comparisons_A_B"]
    projection = ground["A"]["projection"]
    inverse_residuals = []
    for forward, across in zip(projection["slices"], ground["B"]["projection"]["slices"], strict=True):
        assert forward["index"] == across["index"]
        for a, (x, y, z) in zip(forward["section"], across["section"], strict=True):
            inverse_residuals.append(math.dist(a, [x - 3, .4 - z, y - 5.02]))
        assert math.isclose(forward["post_section"]["margin"], -.59, abs_tol=1e-9)
    assert max(inverse_residuals) < 1e-12
    assert projection["mounted_receiver"] is None and projection["resolved_purchase"] is None

    modes = ground["A"]["offsets"]["modes"]
    offsets = [
        {key: row[key] for key in ("parent", "station", "before", "after", "new_offset", "cumulative")}
        for row in modes["applied"]["steps"]
    ]
    assert all(row["TURN_before"] == row["TURN_after"] and not row["new_debit"]
               for row in modes["applied"]["steps"])
    first = atlas["native"]["fixed"]["post"][-1]
    assert first == [3, 6, -3]
    return {
        "scope": "Offline Gallery producer and archival witness comparison. No connected CR-175 run.",
        "sources": {"gallery": [NATIVE, GALLERY], "bars": [NATIVE, BARS], "atlas": [ATLAS, A29],
                    "hailing": [NATIVE, MARBLE], "bellows_offsets": [NATIVE, BELLOWS]},
        "gallery": rows,
        "gallery_overlay_controls": states,
        "gallery_registration_refusals": ["missing ROOMING/07", "ROOMING/06 and /07 swapped"],
        "references_A": {"seat": [3, 1, -3], "fixed_post_top": first, "table_eye": [6, 6, -2]},
        "lattice": {"bounds_A": box, "outside": outside, "offsets_A": offsets,
                    "example_projection_subset": ["T02"],
                    "alternate_projection_subset": ["T05"], "physical_light": None},
        "hailing": {"inherited_connected_build": hailing["build"], "purchasing_five_A": fifth,
                    "controls": ["wrong recipient refused", "withdrawn selection refused",
                                 "exact reload", "repeated Regard preserves receipt count"],
                    "prepared_elevator_station_count": len(charts["A"]["stations"]),
                    "installed_join": charts["A"]["installed_join"],
                    "cupping_points": None, "scope": "Existing public owned-fixture readback only"},
        "bellows": {"slices": projection["slices"], "lily_pointing": ground["A"]["lily"]["lily_points"],
                    "inverse_corner_residual_max": max(inverse_residuals),
                    "mounted_receiver": None, "resolved_purchase": None},
    }


def draw(evidence):
    """Draw the plan and the eight addressable BAR alternatives in chart A."""
    svg = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 645" role="img" aria-labelledby="title desc">',
        '<title id="title">CR-175 Frozen Gallery and PRETEND readouts</title>',
        '<desc id="desc">Eight surveyed doors, separate regular bearings, chart A BAR alternatives, and two unfitted Cupping dispositions.</desc>',
        '<style>text{font:15px sans-serif;fill:#14273d} .heading{font-size:22px;font-weight:700}'
        '.small{font-size:12px} .panel{fill:#fff;stroke:#b9c6d2} .ray{stroke:#b5c2cf;stroke-dasharray:4 5}'
        '.link{stroke:#afbaca;fill:none} .cup{fill:none;stroke:#226b67;stroke-width:3}</style>',
        '<rect width="1000" height="645" fill="#f3f6f9"/>',
        '<text x="30" y="34" class="heading">CR-175 · Head A · From the fixed Seat</text>',
        '<rect x="28" y="55" width="458" height="398" rx="12" class="panel"/>',
        '<rect x="514" y="55" width="458" height="398" rx="12" class="panel"/>',
        '<text x="50" y="87" class="heading">Gallery · surveyed X/Z plan</text>',
        '<text x="536" y="87" class="heading">RADIATIONING · BAR addresses</text>',
        '<text x="50" y="111" class="small">+Z up · −X right · dashed rays are regular BAR bearings</text>',
        '<text x="536" y="111" class="small">Chart A · T and W are alternative loci for each address</text>',
    ]
    rows = evidence["gallery"]
    seat_x, _, seat_z = evidence["references_A"]["seat"]
    x, _, z = rows[0]["door_A"]
    forward = math.atan2(x - seat_x, z - seat_z)
    svg.append('<circle cx="257" cy="264" r="5" fill="#14273d"/><text x="267" y="269">Seat</text>')
    for row in rows:
        door_x, _, door_z = row["door_A"]
        angle = forward - math.radians(row["regular_deg"])
        x = 257 - math.sin(angle) * 123
        y = 264 - math.cos(angle) * 123
        svg.append(f'<path d="M257 264L{x:.1f} {y:.1f}" class="ray"/>')
        x = 257 - (door_x - seat_x) * 28
        y = 264 - (door_z - seat_z) * 28
        svg.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="6" fill="#226b67"/>'
                   f'<text x="{x:.1f}" y="{y - 10:.1f}" text-anchor="middle">{row["address"][-2:]}</text>')
    svg.append('<text x="50" y="427">Door positions fixed while a Regard changes.</text>')

    rejected = {row[0] for row in evidence["lattice"]["outside"]}
    first = evidence["lattice"]["example_projection_subset"]
    alternate = evidence["lattice"]["alternate_projection_subset"]
    for column, ring in enumerate(("T", "W")):
        x = 565 + column * 210
        for index, row in enumerate(rows):
            address = ring + row["address"][-2:]
            y = 145 + index * 34
            color = "#ae3d2c" if address in rejected else "#adc2d0"
            if address in first:
                color = "#226b67"
            if address in alternate:
                color = "#426aae"
            svg.append(f'<circle cx="{x}" cy="{y}" r="6" fill="{color}"/>'
                       f'<text x="{x + 14}" y="{y + 5}">{address}</text>')
            if address in rejected:
                svg.append(f'<text x="{x + 53}" y="{y + 4}" class="small">.50 outside EIGHT</text>')
            elif address in first + alternate:
                label = "first projection" if address in first else "alternate projection"
                svg.append(f'<text x="{x + 53}" y="{y + 4}" class="small">{label}</text>')
    svg.extend([
        '<text x="536" y="427">Both selections are Regard. Physical light is unevidenced.</text>',
        '<rect x="28" y="470" width="944" height="155" rx="12" class="panel"/>',
        '<text x="50" y="505" class="heading">Purchasing Surfacing · two PRETEND Cupping dispositions</text>',
        '<path class="cup" d="M80 545 Q125 613 171 545 M570 545 Q615 613 661 545"/>',
        '<path class="link" d="M125 528v38m-4-7 4 7 4-7 M615 528v38m-4-7 4 7 4-7"/>',
        '<text x="192" y="552">A · Regard the offered Hailing at FIVE</text>',
        '<text x="192" y="577" class="small">Current metadata → signed Marble readout</text>',
        '<text x="682" y="552">B · Inspect finite Receiving</text>',
        '<text x="682" y="577" class="small">Saved TWO + Facing → finite sections</text>',
        '<text x="50" y="610" class="small">Cup diagrams are schematic. Five point coordinates and the physical join remain unbound.</text>',
        '</svg>',
    ])
    return "\n".join(svg) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="refresh the retained evidence")
    args = parser.parse_args()
    evidence = build_evidence()
    path = HERE / "evidence.json"
    plan = HERE / "plan.svg"
    content = json.dumps(evidence, indent=2, ensure_ascii=False) + "\n"
    if args.write:
        path.write_text(content)
        plan.write_text(draw(evidence))
    else:
        assert json.loads(path.read_text()) == evidence, "retained evidence differs"
        assert plan.read_text() == draw(evidence), "plan differs from retained evidence"
    print("Eight ordered doors; two registration refusals; seven invariant overlay inputs.")
    print("Hailing archive controls, three adverse BAR heads and Bellows A→B→A reproduced.")


if __name__ == "__main__":
    main()
