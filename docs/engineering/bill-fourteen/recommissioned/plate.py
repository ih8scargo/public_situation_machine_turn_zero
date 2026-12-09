"""Generate fixed, orthographic inspection views from the native JSON readback."""
import json
import math
import sys
from pathlib import Path
from xml.sax.saxutils import escape

source = json.loads(Path(sys.argv[1]).read_text())
assert source["native"] == "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
platform = source["platform"]
here = source["here"]["corners"]
assert min(p[0] for p in here) - platform[0][0] == -.5
assert math.isclose(source["screen"]["farPlane"] - source["screen"]["nearPlane"], .009)
assert source["table"]["inverse_residual"] < 1e-9


def edges(bounds):
    """Return the twelve segments of an axis-aligned stock piece."""
    low, high = bounds
    for axis in range(3):
        j, k = [i for i in range(3) if i != axis]
        for v in (low[j], high[j]):
            for w in (low[k], high[k]):
                points = []
                for u in (low[axis], high[axis]):
                    point = [0, 0, 0]
                    point[axis], point[j], point[k] = u, v, w
                    points.append(point)
                yield points


def circle(center, radius, count=64):
    x, y, z = center
    return [[x + radius * math.cos(math.tau * i / count), y,
             z + radius * math.sin(math.tau * i / count)] for i in range(count + 1)]


def panel(column, row, title, subtitle, paths, projection):
    x, y = 20 + column * 320, 70 + row * 260
    output = [
        f'<rect x="{x}" y="{y}" width="300" height="240" rx="6" class="panel"/>',
        f'<text x="{x + 13}" y="{y + 26}">{escape(title)}</text>',
        f'<text x="{x + 13}" y="{y + 221}" class="small">{escape(subtitle)}</text>',
    ]
    projected = [(name, [projection(*p) for p in points]) for name, points in paths]
    xs, ys = zip(*(point for _, points in projected for point in points))
    dx, dy = max(xs) - min(xs), max(ys) - min(ys)
    scale = min(262 / max(dx, 1e-9), 156 / max(dy, 1e-9))
    for name, points in projected:
        encoded = " ".join(
            f"{x + 150 + scale * (u - (max(xs) + min(xs)) / 2):.3f},"
            f"{y + 120 + scale * (v - (max(ys) + min(ys)) / 2):.3f}"
            for u, v in points
        )
        output.append(f'<polyline class="{name}" points="{encoded}"/>')
    return output


def iso(x, y, z):
    return x + .43 * z, -y + .32 * z


def top(x, y, z):
    return x, z


def side(x, y, z):
    return z, -y


lo, hi = platform
grid = []
for station in range(7):
    grid += [
        ("grid", [[lo[0] + station, lo[1], lo[2]], [lo[0] + station, lo[1], hi[2]]]),
        ("grid", [[lo[0], lo[1], lo[2] + station], [hi[0], lo[1], lo[2] + station]]),
    ]

stock = {key: list(edges(value["bounds"])) for key, value in source["stock"].items()}
bearing = source["bearing"]
ring = [("axis", circle(p, r, bearing["sides"])) for p in (bearing["from"], bearing["toward"])
        for r in (bearing["inner_radius"], bearing["outer_radius"])]
centerline = [("axis", source["footing"]), ("cross", source["bar"]), ("seam", source["seam"])]
low, high = source["stock"]["cb:seat"]["bounds"]
zero = source["footing"][0]
wedgings = [
    ("seam", [hip, source["sacral"], zero, hip])
    for hip in ([high[0], low[1], low[2]], [low[0], low[1], low[2]])
]
cross = [("cross", p) for p in source["crossing"]["paths"]]
cylinder_axis = [[(lo[0] + hi[0]) / 2, y, (lo[2] + hi[2]) / 2] for y in (lo[1], hi[1])]
cylinder = [("ref", circle(p, 3)) for p in cylinder_axis]
for i in range(8):
    cylinder.append(("grid", [circle(p, 3, 8)[i] for p in cylinder_axis]))

pieces = [("stock", p) for group in stock.values() for p in group]
folds = source["waistband_folds"]
handle = [("seam", [fold["grip"], fold["target"]]) for fold in folds]
handle += [("ref", folds[1]["outline"] + folds[1]["outline"][:1])]
table = [(color, source["table"][key]["path"]) for color, key in (("ref", "flat"), ("seam", "upstanding"))]
local_box = [("ref", edge) for edge in edges([[-1, -1, 0], [1, 1, 2]])]
local_box += [("cross", [[0, 0, 0], [0, 0, 2]]), ("seam", [[0, 0, 2], [1, 0, 2]])]

output = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 980 605" role="img" aria-labelledby="title desc">
<title id="title">Twenty-Eighth native geometry and bounded comparisons</title>
<desc id="desc">Six generated orthographic panels from native stock and presentation frames. Open couplings and unregistered mounted geometry are left open.</desc>
<style>
text{font:600 15px system-ui;fill:#e7f0f6}.title{font-size:21px}.small{font:12px system-ui;fill:#adc2cd}
.panel{fill:#172835;stroke:#39505e}polyline{fill:none;stroke-width:1.55}
.grid{stroke:#54707d;stroke-width:.8}.stock{stroke:#b0c1cd}.ref{stroke:#66dfc2}
.axis{stroke:#efbb7c}.cross{stroke:#bfaeff}.seam{stroke:#df9f84;stroke-dasharray:5 3}
</style>
<rect width="980" height="605" fill="#101e29"/>
<text x="20" y="31" class="title">The SIX-extent platform and its native Relationings</text>
<text x="20" y="52" class="small">Native d6e37b6 · exact source geometry with independently marked comparisons</text>''']
output += panel(0, 0, "SIX platform and FOUR HERE", "FOUR outline · plan only", grid + pieces + wedgings + [("ref", here + here[:1])], top)
output += panel(1, 0, "Seat, Cushion and Axle", "Open coupling · lower receiver unresolved", pieces + ring + centerline + [("ref", p) for p in edges(source["cushion"])], side)
output += panel(2, 0, "Cylindrical Standing", "SIX diameter · known local Cross in violet", cylinder + cross + [("axis", cylinder_axis)], iso)
output += panel(0, 1, "Waistband and Handle", "−45°, zero, +45° · native comparison", pieces + handle + centerline + wedgings, iso)
output += panel(1, 1, "Flat and UPSTANDING Table", "Same vertices · fixed native center", table, iso)
output += panel(2, 1, "Centered TWO Pocketing", "Local bounds · reciprocal receiving fit open", local_box, iso)
output.append("</svg>")
print("\n".join(output))
