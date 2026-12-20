"""Rebuild the signed Apron section from the three filed source objects."""
import json
from math import dist, isclose, atan2, degrees
from pathlib import Path

plate = Path(__file__).resolve().with_suffix(".svg")
root = plate.parents[4] / "priv/grounding"
def read(name):
    return json.loads((root / (name + ".json")).read_text())

f = read("eighteenth/configurationings")["folding"]
chart = read("twentieth/lawful-relationings")["chart"]
x, y, z = read("twentieth/twentieth-c-relationings")["seam"]["halfSections"][0]["path"][0]
seam = [(x-2,y,z), (x+2,y,z)]
assert f["physicalMount"] is None and f["axis"] == [1,0,0]
assert f["down"][3] == f["hinge"] and f["down"][2] == f["toward"]
h = f["hinge"]
r = dist(h, seam[0])
angle = degrees(atan2(h[2]-z, h[1]-y))
assert isclose(angle, f["degrees"], abs_tol=1e-10)

def b(p):
    delta = [i-j for i,j in zip(p,chart["native"])]
    return [v+sum(d*a[k] for d,a in zip(delta,chart["basis"]))
            for k,v in enumerate(chart["table"])]

def residual(face, passage, transform):
    errors = []
    for i,j,p in [(3,0,passage[0]),(2,1,passage[1])]:
        start,end = map(transform,(face[i],face[j]))
        assert abs(dist(start,end)-4) < 1e-12
        q = [a+(c-a)*r/4 for a,c in zip(start,end)]
        errors.append(dist(q,transform(p)))
    return max(errors)

for name, transform in [('A',lambda p:p), ('B',b)]:
    folded = residual(f["folded"],seam,transform)
    down = residual(f["down"],seam,transform)
    reverse = residual(f["folded"],seam[::-1],transform)
    assert 0 < r < 4 and folded < 1e-12 and down > .6 and abs(reverse-4)<1e-12
    print(name, "folded, down at same station, reversed",folded,down,reverse)
print("hinge distance, fraction, angle",r,r/4,angle)
print("B endpoints",list(map(b,seam)))

def xy(p):
    return f"{540+101*p[2]:.3f},{370-101*p[1]:.3f}"

plate.write_text(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 860 565">
<rect width="860" height="565" fill="#101e30"/>
<g font-family="sans-serif" fill="#f5f3e8">
<text x="36" y="43" font-size="24">XXV   /   Stage Apron • A section along X</text>
<text x="36" y="70" fill="#abc3da">+Y up   ·   +Z right   ·   101 px/u   ·   passage extends 4 u along +X</text>
<path d="M{xy(f['folded'][0])} L{xy(h)}" stroke="#55dac9" stroke-width="5"/>
<path d="M{xy(h)} L{xy(f['down'][0])}" stroke="#f9b855" stroke-width="5"/>
<path d="M{xy(seam[0])} H{xy(h).split(',')[0]}" stroke="white" stroke-dasharray="4 4"/>
<circle cx="{540+101*z}" cy="{370-101*y}" r="7" fill="white"/>
<text x="520" y="102">Hinge</text>
<text x="238" y="128">SEAM • end view</text>
<text x="527" y="151">Down plane gap  {abs(h[2]-z):.9f} u</text>
<text x="527" y="192" fill="#55dac9">Folded station</text>
<text x="527" y="216">{r:.9f} u from hinge</text>
<text x="527" y="240">{100*r/4:.6f}% of leaf depth</text>
<text x="130" y="329" fill="#55dac9">Folded • {angle:.6f}°</text>
<text x="522" y="496" fill="#f9b855">Down</text>
<text x="36" y="537">Geometric incidence only   /   physicalMount = null   /   AT REST YELLOW</text>
</g></svg>'''+chr(10))
