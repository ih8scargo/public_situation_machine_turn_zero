"""Render Cabinet reference views from the exact native computed readback."""
import html
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
record = json.loads((HERE / "signed.json").read_text())
ninth = json.loads((HERE / "ninth.json").read_text())
points = {key: value["a"] for key, value in record["native_counterpoints"].items()}
points["ahead"] = record["road"]["comparison"]["prospective"][1]
points["pocket"] = record["confirmed_pocket_comparison"]["point"]
monitor_x, monitor_y, monitor_z = record["monitor"]["origin"]
monitor_half_height = record["monitor"]["stock"][1] / 2
points["monitor_lower"] = [monitor_x, monitor_y - monitor_half_height, monitor_z]
points["monitor_upper"] = [monitor_x, monitor_y + monitor_half_height, monitor_z]
points["pointer"] = record["pointing"]["outComparison"][1]
points["table"] = record["optics"]["structural_table"]

def mapped(p):
    chart=record["native_chart"]
    difference=[p[i]-chart["native"][i] for i in range(3)]
    return [chart["table"][i]+sum(chart["basis"][j][i]*difference[j] for j in range(3)) for i in range(3)]

def txt(x,y,label,cls="text"):
    return f'<text class="{cls}" x="{x:.1f}" y="{y:.1f}">{html.escape(label)}</text>'

def path(pts,color,dash=""):
    p=" ".join(f"{x:.2f},{y:.2f}" for x,y in pts)
    return f'<polyline points="{p}" fill="none" stroke="{color}" stroke-width="1.8"{dash}/>'

out=['''<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="1080" viewBox="0 0 1120 1080" role="img" aria-labelledby="title desc">
<title id="title">Cabinet Work · exact native reference Regards</title>
<desc id="desc">Six signed views of measured single-ship reference points and finite NINTH controls. No Crystal Ball tip, Shell, engagement points or mutual lines are assigned coordinates.</desc>
<style>
text{font-family:system-ui,sans-serif;font-size:12px;fill:#26354a}.heading{font-size:26px;font-weight:650;fill:#12243b}
.sub{font-size:13px;fill:#516276}.chart{font-size:16px;font-weight:650;fill:#12243b}
.number{font-family:monospace;font-size:12px;fill:#556476}.label{font-size:12px;font-weight:650;paint-order:stroke;stroke:#fff;stroke-width:3}
</style><rect width="1120" height="1080" fill="#f1f4f8"/>''']
out.extend([txt(28,37,"Cabinet Work · registered reference Regards","heading"),
            txt(28,60,"Native comparison at 213dce21 · one extent per grid interval · closure and mounting remain open","sub")])

def view(x,y,title, subtitle, coords, domain, labels, segments):
    out.append(f'<rect x="{x}" y="{y}" width="520" height="302" rx="12" fill="white" stroke="#d1dce9"/>')
    out.append(txt(x+16,y+25,title,"chart"))
    out.append(txt(x+16,y+44,subtitle,"sub"))
    u0,u1,v0,v1=domain
    scale=min(447/(u1-u0),217/(v1-v0))
    px=x+40+(447-scale*(u1-u0))/2
    py=y+60+(217-scale*(v1-v0))/2
    def plot(p):
        u,v=coords(p)
        return px+(u-u0)*scale,py+(v1-v)*scale
    for u in range(int(u0),int(u1)+1):
        xp=px+(u-u0)*scale
        out.append(f'<line x1="{xp:.2f}" x2="{xp:.2f}" y1="{py:.2f}" y2="{py+(v1-v0)*scale:.2f}" stroke="#dce4ed"/>')
        out.append(txt(xp-3,py+(v1-v0)*scale+15,str(u),"number"))
    for v in range(int(v0),int(v1)+1):
        yp=py+(v1-v)*scale
        out.append(f'<line x1="{px:.2f}" x2="{px+(u1-u0)*scale:.2f}" y1="{yp:.2f}" y2="{yp:.2f}" stroke="#dce4ed"/>')
        out.append(txt(px-24,yp+4,str(v),"number"))
    for sequence,color,dash in segments:
        out.append(path([plot(points[k]) for k in sequence],color,dash))
    for key,label,dx,dy,color in labels:
        x1,y1=plot(points[key])
        out.append(f'<circle cx="{x1:.2f}" cy="{y1:.2f}" r="3.7" fill="{color}" stroke="white" stroke-width="0.9"/>')
        out.append(txt(x1+dx,y1+dy,label,"label"))

blue="#244f85"
red="#a34942"
green="#15776d"
orange="#a36e16"
dashed=' stroke-dasharray="5 4"'
view(24,77,"UP OVER · World A","Right +X, up −Z, looking toward −Y",lambda p:(p[0],-p[2]),(0,8,0,6),
     [("seat","Seat",7,-8,blue),("cross","Cross",7,-8,red),("pocket","Pocket center",-106,15,green),
      ("cob_body","COB comparison",8,-8,blue),("ahead","HALF", -12,20,orange)],
     [(["bar_from","bar_toward"],red,""),(["cob_body","ahead"],orange,"")])
view(576,77,"DOWN UNDER · World A","Right −X, up −Z, looking toward +Y",lambda p:(-p[0],-p[2]),(-8,0,0,6),
     [("seat","Seat",7,-8,blue),("cross","Cross",7,-8,red),("pocket","Pocket center",8,15,green),
      ("cob_body","COB comparison",-103,-8,blue),("ahead","HALF",0,20,orange)],
     [(["bar_from","bar_toward"],red,""),(["cob_body","ahead"],orange,"")])
view(24,402,"Seated section · World A · X=3","Right +Z, up +Y · monitor and Cross have independent Z",lambda p:(p[2],p[1]),(-4,0,0,4),
     [("seat","Seat",7,-8,blue),("cross","Cross datum",10,7,red),
      ("pointer","OUT comparison",4,-8,orange),("foot","Groundward foot",7,-8,green)],
     [(["foot","seat"],blue,""),(["monitor_lower","monitor_upper"],"#8a98ab",dashed),(["cross","pointer"],orange,dashed)])
view(576,402,"Reciprocal section · Chart B · X=6","Right +Zᴮ, up +Yᴮ · proper −90° X, signed origin change",lambda p:(mapped(p)[2],mapped(p)[1]),(-4,2,0,5),
     [("seat","Seat B",-62,16,blue),("cross","Cross B",11,9,red),
      ("pointer","OUT comparison B",9,-9,orange),("foot","Foot B",10,15,green)],
     [(["foot","seat"],blue,""),(["monitor_lower","monitor_upper"],"#8a98ab",dashed),(["cross","pointer"],orange,dashed)])
ninth_quad = ninth["ninthRespondingSource"]["quadWorldA"]
for index, point in enumerate(ninth_quad):
    points[f"perch_quad_{index}"] = point
points["ninth_perch"] = ninth["perch"]["perch"]
points["eighth_opening"] = ninth["perch"]["opening"]
points["behind_origin"] = ninth["ninthRespondingSource"]["upperTrialRayInQuad"]["point"]
x_at_perch = points["ninth_perch"][0]
points["perch_flat_low"] = [x_at_perch, ninth_quad[0][1], ninth_quad[0][2]]
points["perch_flat_high"] = [x_at_perch, ninth_quad[2][1], ninth_quad[2][2]]
(_, y_low, z_low), (_, y_high, z_high) = ninth["eighthBounds"]
for index, (y, z) in enumerate([(y_low,z_low), (y_low,z_high), (y_high,z_high), (y_high,z_low)]):
    points[f"eight_bound_{index}"] = [x_at_perch, y, z]
for index, (x_side,y_side) in enumerate([(-1,-1),(1,-1),(1,1),(-1,1)]):
    points[f"physical_monitor_{index}"] = [
        monitor_x + x_side * record["monitor"]["stock"][0] / 2,
        monitor_y + y_side * monitor_half_height,
        monitor_z
    ]
def loop(prefix):
    return [f"{prefix}_{index}" for index in (0,1,2,3,0)]
view(24,727,"NINTH → EIGHTH · World A · X=4.5","Right +Z, up +Y · trial and finite Flat section",lambda p:(p[2],p[1]),(-7,3,0,10),
     [("ninth_perch","NINTH upper trial",-102,-7,blue),("eighth_opening","EIGHTH opening",9,6,green),
      ("behind_origin","Behind · outside Flat",-144,-4,red),("perch_flat_high","Flat upper edge",-84,-7,orange)],
     [(loop("eight_bound"),"#8a98ab",""),(["perch_flat_low","perch_flat_high"],orange,""),
      (["ninth_perch","eighth_opening"],blue,""),(["behind_origin","ninth_perch"],red,dashed)])
view(576,727,"NINTH Flat control · World A · Z=−1","Right +X, up +Y · physical monitor shown at its projected boundary",lambda p:(p[0],p[1]),(0,6,0,6),
     [("perch_quad_2","NINTH Flat",-88,-8,orange),("physical_monitor_0","Monitor stock",-53,15,blue),
      ("cross","Cross datum",9,10,red)],
     [(loop("perch_quad"),orange,""),(loop("physical_monitor"),blue,dashed)])
out.append(txt(28,1053,"Source-backed comparisons. Operative tip, fitted Head on XT, recursive Shell and mutual THREE remain unregistered.","sub"))
out.append("</svg>")
(HERE.parent / "cabinet-registered-regards.svg").write_text("\n".join(out)+"\n")
