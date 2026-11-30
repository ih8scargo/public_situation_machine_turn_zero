"""Generate the comparative plate and print its detached numerical checks."""

import json
from fractions import Fraction
from math import sqrt
from pathlib import Path

HERE = Path(__file__).resolve().parent
THIRD = HERE.parent / "machine-atlas/third"


def read_witness(name):
    return json.loads((THIRD / name).read_text(encoding="utf-8"),
                      parse_float=Fraction)


def scale_from_center(point, scale):
    """Re-express an R05 corner about its original center in the same signed plane."""
    return tuple(3 + scale * (axis - 3) for axis in point)


def difference(end, start):
    return tuple(b - a for a, b in zip(start, end))


def span(bounds):
    return difference(bounds[1], bounds[0])


def inspect():
    reference = read_witness("reference-plates/measurements.json")
    ninth = read_witness("ninth-plates/measurements.json")
    original = {"A": ((0, 0), (6, 6)), "B": ((0, 6), (6, 0))}
    # Source endpoints and offices are checked independently by the existing Elixir R05 study.
    resized = {name: tuple(scale_from_center(point, Fraction(2, 3)) for point in pair)
               for name, pair in original.items()}
    assert resized == {"A": ((1, 1), (5, 5)), "B": ((1, 5), (5, 1))}
    for name, pair in resized.items():
        assert tuple(scale_from_center(point, Fraction(3, 2)) for point in pair) == original[name]
        assert tuple((a + b) / 2 for a, b in zip(*pair)) == (3, 3)
    assert difference(resized["A"][1], resized["A"][0]) == (4, 4)
    assert difference(resized["B"][1], resized["B"][0]) == (4, -4)

    rear, front = reference["eight"][0][2], reference["eight"][1][2]
    divide = (rear + front) / 2
    monitor = ninth["planes"]["nativeMidplane"]
    assert (divide - rear, front - divide) == (4, 4)
    assert divide == ninth["planes"]["forHere"] == Fraction("-2.5")
    assert span(reference["six"]) == (6, 6, 6)
    _, _, seat, eye = reference["zeroFootSeatEye"]
    glass = span(reference["glassBounds"])
    monitor_stock = span(reference["monitorBounds"])
    _, _, table_z = reference["tableTHREE"]
    assert glass[:2] == (Fraction("1.6"), Fraction("1.3"))
    assert monitor_stock[:2] == (Fraction("2.4"), Fraction("1.8"))
    assert monitor - divide == Fraction("1.5")
    assert divide - seat[2] == Fraction(".5") and monitor - seat[2] == 2

    center = reference["central"]["origin"]
    direction = difference(reference["tableTHREE"], center)
    parameter = (monitor - center[2]) / direction[2]
    hit = tuple(c + parameter * d for c, d in zip(center, direction))
    assert parameter == 3 and hit == tuple(reference["centralAxisAtMonitor"]) == (9, 1, -1)
    right_miss = hit[0] - reference["monitorBounds"][1][0]
    low_miss = reference["monitorBounds"][0][1] - hit[1]
    assert right_miss == Fraction("4.8") and low_miss == Fraction(".5")

    return {
        "R05": {
            "commonCenterInTrial": [3, 3, 0],
            "sixEndpointsUV": original,
            "fourEndpointsInSameTrialUV": resized,
            "sixDiagonal": 6 * sqrt(2),
            "fourDiagonal": 4 * sqrt(2),
        },
        "world": {
            "eightDepthMarks": [rear, divide, front],
            "sixDepthMarks": [reference["six"][0][2], reference["six"][1][2]],
            "seatZ": seat[2],
            "eyeZ": eye[2],
            "tableZ": table_z,
            "monitorZ": monitor,
            "shellToMonitor": monitor - divide,
            "oppositeFourFacesShortfallIfIdentified": 4 - (monitor - divide),
            "nativeGlassDimensions": glass,
            "nativeMonitorDimensions": monitor_stock,
            "extendedCentralTableLineAtMonitor": hit,
            "missBeyondMonitorRightAndBelow": [right_miss, low_miss],
        },
        "unset": ["apertureWorldMounts", "seamOrdinate", "seatToSeamOffset",
                  "signedTurnPredecessorMap", "occupiedReceiver"],
    }


def build_plate(result):
    r05, world = result["R05"], result["world"]

    def point(uv):
        u, v = uv
        return f"{float(84 + 36*u):g} {float(409 - 36*v):g}"

    def diagonal_strokes(points, suffix):
        return "\n".join(f'  <path d="M{point(start)}L{point(end)}" class="{label.lower()}{suffix}"/>'
                         for label, (start, end) in points.items())

    def zpos(z):
        return float(651 + (z - world["eightDepthMarks"][0]) * 54)

    rear, divide, front = map(zpos, world["eightDepthMarks"])
    six_rear, six_front = map(zpos, world["sixDepthMarks"])
    seat = zpos(world["seatZ"])
    monitor = zpos(world["monitorZ"])
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1170 745" role="img" aria-labelledby="title description">
  <title id="title">What FOUR and FOUR changes</title>
  <desc id="description">Left, the inherited SIX diagonals and their centered FOUR comparison in the same local plane. Right, a common World Z scale shows the retained EIGHT division, SIX frame, Seat, and two separate planes. The installed apertures are deliberately unplotted.</desc>
  <defs>
    <marker id="a-arrow" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto"><path d="M0 0L6 3L0 6Z" fill="#79d6cf"/></marker>
    <marker id="b-arrow" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto"><path d="M0 0L6 3L0 6Z" fill="#bdb0f4"/></marker>
  </defs>
  <style>
    text{{font:16px system-ui,sans-serif;fill:#e5f0f4}}
    .title{{font-size:35px;font-weight:700}} .heading{{font-size:21px;font-weight:700}}
    .small{{font-size:14px;fill:#b9cbd1}} .muted{{fill:#b9cbd1}}
    .teal{{fill:#79d6cf}} .lilac{{fill:#bdb0f4}} .gold{{fill:#edc484}}
    .panel{{fill:#162832;stroke:#3d5662}}
    .native{{stroke:#97afba;stroke-width:2;fill:none}}
    .registered{{stroke:#79d6cf;stroke-width:2;fill:none}}
    .survey{{stroke:#edc484;stroke-width:1.5;stroke-dasharray:5 4;fill:none}}
    .a{{stroke:#79d6cf;stroke-width:2.5;fill:none;marker-end:url(#a-arrow)}}
    .b{{stroke:#bdb0f4;stroke-width:2.5;fill:none;marker-end:url(#b-arrow)}}
    .a-trial,.b-trial{{stroke:#8fa7b3;stroke-width:1.5;stroke-dasharray:4 4;fill:none}}
  </style>
  <rect width="1170" height="745" rx="14" fill="#0d1b25"/>
  <text x="32" y="32" class="small">PUBLIC-SITUATION-MACHINE- · SPECIAL GEOMETRICAL INSPECTIONING</text>
  <text x="32" y="81" class="title">What FOUR and FOUR changes</text>
  <text x="32" y="112" class="muted">The new registration fixes spans and local correspondences. The inherited World and material frames keep their coordinates.</text>

  <rect x="30" y="139" width="545" height="351" rx="10" class="panel"/>
  <text x="53" y="173" class="heading">R05 · one signed trial plane</text>
  <rect x="84" y="193" width="216" height="216" class="native"/>
  <rect x="120" y="229" width="144" height="144" fill="#203a42" stroke="#79d6cf" stroke-width="2"/>
{diagonal_strokes(r05["sixEndpointsUV"], "-trial")}
{diagonal_strokes(r05["fourEndpointsInSameTrialUV"], "")}
  <circle cx="192" cy="301" r="4.5" fill="#e5f0f4"/>
  <text x="270" y="218" class="small teal">A</text>
  <text x="270" y="390" class="small lilac">B</text>
  <path d="M84 434v-5m0 5h216m0 0v-5M120 457v-5m0 5h144m0 0v-5" class="native"/>
  <text x="192" y="450" text-anchor="middle" class="small">SIX</text>
  <text x="192" y="474" text-anchor="middle" class="small teal">FOUR</text>
  <text x="328" y="218">Retained SIX witness</text>
  <text x="328" y="240" class="small">6√2 = {r05["sixDiagonal"]:.6f} extents</text>
  <text x="328" y="277" class="teal">Centered FOUR readback</text>
  <text x="328" y="299" class="small">4√2 = {r05["fourDiagonal"]:.6f} extents</text>
  <text x="328" y="339" class="small">Center (3, 3, 0) · local z = 0</text>
  <text x="328" y="360" class="small">One extent on each side</text>
  <text x="328" y="399" class="small">A · lower left TO upper right</text>
  <text x="328" y="420" class="small">B · upper left TO lower right</text>
  <text x="328" y="457" class="small gold">Trial only · World mount unset</text>

  <rect x="594" y="139" width="546" height="351" rx="10" class="panel"/>
  <text x="618" y="173" class="heading">Inherited World · signed Z</text>
  <rect x="{rear:g}" y="230" width="{divide-rear:g}" height="36" fill="#254753"/>
  <rect x="{divide:g}" y="230" width="{front-divide:g}" height="36" fill="#24404e"/>
  <path d="M{rear:g} 226v45m0 -5h{front-rear:g}m0 5v-45M{divide:g} 226v45" class="registered"/>
  <text x="{(rear+divide)/2:g}" y="253" text-anchor="middle" class="teal">FOUR</text>
  <text x="{(divide+front)/2:g}" y="253" text-anchor="middle" class="teal">FOUR</text>
  <text x="{rear:g}" y="217" text-anchor="middle" class="small">−6.5</text>
  <text x="{front:g}" y="217" text-anchor="middle" class="small">+1.5</text>
  <path d="M{six_rear:g} 286v12m0 -6h{six_front-six_rear:g}m0 -6v12" class="native"/>
  <text x="{(six_rear+six_front)/2:g}" y="316" text-anchor="middle" class="small">SIX framing depth</text>
  <path d="M{seat:g} 325v28m{divide-seat:g} -28v28m{monitor-divide:g} -28v28" class="survey"/>
  <text x="{seat-8:g}" y="371" text-anchor="end" class="small">Seat −3</text>
  <text x="{divide:g}" y="391" text-anchor="middle" class="small">Division −2.5</text>
  <text x="{monitor+8:g}" y="371" class="small">Monitor −1</text>
  <path d="M{divide:g} 407h{monitor-divide:g}m0 -5v10m-{monitor-divide:g} -10v10" class="survey"/>
  <text x="{(divide+monitor)/2:g}" y="434" text-anchor="middle" class="gold">+1.50</text>
  <text x="618" y="466" class="small gold">Survey both mounted centers, the SEAM and aperture normals.</text>

  <rect x="30" y="510" width="1110" height="194" rx="10" class="panel"/>
  <text x="53" y="548" class="heading">What carries across a TURN</text>
  <text x="53" y="582" class="teal">Earlier XT TOWARD YT</text>
  <text x="279" y="582" class="muted">→</text>
  <text x="315" y="582">Next XT TO XT</text>
  <text x="479" y="582" class="muted">→</text>
  <text x="514" y="582">XT TOWARD XT</text>
  <text x="682" y="582" class="muted">→</text>
  <text x="718" y="582">Next XT TOWARD YT</text>
  <text x="53" y="615" class="small">Carry the ordered source, origin, terminal and B measure. The next signed fit and receiver still need evidence.</text>
  <text x="53" y="644" class="small">YT TOWARD YT requires separate qualified issue. YT TOWARD XT retains its own return and gathering office.</text>
  <text x="53" y="673" class="small">Later TERMs can RE-Fashion WITHIN the same TURN. FOUR fixes the aperture spans at the Crossing.</text>
</svg>
"""


if __name__ == "__main__":
    result = inspect()
    (HERE / "comparison.svg").write_text(build_plate(result), encoding="utf-8")
    print(json.dumps(result, indent=2, default=lambda value: float(value)))
