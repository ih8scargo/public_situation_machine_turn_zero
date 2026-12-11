"""Compose the paired A and B sections of the resolved elevation in their signed charts."""
import json
from pathlib import Path

d = Path(__file__).resolve().parent
j = json.loads((d / "elevation.json").read_text())
a = j["body_elevation"]["a"]
b = j["body_elevation"]["b"]


def fmt(p):
    return "[" + ", ".join(f"{x:g}" for x in p) + "]"


panels = []
for face, start, sign, top, chart in [("A", 96, 1, 66, a), ("B", 1104, -1, 672, b)]:
    y = 383
    scale = 27
    x_end = start + sign * chart["run"] * scale
    y_end = y - chart["rise"] * scale
    y_45 = y - chart["run"] * scale
    x_label = x_end + sign * 12
    text_anchor = "start" if sign == 1 else "end"
    panels.append(f"""
      <text x="{top}" y="105" class="title">VIEW {face}</text>
      <text x="{top}" y="130" class="muted">Held UP {fmt(chart["up"])} · run {chart["run"]:.6f}</text>
      <path d="M{start} {y}H{x_end}V{y_45}" class="baseline"/>
      <path d="M{start} {y}L{x_end} {y_45}" class="reference"/>
      <path d="M{start} {y}L{x_end} {y_end}" class="actual"/>
      <circle cx="{start}" cy="{y}" r="4" fill="#84dac4"/>
      <circle cx="{x_end}" cy="{y_end}" r="4" fill="#84dac4"/>
      <text x="{x_label}" y="{y_45+6}" text-anchor="{text_anchor}" class="gold">45° reference</text>
      <text x="{x_label}" y="{y_end+6}" text-anchor="{text_anchor}" class="mint">35.264390° resolved</text>
      <text x="{top}" y="422">FROM {fmt(chart["origin"])}</text>
      <text x="{top}" y="450">TOWARD {fmt(chart["target"])}</text>
      <text x="{top}" y="478" class="muted">Signed body displacement {fmt(chart["displacement"])}</text>
    """)

header = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 630" role="img" aria-labelledby="title desc">
<title id="title">Paired reciprocal terminal elevation</title>
<desc id="desc">At equal run, the SIX by SIX by SIX body diagonal rises SIX while the matched 45 degree reference rises 6 square root 2. View B has the exact signed transport and the same physical elevation.</desc>
<style>
  svg{font:18px system-ui,sans-serif;fill:#ebf5ef} .title{font-size:23px;font-weight:700}
  .muted{fill:#b2cbc2}.actual{stroke:#84dac4;stroke-width:4;fill:none}.mint{fill:#84dac4}
  .reference{stroke:#f0bd70;stroke-width:2;stroke-dasharray:7 6;fill:none}.gold{fill:#f0bd70}
  .baseline{stroke:#678682;stroke-width:1;fill:none}
</style>
<rect width="1200" height="630" fill="#162b28"/>
<text x="66" y="57" font-size="28" font-weight="700">Terminal elevation · the signed SIX body diagonal</text>
<path d="M600 93V490M66 513H1134" class="baseline"/>
"""
footer = """
<text x="66" y="549" class="mint">−9.735610° from the matched 45° reference · −2.485281 extents of rise at the held horizontal run</text>
<text x="66" y="580" class="muted">135° transverse is perpendicular to the resolved tangent. The 180° Opening Slice roll keeps that tangent.</text>
<text x="66" y="608" class="muted">Body-scale comparison. The SEVENTH prepared receiver and installed terminal throat keep separate source addresses.</text>
</svg>
"""
(d / "paired-elevation.svg").write_text(header + "\n".join(panel.rstrip() for panel in panels) + footer)
