"""Static conjoint Inspectioning. Reads immutable witnesses and constructs only named trials."""
from math import atan2, cos, degrees, dist, hypot, radians, sin, sqrt
from pathlib import Path
import json
import runpy

HERE=Path(__file__).resolve().parent
PREV=runpy.run_path(str(HERE.parent/"ninth-plates/build.py"))
Plate, end, side=(PREV[k] for k in ("Plate","end","side"))
NATIVE, HELD, TRIAL, STOP, MUTED=(PREV[k] for k in ("NATIVE","HELD","TRIAL","STOP","MUTED"))
WORLD, JOINTS, EIGHT, SIX=(PREV[k] for k in ("WORLD","JOINTS","EIGHT","SIX"))
FLOOR, DOOR=WORLD["gallery"][:2]
FOR_HERE, OVER_ACROSS=PREV["PLANE"],PREV["MID"]


class ExchangePlate(Plate):
    def save(self, name):
        (HERE/f"{self.letter.lower()}-{name}.svg").write_text("\n".join(self.parts+["</g></svg>",""]))


def plus(a,b):
    return [x+y for x,y in zip(a,b)]


def minus(a,b):
    return [x-y for x,y in zip(a,b)]


def scaled(a,k):
    return [x*k for x in a]


def dot(a,b):
    return sum(x*y for x,y in zip(a,b))


def unit(a):
    return scaled(a,1/sqrt(dot(a,a)))


def cross(a,b):
    x,y,z=a
    X,Y,Z=b
    return [y*Z-z*Y,z*X-x*Z,x*Y-y*X]


def turn(p,axis,angle):
    c,s=cos(radians(angle)),sin(radians(angle))
    return plus(plus(scaled(p,c),scaled(cross(axis,p),s)),scaled(axis,dot(axis,p)*(1-c)))


ORIGIN=SIX[0]
DELTA={"plan":[6,0,6],"face":[6,6,0],"body":[6,6,6]}
BODY_ANGLE=degrees(atan2(6,hypot(6,6)))
OFFSET=45-BODY_ANGLE
SAME_AZIMUTH=[.5,1/sqrt(2),.5]
PITCH_AXIS=unit([1,0,-1])
BODY=unit(DELTA["body"])
assert dist(turn(SAME_AZIMUTH,PITCH_AXIS,OFFSET),BODY)<1e-12
assert dist(turn(BODY,PITCH_AXIS,-OFFSET),SAME_AZIMUTH)<1e-12

FURNISH=[3,.65,FOR_HERE]
BRIDGE=plus(FURNISH,[0,1,1])
START=[FLOOR["origin"][0],.01,FLOOR["origin"][2]]
REST=plus(FLOOR["origin"],[0,.01,0])
CARD={"id":"exchange-card:1","revision":"trial-1","text":"FROM HERE","extents":[.24,.12,.02],
      "from":{"datum":"World Ground Y=0 · detached resource placeholder","center":START},
      "toward":{"datum":"Gallery Floor · hypothetical receiver","center":REST},"acquisitionReceipt":None}
POSES=[
    ("Groundward antecedent", START,-90),
    ("NINTH availability",FURNISH,0),
    ("HERE bridge",BRIDGE,-45),
    ("TOWARD Slate Door",DOOR["origin"],0),
    ("FROM Ground / Floor",REST,-90),
    ("Subsequent Regarding",REST,-90),
]


def corners(center,angle):
    return [plus(center,turn([u,v,n],[1,0,0],angle))
            for u in (-.12,.12) for v in (-.06,.06) for n in (-.01,.01)]


def bounds(corners):
    return [[f(axis) for axis in zip(*corners)] for f in (min,max)]


def margins(half_receiver, half_card, offset=(0,0)):
    return [a-b-abs(c) for a,b,c in zip(half_receiver,half_card,offset)]


def overlap(a,b):
    return [max(0,min(x,y)-max(u,v)) for x,y,u,v in zip(a[1],b[1],a[0],b[0])]


DOOR_STOCK=overlap(bounds(corners(*POSES[3][1:])),WORLD["stock"]["cb:glass"]["bounds"])
assert abs(DOOR_STOCK[2]-.009)<1e-12 and min(DOOR_STOCK)>0
assert margins((.15,.08),(.12,.06),(.05,0))[0]<0

REGARDS = {
    "NINTH trial":[3,2.35,-3.75],
    "Eye TWO":WORLD["eye"],
    "HERE reading":[2.55,.45,-3.9],
    "Reciprocal chart":[5.15,.45,-1.3],
}


def plate_a():
    p=ExchangePlate("A","Common Bearinging and AT REST variance","Three signed SIX CUBICAL diagonals and one bounded SEVENTH registration proposal.")
    p.panel(40,134,520,478,"Three independent extents · oblique source comparison")
    p.panel(576,134,504,478,"Equal-azimuth elevation comparison")
    iso=PREV["iso"]((195,375),23)
    p.wire(iso,EIGHT,MUTED)
    p.wire(iso,SIX,NATIVE)
    for name,color in (("plan",HELD),("face",TRIAL),("body",STOP)):
        p.line([iso(ORIGIN),iso(plus(ORIGIN,DELTA[name]))],color,arrow=True,width=3.2)
    p.dot(iso(ORIGIN),NATIVE,6)
    fourth=PREV["iso"]((427,375),15)
    p.wire(fourth,([0,0,0],[4,4,4]),TRIAL)
    p.text(404,427,"FOUR · unplaced",TRIAL,13,bold=True)
    for y,label,color in ((524,"Horizontal plan  (6,0,6)  ·  6√2",HELD),
                          (549,"UP-OVER face  (6,6,0)  ·  6√2",TRIAL),
                          (574,"Body  (6,6,6)  ·  6√3",STOP)):
        p.text(59,y,label,color,15,bold=True)
    o=(640,455)
    q=lambda r,a:(o[0]+r*cos(radians(a)),o[1]-r*sin(radians(a)))
    p.line([o,q(356,0)],MUTED,arrow=True)
    p.line([o,q(266,45)],HELD,arrow=True,width=3)
    p.line([o,q(298,BODY_ANGLE)],TRIAL,arrow=True,width=3)
    p.line([q(113,BODY_ANGLE+k*OFFSET/18) for k in range(19)],STOP,width=2.5)
    p.dot(o,NATIVE,5)
    p.text(798,245,"A · 45° reference",HELD,16,bold=True)
    p.text(875,300,"B · 35.2643897°",TRIAL,16,bold=True)
    p.text(705,394,"9.7356103°",STOP,15,bold=True)
    p.text(621,504,"Same yaw for this pitch comparison only.",size=14)
    p.text(621,531,"SIXTH rigid. SEVENTH carries the initial offset.",size=14)
    p.text(621,558,"FOUR mount and common pin transform remain YELLOW.",TRIAL,13)
    p.footer("Uniform cube measures (plan or face / body): FOUR 5.656854 / 6.928203 · SIX 8.485281 / 10.392305 · EIGHT 11.313708 / 13.856406.",
             "The retained bottom-plane SIX line misses the native aperture. The 45° trace on the right is transferred in azimuth for comparison.")
    p.save("common-bearing")


def plate_b():
    p=ExchangePlate("B","NINTH, HERE and the Exchange","One World chart holds independent plane, Floor and Door references through successive dispositions.")
    p.panel(40,134,715,465,"Side section X = 3 · Floor projected from its own X locality")
    p.panel(773,134,307,465,"Constitutional succession")
    q=side((646,507),118)
    for z,color,label,extents in ((-3.75,TRIAL,"NINTH trial",(0,2.75)),(FOR_HERE,HELD,"FOR HERE",(0,2.95)),
                                  (OVER_ACROSS,NATIVE,"OVER ACROSS",(0,2.75))):
        p.line([q([3,y,z]) for y in extents],color,dash=True,width=1.5)
        p.text(q([3,0,z])[0],531,label,color,13,align="middle")
    p.line([q([3,0,z]) for z in (-4.55,.55)],MUTED,width=2)
    p.line([q([3,-.32,z]) for z in (-3.05,-2.15)],NATIVE,width=4)
    p.text(291,574,"Gallery Floor y=−.32",NATIVE,13)
    p.line([q([3,y,DOOR["origin"][2]]) for y in (1.65,3.15)],NATIVE,width=4)
    p.dot(q(DOOR["origin"]),NATIVE,5)
    p.text(550,214,"Slate Door",NATIVE,14,bold=True)
    p.line([q(FURNISH),q(BRIDGE)],TRIAL,arrow=True,width=3.5)
    p.dot(q(FURNISH),HELD,6)
    p.text(230,447,"NINTH flat composition",HELD,14,bold=True)
    p.text(419,367,"UP ONE / OUT ONE",TRIAL,14,bold=True)
    p.line([q(BRIDGE),q(DOOR["origin"])],STOP,dash=True,width=2.4)
    p.text(509,291,"Open join",STOP,13)
    gauge=JOINTS["exchange"]["gauge"]["door_chart_corners"]
    lower_gauge=q([sum(point[i] for point in gauge)/len(gauge) for i in range(3)])
    p.dot(lower_gauge,TRIAL,5)
    p.text(lower_gauge[0]-75,lower_gauge[1]-14,"Lower Gauge (projected)",TRIAL,12)
    p.line([q(DOOR["origin"]),q(FLOOR["origin"])],STOP,dash=True,width=1.4)
    p.text(794,202,"AT REST",HELD,14,bold=True)
    p.text(794,228,"Flat Furnishmenting below aperture.",size=13)
    p.text(794,278,"FROM WITHIN",NATIVE,14,bold=True)
    p.text(794,304,"Regard TOWARD Gallery Floor.",size=13)
    p.text(794,354,"Qualified disposition",NATIVE,14,bold=True)
    p.text(794,380,"TOWARD the Door Floor SEAM",size=13)
    p.text(794,402,"Exchange FROM HERE.",size=13)
    p.text(794,464,"HERE Square bridges these offices.",TRIAL,13)
    p.text(794,491,"Finite display size is YELLOW.",TRIAL,13)
    p.text(794,519,"The native Glass remains fixed.",NATIVE,13)
    p.footer("Amber vector Δ=(0,+1,+1) is a signed prospective bridge comparison. Red intervals mark open joining or registration questions.",
             "Native Floor x=3.85 and Slate Door x=3 keep their source identities. The lower Exchange chart is independently addressed.")
    p.save("ninth-and-exchange")


def plate_c():
    p=ExchangePlate("C","One composition THROUGH the bridge","exchange-card:1 · trial-1 · FROM HERE · .24 × .12 × .02 World extents")
    p.panel(40,134,1040,258,"One local material frame reused across six signed comparison poses")
    for i,(label,center,angle) in enumerate(POSES):
        x=65+i*168
        p.text(x,203,str(i+1),HELD,16,bold=True)
        p.text(x,228,"Groundward source" if i==0 else label,HELD,12,bold=True)
        q=lambda point:(x+67+350*((point[0]-center[0])+.3*(point[2]-center[2])),
                        283-350*((point[1]-center[1])+.55*(point[2]-center[2])))
        rect=[plus(center,turn([u,v,0],[1,0,0],angle)) for u,v in ((-.12,-.06),(.12,-.06),(.12,.06),(-.12,.06))]
        p.shape(q,rect,NATIVE,fill="#126c691c")
        p.dot(q(center),TRIAL,4)
        p.text(x,336,f"Rx {angle:+d}°",TRIAL,14)
        p.text(x,359,f"({center[0]:.2f}, {center[1]:.2f}, {center[2]:.3f})",size=12)
    p.panel(40,410,511,202,"Centred trial aperture · U/V clearance only")
    p.panel(569,410,511,202,"Offset and native-stock refusals")
    for cx,delta in ((172,0),(706,.05)):
        cy,scale=513,405
        for w,h,color,off in ((.30,.16,HELD,0),(.24,.12,TRIAL if delta==0 else STOP,delta)):
            a,b=cx+(off-w/2)*scale,cx+(off+w/2)*scale
            c,d=cy-h*scale/2,cy+h*scale/2
            p.line([(a,c),(b,c),(b,d),(a,d),(a,c)],color,fill="#255da112")
    p.text(257,500,"+0.03 U · +0.02 V",HELD,15,bold=True)
    p.text(257,527,"Receiver .30 × .16",size=14)
    p.text(793,494,"+.05 U shift · −.02 margin",STOP,14,bold=True)
    p.text(793,523,"Pose 4 overlaps native Glass",STOP,14)
    p.text(793,547,"by .009 in Z and in both axes.",STOP,13)
    p.footer("The same identity, revision and local material coordinates generate all outlines. They show endpoint dispositions, not a swept route.",
             "Pose 5 is a hypothetical Floor-supported standing, with no receipt. Pose 6 reuses that exact placement and changes only Regarding.")
    p.save("one-composition")


def plate_d():
    p=ExchangePlate("D","Regarding the retained composition","One proposed Floor placement. Four origins change the reading and preserve the material pose.")
    p.panel(40,134,632,487,"Plan traces · Y omitted from the drawing")
    p.panel(687,134,393,487,"Signed references held across Regarding")
    q=lambda p:(131+(p[0]-2)*134,526-(p[2]+4.2)*110)
    p.shape(q,FLOOR["points"],NATIVE)
    for name,origin in REGARDS.items():
        color=TRIAL if "NINTH" in name else HELD
        p.line([q(origin),q(REST)],color,arrow=True,width=2)
        p.dot(q(origin),color,5)
        dx,dy=(9,-10) if "NINTH" in name else (8,25) if "HERE" in name else (7,-9)
        p.text(q(origin)[0]+dx,q(origin)[1]+dy,name,color,14)
    p.dot(q(REST),NATIVE,7)
    p.text(q(REST)[0]+10,q(REST)[1]-12,"Same card at Floor",NATIVE,14,bold=True)
    p.text(71,592,"Two outer traces are reciprocal in X/Z. Their heights remain independent.",size=13)
    for y,label,word in (
        (190,"Reference pin","Common XT TOWARD YT · registration YELLOW"),
        (277,"Invariant Glass","Keep pane coordinates and same subject revision"),
        (363,"Two retained LOCK addresses","FROM HERE and appointed TOWARD"),
        (449,"Regarding Ball","Compose from addressed readings of this card"),
        (535,"Bellows candidate","Keep four inherited U/V/N slices distinct"),
    ):
        p.text(708,y,label,HELD,15,bold=True)
        p.text(708,y+25,word,size=13)
    p.footer("Plan traces and reference coordinates are prospective readings. An appointed pin, actual aperture and signed visibility require verification.",
             "DOWN from NINTH can read a subject standing FROM Ground. Regard changes the projection, with no material relocation.")
    p.save("retained-regarding")


def plate_e():
    p=ExchangePlate("E","Groundward and TOWARD Correspondencing","Ordinary resources carry data. Separate Appointmentings connect the same material to constitutional geometry.")
    p.panel(40,134,1040,471,"Required record relations · storage-neutral comparison")
    for x,title,l1,l2 in (
        (63,"Groundward antecedent","GROUNDING EN-STANDING-MENTING","Folder File · resource + revision"),
        (414,"TOWARD Standing FROM HERE","Folder File · appointed gathering","Rooming + held bridge/receiver"),
        (766,"Appointed Pocketing","Own File File · retained subject","Aperture, frame and revision"),
    ):
        p.panel(x,206,290,132,title)
        p.text(x+16,269,l1,size=13)
        p.text(x+16,292,l2,size=13)
    p.line([(353,272),(414,272)],HELD,arrow=True)
    p.line([(704,272),(766,272)],HELD,arrow=True)
    p.text(65,395,"Ordinary text resource",NATIVE,15,bold=True)
    p.text(65,423,"Resolve authorized access, then pin the source revision.",size=14)
    p.text(65,450,"A permitted read does not supply modification or receipt.",size=14)
    p.text(605,395,"Staging and consequential Standing",HELD,15,bold=True)
    p.text(605,423,"Autosave or seal preserves a revision in Staging.",size=14)
    p.text(605,450,"Explicit RE-STEP + COB RE-ZIPPERING earns a receipt.",size=14)
    p.line([(65,478),(1049,478)],MUTED,width=1)
    p.text(65,512,"Retain identity and appointed FROM/TOWARD on interruption. Dependent availability follows actual permission.",size=15)
    p.text(65,548,"No physical directory nesting is specified. Current Slate persistence is browser-scoped and carries nil receipt.",size=14)
    p.footer("There is one actual Terrestrial Computer. NINTH furnishes an architectural readback for ordinary Computational-ing.",
             "No authority binding, storage migration or production RE-STEP is exercised in this plate.")
    p.save("computational-correspondencing")


def main():
    for plate in (plate_a,plate_b,plate_c,plate_d,plate_e):
        plate()
    records=[]
    for index,(label,center,angle) in enumerate(POSES):
        occupied=corners(center,angle)
        axes=[turn(axis,[1,0,0],angle) for axis in ([1,0,0],[0,1,0],[0,0,1])]
        assert dist(cross(axes[0],axes[1]),axes[2])<1e-12
        for i,p in enumerate(occupied):
            original=turn(minus(p,center),[1,0,0],-angle)
            expected=[.12 if i&4 else -.12,.06 if i&2 else -.06,.01 if i&1 else -.01]
            assert dist(original,expected)<1e-12
        records.append({"label":label,"standing":"hypothetical result" if index>=4 else "prospective comparison","center":center,"axesUVN":axes,"pitchDegrees":angle,"corners":occupied})
    assert records[-2]["corners"]==records[-1]["corners"]
    data={
        "sourceWorld":WORLD["world"],"rigidSIX":WORLD["rigid_six"],"frozen":WORLD["frozen"],
        "diagonals":{"origin":ORIGIN,"vectors":DELTA,"bodyElevationDegrees":BODY_ANGLE,
                     "offsetDegrees":OFFSET,"pitchTrialAxis":PITCH_AXIS,
                     "equalAzimuth45Unit":SAME_AZIMUTH,"bodyUnit":BODY},
        "card":CARD,"poses":records,"bridgeVector":minus(BRIDGE,FURNISH),
        "floorMarginUV":margins(FLOOR["half_spans"],(.12,.06)),
        "trialAperture":{"extentUV":[.30,.16],"centeredMargin":margins((.15,.08),(.12,.06)),
                         "shiftedMargin":margins((.15,.08),(.12,.06),(.05,0))},
        "actualGlassOverlapAtDoorXYZ":DOOR_STOCK,
        "regardingOrigins":REGARDS,"regardingTarget":REST,
        "regardingUnits":{name:unit(minus(REST,origin)) for name,origin in REGARDS.items()},
        "authority":"Signed trial poses and finite local comparisons only. No acquired Standing."
    }
    (HERE/"measurements.json").write_text(json.dumps(data,indent=2)+"\n")


if __name__=="__main__":
    main()
