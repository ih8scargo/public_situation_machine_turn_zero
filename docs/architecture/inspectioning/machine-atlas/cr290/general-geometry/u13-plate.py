"""Render the U13 supplement and check its signed public comparisons."""
import argparse
from html import escape
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = json.loads((ROOT / "u13-center.json").read_text(encoding="utf-8"))
A, B = (DATA["charts"][c] for c in ("A", "B"))
INK, TEAL, AMBER, RED = "#17333b", "#126766", "#8d501b", "#943552"


def text(x, y, value, size=17, color=INK, weight=400):
    return (f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" '
            f'font-weight="{weight}">{escape(str(value))}</text>')


def box(x, y, w, h, color="#fffdf6"):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" fill="{color}" stroke="#c0cdca"/>'


def path(points, color=TEAL, width=2, dashed=False):
    xy = " ".join(f"{x:.3f},{y:.3f}" for x,y in points)
    dash = ' stroke-dasharray="7 5"' if dashed else ''
    return f'<polyline points="{xy}" fill="none" stroke="{color}" stroke-width="{width}"{dash}/>'


def dot(x, y, color=TEAL, radius=5):
    return f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{radius}" fill="{color}"/>'


def fmt(p, digits=6):
    return "(" + ", ".join(f"{x:.{digits}f}".rstrip("0").rstrip(".") for x in p) + ")"


def sign(p):
    x, y, z = p
    return [x+3,z+5.02,.4-y]


def sub(a,b):
    return [x-y for x,y in zip(a,b)]


def vec(p):
    return sub(sign(p),sign([0,0,0]))


def assert_close(a,b):
    assert math.dist(a,b) < 1e-10, (a,b)


def slab(start, end, bounds):
    lo, hi = 1e-10, 1-1e-10
    for o,q,x,y in zip(start,end,*bounds,strict=True):
        delta = q-o
        if abs(delta)<1e-12:
            if not x <= o <= y:
                return None
            continue
        near, far = sorted([(x-o)/delta,(y-o)/delta])
        lo,hi = max(lo,near),min(hi,far)
        if lo>hi:
            return None
    return [lo,hi]


def camera_checks():
    camera=A["camera"]
    origin=camera["origin"]
    targets = [("straight down",camera["target_straight"])]
    targets += [(f"raised station {n}",r["target"]) for n,r in zip((25,26,27),camera["aimed"],strict=True)]
    targets += [("left Workshop tine",camera["aimed_tines"][0]["target"]),
                ("right Workshop tine",camera["aimed_tines"][1]["target"]),
                ("Workshop CENTER",camera["aimed_center"]["target"])]
    table=DATA["tables"]
    result=[]
    for label,target in targets:
        delta=sub(target,origin)
        t=(table["finished"][1]-origin[1])/delta[1]
        contact=[x+t*y for x,y in zip(origin,delta)]
        radius=math.hypot(contact[0]-table["finished"][0],contact[2]-table["finished"][2])
        annulus = 0<t<1 and table["radial_bore"]<=radius<=table["radial_rim"]
        solids=[k for k,bounds in DATA["stock"].items() if k!="cb:table" and slab(origin,target,bounds) is not None]
        result.append({"aim":label,"A":target,"B":sign(target),"top_t":t,"top_radius":radius,
                       "table_annulus_before_target":annulus,"stock_before_target":solids})
    return result


def validate():
    assert len(DATA["letters"]) == 25
    assert DATA["original"]["ordinal"] == 13
    assert DATA["law_fields"]["ordered_signed_measure"] is None
    assert DATA["original"]["maximum_projectioning_height"] is None
    for i,letter in enumerate(DATA["letters"],1):
        assert letter["id"]==f"inscription-letter-{i}" and letter["displayed"]==i+1
        assert letter["leading_bar_trial"]-0.5==i-1 and letter["trailing_bar_trial"]-0.5==i
    for key in ("workshop","cage","coil"):
        assert_close(sign(A["centers"][key]),B["centers"][key])
    for a,b in zip(A["workshop"]["aperture"],B["workshop"]["aperture"],strict=True):
        assert_close(sign(a),b)
    assert_close(vec(A["zeroeth"]["direction"]),B["zeroeth"]["direction"])
    for ar,br in zip(A["camera"]["aimed"],B["camera"]["aimed"],strict=True):
        assert_close(sign(ar["target"]),br["target"])
        assert_close(vec(ar["direction"]),br["direction"])
    for a,b in zip(A["winding"],B["winding"],strict=True):
        assert_close(sign(a["point"]["regarded"]),b["point"]["regarded"])
        assert a["degrees"]==b["degrees"]==a["index"]*45
        assert a["winding"]==b["winding"]==a["index"]//8
    for a,b in zip(A["framing"]["rows"],B["framing"]["rows"],strict=True):
        u=.50+(a["ordinate"]-1.405)/10
        assert math.isclose(u,.48+(a["station"]-24)*.01,abs_tol=1e-14)
        assert math.isclose(1.405+10*(u-.50),.40-b["ordinate"],abs_tol=1e-14)
        assert_close(sign(a["native"]),b["native"])
    for a,b in zip(A["boundary_rules"]["samples"],B["boundary_rules"]["samples"],strict=True):
        assert_close(sign(a["point"]),b["point"])
        assert a["native"]["result"]==b["native"]["result"]
    return camera_checks()


def workshop_panel(chart, record, left):
    out=box(left,335,547,319)
    out+=text(left+18,367,"Signed Workshop "+chart+" · 2.40 × 2.40 prepared",20,INK,650)
    screen=record["workshop"]["aperture"]
    col,row=(0,1) if chart=="A" else (0,2)
    up=1 if chart=="A" else -1
    center=record["centers"]["workshop"]
    project=lambda p:(left+165+55*(p[col]-center[col]),490-55*up*(p[row]-center[row]))
    out+=path([project(p) for p in screen+screen[:1]],AMBER,2,True)
    for tine in record["tines"]:
        out+=path([project(p) for p in tine["endpoints"]],TEAL,4)
    out+=dot(*project(center))
    start,end=record["workshop"]["approach"]
    labelx=left+275
    out+=text(labelx,423,"CENTER "+fmt(center,2),15,TEAL,700)
    out+=text(labelx,453,"Entry "+fmt(start,2),15)
    out+=text(labelx,479,"Toward "+fmt(end,2),15)
    out+=text(labelx,505,("ZEROETH +Z" if chart=="A" else "ZEROETH +Y")+" · perpendicular to face",14)
    out+=text(labelx,553,"Forward t=.60 / reverse .40",15,TEAL,650)
    out+=text(labelx,578,"UV (.50,.50) · same finite point",15)
    out+=text(left+18,637,"Detached tines and incidence; installed reserved-ONE Square still held.",14,RED)
    return out


def plate(controls):
    root='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1180 1130" role="img" aria-labelledby="title desc" font-family="system-ui,sans-serif">'
    root+='<title id="title">U13 CENTER and the reserved ONE for Projectioning</title><desc id="desc">Signed unit comparison, Workshop tines, prepared domain, camera rays and winding phase.</desc>'
    root+=box(0,0,1180,1130,"#f8f4e9")+text(32,42,"CR-292  /  STATION 25  /  AT REST YELLOW",16,TEAL,700)
    root+=text(32,79,"U13 CENTER · TWENTY-SIX OVER TWENTY-FIVE",29,INK,700)
    root+=box(26,103,1128,207)
    root+=text(44,136,"Equal-unit placement trial · b = s + .5  /  s = b − .5",20,INK,700)
    start=103
    dx=37.5
    for i in range(27):
        x=start+i*dx
        root+=path([(x,171),(x,187)],TEAL)
        if i in (0,1,12,13,14,25,26):
            root+=text(x-6,168,str(i),14,TEAL,650)
    root+=path([(start,181),(start+26*dx,181)],TEAL,3)
    root+=text(43,187,"Bar b",15)
    for i in range(26):
        x=start+(i+.5)*dx
        root+=path([(x,219),(x,234)],AMBER)
        if i<25:
            letter=DATA["letters"][i]
            root+=text(x+12,256,letter["glyph"],14,INK,750 if i==12 else 400)
    root+=path([(start+.5*dx,228),(start+25.5*dx,228)],AMBER,3,True)
    root+=text(43,234,"s",16,AMBER)
    center=start+13*dx
    root+=path([(center,172),(center,225)],RED,2,True)+dot(center,224,RED)
    root+=text(center-49,285,"13/26 = 12.5/25 = .50",17,TEAL,700)
    root+=text(103,283,"HALF 0→.5",14,AMBER,650)+text(983,283,"HALF 25.5→26",14,AMBER,650)
    root+=text(466,302,"One scalar reserve; UP OVER needs its own supported spatial origin and axes.",13,RED)
    root+=workshop_panel("A",A,26)+workshop_panel("B",B,607)

    root+=box(26,672,547,217)
    root+=text(44,703,"Current prepared TURN ZERO extent",20,INK,650)
    geom=A["boundary_rules"]["limit"]["maximum"]
    guard=A["boundary_rules"]["samples"][1]
    for i,(label,extent,color) in enumerate([
        ("Retained appointment",A["boundary_rules"]["limit"]["appointed"],TEAL),
        ("Protected address edge",guard["signed_distance"],TEAL),
        ("Geometric face edge",geom,AMBER)]):
        y=740+45*i
        root+=text(44,y,f"{label} · {extent:.9f}",15,color,650)
        root+=path([(44,y+12),(44+extent*3050,y+12)],color,4,color==AMBER)
    root+=text(44,876,"EX-TENT from held origin reference · supported limit still NIL",14,RED)

    root+=box(607,672,547,217)
    root+=text(626,703,"Fixed Camera · (6,6,−2) A / (9,3.02,−5.6) B",19,INK,650)
    for i,row in enumerate(controls):
        blocked=row["table_annulus_before_target"] or bool(row["stock_before_target"])
        copy=f"{row['aim']} · {('stock before target' if blocked else 'no model stock before target')}"
        root+=text(626,735+20*i,copy,15,RED if blocked else TEAL)
    root+=text(626,879,"Finite model rays only · optics, viewport and mounted support independent",13,RED)

    root+=box(26,908,1128,164)
    root+=text(44,943,"Eight 45° intervals per winding · 96 sampled addresses per winding",20,INK,700)
    for i,row in enumerate(A["winding"]):
        x=54+66.5*i
        root+=dot(x,989,TEAL if i%8==0 else AMBER,6 if i%8==0 else 4)
        root+=text(x-4,1010,str(row["index"]),12)
        if i%8==0:
            root+=text(x-3,972,f"{row['degrees']}° · sample {row['sample']}",14,TEAL,700)
    root+=path([(54,989),(1118,989)],TEAL,1)
    root+=text(44,1045,"Same azimuth at 0 / 360 / 720°. A Y = −1 / 0 / 1. B Z = 1.4 / .4 / −.6. These are prepared coordinates.",16)
    root+=text(28,1105,"Native cut "+ DATA["executable"][:8]+" · original E/P and whole .01 carry · see u13-center.md for source and inverse.",15,TEAL,700)
    return root+"</svg>\n"


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--check",action="store_true")
    args=parser.parse_args()
    controls=validate()
    drawing=plate(controls)
    out=ROOT/"u13-center.svg"
    if args.check:
        assert out.read_text(encoding="utf-8")==drawing
    else:
        out.write_text(drawing,encoding="utf-8")
    for row in controls:
        print(json.dumps(row,ensure_ascii=False,separators=(",",":")))


if __name__=="__main__":
    main()
