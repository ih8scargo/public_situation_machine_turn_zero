"""Draw four static Round ONE plates from the paired native witness JSON."""
from html import escape
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = json.loads((HERE / "witness.json").read_text())

INK = "#182e30"
MUTED = "#415b5c"
BLUE = "#146763"
RUST = "#923b2d"
GOLD = "#79530d"
GRID = "#b3c4bd"
LIGHT = "#edf3ed"


class Sheet:
    def __init__(self, code, title, subtitle, height):
        self.code = code
        self.title = title
        self.height = height
        self.parts = [
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 390 {height}" '
            f'width="390" height="{height}" role="img" aria-labelledby="title description">',
            f"<title id=\"title\">{escape(title)}</title>",
            f"<desc id=\"description\">{escape(subtitle)}</desc>",
            "<style>svg:root{width:100%;max-width:550px;height:auto;display:block;margin:auto}"
            "text{font-family:system-ui,sans-serif}</style>",
            f'<rect width="390" height="{height}" fill="#faf9f3"/>',
        ]
        self.text(20, 32, f"CR-168  /  ROUND ONE  /  {code}", 13, BLUE, 700)
        self.text(20, 67, title, 26, INK, 720)
        self.text(20, 93, subtitle, 14, MUTED)

    def text(self, x, y, value, size=14, color=INK, weight=450, anchor="start"):
        self.parts.append(
            f'<text x="{x:.3f}" y="{y:.3f}" font-size="{size}" font-weight="{weight}" '
            f'text-anchor="{anchor}" fill="{color}">{escape(str(value))}</text>'
        )

    def lines(self, x, y, values, size=14, color=INK, spacing=20):
        for n, value in enumerate(values):
            self.text(x, y+n*spacing, value, size, color)

    def rect(self, x, y, w, h, fill=LIGHT, stroke="none", curve=0):
        self.parts.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{curve}" '
            f'fill="{fill}" stroke="{stroke}"/>'
        )

    def path(self, points, color=BLUE, width=1.6, fill="none", closed=False, dash=""):
        commands = "M " + " L ".join(f"{x:.3f} {y:.3f}" for x,y in points)
        if closed:
            commands += " Z"
        self.parts.append(
            f'<path d="{commands}" stroke="{color}" stroke-width="{width}" '
            f'fill="{fill}" stroke-linecap="round" stroke-linejoin="round" stroke-dasharray="{dash}"/>'
        )

    def dot(self, point, color=BLUE, radius=3.8, fill=None):
        x, y = point
        self.parts.append(
            f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{radius}" fill="{fill or color}" stroke="{color}"/>'
        )

    def note(self, y, label, lines, accent=RUST):
        h = 43+20*len(lines)
        self.rect(20,y,350,h,LIGHT,curve=5)
        self.rect(20,y,4,h,accent)
        self.text(32,y+23,label,14,accent,700)
        self.lines(32,y+47,lines)

    def finish(self, name):
        y = self.height-26
        self.path([(20,y-17),(370,y-17)],GRID,1)
        self.text(20,y,"EARLINE FROM HERE, FROM HERE",12,MUTED,650)
        self.text(370,y,"B FIRST · 277d9cba",12,MUTED,650,"end")
        self.parts.append("</svg>")
        (HERE / name).write_text("\n".join(self.parts)+"\n",encoding="utf-8")


def projection(axes, origin, target, unit):
    right, down = axes
    return lambda p: (target[0]+unit*(p[right]-origin[right]),
                      target[1]+unit*(p[down]-origin[down]))


def gallery():
    sheet = Sheet("C · TAIL B", "Gallery → Stage", "B Groundward plan · +X right, +Y up", 790)
    hub = DATA["rooming"]["hub"]
    doors = DATA["rooming"]["doors"]
    project_down = projection((0,1),hub,(192,279),27)
    def plan(p):
        x,y = project_down(p)
        return x,558-y
    sheet.rect(20,115,350,310,"#f0f3eb",GRID,5)
    sheet.path([(36,398),(64,398),(64,376)],INK)
    sheet.text(70,402,"+X",13)
    sheet.text(57,369,"+Y",13)
    for line in doors:
        is_current = line["id"].endswith("/01")
        outline = [plan(p) for p in line["floor"]]
        sheet.path(outline, GRID, 1.1, "#d9e9df" if is_current else "none", True)
        hx,hy = plan(hub)
        x,y = plan(line["floor"][2])
        sheet.path([(hx,hy),(x,y)],BLUE if is_current else "#78958b",1.8)
        sheet.dot((x,y),BLUE if is_current else MUTED,3)
        tx,ty = x+.19*(x-hx),y+.16*(y-hy)
        sheet.text(tx,ty-3,line["id"].split("/")[-1],14,INK,700,"middle")
    sheet.dot(plan(hub), INK, 4)
    sheet.path([plan(p) for p in doors[0]["from_here"]], BLUE, 3)
    for prospect in doors[0]["prospects"]:
        sheet.dot(plan(prospect["center"]), BLUE, 4.5, "#faf9f3")
    sheet.path([(301,402),(328,402)],INK,2)
    sheet.text(335,406,"1",13)
    sheet.text(20,453,"B signed ROOMING bearings",16,INK,700)
    for n,row in enumerate(doors):
        x = 20+178*(n//4)
        y = 478+22*(n%4)
        sheet.text(x,y,f'{row["id"][-2:]}  {row["bearing_degrees"]:+.3f}°',14,MUTED)
    sheet.lines(20,580,["Hub  (6, 2.02, .4) · Floor z = .4 EX-TENTS",
                        "ROOMING/01 jamb HIT · 2 native prospects",
                        "ROOMING/02–08 lack a native Pocketing."])
    sheet.note(655,"First open joint",["Survey same-occurrence Door, Pocketing",
                                     "and fitted Stage transfer." ])
    sheet.finish("rooming-and-stage.svg")


def aperture():
    sheet = Sheet("A/G · TAIL B", "Near and Far · NINTH", "B face and side · common signed source", 780)
    data = DATA["B"]
    opening, eye_control = data["opening"], DATA["eyeControl"]
    sheet.rect(20,116,350,255,"#f0f3eb",GRID,5)
    sheet.text(32,140,"Face look · +X right / +Z down",14,INK,650)
    face = projection((0,2),opening["near"][3],(106,173),62)
    sheet.path([face(p) for p in opening["near"]],BLUE,2,"#cfe6dc",True)
    hit = face(eye_control["nearPoint"])
    light = face(opening["independent_light"]["finite"]["point"])
    sheet.dot(hit,RUST,5)
    sheet.dot(light,BLUE,4)
    sheet.text(light[0]+9,light[1]+4,"Independent Light",13,BLUE,650)
    sheet.text(hit[0]+10,hit[1]+5,"Eye plane point · MISS",14,RUST,700)
    sheet.text(106,166,"1.70 EX-TENTS",13,MUTED)
    sheet.text(255,207,".74",13,MUTED)
    sheet.lines(32,360,["Area 1.258 EX-TENT² · Near and Far overlap here."],13,MUTED)
    sheet.rect(20,387,350,188,"#f0f3eb",GRID,5)
    sheet.text(32,411,"Side · +Y right / +Z down",14,INK,650)
    side = projection((1,2),[0,2.02,-3.88],(77,434),42)
    for name,color in (("near",BLUE),("far",GOLD)):
        points = [side(opening[name][i]) for i in (0,3)]
        sheet.path(points,color,2)
    label_x,label_y = side(opening["far"][3])
    sheet.text(label_x+13,label_y+6,"Near→Far .12",14,MUTED)
    sheet.path([side(data["eye"]),side(eye_control["farPoint"])],RUST,1.6,dash="4 4")
    sheet.dot(side(data["eye"]),INK,4)
    sheet.dot(side(eye_control["nearPoint"]),RUST,4)
    sheet.text(32,559,"Eye (6, 2.02, −1.23) · +Y ray",14,MUTED)
    u,v = eye_control["nearUV"]
    sheet.lines(20,605,[f'Near t = {eye_control["nearT"]:.2f} · Far t = {eye_control["farT"]:.2f}',
                        f'Near UV ({u:.6f}, {v:.6f}) · outside face',
                        f'Reversed ray: Near t = {eye_control["reversedNearT"]:.2f}'])
    sheet.note(684,"Required same-occurrence witness",["Survey finite clearance at the elected face."])
    sheet.finish("near-far-ninth.svg")


def lesson():
    sheet = Sheet("H · TAIL B", "Two hands of the Lesson", "Two owner-local directions · voluntary read", 765)
    descriptors = DATA["ownerLesson"]
    sheet.rect(20,118,350,97,"#e6f0ea",curve=5)
    sheet.text(32,144,"GROUNDWARD FOLDER FILE",13,BLUE,700)
    sheet.lines(32,167,[f'Authorized File File · {descriptors[0]["source"]["id"]}',
                        f'{descriptors[0]["source"]["revision"][:23]}…'],14,INK,22)
    for n,row in enumerate(descriptors):
        y = 236+n*126
        first,last = ("A owner","B owner") if n==0 else ("B owner","A owner")
        sheet.text(32,y+16,first,17,INK,700)
        sheet.text(351,y+16,last,17,INK,700,"end")
        sheet.text(32,y+40,"Teacher offers",14,BLUE)
        sheet.text(351,y+40,"Student elects",14,BLUE,anchor="end")
        sheet.path([(119,y+11),(257,y+11),(249,y+6)],BLUE,1.8)
        sheet.text(32,y+67,f'TERM {row["term"][:12]}… · /01 prospect',14,MUTED,650)
        sheet.text(32,y+89,"Exact Return · both owners TURN 0",14,INK)
    sheet.rect(20,488,350,91,"#f4eee0",curve=5)
    sheet.text(32,514,"TOWARD STANDING FOLDER FILE",13,GOLD,700)
    sheet.lines(32,538,["Applicable ROOMING and Pocketing prospect.",
                        "Material receipt requires its own election."],14)
    sheet.note(602,"Contrary controls",["Foreign authority and withdrawn offers refused.",
        "A/B chart inversion preserves one owner.",
        "The two prepared directions use distinct TERMs."])
    sheet.finish("owner-local-lesson.svg")


def restep():
    sheet = Sheet("G · TAIL B", "One explicit RE-STEP", "Ordered readback · exact Return", 845)
    p = DATA["B"]
    lanes = DATA["retained"]
    sheet.rect(20,115,350,153,"#f0f3eb",GRID,5)
    view = projection((1,2),[0,2.02,-2.6],(178,206),20)
    sheet.text(32,138,"B side · +Y right / +Z down",14,INK,650)
    for mode, color in (("vertical",BLUE),("lateral",GOLD)):
        row = p["courses"][mode]
        points = [view(p) for p in row["path"]]
        sheet.path(points,color,2, dash="5 3" if mode=="lateral" else "")
        sheet.dot(points[0],color,3.5)
        sheet.dot(points[-1],color,4.5,"#faf9f3")
        sheet.text(348,163 if mode=="lateral" else 236,
                   f'{mode}  {row["length"]:.6f}',13,color,700,"end")
    for typ,color in (("near",BLUE),("far",GOLD)):
        location = view(p["opening"][typ][3])[0]
        sheet.path([(location,183),(location,252)],color,1,dash="2 4")
    sheet.text(32,254,"Zero sampled plane cuts",13,MUTED)
    rows = [
        ("01   AT REST", "Current retained /02 · TURN 1 in both lanes."),
        ("02   VOLUNTARY REGARDING", "Selected signed Pocketing · prospect only."),
        ("03   EXACT NATIVE LOCK", "Requires current source and elected face."),
        ("04   DELIBERATE CONFIRMATION", "Downward sweep · separate qualified action."),
        ("05   ACQUIRED OR RETURNED", "Eligible fixture: TURN 1; duplicate refused."),
    ]
    for n,(label,description) in enumerate(rows):
        y = 299+n*55
        sheet.text(32,y,label,14,BLUE,700)
        sheet.text(32,y+22,description,14,INK)
    sheet.note(579,"Retained 17 and 31 · B → A → B",[
        "LOCK refused. Both exact Returns verified.",
        "Dry RE-CLASP status remained hidden.",
        f'Prior {lanes[0]["olderReceiptShownAsElected"][-3:]} label and retained /02 differ.'
    ])
    sheet.note(700,"First open joint",["Occupied same-source section and clearance",
                                     "through the elected Near face."],GOLD)
    sheet.finish("restep-return.svg")


if __name__ == "__main__":
    gallery()
    aperture()
    lesson()
    restep()
