"""Generate the concluding AT REST plate from witness.exs output."""
import json
import math
import sys
from pathlib import Path
from xml.sax.saxutils import escape

native = json.loads(Path(sys.argv[1]).read_text())


def loop(points):
    return [*points, points[0]]


def rectangle(bounds, y):
    (xl, _, zl), (xh, _, zh) = bounds
    return loop([[xl, y, zl], [xh, y, zl], [xh, y, zh], [xl, y, zh]])


def circle(origin, radius):
    x, y, z = origin
    return loop([[x + radius * math.cos(i * math.tau / 96), y,
                  z + radius * math.sin(i * math.tau / 96)] for i in range(96)])


def panel(x, y, title, subtitle, project, paths):
    output = [f'<rect x="{x}" y="{y}" width="468" height="270" rx="5" class="panel"/>',
              f'<text x="{x + 16}" y="{y + 27}">{escape(title)}</text>',
              f'<text x="{x + 16}" y="{y + 250}" class="note">{escape(subtitle)}</text>']
    projected = [(color, [project(*p) for p in points]) for color, points in paths]
    us, vs = zip(*(point for _, points in projected for point in points))
    scale = min(425 / max(1e-9, max(us) - min(us)), 185 / max(1e-9, max(vs) - min(vs)))
    for color, points in projected:
        point_string = " ".join(
            f"{x + 234 + scale * (u - (max(us) + min(us))/2):.3f},"
            f"{y + 132 + scale * (v - (max(vs) + min(vs))/2):.3f}"
            for u, v in points
        )
        output.append(f'<polyline class="{color}" points="{point_string}"/>')
    return output


def plan(x, y, z):
    return x, z


def side(x, y, z):
    return z, -y


def iso(x, y, z):
    return x + .42 * z, -y + .27 * z


lo, hi = native["platform"]
cylinder_center = [(lo[0] + hi[0]) / 2, lo[1], (lo[2] + hi[2]) / 2]
axle = native["stock"]["cb:square-axle"]["bounds"]
low_profile = rectangle(axle, axle[0][1])
high_profile = rectangle(axle, axle[1][1])
actual_leg = [("axle", [p, q]) for p, q in zip(low_profile, high_profile, strict=True)]
here = loop(native["here"]["corners"])
table = native["flat_table"]["path"]
rise = [
    ("warm", [[0, 0, 0], [0, 1, 1]]),
    ("cool", [[0, 0, 0], [0, 1, math.sqrt(2)]]),
    ("compare", [[0, 0, 0], [0, 0, 1.5], [0, 1, 1.5], [0, 1, 0], [0, 0, 0]]),
]
faces = [("stock", loop(face["corners"])) for face in native["cage"]["faces"]]
coil = native["historical_opening_slice_trace"]
out = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 980 664" role="img" aria-labelledby="title desc">
<title id="title">Concluding AT REST geometry for EARLINE</title>
<desc id="desc">Four source-bound panels give the platform and circle, the finite square Axle with native Cross and seam, the common-rise signed comparisons, and the historical helix with one native Cage cell.</desc>
<style>
text{font:600 16px system-ui;fill:#e9f0f4}.title{font-size:24px}.note{font:13px system-ui;fill:#b3c4ce}
.panel{fill:#182a36;stroke:#445a68}polyline{fill:none;stroke-width:1.7}
.cool{stroke:#5de0be}.warm{stroke:#ffbf81}.cross{stroke:#c4b7ff}.stock{stroke:#bdcdd8}
.axle{stroke:#f5c485;stroke-width:2}.compare{stroke:#b0bdce;stroke-dasharray:4 4}
</style>
<rect width="980" height="664" fill="#10202c"/>
<text x="16" y="32" class="title">Fundamental OUT-Reading-Menting · circles and squares</text>
<text x="16" y="53" class="note">Exact native d6e37b6 · World A except the explicitly local common-rise comparison</text>''']
out += panel(16, 70, "SIX, FOUR and the standing circle", "Plan · dashed FOUR overhang .50 · square Axle in copper",
             plan, [("stock", rectangle(native["platform"], 0)), ("cool", circle(cylinder_center, 3)),
                    ("compare", here), ("axle", low_profile), ("warm", table)])
out += panel(496, 70, "Square Axle and central Setting", "Stock, the native Cross and the S-E-A-M",
             iso, [("axle", low_profile), ("axle", high_profile), *actual_leg,
                   ("stock", rectangle(native["stock"]["cb:seat"]["bounds"], 1.1)),
                   ("compare", native["native_seam"]), ("warm", native["native_bar"]),
                   *[("cross", path) for path in native["crossing"]["paths"]]])
out += panel(16, 354, "ONE rise · two distinct Bearinging reaches", "45° reaches 1 · 35.264390° reaches √2",
             side, rise)
out += panel(496, 354, "Helix and CUBICAL address comparison", "Helix in copper · Rail in green · Cage in white",
             iso, [("warm", coil), ("cool", native["native_rail"]["points"]), *faces, *[("cross", p) for p in native["crossing"]["paths"]]])
out.append('<text x="16" y="650" class="note">The Half Pipe and occupied Rail–Cage passage require recovered finite mounting. Separate panels use independent view scales.</text>')
out.append("</svg>")
print("\n".join(out))
