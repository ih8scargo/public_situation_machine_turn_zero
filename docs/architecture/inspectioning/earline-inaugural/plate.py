"""Generate EARLINE's chart-A square plate from the exact native JSON."""
import json
from pathlib import Path

root = Path(__file__).resolve().parent
record = json.loads((root / "originating-native.json").read_text())
chart = record["charts"]["A"]
squares = record["squares"]

def screen(point):
    x, y, z = point
    return (125 + 55*x - 20*z, 378 - 68*y + 20*z)

def polygon(points):
    return " ".join(f"{x:.1f},{y:.1f}" for x, y in map(screen, points))

def line(endpoints, color):
    (x1, y1), (x2, y2) = map(screen, endpoints)
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{color}" stroke-width="3"/>'

layers = [
    ("foldedTHERE", "#a75620"),
    ("stageSEAM", "#625991"),
    ("nearHERE", "#17635d"),
]
shapes = "\n".join(
    f'<polygon points="{polygon(chart[key])}" fill="{color}" fill-opacity=".22" stroke="{color}" stroke-width="2"/>'
    for key, color in layers
)
links = line(chart["stageSEAM"][2:4], "#625991")
svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 940 430" width="940" height="430" role="img" aria-labelledby="title desc">
<title id="title">HERE and folded THERE through the Stage</title>
<desc id="desc">Native chart A coordinates are rendered with an oblique projection. Both squares have four-unit sides. Their connecting Stage is at the common edge. Mounted passage remains open.</desc>
<rect width="940" height="430" fill="#fbf9f3"/>
<g font-family="system-ui, sans-serif" fill="#17282d">
<text x="30" y="45" font-size="25" font-weight="700">HERE and THERE through the Stage</text>
<text x="30" y="72" font-size="14">Originating Standing · native chart A · oblique projection</text>
{shapes}
{links}
<path d="M555 101V345" stroke="#c5c3ba"/>
<text x="585" y="125" fill="#17635d" font-size="17" font-weight="700">Near HERE · FOUR × FOUR</text>
<text x="585" y="150" font-size="14">Upward normal · invariant reference</text>
<text x="585" y="194" fill="#625991" font-size="17" font-weight="700">Stage S-E-A-M and Bar hinge</text>
<text x="585" y="219" font-size="14">Cross-to-edge residual {squares["crossingToStageEdge"]:g}</text>
<text x="585" y="263" fill="#a75620" font-size="17" font-weight="700">Folded THERE · FOUR × FOUR</text>
<text x="585" y="288" font-size="14">Opposing normal · rigid +{squares["foldDegrees"]}° comparison</text>
<text x="585" y="313" font-size="14">A/B inverse residual ≤ {record["charts"]["B"]["inverseResidual"]:.2e}</text>
<path d="M30 366H908" stroke="#c5c3ba"/>
<text x="30" y="392" font-size="14">Mounted closing and finite OVER ACROSS passage remain open.</text>
</g>
</svg>
'''
(root / "square-relations.svg").write_text(svg)
