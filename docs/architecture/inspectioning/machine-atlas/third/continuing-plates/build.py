"""Static comparisons for ordinary Computering and continuing Standing."""
from math import cos, dist, hypot, pi, sin
from pathlib import Path
import json
import runpy

HERE = Path(__file__).resolve().parent
PREV = runpy.run_path(str(HERE.parent / "ninth-plates/build.py"))
Plate, side = (PREV[key] for key in ("Plate", "side"))
NATIVE, HELD, TRIAL, STOP, MUTED = (PREV[key] for key in ("NATIVE", "HELD", "TRIAL", "STOP", "MUTED"))
WORLD = PREV["WORLD"]
ZERO, FOOT, SEAT = WORLD["fixed"]["zero_one"]


class ContinuingPlate(Plate):
    def save(self, name):
        (HERE / f"{self.letter.lower()}-{name}.svg").write_text("\n".join(self.parts + ["</g></svg>", ""]))


def xt_and_four():
    p = ContinuingPlate("A", "XT, the enclosing HERE Square and FOUR",
                        "Constitutional registration, native side references, and the distinct intervals held through TURNs.")
    p.panel(40, 134, 489, 452, "Chart registration · ordinary resource to XT")
    p.panel(545, 134, 535, 452, "Enclosure and the two different measures")
    p.line([(86,220),(278,220),(278,412),(86,412),(86,220)],HELD,fill="#255da113")
    p.dot((86,412),TRIAL,7)
    p.text(85,444,"XT · ZERO, ZERO FROM HERE",TRIAL,14,bold=True)
    p.text(85,469,"Lower left of Flat. Resource / revision at this address.",size=13)
    p.text(305,256,"NINTH",HELD,16,bold=True)
    p.text(305,278,"FOR Regarding.",size=13)
    p.text(305,318,"EIGHT, ZERO",NATIVE,14,bold=True)
    p.text(305,340,"Material subject to fit.",size=13)
    p.text(305,380,"NINE, ZERO",STOP,14,bold=True)
    p.text(305,402,"No material appointment.",size=13)
    p.text(85,521,"World pin and behind-left-elbow mount YELLOW.",TRIAL,13)
    q = side((1005,382),116)
    near = [3, WORLD["aperture"]["y"][0], WORLD["aperture"]["z"][1]]
    p.line([q([3,0,z]) for z in (-3.72,-.48)],MUTED)
    p.line([q([3,y,near[2]]) for y in (1.5,1.97)],NATIVE,width=4)
    p.line([q(near),q(FOOT),q(SEAT)],TRIAL,dash=True,width=2.5)
    p.line([q(ZERO),q(FOOT),q(SEAT)],NATIVE,width=1.6)
    for point,label,dx,dy in ((near,"Near aperture lower edge",10,-7),
                               (SEAT,"Seat ONE",-47,-14),(FOOT,"Axle foot",-33,29),(ZERO,"World ZERO",9,26)):
        p.dot(q(point),NATIVE,4)
        x,y=q(point)
        p.text(x+dx,y+dy,label,NATIVE,12)
    p.text(577,423,"Amber trace is an enclosure relation, not a fitted Square.",TRIAL,13)
    for y,l,r,span,color in ((478,"TWO HERE","TWO THERE",320,HELD),
                              (548,"1½ HERE","1½ THERE",240,NATIVE)):
        left,mid,right=616,616+span/2,616+span
        p.line([(left,y),(right,y)],color,width=2)
        for x in (left,mid,right):
            p.line([(x,y-5),(x,y+5)],color,width=1.4)
        p.text((left+mid)/2,y-10,l,color,13,align="middle")
        p.text((mid+right)/2,y-10,r,color,13,align="middle")
        p.text(right+10,y+4,"FOUR Glass" if y==478 else "Table THREE",color,13)
    p.footer("The HERE Square encloses the seat-to-Glass relation and gives the COB its FROM picture locality. Hinge and mounting are YELLOW.",
             "Collar holds STAGING at FOUR. A qualified RE-STEP and COB RE-ZIPPERING furnish the retained composition upon Sail Cloth.")
    p.save("xt-here-and-four")
    return near


def coil(t, radius, baseline):
    return [3 + radius*cos(3*pi*t), baseline-1.5*t, -3 + radius*sin(3*pi*t)]


def continuing(placed):
    p = ContinuingPlate("B", "The inherited coil and continuing Standing",
                        "145 placed Snail samples, preserved return prefix, and separate readiness for the next framing.")
    p.panel(40,134,531,473,"Layering ZERO · side comparison")
    p.panel(587,134,493,473,"The constitutional course through the present framing")
    q=lambda a:(274+(a[0]-3)*99,273-a[1]*134+(a[2]+3)*25)
    for lo,hi,color in ((0,96,NATIVE),(96,144,HELD)):
        p.line([q(point) for point in placed[lo:hi+1]],color,width=3,arrow=True)
    for idx,color,label,dx,dy in ((0,NATIVE,"0 · start",12,-11),
                                  (96,HELD,"96 · return begins",12,4),
                                  (144,HELD,"144 · sampled end",-49,-12)):
        x,y=q(placed[idx])
        p.dot((x,y),color,6)
        p.text(x+dx,y+dy,label,color,13)
    p.text(61,505,"Footing offset ⅛ TURN · framing offset ¼ TURN",HELD,15,bold=True)
    p.text(61,531,"UP ONE THROUGHBY OUT ONE · local relation",HELD,14)
    p.text(61,557,"Neither sample boundary identifies lawful closure.",STOP,13)
    items=[
        ("Acquired Footing → ROUNDABOUT","Return to a next Footing encounter before Tunneling."),
        ("Conditions and PENDING UN-BUTTONING","Hold if opening, exit, securing or closing refuses."),
        ("Next Landinging → next XT TO XT","Preserve its recorded origin, material and separate authorization."),
        ("Completion of the framing","Keep acquired Standing and ROUNDABOUT availability."),
        ("Later framing, if acquired","ONE full CUBICAL UP FROM the named coil closure."),
    ]
    for idx,(head,detail) in enumerate(items):
        y=195+77*idx
        p.text(608,y,head,HELD,15,bold=True)
        p.text(608,y+24,detail,size=13)
        if idx < len(items)-1:
            p.line([(610,y+35),(610,y+54)],MUTED,arrow=True,width=1.2)
    p.footer("The line at index 144 is the end of the sampled 1½-winding trace. The next vertical datum is relative to a measured lawful closure.",
             "Minimum TWO qualifies framing readiness under the Human's requirement. Lanterning governs visibility and never supplies a Footing.")
    p.save("continuing-coil")


def main():
    near = xt_and_four()
    placed = [coil(i/144,1.5,0) for i in range(145)]
    continuing(placed)
    local = [coil(i/144,.85,-.55) for i in range(145)]
    analytic_local=hypot(.85*3*pi,1.5)
    analytic_placed=hypot(1.5*3*pi,1.5)
    sampled_placed=sum(dist(a,b) for a,b in zip(placed,placed[1:]))
    assert abs(dist(ZERO,FOOT)-1)<1e-12 and abs(dist(FOOT,SEAT)-1)<1e-12
    assert dist(placed[96],[4.5,-1,-3])<1e-12
    assert dist(placed[144],[1.5,-1.5,-3])<1e-12
    assert 0 < analytic_placed-sampled_placed < .01
    data={
        "sourceWorld": WORLD["world"], "rigidSIX": WORLD["rigid_six"], "frozenPose": WORLD["frozen"],
        "xtRegistration":{
            "office": "GROUNDING EN-STANDING-MENTING · XT · ZERO, ZERO FROM HERE",
            "flatUV":[0,0], "materialRange":"ZERO through EIGHT; NINTH is FOR Regarding",
            "worldMount":None, "nativeZeroToOne":[ZERO,FOOT,SEAT],
            "nearApertureLowerEdgeSectionX3":near,
        },
        "dimensions":{"glassFour":[2,2],"tableThree":[1.5,1.5]},
        "coil":{
            "source": "SnailBody.arc_point/1, placed by LayeringZero.coil_point/1",
            "sampleCount":len(placed), "windings":1.5, "dyPlaced":-1.5, "dyPerRevolution":-1,
            "localRadius":.85,"placedRadius":1.5,"localDeveloped":analytic_local,
            "placedDeveloped":analytic_placed,"placedSamplePolylineLength":sampled_placed,
            "currentPlacedDevelopedThrough96":analytic_placed*2/3,
            "returnPlacedDeveloped96Through144":analytic_placed/3,
            "worldAddresses":{str(i):placed[i] for i in (0,96,144)},
            "localAddresses":{str(i):[local[i][0]-3,local[i][1],local[i][2]+3] for i in (0,96,144)},
            "lawfulClosure":None,"nextVerticalRequirement":"y_next=y_closure+CUBICAL height; current SIX witness would give +6 if registered",
        },
        "coilingInvariants":{
            "authority":"Human reaffirmation, 29 November · retention of established coiling geometry",
            "footingOffsetTurn":.125,"framingOffsetTurn":.25,"localUpExtent":1,"localOutExtent":1,
            "sharedWorldAxis":None,"worldHandedness":None,"independentOfSampleIndex":True,
        },
        "acquisitionReceipt":None,
    }
    (HERE / "measurements.json").write_text(json.dumps(data,indent=2)+"\n")


if __name__ == "__main__":
    main()
