"""Regenerate the signed SIX along THROUGH FIVE comparison and three SVGs."""
from decimal import Decimal
from hashlib import sha256
from html import escape
from math import atan2, cos, dist, floor, hypot, pi, radians, sin, sqrt, tau
from pathlib import Path
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
ROLES = HERE.parent.parent.relative_to(ROOT).as_posix()
ATLAS = "docs/architecture/inspectioning"
EARLIER = "13697a8a7a3ff56a743c07811649b5fc4c50ce54"
WORLD = "23a82950f9a701bfd45e42263dedb5a55a058925"
REGISTRY = "c9c9aaf44af0367103dbbe109778af82d70c43f7"
PRINT = "48c1548e6d49d707bfbab1ab65c24c8f132386d0"
HANDLE = "c564d4abf1b093a662bbd43eab9713b771d285f1"
URL = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob"
SOURCES = {}
TOL = 1e-10


def source(ref, path):
    data = subprocess.check_output(["git", "show", f"{ref}:{path}"], cwd=ROOT)
    SOURCES[f"{ref}:{path}"] = dict(url=f"{URL}/{ref}/{path}", sha256=sha256(data).hexdigest())
    return data


def record(ref, path):
    return json.loads(source(ref, path))


def add(a, b, scale=1):
    return [x+scale*y for x,y in zip(a,b,strict=True)]


def sub(a,b):
    return add(a,b,-1)


def dot(a,b):
    return sum(x*y for x,y in zip(a,b,strict=True))


def lerp(a,b,t):
    return add(a,sub(b,a),t)


def chart(a):
    x,y,z=a
    return [x+3,z+5.02,.4-y]


def cross2(a,b):
    return a[0]*b[1]-a[1]*b[0]


def flat(a):
    return a[0],a[2]


def plan(a):
    return a[0],a[1]


def elev(a):
    return a[1],-a[2]


def segments(points):
    return zip(points,points[1:])


def crossing_search(one,two):
    hits={}
    for i,(a,b) in enumerate(segments(one)):
        v=flat(sub(b,a))
        for j,(c,d) in enumerate(segments(two)):
            w=flat(sub(d,c))
            den=cross2(v,w)
            if abs(den)<TOL:
                continue
            q=flat(sub(c,a))
            t,s=cross2(q,w)/den,cross2(q,v)/den
            if TOL<t<1-TOL and TOL<s<1-TOL:
                hits[i,j]=(t,s)
    return hits


def point_at(curve,index,t):
    return lerp(curve[index],curve[index+1],t)


def helix(u):
    theta=tau*u/96
    return [3+1.5*cos(theta),-u/96,-3+1.5*sin(theta)]


def curve_hit(a,b,j):
    """Intersect the local Civic segment with the verified analytic circle."""
    origin=flat(sub(a,[3,0,-3]))
    direction=flat(sub(b,a))
    p=dot(direction,direction)
    q=dot(origin,direction)
    r=dot(origin,origin)-1.5**2
    disc=q*q-p*r
    assert p>0 and disc>0
    candidates=[]
    for t in ((-q-sqrt(disc))/p,(-q+sqrt(disc))/p):
        if 0<t<1:
            point=lerp(a,b,t)
            phase=(atan2(point[2]+3,point[0]-3)%tau)*96/tau
            sample=phase+96*round((j+.5-phase)/96)
            if j<sample<j+1:
                candidates.append((t,sample,point))
    (t,sample,point),=candidates
    other=helix(sample)
    assert dist(flat(point),flat(other))<TOL
    return t,sample-j,point,other


def local_section(pair, one, two):
    """Station plane uses the Civic plan tangent plus B depth."""
    tangent=sub(one[1],one[0])[:2]
    n=hypot(*tangent)
    u=[c/n for c in tangent]
    normal=[-u[1],u[0],0]
    origin=pair[0]
    def local(p):
        dx,dy,dz=sub(p,origin)
        return [dot([dx,dy],u),dz,dot([dx,dy],normal[:2])]
    assert abs(local(pair[1])[2])<TOL
    transverse=[local(p) for p in two]
    assert transverse[0][2]*transverse[1][2]<0
    return dict(origin_B=origin, axis_B=u+[0], depth_B=[0,0,1], normal_B=normal,
                civic=[local(p) for p in one], layering_segment=transverse,
                two_cut_points=[local(p) for p in pair], material_stock=None)


def twist_x(p,pivot,angle):
    x,y,z=sub(p,pivot)
    a=radians(angle)
    return add(pivot,[x,y*cos(a)-z*sin(a),y*sin(a)+z*cos(a)])


def max_error(a,b):
    return max(dist(x,y) for x,y in zip(a,b,strict=True))


def leaf_trials(prior):
    records={}
    for leaf in prior["flaps"]["two_trials"]:
        start=leaf["start"]["B"]
        pivot=leaf["axis"]["B"][0]
        assert leaf["axis"]["B"][1][0]>pivot[0]
        angle=leaf["first_degrees"]
        moved=[twist_x(point,pivot,angle) for point in start]
        returned=[twist_x(point,pivot,-angle) for point in moved]
        assert max_error(moved,leaf["at_first_contact"]["B"])<TOL
        assert max_error(start,returned)<TOL
        records[leaf["side"]]=dict(
            start=start, fixed_axis=leaf["axis"]["B"],
            sampled_sweep=[[twist_x(p,pivot,angle*i/12) for p in start] for i in range(13)],
            first=leaf["first_contact"], angle=angle, held_opposite=leaf["stationary"],
            first_B=chart(leaf["first_contact"]["point"]), restored=returned,
            restore_error=max_error(start,returned), attachment_to_crossings=None)
    return records


PALETTE={"navy":"#193347","teal":"#12676a","violet":"#564097","rust":"#a43e27","grey":"#536477"}


class Plate:
    def __init__(self,title,id,subtitle):
        self.id=id
        self.title=title
        self.y=100
        self.parts=[]
        self.text(16,26,f"CR-173  /  XXV-{id}  ·  ROUND ONE",13,"teal",700)
        self.text(16,58,title,23,"navy",700)
        self.text(16,82,subtitle)

    def text(self,x,y,value,size=14,color="navy",weight=400):
        self.parts.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" fill="{PALETTE[color]}" '
                          f'font-weight="{weight}">{escape(value)}</text>')

    def panel(self,title,traces,projection,marks=(),height=164):
        self.parts.append(f'<rect x="12" y="{self.y}" width="336" height="{height}" rx="9" fill="#e8f0ef"/>')
        self.text(22,self.y+22,title,14,"teal",700)
        plotted=[projection(p) for path,_ in traces for p in path]+[projection(p) for p,_ in marks]
        xs,ys=zip(*plotted)
        m=min(272/max(max(xs)-min(xs),.001),(height-52)/max(max(ys)-min(ys),.001))
        cx,cy=(min(xs)+max(xs))/2,(min(ys)+max(ys))/2
        def screen(p):
            x,y=projection(p)
            return 180+(x-cx)*m,self.y+(height+28)/2-(y-cy)*m
        for path,color in traces:
            coords=" ".join(f"{x:.2f},{y:.2f}" for x,y in map(screen,path))
            dash=' stroke-dasharray="4 3"' if color=="grey" else ""
            self.parts.append(f'<polyline points="{coords}" fill="none" stroke="{PALETTE[color]}" '
                              f'stroke-width="1.75" stroke-linejoin="round"{dash}/>')
        for p,label in marks:
            x,y=screen(p)
            self.parts.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3" fill="{PALETTE["rust"]}"/>')
            if label:
                dx = -25 if label == "C7" else (6 if x < 250 else -47)
                dy = 13 if label == "C7" else -6
                self.text(x+dx,y+dy,label,12,"navy",700)
        self.y+=height+10

    def notes(self,title,lines):
        self.text(16,self.y+18,title,16,"teal",700)
        for n,line in enumerate(lines):
            self.text(16,self.y+40+19*n,line)
        self.y+=51+19*len(lines)

    def save(self,slug):
        svg=[f'<svg xmlns="http://www.w3.org/2000/svg" width="360" height="{self.y}" '
             f'viewBox="0 0 360 {self.y}" role="img" aria-labelledby="title">',
             f'<title id="title">{escape(self.title)}</title>',
             f'<rect width="360" height="{self.y}" fill="#fbfaf3"/>',
             '<g font-family="system-ui,sans-serif">',*self.parts,'</g>','</svg>']
        (HERE/f"xxv-{self.id}-{slug}.svg").write_text("\n".join(svg)+"\n")


def closed(points):
    return points+points[:1]


def main():
    source(PRINT,"docs/correspondencing/cr173-replatings-two-leaves-at-six-through-five-four-layering-zero-2026-12-22.md")
    prior=record(EARLIER,f"{ROLES}/cr173-xxv/replatings/evidence.json")
    w=record(WORLD,f"{ROLES}/cr173-xxv/w-seam/evidence.json")
    layering=record(WORLD,f"{ATLAS}/machine-atlas/third/conjoint/layering-zero.json")
    registered=record(REGISTRY,f"{ATLAS}/one-working-machine/round-one/cr172.json")["bar"]
    handle=record(HANDLE,f"{ROLES}/cr173-xxv/handle-cage/evidence.json")
    anchors=record(WORLD,f"{ATLAS}/machine-atlas/source-world.json")
    purchasing=record(HANDLE,f"{ATLAS}/one-working-machine/round-one/cr173.json")["purchase"]
    fixed_six=[chart(p) for p in anchors["six"]]
    five=chart(purchasing["FIVE"])
    c=w["tunnel"]["curve"]["A"]
    l=next(p["paths"][0] for p in layering["pieces"] if p["id"]=="snail:coil")
    assert c==prior["plan"]["civic_tunnel"]["A"] and l==prior["plan"]["filed_layering_curve"]["A"]
    helix_error=max_error(l,[helix(i) for i in range(len(l))])
    assert helix_error<TOL
    forward=crossing_search(c,l)
    rev_c,rev_l=c[::-1],l[::-1]
    reverse=crossing_search(rev_c,rev_l)
    assert len(forward)==len(reverse)==6
    original={(x["segment_one"],x["segment_two"]):x for x in prior["plan"]["all_crossings"]}
    assert set(forward)==set(original)
    continuous=registered["continuous"][1]
    chords=registered["registry_27_to_24"][1]["length"]
    length_24_27=3/96*hypot(1.5*tau,1)
    assert abs(continuous-length_24_27)<TOL
    assert abs(sum(dist(a,b) for a,b in segments(l[24:28]))-chords)<TOL
    fitted_marks=registered["marks_layering"]
    assert max_error([a["origin"] for a in fitted_marks],l[24:28])<TOL
    leaves=leaf_trials(prior)
    rows=[]

    for (i,j),(t,s) in forward.items():
        before=original[i,j]
        assert abs(t-before["t"])<TOL and abs(s-before["s"])<TOL
        a,b=point_at(c,i,t),point_at(l,j,s)
        gap=b[1]-a[1]
        ap,bp=chart(a),chart(b)
        assert dist(flat(a),flat(b))<TOL and abs(gap)>TOL
        assert abs(gap-before["signed_A_height_gap"])<TOL
        ri,rj=len(c)-2-i,len(l)-2-j
        rt,rs=reverse[ri,rj]
        ar,br=point_at(rev_c,ri,rt),point_at(rev_l,rj,rs)
        restoration=max(dist(a,ar),dist(b,br))
        assert restoration<TOL and abs(rt-(1-t))<TOL and abs(rs-(1-s))<TOL
        ct,cs,ca,cb=curve_hit(c[i],c[i+1],j)
        analytic_gap=cb[1]-ca[1]
        r=abs(gap)-4
        rows.append(dict(address=[i,j],t=t,s=s,pair_A=[a,b],pair_B=[ap,bp],
                         reversed_courses=dict(address=[ri,rj],t=rt,s=rs,pair_A=[ar,br],
                                               error=restoration, bearing_order_B=[bp,ap],
                                               exchanged_B_depth=ap[2]-bp[2]),
                         signed_A=gap,signed_B=bp[2]-ap[2],absolute=abs(gap),four_remainder=r,
                         residual_continuous=r-continuous,residual_chords=r-chords,
                         smooth_circle_test=dict(t=ct,s=cs,pair_A=[ca,cb],signed_A=analytic_gap,
                                                 delta_A=analytic_gap-gap,
                                                 residual_continuous=abs(analytic_gap)-4-continuous),
                         section=local_section([ap,bp],[chart(p) for p in c[i:i+2]],
                                               [chart(p) for p in l[j:j+2]]),
                         independent_leaf_comparisons={
                             "here":dict(source_control="here", first_stock=leaves["here"]["first"]["stock"],
                                         mapped_crossing=None, physical_clearance=None),
                             "monitor":dict(source_control="monitor", first_stock=leaves["monitor"]["first"]["stock"],
                                            mapped_crossing=None, physical_clearance=None),
                             "neither":dict(control="both held", physical_coupling=None)},
                         matched_24_27_interval=None, fixed_SIX_to_FIVE=None))

    paired=[]
    for i in sorted({r["address"][0] for r in rows}):
        earlier,later=[row for row in rows if row["address"][0]==i]
        j,k=earlier["address"][1],later["address"][1]
        translation=max_error([add(p,[0,-1,0]) for p in l[j:j+2]],l[k:k+2])
        assert k-j==96 and translation<TOL
        assert abs(later["signed_A"]-earlier["signed_A"]+1)<TOL
        paired.append(dict(civic=i,winding_addresses=[j,k],span_samples=k-j,translation_A=[0,-1,0],
                           translation_B=[0,0,1],translation_error=translation,
                           changes_sign=earlier["signed_A"]*later["signed_A"]<0))
    marked=next(r for r in rows if r["address"]==[0,114])
    companion=next(r for r in rows if r["address"]==[0,18])
    assert abs(companion["absolute"]-3-continuous-marked["residual_continuous"])<TOL
    historic=Decimal("4.295893701")-Decimal("4")-Decimal("0.296177535")
    assert historic==Decimal("-0.000283834")
    p=Plate("Six crossings, three addresses","60","B plan and elevation · two windings per address")
    world=prior["plan"]
    paths=[([chart(p) for p in c],"teal"),([chart(p) for p in l],"violet")]
    refs=[(closed(world["two_candidate_squares"][k]["B"]),"grey") for k in ("here","there")]
    pins=[(pin,"") for pin in world["ground_pin_offers"]["B"]]
    markers=[(r["pair_B"][0],f"C{r['address'][0]}") for r in rows[::2]]
    p.panel("Plan · HERE / THERE and eight pin references",paths+refs,plan,pins+markers,height=208)
    projected=[(r["pair_B"],"rust") for r in rows]
    p.panel("Elevation · all six signed crossing gaps",paths+projected,elev,height=206)
    p.panel("Fixed SIX and Purchasing FIVE references",
            [(fixed_six,"teal"),(purchasing["upper_tip_to_five"]["course"]["B"],"violet")],plan,
            [(five,"FIVE"),(fixed_six[0],"SIX")],height=136)
    p.notes("A fixed winding step",[
        "Three flat addresses. Two windings at each.",
        "96 samples give −1 A height and +1 B depth.",
        "C7 changes sign. Both C25 gaps stay negative.",
        "The marked gap is +4.295893701 in B.",
        "Six is the crossing count. Fixed SIX is held.",
    ])
    p.save("windings")

    p=Plate("Six finite source sections","61","Same plan address · separate source depths")
    for r in rows:
        i,j=r["address"]
        sec=r["section"]
        cuts=sec["two_cut_points"]
        p.panel(f"C{i} / L{j}  ·  B depth {r['signed_B']:+.9f}",
                [(sec["civic"],"teal"),(cuts,"grey")],lambda pt:(pt[0],-pt[1]),
                [(cuts[0],"Civic"),(cuts[1],"Layer")],height=105)
        p.notes(f"R {r['four_remainder']:+.9f}  ·  δ {r['residual_continuous']:+.9f}",[
            f"t {r['t']:.9f}   ·   s {r['s']:.9f}",
            f"Reverse C{r['reversed_courses']['address'][0]} / L{r['reversed_courses']['address'][1]} restores both cuts.",
        ])
    p.save("sections")

    p=Plate("Either leaf, then Return","62","Detached W stock · separate Bar and Stitch")
    for name,label,col in (("here","HERE only · Seat-back","rust"),("monitor","Monitor only · cabinet bar","violet")):
        trial=leaves[name]
        p.panel(label,[(closed(x),"grey") for x in trial["sampled_sweep"][::3][:-1]]+
                [(closed(trial["sampled_sweep"][-1]),col)],elev,[(trial["first_B"],f"{trial['angle']:+.3f}°")])
    bar=w["bar"]
    p.panel("PUSH / PULL · independently held Bar ends",
            [(bar["start"]["B"],"grey"),(bar["push_compared"]["B"],"violet"),
             (bar["pull_compared"]["B"],"teal")],elev,
            [(chart(bar["push_fixed"]),"FROM"),(chart(bar["pull_fixed"]),"TOWARD")])
    loop=prior["loop"]
    p.panel("Preceding loop · detached Workshop section",
            [(closed([v[:2]+[0] for v in loop["local_chords"]]),"teal")],plan,
            [([0,0,0],"trial")],height=110)
    table=handle["table"]["rims_B"]
    mark=handle["native_fixture"]["neutral_marks"]["B"]
    p.panel("Retained Table, COB and prospective Bar",
            [(closed(r),"teal") for r in table]+[([mark["cob"]["point"],mark["cob"]["tip"]],"rust")],
            plan,[(mark["bar"]["held"],"Bar"),(mark["cob"]["tip"],"TIP")],height=136)
    p.notes("Preserve separate ends and material",[
        "Return each leaf before considering the other.",
        "Withholding keeps both start poses.",
        "Neither sweep is registered to the six cuts.",
        "The next opening, EYES and COB path are open.",
    ])
    p.save("leaves")

    evidence=dict(sources=SOURCES,crossings=rows,winding_pairs=paired,
                  helix_sample_match_error=helix_error,
                  reference_measures=dict(layering_continuous=continuous,layering_chords=chords,
                                          continuous_minus_chords=continuous-chords,
                                          VII_continuous=registered["continuous"][0],
                                          VII_chords=registered["registry_27_to_24"][0]["length"],
                                          ribbon_chords=registered["registry_27_to_24"][2]["length"],
                                          human_rounded_residual=str(historic),
                                          companion_three_residual=companion["absolute"]-3-continuous,
                                          station_24_to_27_A=sub(l[27],l[24]),
                                          station_24_to_27_B=sub(chart(l[27]),chart(l[24])),
                                          mount=registered["mounted_orientation"],
                                          same_occurrence_cob=registered["same_occurrence_cob"],
                                          filed_phase=registered["filed_phase"]),
                  leaf_trials=leaves,retained=dict(loop=loop,flaps={k:v for k,v in prior["flaps"].items() if k!="two_trials"},
                             table={k:handle["table"][k] for k in ("pivot_B","rims_B","incidence","carried_B")},
                             fixed_SIX_A=anchors["six"],fixed_SIX_B=fixed_six,
                             purchasing_FIVE=purchasing,
                             OAG=w["OAG"],two_pad_sections=prior["sections"],
                             four_diagnostic=world["diagnostic"],pins=world["ground_pin_offers"],
                             separate_elbows=world["workshop_elbows"],bar=bar,
                             tip_and_stock_controls={k:w["tunnel"][k] for k in ("floor_controls","monitor_plane_controls","curved_elbow_trial","ground_contact_allowed","native_loaded_capture")}))
    (HERE/"evidence.json").write_text(json.dumps(evidence,indent=2,sort_keys=True)+"\n")


if __name__=="__main__":
    main()
