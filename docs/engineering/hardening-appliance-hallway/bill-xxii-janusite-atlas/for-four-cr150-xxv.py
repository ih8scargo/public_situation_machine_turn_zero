"""Replay CR-150 source arithmetic and draw the signed comparison plate."""
from itertools import product
from math import dist, isclose, sqrt
from pathlib import Path
from subprocess import check_output
from xml.sax.saxutils import escape
import json
import re

PRINT = "fb32d3c361b88c89142a8bc039185fd6f08c85c1"
PAIRED = "bcea90d6a7d25e716df150b569c2526e9de4e20a"
NATIVE = "c44b49b389076726d17292896b1ace8c958edbc8"
HALL = "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas"


def source(ref, path):
    return check_output(["git", "show", f"{ref}:{path}"], text=True)


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def scale(a, s):
    return tuple(x * s for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return y*w-z*v, z*u-x*w, x*v-y*u


def to_b(p):
    x, y, z = p
    return x + 3, z + 5.02, .40 - y


def to_a(p):
    x, y, z = p
    return x - 3, .40 - z, y - 5.02


def close(a, b):
    assert dist(a, b) < 1e-9, (a, b)


commission = source(PRINT, "docs/correspondencing/conjoint-recommissioning-xxxvi-braining-stemming-sixteen-resolutionings-for-four-2026-12-21.md")
paired = source(PAIRED, "docs/correspondencing/retreading-correspondencing-mobs.md")
inscriptions = re.findall(r"^\*\*(THIS ONE MACHINE FOU?R EVERY ONE)\*\*$", commission, re.M)
assert inscriptions == ["THIS ONE MACHINE FOR EVERY ONE", "THIS ONE MACHINE FOUR EVERY ONE"]
assert all(inscription in paired for inscription in inscriptions)
old, new = (text.replace(" ", "") for text in inscriptions)
assert [len(old), len(new)] == [25, 26]
assert [len(text) for text in inscriptions] == [30, 31]
assert [sum(c == " " for c in text) for text in inscriptions] == [5, 5]
assert [list(map(len, text.split(" "))) for text in inscriptions] == [
    [4, 3, 7, 3, 5, 3], [4, 3, 7, 4, 5, 3]
]
assert old[12] == "N" and new[12:14] == "NE" and new[16] == "U"
assert new[:16] + new[17:] == old
native_title = "THE PUBLIC SITUATION MACHINE"
native_letters = native_title.replace(" ", "")
assert len(native_letters) == 25 and native_letters[12] == "U"
assert tuple(len(range(n-1)) for n in (25, 26, 27)) == (24, 25, 26)
assert 3 * (9 - 1) + 2 == 26

faces = json.loads(source(NATIVE, "priv/grounding/twentieth/lawful-relationings.json"))["squares"]
ordered_faces = {}
orders = [(0, 0), (4, 0), (4, 4), (0, 4)]
max_error = 0.0
for face in faces:
    native = face.get("sourceBoundary", face["boundary"])[:4]
    b = list(map(to_b, native))
    p, q, r, s = b
    u, v = scale(sub(q, p), .25), scale(sub(s, p), .25)
    normal = cross(u, v)
    close((dot(u,u), dot(v,v), dot(u,v)), (1,1,0))
    assert isclose(dot(normal, normal), 1, abs_tol=1e-9)
    for point, local in zip(b, orders):
        offset = sub(point, p)
        close((dot(offset,u), dot(offset,v), dot(offset,normal)), (*local, 0))
        close(add(p, add(scale(u, local[0]), scale(v, local[1]))), point)
    assert all(dist(b[i], b[(i+1)%4]) > 3.999999999 for i in range(4))
    close(scale(add(p,r), .5), scale(add(q,s), .5))
    for point, original in zip(reversed(b), reversed(native)):
        error = dist(to_a(point), original)
        assert error < 1e-9
        max_error = max(error, max_error)
    ordered_faces[face["id"]] = b
    print(face["id"], "B center", tuple(round(x, 9) for x in scale(add(p,r), .5)),
          "B normal", tuple(round(x, 9) for x in normal))
assert len(ordered_faces) == 4
centers = [scale(add(b[0], b[2]), .5) for b in ordered_faces.values()]
assert dist(centers[0],centers[1]) > 1 and dist(centers[0],centers[2]) > 1

for l, r in product(range(-5, 6), repeat=2):
    common, diff = (l+r)/2, (r-l)/2
    assert (common-diff, common+diff) == (l,r)
    assert ((r+l)/2, (l-r)/2) == (common,-diff)
assert all(isclose(1.2 - abs(.4 * n), margin) for n, margin in ((0, 1.2), (1, .8)))
assert isclose(1.2 - abs(.4 * -3), 0, abs_tol=1e-12)
assert isclose(1.2 - abs(.4 * -4), -.4)
assert len(range(17)) - 1 == 16
assert [96 - 12*(i%8) for i in (0,8,16)] == [96,96,96]
assert [round(1.4-i*.125, 2) for i in (0,8,16)] == [1.4,.4,-.6]

start = (4.249314874098486,2.5562088123840065,-1.7739490215114482)
here = (3,2.40,-3)
displacement = sub(here,start)
close(add(here, scale(displacement,-1)), start)
material_overrun = 1.7960562856192914 - .44901407140482286
assert isclose(material_overrun,1.3470422142144686)
b_start, b_here = to_b(start), to_b(here)
guide_miss = dist(b_here[1:],b_start[1:])
assert isclose(guide_miss,1.235962052378291)
assert isclose(dot(displacement,(0,1,0)),-.1562088123840066)
assert isclose(sqrt(18),dist((15,3,0),(18,0,0)))
print(f"16 ordered face corners and inverses. Maximum A/B residual {max_error:.3g}.")
print(f"121 Common/Differential pairs. Prepared overrun {material_overrun:.9f}, Guide miss {guide_miss:.9f}.")

parts = ['<svg xmlns="http://www.w3.org/2000/svg" width="1150" height="770" viewBox="0 0 1150 770">',
         '<rect width="1150" height="770" fill="#f6f5ef"/>']
colors = ["#275c61", "#9e4032", "#27568b", "#665284"]
def label(x,y,text,size=15,color="#202f36",family="sans-serif"):
    parts.append(f'<text x="{x}" y="{y}" font-family="{family}" font-size="{size}" fill="{color}">{escape(text)}</text>')
def poly(points,color,dash=""):
    coords = " ".join(f"{x:.3f},{y:.3f}" for x,y in points)
    parts.append(f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="2" stroke-dasharray="{dash}"/>')
label(36,40,"CR-150 · Closure TOWARD HERE",28)
label(36,67,"The letter centerings and the registered B-first source faces")
for i,(name,value) in enumerate(zip(["Native Cage","FOR • Letter 13","FOUR • boundary 13│14"],[native_title,*inscriptions])):
    y=118+i*48
    label(36,y,name)
    label(250,y,value,22,family="monospace")
    mark = [index for index, glyph in enumerate(value) if glyph != " "][12]
    x=250+(mark+(.98 if i==2 else .12))*13.25
    poly([(x,y+6),(x+(0 if i==2 else 10),y+6 if i!=2 else y-23)],"#9e4032")
label(36,269,"B-first signed views • native four-square source boundaries",20)
for i,(horizontal,vertical,caption) in enumerate([(0,2,"Plan • X′ / Z′"),(0,1,"Elevation • X′ / Y′"),(1,2,"Transverse • Y′ / Z′")]):
    ox=65+365*i
    label(ox,306,caption,17)
    pairs=[(p[horizontal],p[vertical]) for b in ordered_faces.values() for p in b]
    min_u,min_v=map(min,zip(*pairs))
    def view(p):
        return ox+(p[horizontal]-min_u)*52,512-(p[vertical]-min_v)*44
    for n,b in enumerate(ordered_faces.values()):
        coords=list(map(view,b))
        poly(coords+[coords[0]],colors[n],["","7 4","2 5","10 3 2 3"][n])
        x,y=view(scale(add(b[0],b[2]),.5))
        parts.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="4" fill="{colors[n]}"/>')
    poly([view(b_start),view(b_here)],"#222222","3 3")
for i,(name,color) in enumerate(zip(ordered_faces,colors)):
    label(36+270*i,557,name,14,color)
label(36,589,"Dashed black • prepared U13→HERE comparison chord. Mounted Bearing and receiver binding held.")
label(36,633,"Bar / Scissoring • signed local comparisons",20)
for i,(l,r) in enumerate([(0,0),(-2,-2),(-1,1)]):
    x=42+365*i
    label(x,671,f"L={l:+}, R={r:+}   C={(l+r)/2:+g}, D={(r-l)/2:+g}",17)
    label(x,697,["Neutral reference","Equal stations • prepared −18°","Opposed stations • no common rectangle"][i],14)
label(36,744,"Source geometry only • separate owner registrations and independent physical supports remain held.")
parts.append('</svg>')
Path(__file__).with_suffix(".svg").write_text("\n".join(parts)+"\n", encoding="utf-8")
