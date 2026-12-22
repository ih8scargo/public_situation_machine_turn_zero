"""Round ONE continuation. Draw the measured directions and the open passage."""
from importlib.util import module_from_spec, spec_from_file_location
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
loader = spec_from_file_location("first_plates", HERE / "generate.py")
style = module_from_spec(loader)
sys.dont_write_bytecode = True
loader.loader.exec_module(style)
Sheet, projection = style.Sheet, style.projection
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
DATA = json.loads((HERE / "ribbon-evidence.json").read_text())


def ordered_arrow(sheet, start, end, color, width=2.1):
    from math import hypot
    dx, dy = end[0]-start[0],end[1]-start[1]
    length = hypot(dx,dy)
    ux,uy = dx/length,dy/length
    x,y = end[0]-ux*8,end[1]-uy*8
    sheet.path([start,end],color,width)
    sheet.path([(x+uy*3.5,y-ux*3.5),end,(x-uy*3.5,y+ux*3.5)],color,width)


def collar():
    sheet = Sheet("B/F · TAIL B", "THREE Bumps and Collar", "Nominal station order · signed B references", 900)
    sheet.rect(20,117,350,147,"#f0f3eb",GRID,5)
    sheet.text(32,142,"SEAT CUSHION · SOURCE STATIONS",13,BLUE,700)
    calibration = DATA["native"]["stations"]
    positions = [36+124*n for n in [0,*calibration["boundaries"]]]
    for n,(lo,hi) in enumerate(zip(positions,positions[1:])):
        sheet.path([(lo,175),(hi,175)],(BLUE,GOLD,RUST)[n],5)
    for position,n in zip(positions,calibration["stations"]):
        sheet.dot((position,175),INK,4)
        sheet.text(position,163,n,14,INK,700,"middle")
    for position,label in zip(positions,["0",".50","2.00","2.50"]):
        sheet.text(position,200,label,13,MUTED,550,"middle")
    sheet.lines(32,225,["BIG 0→1 · MEDIUM 1→4 · LITTLE 4→5",
                        "ONE / THREE / ONE half-section groups."],14)
    sheet.text(20,296,"B section · common X/Z scale",16,INK,700)
    b=DATA["native"]["charts"]["B"]
    lines=b["collar"]
    pin=lines["xtToXt"][0]
    sheet.rect(20,312,350,209,"#f0f3eb",GRID,5)
    sheet.text(32,336,"+X right · +Z down · EX-TENTS",13,MUTED)
    p=projection((0,2),pin,(112,488),22)
    medium0,medium1=map(p,lines["xtTowardYt"])
    terminal0,terminal1=map(p,lines["ytTowardYt"])
    xt0,xt1=map(p,lines["xtToXt"])
    ordered_arrow(sheet,xt0,xt1,BLUE)
    ordered_arrow(sheet,medium0,medium1,BLUE)
    ordered_arrow(sheet,terminal0,terminal1,GOLD)
    sheet.dot(medium0,BLUE)
    sheet.dot(terminal0,GOLD)
    sheet.text(93,493,"P",14,BLUE,700)
    sheet.text(150,511,"T",14,GOLD,700)
    sheet.text(202,493,"XT TO XT",13,BLUE,700)
    sheet.text(82,398,"−Z",13,BLUE)
    sheet.text(165,407,"LITTLE",13,GOLD,700)
    sheet.text(212,446,"XT projects shorter in X/Z.",12,MUTED)
    sheet.path([(308,498),(330,498)],INK)
    sheet.text(335,502,"1",13)
    sheet.lines(20,552,["XT TO XT and XT TOWARD YT: 6.000 each.",
                        "YT TOWARD XT reverses the second line.",
                        "YT TOWARD YT leaves a separate terminal.",
                        "P (6, 2.02, −2) · T (7.161, 2.970, −1.23)."])
    sheet.note(647,"Contrary receiving witness",[
        f"Historical J06 Little is {DATA['j06Historical']['distanceToCurrentProspectiveTerminal']:.6f} EX-TENTS",
        "from the current prospective terminal.",
        "J06 0 / 1 / 2 / 2 edge counts bound no interval."
    ])
    sheet.note(773,"Calibrationing stays prospective",[
        "Loaded Cushion lengths and the two Bar",
        "associations require their own witnesses."
    ],GOLD)
    sheet.finish("three-bumps-collar.svg")


def ribbon():
    sheet = Sheet("D/E · TAIL B", "Ribbon and two contacts", "Proposed bodily Slate · independent B section", 928)
    sheet.rect(20,117,350,157,"#f4eee0",curve=5)
    sheet.text(32,142,"PROPOSED ORDER · OWN OCCURRENCE",13,GOLD,700)
    sheet.lines(32,165,[
        "Cage → BOBBINING STRINGING → Needle",
        "Needle through Slate → S-E-A-M",
        "STRAIGHT AHEAD → into transverse Bar",
        "Projectioning Crossing → receiving Line",
        "Bodily mount and downstream roll: open."
    ],14)
    slate = DATA["native"]["charts"]["B"]["lines"]["slate"]
    sheet.rect(20,294,350,253,"#f0f3eb",GRID,5)
    sheet.text(32,320,"B · native Slate face, viewed along +Y",14,INK,700)
    center = slate["center"]
    p = projection((0,2),center,(195,406),72)
    sheet.path([p(point) for point in slate["corners"]],BLUE,2,"#d9e9df",True)
    eye_point = p(slate["eye_cut"]["point"])
    light_point = p(slate["light_cut"]["point"])
    sheet.dot(eye_point,RUST,4, "#faf9f3")
    sheet.dot(light_point,GOLD,4,"#faf9f3")
    sheet.text(32,466,"Independent Light · beyond face",13,GOLD)
    sheet.path([light_point,(185,484),(159,467)],GOLD,1)
    sheet.text(32,361,"Eye MISS",13,RUST,700)
    sheet.path([eye_point,(140,340),(79,354)],RUST,1)
    sheet.lines(32,514,["1.80 × 1.50 EX-TENTS · normal +Y in B.",
                        "Eye .020 beyond the finite Slate edge."],13,MUTED)
    sheet.note(567,"Two directed contacts remain open",[
        "Before / through / after require one File,",
        "TERM, occurrence, tangent, width axis and",
        "oriented normal on the elected Line.",
        "Twist angle, sign and clearance are open."
    ])
    sheet.note(710,"Historical contrary control",[
        "CR-161 .040 Ribbon vs .015 clearance.",
        ".025 EX-TENT short on that aligned trial.",
        "Centerline bending and material roll differ."
    ],GOLD)
    sheet.lines(20,848,["Foot/Cup Storybooking stays in its source scope.",
                        "UP BY and OUT BY keep separate Gauge offices."],13,MUTED)
    sheet.finish("ribbon-contacts.svg")


if __name__ == "__main__":
    collar()
    ribbon()
