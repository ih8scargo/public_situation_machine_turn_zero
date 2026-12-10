"""Render a World A side section and the two-dimensional R59 plan from the replay."""

import json
from pathlib import Path

root = Path(__file__).resolve().parent
data = json.loads((root / "section.json").read_text())
projection = data["projection"]
glass = data["glass"]
reciprocal = data["five"]

svg = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1100 595" role="img"
  aria-labelledby="title description">
  <title id="title">Registered Projectioning and Reciprocal FIVE</title>
  <desc id="description">Two World A projections. Solid cyan marks native Eye to ONE.
  Amber dashes mark the proposed computational segment from Glass to TWO.
  The screen blocks the direct continuation. The right section shows the R59 points
  FIVE, FOUR, and THREE and the failed direct FIVE cast toward the EIGHT reference.</desc>
  <style>
    text { fill:#ecf1ef; font: 16px system-ui,sans-serif }
    .heading {font-size: 25px;font-weight: 650}
    .muted {fill:#bac8d1;font-size:14px}
    .axis {stroke:#788c9d;stroke-width:1}
  </style>
  <rect width="1100" height="595" rx="15" fill="#11232e"/>
  <path class="axis" d="M575 68v433"/>
  <text class="heading" x="25" y="39">Glass and the registered bend</text>
  <text class="muted" x="25" y="65">Side section · World A · Z horizontally, Y vertically</text>
  <text class="heading" x="595" y="39">Reciprocal FIVE</text>
  <text class="muted" x="595" y="65">R59 plan · World A · X horizontally, Z vertically</text>''']


def side(point):
    _, y, z = point
    return 53 + (z + 3.5) * 185, 475 - (y - 1) * 145


def plan(point):
    x, _, z = point
    return 628 + (x - 3) * 89, 393 - (z + 3) * 63


def line(p, q, color, view=side, dash=None, width=2.5):
    x1,y1 = view(p)
    x2,y2 = view(q)
    dashes = f' stroke-dasharray="{dash}"' if dash else ""
    svg.append(f'<line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}"'
               f' stroke="{color}" stroke-width="{width}"{dashes}/>')


def point(p, label, dx, dy, color, view=side):
    x,y = view(p)
    svg.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')
    svg.append(f'<text x="{x+dx:.2f}" y="{y+dy:.2f}">{label}</text>')


cyan = "#7ce2dc"
amber = "#ffd186"
coral = "#ea9f8f"
chalk = "#cbd6e1"
eye = projection["eye_from"]
one = projection["one_hit"]["point"]
screen = projection["monitor_hit"]["point"]
head, two = projection["outgoing_a"]
one_corners = projection["one"]["corners"]
line(one_corners[0], one_corners[3], "#557b86", width=4)
line([3,1.5,-1.01], [3,3.3,-1.01], chalk, width=4)
line(eye, one, cyan)
line(one, screen, cyan, dash="3 7")
line(head, two, amber, dash="9 5")
line(*glass["post"], amber, width=1.6)
point(eye,"Seated Eye",-33,26,cyan)
point(one,"Aperture ONE",-45,27,cyan)
point(two,"TWO receiver",-30,53,amber)
point(screen,"Physical stop",-46,29,coral)
point(head,"Head (0,0)",-101,-10,amber)
point(glass["post"][1],"UP ONE",-64,-11,amber)

five, four, three = reciprocal["r59"]
eight = reciprocal["eighth"]
line(five,four,cyan,plan)
line(four,three,cyan,plan)
line(five,eight,coral,plan,dash="6 6")
line(*[reciprocal["seat_back"]["corners"][i] for i in (0,1)],chalk,plan,width=4)
point(five,"FIVE",9,4,cyan,plan)
point(four,"FOUR",-36,-15,cyan,plan)
point(three,"THREE",4,26,cyan,plan)
point(eight,"EIGHT",9,4,coral,plan)
svg.append('''<text class="muted" x="600" y="447">Cyan preserves the ordered R59 course and its reverse.</text>
<text class="muted" x="600" y="470">The direct FIVE cast misses both finite NINTH panes.</text>
<text class="muted" x="25" y="527">Amber dashes show the signed address relay, one geometric comparison of the outgoing segment.</text>
<text class="muted" x="25" y="554">ONE transfers its address at the screen. The Eye segment and the outgoing segment have distinct origins.</text>
<text class="muted" x="25" y="580">The independent Projectioning Light, Bellows sections, and exact NINTH channel are recorded in the signed register.</text>
</svg>''')
(root.parent / "registered-section.svg").write_text("\n".join(svg) + "\n")
