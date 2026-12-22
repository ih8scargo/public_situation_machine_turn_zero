"""Generate the four Footing supplement SVGs from the signed numerical companion."""
from importlib.util import module_from_spec, spec_from_file_location
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = spec_from_file_location("atlas_sheet", HERE.parent / "cr168-tail-b" / "generate.py")
style = module_from_spec(spec)
spec.loader.exec_module(style)
style.HERE = HERE
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
DATA = json.loads((HERE / "footing-evidence.json").read_text())


class Plate(style.Sheet):
    def __init__(self, code, title, subtitle, height):
        super().__init__(code, title, subtitle, height)
        self.parts[5] = self.parts[5].replace("CR-168", "CR-169")


def outline(sheet, vertices, project, color=GRID, fill="none"):
    sheet.path([project(p) for p in vertices], color, 1.4, fill, True)


def ground():
    sheet = Plate("GROUND · TAIL B", "Two elections, fixed stock",
                  "/06 → /07 → /06 · one survey origin", 852)
    fixed = DATA["fixed"]
    rows = DATA["survey"]
    r6, r7 = rows[5:7]
    for top, under in [(113, False), (383, True)]:
        sheet.rect(20, top, 350, 250, stroke=GRID, curve=5)
        title = "FROM DOWN UNDER · signed shear" if under else "FROM ABOVE · Groundward plan"
        sheet.text(32, top+21, title, 13, BLUE, 700)

        def project(p):
            x, y, z = p
            ordinate = -z + .55*(y-1.63) if under else z
            middle = 3 if under else -3
            return 189+21*(x-3), top+(139 if under else 129)-(14 if under else 18)*(ordinate-middle)

        ring = fixed["ringA"]
        outline(sheet, [r[0] for r in ring], project, GOLD)
        for i, (base, end) in enumerate(ring):
            if under:
                sheet.path([project(base), project(end)], GOLD, .85, dash="3 3")
            sheet.dot(project(base), GOLD, 3.2, "#faf9f3")
            if i in (1, 2):
                x, y = project(base)
                dx, dy = (-32, 5) if i==2 else (10, -6)
                sheet.text(x+dx, y+dy, f"R{i+1:02}", 12, GOLD, 750)

        for row in rows:
            if row not in (r6, r7):
                sheet.dot(project(row["surveyedPostA"][0]), MUTED, 2.8)

        for row, color, label_drop in [(r6, BLUE, 11), (r7, RUST, -8)]:
            mark, threshold, door, _, three, eight = row["towardA"]
            sheet.path([project(fixed["originA"]), project(mark)], color, 1.2, dash="3 3")
            sheet.path([project(p) for p in [mark, threshold, door, three, eight]], color, 2.1)
            sheet.dot(project(mark), color, 3.4, "#faf9f3")
            sheet.dot(project(threshold), color, 2.4)
            sheet.dot(project(door), color, 3.6)
            x, y = project(door)
            sheet.text(x+8, y+label_drop, row["id"][-3:], 13, color, 800)
        sheet.dot(project(fixed["originA"]), INK, 3.4)
        sheet.dot(project(fixed["fifthA"]), GOLD, 4)
        sheet.text(32, top+236, "Open circles · prepared marks   Gold · Ring and FIVE", 12, MUTED)

    sheet.note(653, "Same station 02 · distinct bearing and gaps", [
        f'/06 → R02 {r6["station02Gap"]:.6f} · R03 {r6["station03Gap"]:.6f}',
        f'/07 → R02 {r7["station02Gap"]:.6f} · R03 {r7["station03Gap"]:.6f}',
        "R03 stays standing as its own Ring support.",
        "Return to /06 recovers the opening comparison."
    ], GOLD)
    sheet.finish("footing-ground.svg")


def seat():
    d = DATA["seat"]
    section = DATA["ground"]
    sheet = Plate("SECTION · TAIL B", "The turn and the break",
                  "Same survey mark /06 · signed Traversaling sections", 925)
    sheet.rect(20, 114, 350, 187, stroke=GRID, curve=5)
    sheet.text(32, 137, "/06 course in its own vertical plane", 13, BLUE, 700)
    chain = DATA["survey"][5]
    mark, threshold, door, top, three, eight = chain["towardA"]
    horizontal = [mark, threshold, door]
    lengths = chain["lengths"]
    start, first, end = 48, 48+sum(lengths[:1])*68, 48+sum(lengths[:2])*68
    def p(height):
        return 261-(height-1.63)*16
    sheet.path([(start,p(mark[1])),(first,p(threshold[1])),(end,p(door[1])),(end,p(top[1]))],BLUE,2.6)
    sheet.path([(end,p(top[1])),(end,p(three[1]))],RUST,2.4,dash="3 3")
    sheet.path([(end,p(three[1])),(end,p(eight[1]))],GOLD,2.4)
    for xx,point in zip([start,first,end], horizontal):
        sheet.dot((xx,p(point[1])),BLUE,3.7)
    sheet.text(start,286,"Mark",12,BLUE,700)
    sheet.text(first,286,"Threshold",12,BLUE,700)
    sheet.text(end+9,268,"Door",12,BLUE,700)
    sheet.text(end+9,p(three[1])-4,"THREE",12,GOLD,700)
    sheet.text(end+9,p(eight[1])+4,"EIGHT",12,GOLD,700)
    sheet.text(52,200,"9.47 from the mark",13,BLUE,700)
    sheet.text(52,220,"7.97 from the threshold",13,INK)

    sheet.rect(20, 322, 350, 255, stroke=GRID, curve=5)
    sheet.text(32,345,"Sacral line · B section, +Y′ right, +Z′ down",13,BLUE,700)
    def section_xy(point):
        _, y, z = point
        return 56+62*(z+5.5), 546-70*y
    for low, high, color in [(d["mixingBox"][0],d["mixingBox"][1],GOLD),
                              (d["panA"][0],d["panA"][1],RUST)]:
        outline(sheet, [(3,y,z) for y,z in [(low[1],low[2]),(high[1],low[2]),(high[1],high[2]),(low[1],high[2])]],
                section_xy, color, "#e7e6d7")
    for pnt,qnt,color,dash in [(section["W"],section["P"],BLUE,""),
                               (section["P"],section["X"],RUST,"4 3"),
                               (*d["u3A"],GOLD,"")]:
        sheet.path([section_xy(pnt),section_xy(qnt)],color,2,dash=dash)
    for label,point,dx,dy in [("W",section["W"],6,4),("P",section["P"],8,-12),
                              ("X",section["X"],-8,18),("U3",d["u3A"][0],7,-7)]:
        xx,yy=section_xy(point)
        sheet.dot((xx,yy),BLUE,3.2)
        sheet.text(xx+dx,yy+dy,label,13,INK,750)
    sheet.text(34,526,"Ground",12,MUTED)
    sheet.text(228,522,"Under-Seat survey",12,GOLD,700)
    sheet.text(255,469,"Pan",12,RUST,700)
    sheet.note(597,"W → P → X · extension through fixed P",[
        "t = 24/13 · reciprocal t = −11/13.",
        "HERE FOUR / Closure SIX margin −1/65.",
        "World SIX +63/130 · Landinging −67/130.",
        "The extension meets Pan and misses the box."
    ])
    sheet.note(743,"The lower course and its own receiver",[
        "ONWARD .92 ↔ Valve 1.19 ↔ UP 1.47.",
        "Station 24 −.15 · Pan .06 · closure .04.",
        "The R58 ±.01 offsets have zero depth."
    ],BLUE)
    sheet.finish("footing-seat.svg")


def harbor():
    d = DATA["harbor"]
    sheet = Plate("HARBOR · TAIL B", "The square seated Harbor",
                  "R59 FOUR · B face-local /06 comparison", 880)
    sheet.rect(33,116,324,324,stroke=GRID,curve=4)
    u0,v0,extent=102,170,174
    sheet.rect(u0,v0,extent,extent,"#dcece4",BLUE,curve=2)
    sheet.text(45,141,"Face-local inset · exact finite UV",13,BLUE,700)
    def face(p):
        return u0+extent*p[0],v0+extent*(1-p[1])
    uv = d["prior"]["availableUV"]
    sheet.dot(face(uv),BLUE,5)
    sheet.dot(face(d["prior"]["off_face_UV"]),RUST,4)
    sheet.text(116,310,"FOUR (.5,.5)",13,BLUE,700)
    sheet.text(213,370,"U = 1.0625 · MISS",13,RUST,700)
    sheet.text(45,405,"/06 mark projects off the fixed square.",13,MUTED)
    sheet.text(45,425,"Door-to-pupil image transform remains open.",13,MUTED)

    sheet.note(462,"R59 FOUR available · Gauge passage refused",[
        f'Seat-back chord {d["prior"]["backExtent"]:.9f}.',
        "Native return recovers bearing and Standing.",
        "Fixed Eye, Perch, Light and U3 stay distinct."
    ],BLUE)
    sheet.note(592,"Actual 390 px portrait witness",[
        "Square canvas 366 × 366 px.",
        "At Harbor selection its top is −780.5 px.",
        "The canvas sits above the visible viewport."
    ],RUST)
    sheet.lines(20,755,[
        "/02 control projects beyond the right edge.",
        "Do not interpret UV as the survey mark’s pixel.",
        "This inset uses the finite receiver’s own frame."
    ],13,MUTED,22)
    sheet.finish("footing-harbor.svg")


def terms():
    d = DATA["term"]
    c = DATA["coil"]
    sheet = Plate("TERM · TAIL B", "Follow the retained TERM",
                  "One filed predecessor · one current synthetic receipt", 928)
    sheet.note(112,"Current TURN 2 → retained TURN 1",[
        f'TERM 2   {d["turn2"]["term"][:16]}…',
        f'TERM 1   {d["turn1"]["term"][:16]}…',
        "Same receiving Pocketing address [0,0].",
        "TERM 1's own File carries its exact revision."
    ],BLUE)
    sheet.note(261,"Return → the entering TURN 2",[
        "Touch and keyboard recover focus and view.",
        "The retained Screen inverts B → A cornerwise.",
        "The late read is discarded after Return."
    ],BLUE)

    sheet.rect(20,390,350,282,stroke=GRID,curve=5)
    sheet.text(32,414,"Coil specimen · common aperture CENTER",13,BLUE,700)
    def side(p):
        x,y,z=p
        return 136+109*z+28*(x-3),624-64*y
    sheet.path([(51,624),(347,624)],GRID,1,dash="3 3")
    for coil, color, dash in zip(c["coils"][:3],[BLUE,RUST,GOLD],["","4 3","2 3"]):
        sheet.path([side(p) for p in coil["points"]],color,2.1,dash=dash)
    sheet.dot(side(c["coils"][0]["entrance"]),RUST,4)
    for line,y,color in [("1 · retained",473,BLUE),("2 · collides",529,RUST),
                          ("3 · trial",573,GOLD),("Ground limit",651,MUTED)]:
        sheet.text(31,y,line,12,color,700)
    sheet.note(697,"Equal plan radius .75 · finite width .16",[
        "Depths 1.50 → 2.25 → 2.625 → 3 limit.",
        "Newer trial folds lie closer to Ground.",
        "The first pair contacts in segments 0 / 0.",
        "Physical Footing and TURN receipts differ."
    ],GOLD)
    sheet.finish("footing-term.svg")


if __name__ == "__main__":
    ground()
    seat()
    harbor()
    terms()
