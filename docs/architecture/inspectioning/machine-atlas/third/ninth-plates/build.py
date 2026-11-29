"""Build six static Inspectioning plates from retained witness data and named trials."""
from html import escape
from itertools import product
from math import cos, dist, radians, sin, sqrt
from pathlib import Path
import json

HERE = Path(__file__).resolve().parent
THIRD = HERE.parent
WORLD = json.loads((THIRD.parent / "source-world.json").read_text())
JOINTS = json.loads((THIRD / "joints-witness.json").read_text())
STANDING = json.loads((THIRD / "standing-witness.json").read_text())
TURN = json.loads((THIRD.parent / "continuity.json").read_text())
NATIVE, HELD, TRIAL, STOP, MUTED = "#126c69", "#255da1", "#97500b", "#a02a49", "#60777c"
EIGHT, SIX = WORLD["eight"], WORLD["six"]
PLANE = JOINTS["seam"]["references"][0]["z"]
MONITOR = WORLD["stock"]["cb:monitor"]["bounds"]
GLASS = WORLD["stock"]["cb:glass"]["bounds"]
MID = sum(point[2] for point in MONITOR) / 2
BACK = JOINTS["stock"]["cb:seat-back"]
EYE = WORLD["eye"]
ANCHOR = [3, BACK[1][1], BACK[0][2]]
ALT = [3, ANCHOR[1] + .35, ANCHOR[2]]
APERTURE = WORLD["aperture"]
SEAM = [3, 2.4, APERTURE["z"][1]]
NINTH_Z = ANCHOR[2] - .35


def spin(point, anchor, angle):
    dx, dy, dz = (a-b for a, b in zip(point, anchor))
    c, s = cos(radians(angle)), sin(radians(angle))
    return [anchor[0]+dx, anchor[1]+c*dy-s*dz, anchor[2]+s*dy+c*dz]


def sample_at_z(a, b, z):
    t = (z-a[2])/(b[2]-a[2])
    return [p+t*(q-p) for p,q in zip(a,b)]


def corners(bounds):
    return list(product(*zip(*bounds)))


def cut(bounds, x=3):
    a,b = bounds
    return [[x,a[1],a[2]],[x,a[1],b[2]],[x,b[1],b[2]],[x,b[1],a[2]]]


def face(bounds, z):
    a,b = bounds
    return [[a[0],a[1],z],[b[0],a[1],z],[b[0],b[1],z],[a[0],b[1],z]]


def end(pts):
    return [*pts,pts[0]]


class Plate:
    def __init__(self, letter, title, subtitle):
        self.letter = letter
        self.parts = [
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 735" role="img">',
            f'<title>{escape(letter+" · "+title)}</title>',
            """<defs><marker id="arrow" markerWidth="7" markerHeight="7" refX="6" refY="3.5" orient="auto">
            <path d="M0 0L7 3.5L0 7Z" fill="context-stroke"/></marker></defs>
            <rect width="1120" height="735" fill="#f7f4ec"/>
            <g font-family="system-ui, sans-serif">""",
        ]
        self.text(40, 34, "PUBLIC-SITUATION-MACHINE-    /    INTERIM INSPECTIONING", NATIVE, 14, bold=True)
        self.text(40, 77, f"{letter}   {title}", size=32, bold=True)
        self.text(40, 105, subtitle, size=15)

    def text(self, x, y, label, color="#193335", size=15, *, bold=False, align="start"):
        weight = 700 if bold else 400
        self.parts.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" font-weight="{weight}" text-anchor="{align}">{escape(label)}</text>')

    def line(self, points, color=NATIVE, *, width=2.2, dash=False, fill="none", arrow=False):
        coords = " ".join(f"{x:.3f},{y:.3f}" for x,y in points)
        attrs = (' stroke-dasharray="7 5"' if dash else '') + (' marker-end="url(#arrow)"' if arrow else '')
        self.parts.append(f'<polyline points="{coords}" fill="{fill}" stroke="{color}" stroke-width="{width}" stroke-linejoin="round"{attrs}/>')

    def shape(self, project, points, color=NATIVE, *, fill="none", dash=False):
        self.line([project(p) for p in end(points)],color,fill=fill,dash=dash)

    def wire(self, project, bounds, color=NATIVE):
        pts=corners(bounds)
        for i,point in enumerate(pts):
            for bit in (1,2,4):
                if not i & bit:
                    self.line([project(point),project(pts[i^bit])],color,width=1.5)

    def dot(self, xy, color=NATIVE, radius=4):
        x,y=xy
        self.parts.append(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{radius}" fill="{color}" stroke="#f7f4ec" stroke-width="1"/>')

    def panel(self, x, y, w, h, label):
        self.parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="#fffdf7" stroke="#b5c3bc"/>')
        self.text(x+16,y+27,label,bold=True)

    def footer(self, *lines):
        self.line([(40,653),(1080,653)],MUTED,width=1)
        for i,label in enumerate(lines):
            self.text(40,677+i*20,label,size=14)

    def save(self, name):
        (HERE / f"{self.letter.lower()}-{name}.svg").write_text("\n".join(self.parts+["</g></svg>",""]))


def side(origin, scale):
    return lambda p: (origin[0]+scale*p[2],origin[1]-scale*p[1])


def iso(origin, scale):
    return lambda p: (origin[0]+scale*(.88*p[0]+.55*p[2]),origin[1]+scale*(.3*p[0]-.38*p[2]-p[1]))


def depth_y(plate, project, z, limits, color, **opts):
    plate.line([project([3,y,z]) for y in limits],color,**opts)


def dimension(plate, project, a, b, value, color=HELD, *, align="middle"):
    A,B = project(a),project(b)
    plate.line([A,B],color,width=1.4)
    for x,y in (A,B):
        plate.line([(x,y-4),(x,y+4)],color,width=1.4)
    plate.text((A[0]+B[0])/2,(A[1]+B[1])/2-6,value,color,13,align=align)


def a_encompassing():
    p=Plate("A","The encompassing composition","Native World Z/Y section and the same EIGHT/SIX/plane references in an oblique chart.")
    p.panel(40,134,520,492,"Signed World section · +Z right, +Y up")
    p.panel(576,134,504,492,"EIGHT, rigid SIX and separate plane offices")
    project=side((424,540),47)
    p.shape(project,cut(EIGHT),MUTED)
    p.shape(project,cut(SIX),NATIVE,dash=True)
    p.shape(project,cut(BACK),NATIVE,fill="#126c6925")
    depth_y(p,project,PLANE,(0,8),HELD)
    depth_y(p,project,MID,(0,8),NATIVE,dash=True)
    depth_y(p,project,MID,(MONITOR[0][1],MONITOR[1][1]),NATIVE,width=5)
    p.line([project(point) for point in ROOF],TRIAL,dash=True)
    p.line([project([3,y,-2.3]) for y in (6.35,7.27)],TRIAL,dash=True,arrow=True)
    p.dot(project(ANCHOR),TRIAL)
    p.dot(project(EYE))
    p.dot(project(SEAM),TRIAL)
    depth_y(p,project,NINTH_Z,(1.9,5.95),TRIAL,dash=True)
    p.text(68,198,"NINTH AT FOUR / FROM FOUR",TRIAL,14,bold=True)
    p.text(68,217,"Perch plane trial Z −3.75",TRIAL,13)
    p.line([(221,217),project([3,5.95,NINTH_Z])],TRIAL,width=1)
    p.text(344,198,"Ceiling trial",TRIAL,13)
    base=[3,5.04,.26]
    tip=[3,5.74,.96]
    p.line([project(base),project([3,base[1],tip[2]])],MUTED,width=1,dash=True)
    p.line([project(base),project(tip)],TRIAL,arrow=True)
    p.text(405,278,"45° trial",TRIAL,12)
    p.text(338,308,"SEAM locality",TRIAL,13)
    p.line([(381,315),project(SEAM)],TRIAL,width=1)
    p.text(129,438,"Bar trial at back",TRIAL,13)
    p.line([(224,443),project(ANCHOR)],TRIAL,width=1)
    p.text(134,486,"Eye TWO",NATIVE,13)
    p.line([(192,483),project(EYE)],NATIVE,width=1)
    for a,b,value in ((EIGHT[0][2],PLANE,"FOUR"),(PLANE,EIGHT[1][2],"FOUR")):
        dimension(p,project,[3,-.42,a],[3,-.42,b],value)
    dimension(p,project,[3,-1.05,PLANE],[3,-1.05,MID],"1.50")
    dimension(p,project,[3,-1.05,MID],[3,-1.05,MID+1.5],"1.50",TRIAL)
    dimension(p,project,[3,-1.54,ANCHOR[2]],[3,-1.54,MID],"2.40",MUTED)
    q=iso((773,396),27)
    p.wire(q,EIGHT,MUTED)
    p.wire(q,SIX,NATIVE)
    p.shape(q,face(EIGHT,PLANE),HELD,fill="#255da117")
    p.shape(q,face(MONITOR,MID),NATIVE,fill="#126c6930")
    p.line([q([x,ANCHOR[1],ANCHOR[2]]) for x in (2.65,3.35)],TRIAL,width=4)
    p.wire(q,WORLD["stock"]["cb:table"]["bounds"],TRIAL)
    p.line([q(v) for v in JOINTS["seam"]["axle"]],HELD,width=3,arrow=True)
    for z in (PLANE,MID):
        p.dot(q([3,2.4,z]),HELD)
    table_center=q([6,3,-2])
    p.text(table_center[0]+43,table_center[1]-17,"Table THREE",TRIAL,12,bold=True)
    p.line([table_center,(table_center[0]+41,table_center[1]-12)],TRIAL,width=1)
    landing=next(r["points"] for r in WORLD["groundward"]["references"] if r["id"]=="human-circle")
    p.shape(q,landing,TRIAL,dash=True)
    p.text(604,552,"FOR HERE     Shell Z = −2.50",HELD,15,bold=True)
    p.text(604,577,"OVER ACROSS     Native midplane Z = −1.00",NATIVE,14,bold=True)
    p.text(604,601,"Blue points mark the YT axle plane passages.",HELD,13)
    p.text(604,619,"Landing circle overlay and enclosure are trials.",TRIAL,12)
    p.footer("Groundward Y = 0. EIGHT Z −6.50…+1.50. Rigid SIX Z −5.50…+.50. The Groundward Landing circle has separate chart custody.",
             "The two planes differ by office. 2.40 is perpendicular Z separation to the back-edge datum, with the finite span still YELLOW.")
    p.save("encompassing")


def roof_crossing(material):
    a, b = material[2:]
    t = (8-a[1])/(b[1]-a[1])
    assert 0 < t < 1
    return [v+t*(w-v) for v,w in zip(a,b)]


def b_pivots():
    p=Plate("B","Held references and relative pivoting","Two proper rotations of trial material. Each LOCK names a plane, a separate axis and the moving set.")
    p.panel(40,134,520,474,"LOCK 1 · native midplane as fixed comparison")
    p.panel(576,134,504,474,"LOCK 2 · carried FOR HERE reference")
    project=side((401,480),30)
    small=side((929,480),30)
    material=cut(EIGHT)
    s1=[spin(u,ANCHOR,30) for u in material]
    p.shape(project,material,MUTED,dash=True)
    depth_y(p,project,MID,(0,9),HELD)
    p.shape(project,s1,TRIAL)
    p.shape(project,[spin(u,ALT,30) for u in material],TRIAL,dash=True)
    rear=material[3]
    p.line([project(spin(rear,ANCHOR,k/2)) for k in range(61)],STOP,arrow=True,width=3)
    p.dot(project(roof_crossing(s1)),STOP,6)
    p.dot(project(ANCHOR),TRIAL)
    p.dot(project(ALT),HELD)
    p.text(61,560,"AT REST dashed grey. +30° +X trial solid amber.",size=14)
    p.text(61,582,"+0.35 Y bar alternative dashed amber. Roof sweep red.",size=13)
    pivot=spin([3,ANCHOR[1],PLANE],ANCHOR,30)
    held=[spin([3,y,PLANE],ANCHOR,30) for y in (0,8)]
    moved=[spin(u,pivot,-15) for u in s1]
    p.shape(small,s1,MUTED,dash=True)
    p.shape(small,moved,TRIAL)
    p.line([small(u) for u in held],HELD,width=3)
    depth_y(p,small,MID,(0,7),NATIVE,dash=True)
    p.line([small(spin(s1[3],pivot,-k/2)) for k in range(31)],STOP,arrow=True,width=3)
    p.dot(small(roof_crossing(moved)),STOP,6)
    p.dot(small(pivot),TRIAL)
    p.text(596,560,"−15° about new +X trial axis. Physical Glass stays put.",size=13)
    p.text(596,582,"Blue line is the held carried chart, separate from Glass.",size=13)
    for q in (project,small):
        p.line([q([3,8,z]) for z in (-8,2)],STOP,dash=True,width=1.2)
    p.footer("Red traces follow the rear upper corner. Red dots mark moved roof crossing at fixed Y=8. Ground and stock clearance remain YELLOW.",
             "Recover AT REST by applying the inverse of LOCK 2, followed by the inverse of LOCK 1. Change the Regarding basis independently.")
    p.save("pivoting")
    return material,pivot,s1,moved


def c_opening():
    p=Plate("C","FROM the cursor TOWARD inhabitation","A finite cursor trial, an Eye-only passage and three differentiated opening operations.")
    p.panel(40,134,341,370,"1 · FROM NINTH · AT REST")
    p.panel(393,134,328,370,"2 · PUFFING · lay down cursor")
    p.panel(733,134,347,370,"3 · RE-STEP · INNER FACE")
    # 34 diagram units per extent in the first panel. The second is a local enlargement.
    for y,label in ((191,"Upper Square · TOWARD"),(330,"Lower Square · FOR HERE")):
        p.line([(145,y),(281,y),(281,y+136),(145,y+136),(145,y)],NATIVE,fill="#126c6911")
        p.text(145,y+22,label,size=12)
    p.line([(133,329),(293,329)],HELD,dash=True,width=2.5)
    p.text(63,487,"Two 4 × 4 chart specimens around a SEAM.",size=13)

    cx,cy,scale=557,328,600
    for w,h,color,fill in ((.30,.16,HELD,"#255da111"),(.24,.08,TRIAL,"#d5a66c5a")):
        rect=[(cx-w*scale/2,cy-h*scale/2),(cx+w*scale/2,cy-h*scale/2),
              (cx+w*scale/2,cy+h*scale/2),(cx-w*scale/2,cy+h*scale/2)]
        p.line(end(rect),color,fill=fill)
    p.line([(450,328),(664,328)],MUTED,width=1,dash=True)
    p.text(470,251,"Trial opening .30 × .16",HELD,14)
    p.text(487,393,"Cursor .24 × .08",TRIAL,14)
    p.text(415,423,"Centred margins .03 U / .04 V",size=13)
    p.text(415,449,"Separate poses in the same local chart.",size=13)
    p.text(415,473,"Physical clearance stays YELLOW.",STOP,13)

    q=side((1048,462),89)
    terminal=[3, 2.4+(2.4-EYE[1])*(.435/(SEAM[2]-EYE[2])), -.6]
    depth_y(p,q,SEAM[2],(1.38,3.25),HELD)
    depth_y(p,q,MID,(1.5,3.3),NATIVE,dash=True)
    p.line([q(EYE),q(terminal)],TRIAL,arrow=True,width=3)
    p.dot(q(EYE),NATIVE)
    p.dot(q(SEAM),TRIAL)
    p.dot(q(terminal),TRIAL)
    p.text(758,340,"Eye TWO basis",size=12)
    p.text(909,202,"INNER FACE",TRIAL,14,bold=True)
    p.text(754,470,"X = 3. Eye ray only · +Z TOWARD inset.",size=13)
    p.text(754,489,"The solid monitor witness remains.",STOP,12)
    for x,head,words in ((40,"First PUFFING + RE-STEP","Cylinder · FROM WITHIN · Table THREE"),
                         (393,"Second PUFFING + RE-STEP","Groundward FROM · HERE Square folds"),
                         (733,"POOFING + RE-STEP","Pocketing · held aperture · Table 1.5 FOR HERE")):
        p.text(x+3,553,head,HELD,15,bold=True)
        p.text(x+3,578,words,size=13)
    p.footer("Finite samples use a local U/V chart at the Slate reference Z −1.035. Cursor and small aperture extents are trial dimensions only.",
             "The cursor is shown overlaid to compare dimensions. The Eye-only ray is evaluated for the cleared comparison, not through a solid cursor.")
    p.save("opening")
    return terminal


def d_spindle():
    p=Plate("D","Spindle, TURN and TERM","Three axes remain separate. A Pocketing acquires a locality ON the spindle through the inaugural TURN.")
    p.panel(40,134,1040,217,"Address succession · ordinal, unscaled")
    p.line([(110,248),(1014,248)],NATIVE,arrow=True)
    p.text(69,190,"Spindle     XT TOWARD YT FROM HERE",NATIVE,16,bold=True)
    for x,head,words in ((250,"T₀ · inaugural TURN","Select → POOF → confirm RE-STEP"),
                         (540,"T₁ · acquired successor","Retain T₀ and new PINNED point"),
                         (828,"T₂ · acquired successor","Re-PIN YT TOWARD YT to retained bearing")):
        p.dot((x,248),HELD,6)
        p.text(x,273,head,HELD,15,bold=True,align="middle")
        p.text(x,300,words,size=13,align="middle")
    p.panel(40,369,1040,237,"Human TERMs of Time · intervals drawn independently of geometrical extent")
    p.line([(118,466),(990,466)],MUTED,arrow=True)
    for a,b,label in ((190,407,"TERM α · type → relinquish"),(515,650,"TERM β"),(742,957,"TERM γ · refashion")):
        p.line([(a,466),(b,466)],TRIAL,width=7)
        p.dot((a,466),TRIAL,5)
        p.dot((b,466),TRIAL,5)
        p.text((a+b)/2,447,label,TRIAL,14,align="middle")
    p.text(125,529,"Same File File and original TURN on return. Later revisions retain ancestry.",size=16)
    p.text(125,555,"Reservation and Chain Resolutioning are read at named TERMs. Elapsed duration grants no extent.",size=14)
    p.text(125,578,"Steering Axle, YT axle and historical feed/spindle retain independent identity.",STOP,14)
    p.footer("Intervals and spacing above are ordinal proposals. The retained two-TURN replay independently measures 0 → 1.358380 → 2.716761.",
             "No time-to-length conversion and no spindle-to-axle mount is derived by the replay.")
    p.save("spindle-and-time")


def e_reciprocal():
    p=Plate("E","Reciprocal Bearingings and the retained surface","Within ONE Tuple Ship. The two trials share one material subject and inverse signed plan bearings.")
    p.panel(40,134,487,478,"Bottom-plane plan · opposite SIX corners")
    p.panel(545,134,535,478,"Standing changes and held Glass")
    scale=52
    q=lambda a:(118+scale*(a[0]-SIX[0][0]),515-scale*(a[2]-SIX[0][2]))
    a=[SIX[0][0],SIX[0][1],SIX[0][2]]
    b=[SIX[1][0],SIX[0][1],SIX[1][2]]
    p.shape(q,[[a[0],0,a[2]],[b[0],0,a[2]],b,[a[0],0,b[2]]],NATIVE)
    p.line([q(a),q(b)],HELD,arrow=True,width=3)
    p.line([(q(b)[0]-13,q(b)[1]+2),(q(a)[0]-6,q(a)[1]-14)],TRIAL,arrow=True,width=2,dash=True)
    for z,color,label in ((PLANE,HELD,"FOR HERE"),(MID,NATIVE,"OVER ACROSS")):
        f=sample_at_z(a,b,z)
        p.line([q([a[0],0,z]),q([b[0],0,z])],color,width=1,dash=True)
        p.dot(q(f),STOP)
        p.text(124,q(f)[1]-6,label,color,12,bold=True)
    p.text(118,547,"HERE trial (1.5, 0, −5.5) · bodily assignment YELLOW",HELD,12)
    p.text(118,569,"Other-corner trial (7.5, 0, .5) · inverse direction",TRIAL,12)
    p.text(118,591,"Both plan cuts at Y=0 lie below native aperture.",STOP,12)
    p.text(568,199,"DOWN ONE · Human at TWO · Longhouse",HELD,15,bold=True)
    p.text(568,225,"1.50 FOR HERE and fashioning TOWARD UPSTANDING.",size=14)
    p.text(568,274,"Relinquish held Time + qualified RE-STEP",TRIAL,15,bold=True)
    p.text(568,298,"Contraption stands UPON newly fashioned Landinging.",size=14)
    p.text(568,347,"UP ONE · ROUNDABOUT Regarding",NATIVE,15,bold=True)
    p.text(568,371,"THREE OVER ACROSS · reciprocal reading of prior material.",size=14)
    p.text(568,397,"Fashioning authority remains a separately acquired office.",size=13)
    p.line([(568,429),(1050,429)],MUTED,width=1)
    p.text(568,463,"A retains HERE / opening · B acquires history",HELD,15,bold=True)
    p.text(568,488,"LOCK FROM or TOWARD for RE-REGARDING.",size=14)
    p.text(568,513,"Sail Cloth carries the last acquired Standing.",size=14)
    p.text(568,538,"Invariant Glass retains its panes and coordinate frame.",NATIVE,14)
    p.text(568,566,"SEVENTH carries particular DEFORMATIONING.",TRIAL,14)
    p.footer("Trial diagonal length 6√2. Azimuths are +45° and −135° from +Z toward +X. These are chart bearings, not a bodily calibration.",
             "The UP ONE / DOWN ONE office gives a differentiated disposition. A signed occupied and mounted transform remains YELLOW.")
    p.save("reciprocal")
    return a,b


ROOF=[ANCHOR,[3,6.75,-3.65],[3,6.75,-2.05],SEAM]
MOUTH=STANDING["mouth"]
OTHER_MOUTH=[3.18,1.52,-2.82]


def f_configurations():
    p=Plate("F","The particularizable apparatus","Two proposed AT REST setup choices with common held Glass, Seat source and authored material.")
    p.panel(40,134,510,335,"Furnished default · proposal")
    p.panel(570,134,510,335,"Particularized comparison · proposal")
    for left,origin,base,angle,mouth in ((40,326,ANCHOR,0,MOUTH),(570,856,ALT,12,OTHER_MOUTH)):
        q=side((origin,400),30)
        depth_y(p,q,PLANE,(0,5),HELD)
        depth_y(p,q,MID,(0,5),NATIVE,dash=True)
        p.shape(q,cut(BACK),NATIVE,fill="#126c6914")
        trial_roof=[spin([v[0],v[1]+base[1]-ANCHOR[1],v[2]],base,angle) for v in ROOF[:3]]
        p.line([q(v) for v in trial_roof],TRIAL,width=3)
        p.line([q(trial_roof[-1]),q(SEAM)],TRIAL,dash=True)
        p.dot(q(base),TRIAL)
        p.dot(q(mouth),HELD,5)
        p.dot(q(SEAM),TRIAL,4)
        p.text(left+15,427,"Blue point = Mouthing / microphone comparison.",HELD,13)
        p.text(left+15,449,"Dashed amber roof-to-SEAM portion is an open join.",TRIAL,13)
    p.text(55,506,"Bar axis +X at (3, 1.75, −3.40)",size=16,bold=True)
    p.text(55,534,"Shelf/Bellows neutral trial. Mouth (3, 1.48, −2.89).",size=14)
    p.text(585,506,"Bar axis +X at (3, 2.10, −3.40)",size=16,bold=True)
    p.text(585,534,"Detached +12° pitch. Mouth (3.18, 1.52, −2.82).",size=14)
    p.text(55,587,"Restore the default revision and inverse transforms. Check closing support before using the changed aperture.",size=15)
    p.footer("The pane coordinates, held subject and prior A/B histories remain in custody. Change of body mount or aperture needs registration.",
             "A default is PRETEND pending Human comfort, finite fit, surface incidence and a measured signed return.")
    p.save("configuration")


def main():
    a_encompassing()
    points,pivot,first,second=b_pivots()
    terminal=c_opening()
    d_spindle()
    a,b=e_reciprocal()
    f_configurations()
    residual=max(dist(u, spin(spin(v,pivot,15),ANCHOR,-30)) for u,v in zip(points,second))
    assert residual < 1e-12
    assert abs(PLANE-EIGHT[0][2]-4)<1e-12 and abs(EIGHT[1][2]-PLANE-4)<1e-12
    assert abs(MID-PLANE-1.5)<1e-12 and abs(MID-ANCHOR[2]-2.4)<1e-12
    assert all(abs(x-y)<1e-12 for x,y in zip(sample_at_z(EYE,terminal,SEAM[2]), SEAM))
    assert abs(dist(a,b)-6*sqrt(2))<1e-12
    assert APERTURE["y"][0]>a[1]
    roof_cuts=[roof_crossing(s) for s in (first, [spin(u,ALT,30) for u in points], second)]
    assert all(abs(p[1]-8)<1e-12 for p in roof_cuts)
    data={
        "sourceWorld": WORLD["world"],
        "rigidSIX": WORLD["rigid_six"],
        "frozenPose": WORLD["frozen"],
        "planes": {"forHere":PLANE,"nativeMidplane":MID,"monitorStock":MONITOR,"glassStock":GLASS,
                   "ytAxle":JOINTS["seam"]["axle"],"ytAxlePlaneHits":[sample_at_z(JOINTS["seam"]["axle"][0],JOINTS["seam"]["axle"][-1],z)
                   for z in (PLANE,MID)],"nativeChordNearFace":JOINTS["seam"]["monitorHit"],
                   "threeRegistrationTrialZ":[PLANE,MID,MID+1.5]},
        "pivotTrial": {"anchor":ANCHOR,"alternate":ALT,"firstDegrees":30,"secondDegrees":-15,
                       "secondAxisOrigin":pivot,"materialYZ":[points,first,second],
                       "rearUpperYAt30":[spin(points[3],axis,30)[1] for axis in (ANCHOR,ALT)],
                       "roofCrossingY8":[*roof_cuts],
                       "inverseMaxResidual":residual},
        "cursorTrial":{"widths":[.24,.08],"opening":[.30,.16],"eachSideMargins":[.03,.04],
                       "ray":[EYE,SEAM,terminal]},
        "reciprocalTrial":{"origins":[a,b],"length":dist(a,b),"directions":[[1/sqrt(2),0,1/sqrt(2)],[-1/sqrt(2),0,-1/sqrt(2)]],
                           "forwardIntersections":[sample_at_z(a,b,z) for z in (PLANE,MID)],
                           "nativeApertureAdmission":False},
        "configurationTrial":{"ninthPlaneZ":NINTH_Z,"enclosure":ROOF,"mouth":[MOUTH,OTHER_MOUTH],"pitchDegrees":12,
                              "barDefault":ANCHOR,"barAlternate":ALT},
        "replay":{"turns":[record["addresses"] for record in TURN["turns"]],"scope":TURN["scope"]},
    }
    (HERE/"measurements.json").write_text(json.dumps(data,indent=2)+"\n")


if __name__=="__main__":
    main()
