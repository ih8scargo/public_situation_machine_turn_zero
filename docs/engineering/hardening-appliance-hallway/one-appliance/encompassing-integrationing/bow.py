"""Reproduce the measured E Bow from its native sampled source and render both Bearings."""

import json
import math
import sys
from decimal import Decimal, localcontext
from pathlib import Path

root = Path(__file__).resolve().parents[5]
archive = root / "docs/architecture/inspectioning/one-working-machine"
native = json.loads((archive / "motor-witness.json").read_text())["composition"]["closure"]["bow"]
filed = json.loads((archive / "seventeenth-e-evidence.json").read_text())["bow"]
assert len(native) == 17 and native == filed["points"]


def chart(point):
    x, y, z = point
    return [x + 3, z + 5.02, 0.4 - y]


lengths = [math.dist(a, b) for a, b in zip(native, native[1:])]
developed = math.fsum(lengths)
chord = math.dist(native[0], native[-1])
reciprocal = [chart(point) for point in reversed(native)]
assert abs(developed - filed["sampleLength"]) < 1e-14
assert abs(chord - filed["chord"]) < 1e-14
assert abs(developed - math.fsum(math.dist(a, b) for a, b in zip(reciprocal, reciprocal[1:]))) < 1e-14

with localcontext() as ctx:
    ctx.prec = 50
    parameters = [Decimal(i) / 16 for i in range(17)]
    reconstructed = [
        [3 + Decimal(".12") * t + Decimal(".48") * t * (1 - t),
         Decimal("1.63"), Decimal("-2.59") + Decimal(".74") * t]
        for t in parameters
    ]
    sample_residual = max(math.dist(list(map(float, a)), b) for a, b in zip(reconstructed, native))
    assert sample_residual < 1e-14

    def exact_norm(a, b):
        return sum((x - y) ** 2 for x, y in zip(a, b)).sqrt()

    sampled_decimal = sum(exact_norm(a, b) for a, b in zip(reconstructed, reconstructed[1:]))
    chord_decimal = exact_norm(reconstructed[0], reconstructed[-1])

delta = [b - a for a, b in zip(native[0], native[-1])]
delta_b_return = [b - a for a, b in zip(reciprocal[0], reciprocal[-1])]
record = {
    "source": filed["source"],
    "samples": native,
    "reciprocal_return_samples": reciprocal,
    "segment_lengths": lengths,
    "developed": developed,
    "chord": chord,
    "developed_minus_chord": developed - chord,
    "a_forward_vector": delta,
    "b_return_vector": delta_b_return,
    "a_forward_unit": [component / chord for component in delta],
    "b_return_unit": [component / chord for component in delta_b_return],
    "developed_decimal_of_reconstructed_samples": str(sampled_decimal),
    "chord_decimal_of_reconstructed_samples": str(chord_decimal),
    "reconstructed_sample_max_residual": sample_residual,
    "loaded_curvature": filed["loadedCurvature"],
}


def panel(title, x0, points, ordinate, coordinate_label, order):
    low = min(p[ordinate] for p in points)
    locations = [(x0 + 42 + (p[ordinate] - low) * 420, 284 - (p[0] - min(x[0] for x in points)) * 420)
                 for p in points]
    start, end = locations[0], locations[-1]
    polyline = " ".join(f"{x:.3f},{y:.3f}" for x, y in locations)
    dots = "".join(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="2.4"/>' for x, y in locations)
    return f'''
    <g>
      <rect x="{x0}" y="143" width="395" height="224" fill="#f8fafc" stroke="#a9b9ca"/>
      <text x="{x0+18}" y="170" class="heading">{title}</text>
      <text x="{x0+18}" y="191" class="sub">{order}</text>
      <line x1="{start[0]}" y1="{start[1]}" x2="{end[0]}" y2="{end[1]}" stroke="#8a4c1e" stroke-width="2" stroke-dasharray="5 4"/>
      <polyline points="{polyline}" fill="none" stroke="#0f6387" stroke-width="3" marker-end="url(#arrow)"/>
      <g fill="#0f6387">{dots}</g>
      <text x="{start[0]}" y="{start[1]+19}" text-anchor="middle" class="sub">FROM</text>
      <text x="{end[0]}" y="{end[1]+19}" text-anchor="middle" class="sub">TOWARD</text>
      <text x="{x0+18}" y="343" class="sub">{coordinate_label}</text>
    </g>'''


svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="880" height="450" viewBox="0 0 880 450" role="img" aria-labelledby="title desc">
  <title id="title">EIGHT Bow String in two Bearings</title>
  <desc id="desc">The same 17 directed native Bow samples in A and the reciprocal returning B chart, alongside their dashed end-to-end chords.</desc>
  <defs>
    <style>text {{fill:#15283c;font: 15px sans-serif}} .heading {{font-weight:bold;font-size:18px}} .sub {{font-size:13px}} .title {{font-size:27px;font-weight:bold}}</style>
    <marker id="arrow" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0 L10 5 L0 10 Z" fill="#0f6387"/></marker>
  </defs>
  <rect width="880" height="450" fill="white"/>
  <text x="30" y="45" class="title">EIGHT Bow String · paired directed readings</text>
  <text x="30" y="77">Developed sampled extent {developed:.15f} · chord {chord:.15f}</text>
  <text x="30" y="105">Equal scale in both views · blue sampled length · brown dashed chord</text>
  {panel("A · originating", 30, native, 2, "Horizontal Z → · vertical X ↑ · Y=1.63", "Source indices 0 → 16")}
  {panel("B · reciprocal Return", 455, reciprocal, 1, "Horizontal Y → · vertical X ↑ · Z=−1.23", "Same source indices 16 → 0")}
  <text x="30" y="407" class="sub">Loaded curvature, common purchasing contact and physical clearance unregistered.</text>
</svg>
'''

def fittings_svg():
    data = json.loads(Path(__file__).with_name("circuit.json").read_text())["fittings"]

    def view(x0, side, ordinate, sign, center, subheading):
        def plot(point):
            x, y = point[0], sign * point[ordinate]
            return [x0 + 21 + 180 * (x - center), 343 - 180 * (y - 1.22)]

        sail = " ".join(f"{x:.3f},{y:.3f}" for x, y in [plot(row[side]) for row in data["sail"]])
        collar = " ".join(f"{x:.3f},{y:.3f}" for x, y in [plot(row[side]) for row in data["collar"]])
        cup_x, cup_y = plot(data["cup"][side])
        return f"""
        <g>
          <rect x="{x0}" y="118" width="395" height="237" fill="#f8fafc" stroke="#a9b9ca"/>
          <text x="{x0+18}" y="146" class="heading">View {side.upper()}</text>
          <text x="{x0+18}" y="169" class="sub">{subheading}</text>
          <polyline points="{sail}" fill="#b6def1" fill-opacity=".7" stroke="#0f6387" stroke-width="3"/>
          <polyline points="{collar}" fill="none" stroke="#7b4928" stroke-width="4"/>
          <circle cx="{cup_x}" cy="{cup_y}" r="5" fill="white" stroke="#415b6c" stroke-width="2"/>
        </g>"""

    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="880" height="444" viewBox="0 0 880 444" role="img" aria-labelledby="title desc">
      <title id="title">Sail Cloth, Sounding Cup and Collar in the native medium source</title>
      <desc id="desc">Planar projections in A and B. The Cloth quadrangle, Cup center and short Collar axis are distinct geometrical records.</desc>
      <style>text {{fill:#15283c;font:15px sans-serif}} .heading {{font-weight:bold;font-size:18px}} .sub {{font-size:13px}} .title {{font-size:25px;font-weight:bold}}</style>
      <rect width="880" height="444" fill="white"/>
      <text x="30" y="42" class="title">Sail Cloth, Sounding Cup and Collar · paired native projections</text>
      <text x="30" y="75">Blue · .96 × .22 Cloth    Brown · .35 Collar axis    Ring · Cup center</text>
      {view(30, "a", 1, 1, 2.0, "X → · Y ↑ · Cloth depth Z=−3.49")}
      {view(455, "b", 2, -1, 5.0, "X → · −Z ↑ · Cloth depth Y=1.53")}
      <text x="30" y="385" class="sub">Cup and Cloth coincide in this projection at the Cloth edge center. Their native axial separation is .20.</text>
      <text x="30" y="410" class="sub">Native fitting references retained. No supported common bearing, loaded transfer or FIFTH mounting measured.</text>
    </svg>
"""


if len(sys.argv) != 2 or sys.argv[1] not in {"json", "svg", "fittings"}:
    raise SystemExit("Usage: python3 bow.py json|svg|fittings")
if sys.argv[1] == "json":
    print(json.dumps(record, indent=2, sort_keys=True))
elif sys.argv[1] == "svg":
    print("\n".join(line.rstrip() for line in svg.splitlines()))
else:
    print("\n".join(line.rstrip() for line in fittings_svg().splitlines()))
