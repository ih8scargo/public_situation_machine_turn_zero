"""Static signed View B comparison plates for the CR-168 Round ONE entrance."""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import json
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = spec_from_file_location("first_plates", HERE / "generate.py")
style = module_from_spec(spec)
spec.loader.exec_module(style)
Sheet, projection = style.Sheet, style.projection
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
D = json.loads((HERE / "view-b-evidence.json").read_text())


def bearing():
    s=Sheet("A–C · TAIL B","Bearing to Groundward","Signed B plan and elevation",1040)
    g=D["grounding"]
    s.rect(20,116,350,322,"#f0f3eb",GRID,5)
    s.text(32,143,"+Y′ right · +Z′ down",13,MUTED,650)
    p=projection((1,2),g["groundB"],(105,395),29)
    lo,hi=D["lines"]["B"]["ytToXt"]
    x,y=p(g["groundB"])
    monitor_x=p([0,g["monitorPlaneB"],0])[0]
    s.path([(monitor_x,157),(monitor_x,404)],GOLD,1.5,dash="5 3")
    s.text(monitor_x+12,173,"Monitor y′ = 4.02",13,GOLD,650)
    s.path([p(lo),p(hi)],BLUE,3.3)
    s.path([p(hi),p(g["extensionCutB"])],RUST,2,dash="5 4")
    s.dot(p(lo),BLUE,4)
    s.dot(p(hi),BLUE,4)
    s.dot((x,y),RUST,5)
    s.path([(34,y),(353,y)],INK,1)
    s.text(x-10,p(lo)[1]+16,"−8",13,BLUE,650,"end")
    s.text(x-10,p(hi)[1],"−2",13,BLUE,650,"end")
    s.text(monitor_x+10,267,"YT → XT",17,BLUE,700)
    s.text(monitor_x+10,291,"finite SIX",13,BLUE)
    s.text(monitor_x+17,353,"Extension only",14,RUST,700)
    s.text(33,420,"Ground z′ = .40 · foot at (6, 2.02, .40)",14,INK,650)
    s.lines(20,468,["YT → XT ends at P, 2.40 short of Ground.",
                   "Axle-foot extension t = 1.40.",
                   "The opposite order gives t = −.40."])
    s.note(548,"Reliable Monitor and Axle",[
        "Axle y′ = 2.02 · Monitor y′ = 4.02.",
        "Monitor-to-Axle offset −2.00 along Y′.",
        "The Bearing lies parallel to the Monitor."
    ])
    s.note(678,"First missing mounted operand",[
        "A signed supported CENTER and datum",
        "on the elected occurrence."
    ],GOLD)
    s.rect(20,778,350,175,"#f0f3eb",GRID,5)
    s.text(32,805,"B Groundward plan · +X′ right / +Y′ down",13,INK,650)
    plan = projection((0,1),g["groundB"],(152,873),25)
    ground_bounds = D["circleTrials"][0]["B"]["before"]["corners"]
    s.path([plan(edge) for edge in ground_bounds],BLUE,1.5,"none",True)
    gp = plan(g["groundB"])
    mp = plan([g["groundB"][0],g["monitorPlaneB"],0])
    s.path([mp,gp],GOLD,2)
    s.dot(gp,BLUE,4)
    s.dot(mp,GOLD,4)
    s.text(218,868,"Axle foot",13,BLUE,650)
    s.text(218,925,"Monitor trace",13,GOLD,650)
    s.text(31,979,"The X′/Y′ view carries no vertical passage.",13,MUTED)
    s.finish("bearing-groundward.svg")


def projectioning():
    s=Sheet("D/E · TAIL B","Square OVER Circle","A/B coordinates of the same fixed furnishing",900)
    g=D["circleTrials"][3]
    s.rect(20,116,350,284,"#f0f3eb",GRID,5)
    s.text(32,143,"B Monitor face · +X′ right / +Z′ down",14,INK,650)
    p=projection((0,2),g["B"]["fixed"],(187,259),37)
    s.path([p(r) for r in g["B"]["before"]["corners"]],GOLD,1.6,"none",True,"6 4")
    s.path([p(r) for r in g["B"]["comparison"]["corners"]],BLUE,2,"none",True)
    s.path([p(r) for r in g["rimB"]],BLUE,1.8)
    s.dot(p(g["B"]["fixed"]),BLUE)
    s.dot(p(g["B"]["center"]),GOLD)
    s.text(272,222,"centered",13,BLUE,650)
    s.text(272,322,"original",13,GOLD,650)
    s.text(32,383,"Fixed Head–Tail rim · radius 2 EX-TENTS",13,MUTED)
    s.lines(20,428,["Reliable Monitor FOUR moves −.70 Z′.",
                    "Inverse +.70 Z′ restores original corners.",
                    "Projected HERE FOUR moves +1.30 Z′.",
                    "Grounded HERE FOUR moves 0."])
    s.note(531,"View order and chart are distinct",[
        "VIEW A · FIVE–SIX–NINE · UP",
        "VIEW B · SIX–FIVE–NINE · OUT",
        "The same NINTH CENTER reads in A and B."
    ],BLUE)
    s.lines(20,675,["Monitor-normal orthographic view: circle.",
                    "Ground-normal view: edge-on segment.",
                    "An oblique view can give an ellipse.",
                    "The mounted sightline is still open."])
    s.note(762,"Groundward MISS retained",[
        "W → P reaches Ground only at t = 24/13.",
        "The cut misses Grounded HERE by 1/65."
    ])
    s.finish("view-b-projectioning.svg")


def contacts():
    s=Sheet("F · TAIL B","Two ordered Contacts","Straight incoming Ribbon · finite witness inquiry",839)
    s.rect(20,118,350,224,"#f0f3eb",GRID,5)
    s.text(32,145,"ONE elected Line · same material occurrence",14,INK,700)
    s.path([(44,223),(347,223)],BLUE,2,dash="6 4")
    s.path([(341,218),(348,223),(341,228)],BLUE,2)
    for x,label,job in [(119,"C1","S-E-A-M exit"),(263,"C2","Bar entry")]:
        s.path([(x,200),(x,248)],GOLD,2.8)
        s.text(x,185,label,16,GOLD,700,"middle")
        s.text(x,270,job,14,INK,650,"middle")
    s.path([(328,293),(71,293),(77,288)],MUTED,1.7)
    s.text(194,316,"Reciprocal read · C2 then C1",13,MUTED,650,"middle")
    s.lines(20,377,["Candidate sections · schematic order.",
                    "Both measured contact intervals are NIL.",
                    "The straight Ribbon has no incoming twist."])
    s.note(463,"Qualification on the same finite Line",[
        "Retain owner, Holding, File revision, TERM,",
        "edge or mark, source pose and oriented face.",
        "The end of C1 must precede the start of C2.",
        "Reversal preserves each observed point."
    ])
    s.note(619,"Adverse controls",[
        "J06 through-edge counts 0 / 1 / 2 / 2",
        "leave bound_intervals NIL.",
        "Historical issuing-to-Bar offset: 1.30 Z′."
    ],GOLD)
    s.lines(20,754,["Contact ≠ clear passage through an opening.",
                    "No Calibrationing boundary assigned."],13,MUTED)
    s.finish("view-b-two-contacts.svg")


def detent():
    s=Sheet("G/H · TAIL B","RE-CLASPING Detent","Historical shared travel · current guards",889)
    s.rect(20,115,350,248,"#f0f3eb",GRID,5)
    s.text(32,140,"Elementary Round FOUR · rail section",14,INK,700)
    from math import cos,pi,sin
    def point(angle):
        return (159+26*5.2*sin(angle),240+24*3.25*cos(angle))
    s.path([point(pi*n/48) for n in range(49)],BLUE,2.5)
    for angle,caption,dx,dy in [(0,"0° · approach",-98,2),(pi/2,"90° · traveling",-116,-16),(pi,"180° · held",14,4)]:
        p=point(angle)
        s.dot(p,BLUE,4.3)
        s.text(p[0]+dx,p[1]+dy,caption,13,BLUE,650)
    s.text(32,343,"Deliberate release keeps progress at 1.",13,MUTED,650)
    s.lines(20,399,["Intermediate notch holds a chosen Regard",
                    "or crossing comparison in its own source.",
                    "The 90° travel point remains incomplete."])
    s.note(476,"Ordinary route retains separate guards",[
        "Free Regard → PRETEND → Cross LOCK",
        "First locative confirmation has its receipt.",
        "Second confirms the exact successor",
        "within the same nominated Holding."
    ],BLUE)
    s.note(622,"CLICK and continuing COB",[
        "One receipt-bound synthetic CLICK.",
        "No passage or TURN from the dial.",
        "Dry RE-CLASP status remains hidden."
    ])
    s.lines(20,755,["Held mount needs C1 and C2 verified first.",
                    "Bellows misses and Table pivot gaps carry.",
                    "A mounted release condition remains open."],13,MUTED)
    s.finish("view-b-detent.svg")


if __name__ == "__main__":
    bearing()
    projectioning()
    contacts()
    detent()
