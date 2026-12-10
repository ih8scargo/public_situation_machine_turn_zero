"""Build the conjunction plate from signed exact-source and PRETEND replay records."""

import json
from pathlib import Path

root = Path(__file__).resolve().parent
native = json.loads((root / "registration.json").read_text())
svg = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 700" role="img"
aria-labelledby="title desc">
<title id="title">First recursive RE-STEPPING framing</title>
<desc id="desc">Four panels compare the exact World frame divisions, the ordered HERE corners, two finite trial coils, and the shared PRETEND ceiling and next floor.</desc>
<style>text{fill:#e8f0ef;font:14px sans-serif}.h{font-weight:bold;font-size:21px}.sub{fill:#b4c7ce;font-size:13px}</style>
<rect width="1080" height="700" rx="18" fill="#14232d"/>
<path d="M540 24v638 M22 340h1036" fill="none" stroke="#4e6671"/>
</svg>'''.replace("</svg>", "")]

def txt(x, y, value, cls=""):
    svg.append(f'<text x="{x}" y="{y}" class="{cls}">{value}</text>')

def line(p, q, color, dashed=False, width=2):
    dash = ' stroke-dasharray="6 5"' if dashed else ""
    svg.append(f'<line x1="{p[0]}" y1="{p[1]}" x2="{q[0]}" y2="{q[1]}" stroke="{color}" stroke-width="{width}"{dash}/>')

def poly(points, color, width=2, dashed=False):
    for x,y in zip(points, points[1:]):
        line(x,y,color,dashed,width)

def point(p, color):
    svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="4" fill="{color}"/>')

cyan, amber, pink, grey = "#83dfd4", "#f9cf89", "#ef9a9c", "#8fadb8"
txt(26, 42, "A. World depth and Table reference", "h")
txt(26, 65, "Z horizontal, Y vertical · World A with X suppressed", "sub")
def yz(p):
    return (74+(p[2]+6.5)*48, 276-p[1]*23)
for label,color in (("eight",cyan),("six",amber)):
    a,b = native["world"][label]
    poly([yz(p) for p in [a,[a[0],b[1],a[2]],b,[b[0],a[1],b[2]],a]],color)
for s in native["divisions"]:
    p = yz(s["station_a"])
    line((p[0],p[1]),(p[0],276),grey,True,1)
    point(p,amber)
    txt(p[0]-13,296,f'{s["world_z"]:g}')
t=yz(native["table"]["finished_table"]); point(t,pink)
txt(30,317,"EIGHT (cyan), SIX (amber), Table datum (pink). Marks are stations, not openings.","sub")

txt(562,42,"B. HERE corners and reciprocal passage","h")
txt(562,65,"Ordered native HERE chart · visual positions require signed projection","sub")
rect=[(632,254),(950,254),(950,95),(632,95),(632,254)]
poly(rect,cyan)
for i,((x,y),v) in enumerate(zip(rect,native["corners"])):
    point((x,y),cyan)
    label=("TOWARD Folder","FROM prospective","TOWARD File File","FROM inherited")[i]
    txt(x-28, y+(21 if i<2 else -12),label)
line(rect[0],rect[2],amber,True)
txt(562,302,"Diagonal and names await corner-to-Rail and custody fitment.", "sub")
txt(562,321,"Perch, Glass, Seat and FIVE keep the independent registered charts.", "sub")

txt(26,376,"C. Two bounded Footing profiles","h")
txt(26,397,"GeometryExploration · local XY, Z omitted · prepared, common center","sub")
def xy(p):
    return (265+(p[0]-3)*155,650-p[1]*77)
for f,color in zip(native["footing_trials"],(cyan,amber)):
    poly([xy(p) for p in f["points"]],color)
    point(xy(f["entrance"]),pink)
txt(276,425,"Common native entry")
txt(38,650,"Trial solids interfere at the common aperture.", "sub")
txt(38,671,"Native helix source and ordered frames are filed separately.", "sub")

txt(562,376,"D. Closure and next Flooring","h")
txt(562,397,"ClosingFraming · same World boundary, separate prerequisites","sub")
for y,k,color,label in ((646,"floor",grey,"Preceding Flooring"),
                        (520,"approachingFloor",amber,"Ceiling / next Flooring"),
                        (405,"followingCeiling",cyan,"Next Ceiling, prospective")):
    line((589,y),(827,y),color)
    point((705,y),color)
    txt(839,y+5,f'{label} · Y={native["closing_a"][k][1]:g}')
line((705,646),(705,405),grey,True,1)
txt(565,673,"No occupied passage or next ROOMING receipt is asserted.","sub")
svg.append("</svg>")
(root.parent / "registered-plates.svg").write_text("\n".join(svg)+"\n")
