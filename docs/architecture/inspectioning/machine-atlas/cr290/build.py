"""Render the CR-290 Atlas from the public coordinate witness."""
from html import escape
from itertools import product
from pathlib import Path
import json
import re
from math import cos, pi, sin

ROOT = Path(__file__).resolve().parent
D = json.loads((ROOT / "measurements.json").read_text())
INK = "#182d33"
TEAL = "#08736c"
AMBER = "#92550c"
RED = "#a13247"
SOFT = "#5d6d71"


def text(x, y, label, size=16, color=INK, weight=400, anchor="start"):
    return (f'<text x="{x:.2f}" y="{y:.2f}" fill="{color}" font-size="{size}" '
            f'font-weight="{weight}" text-anchor="{anchor}">{escape(str(label))}</text>')


def line(points, color=INK, width=2, dash=None, arrow=False):
    coords = " ".join(f"{x:.3f},{y:.3f}" for x, y in points)
    style = f' stroke-dasharray="{dash}"' if dash else ""
    marker = ' marker-end="url(#arrow)"' if arrow else ""
    return (f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="{width}" '
            f'stroke-linejoin="round" stroke-linecap="round"{style}{marker}/>')


def polygon(points, color=INK, fill="none", width=1.5):
    coords = " ".join(f"{x:.3f},{y:.3f}" for x, y in points)
    return f'<polygon points="{coords}" fill="{fill}" stroke="{color}" stroke-width="{width}"/>'


def dot(p, color=TEAL, radius=5, label="", dx=10, dy=-9):
    x, y = p
    node = f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{radius}" fill="{color}"/>'
    return node + (text(x + dx, y + dy, label, 14, color, 600) if label else "")


def axes(x, y, a="X", b="Z"):
    return (line([(x, y), (x+34, y)], SOFT, 1, arrow=True)
            + line([(x, y), (x, y-34)], SOFT, 1, arrow=True)
            + text(x+42, y+4, a, 13, SOFT) + text(x-3, y-42, b, 13, SOFT))


def box(x, y, w, h, fill="#f7f7ee", edge="#c7d4cf"):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4" fill="{fill}" stroke="{edge}"/>'


def panel(x, y, w, h, heading, sub=""):
    return box(x, y, w, h, "#fffefa") + text(x+16, y+26, heading, 18, INK, 650) + (
        text(x+16, y+47, sub, 13, SOFT) if sub else "")


def write(name, title, subtitle, drawing, edition="Numbered Wall seal 354af692"):
    (ROOT / "plates").mkdir(exist_ok=True)
    (ROOT / "plates" / f"{name}.svg").write_text(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 592" role="img" '
        'aria-labelledby="name scope" font-family="system-ui, sans-serif">'
        f'<title id="name">{escape(title)}</title><desc id="scope">{escape(subtitle)}</desc>'
        '<defs><marker id="arrow" markerWidth="6" markerHeight="6" refX="5" refY="3" '
        'orient="auto"><path d="M0 0L6 3L0 6z" fill="#5d6d71"/></marker></defs>'
        '<rect width="1120" height="592" fill="#f5f1e6"/>'
        + text(30, 32, f"CR-290    /    {name.upper()}    /    AT REST YELLOW", 13, TEAL, 700)
        + text(30, 71, title, 30, INK, 680)
        + text(30, 95, subtitle, 15, SOFT)
        + drawing
        + line([(30, 549), (1090, 549)], "#c9c8ba", 1)
        + line([(31, 572), (62, 572)], TEAL, 3) + text(70, 576, "filed or witnessed", 13)
        + line([(246, 572), (277, 572)], AMBER, 3, "6 4") + text(285, 576, "prepared comparison", 13)
        + line([(492, 572), (523, 572)], RED, 3, "2 4") + text(531, 576, "open joint or refusal", 13)
        + text(1090, 576, edition + "  /  native measures in EX-TENT", 12, SOFT, anchor="end")
        + "</svg>\n", encoding="utf-8")


def project(x, y, sx=1, sy=1):
    return lambda p: (x + sx*p[0], y - sy*p[2])


def callout_rows(x, y, rows, step=28):
    return "".join(text(x, y+i*step, row, 13, SOFT) for i, row in enumerate(rows))


# A: fixed whole-Machine pose and the key to the detailed joint identifiers.
iso = lambda p: (315 + 48*p[0] + 17*p[2], 437 - 31*p[1] + 12*p[2])
a = panel(26, 113, 740, 421, "A0 · inherited stock and surveyed Gallery", "Fixed axonometric A pose · projected axes have different foreshortening")
for bounds in [D["world"]["bounds"], *D["world"]["stock"].values()]:
    if not bounds:
        continue
    verts = list(product(*zip(*bounds)))
    strong = bounds != D["world"]["bounds"]
    for i, p in enumerate(verts):
        for j, q in enumerate(verts):
            if j > i and sum(u != v for u, v in zip(p, q)) == 1:
                a += line([iso(p), iso(q)], "#83a4a0" if strong else "#b5c1b9", 1)
a += line([iso(p) for p in D["coil_points"]], AMBER, 2, "5 3")
for row in D["gallery"]:
    a += line([iso(p) for p in row["face"] + [row["face"][0]]], TEAL, 1)
seat = iso(D["world"]["seat"])
a += dot(seat, TEAL, 5)
a += line([seat,(195,338),(62,338)], TEAL, 1)
a += text(62,358,"P-01 Seat · receiving owner",13,TEAL,650)
a += line([seat,(seat[0]+90,seat[1]+43)], AMBER, 1,"5 4")
a += text(seat[0]+92,seat[1]+62,"Authoring owner",12,AMBER,650)
a += dot(iso(D["gallery"][1]["threshold"]), AMBER, 5, "G-02  Door TWO", 15, -11)
a += dot(iso(D["world"]["opening"]), TEAL, 5, "C-01  upper opening", 10, -5)
u13 = iso(D["bunting"]["u13"]["point"])
a += dot(u13, AMBER, 5)
a += line([u13,(200,450),(62,450)], AMBER, 1,"5 4")
a += text(62,473,"L-02 Prepared U13",13,AMBER,650)
a += line([iso(D["world"]["seat"]), iso([3, 3, -3]), iso([4, 3, -3])], AMBER, 2, "5 4")
a += dot(iso([4, 3, -3]), AMBER, 4, "S-01  Station register", 12, 5)
a += panel(785, 113, 309, 421, "Follow a joint", "Stable addresses shared with the audit")
for i, (j, label) in enumerate([
    ("S-01","Station 26 and finite 27→28"),
    ("P-01","Original point and Door receiver"),
    ("G-02","Door TWO and all 16 Pocketings"),
    ("C-01","NINTH, Glass and opaque Monitor"),
    ("W-01","Wall and two crease addresses"),
    ("O-01","The continuous Opening"),
    ("L-02","Bunting, U13 and the mounting"),
    ("R-01","Terminal and supported SIX"),
    ("H-01","Joined Hailing and Sounding"),
    ("F-01","FIRST TOUCH, both HALFs and winding")]):
    a += text(803, 178+i*35, j, 16, RED if j in ["P-01","R-01","H-01"] else TEAL, 650)
    a += text(858, 178+i*35, label, 13)
write("a", "ONE working Machine AT REST", "Locate a joint on the retained A pose. The details keep its source, finite result and first open condition.", a)

# B: evidence for the Station maximum, showing the break at the receiver.
p = panel(26, 113, 650, 414, "S-01 · five Station references", "Prepared UP difference in EX-TENT, retained chart A")
xs = [108,225,342,459,576]
ys = [433 - rise*4200 for rise in [0,.0375,.05,.0375,0]]
p += line([(89,433),(600,433)], "#aab7b1", 1)
p += line(list(zip(xs[:4],ys[:4])), AMBER, 3, "6 4")
p += line([(xs[3],ys[3]),(505,376)], RED, 3, "2 4")
p += line([(536,411),(xs[4],ys[4])], RED, 3, "2 4")
for i in range(5):
    p += dot((xs[i],ys[i]), AMBER if i < 4 else RED, 6)
    p += text(xs[i], 474, str(24+i), 16, INK, 650, "middle")
    p += text(xs[i], ys[i]-15, f"{[0,.0375,.05,.0375,0][i]:.4f}", 14, SOFT, 500, "middle")
p += text(95, 505, "Return: 28 → 27 → 26 → 25 → 24. The prepared maximum stays at 26.", 14)
p += panel(698, 113, 396, 414, "The .13 Relating stays in its family", "Fourth B retains its original addresses and pose")
p += callout_rows(714, 195, ["A uses +Y for UP. B uses −Z.", "Winding sample 42 remains a Gauge comparison.", "U13 takes sample 72 under its own address.",
                            "The 24–28 Station register stays separately filed.", "A prepared maximum spends no TURN."])
p += text(714, 368, "27 → 28  ·  open at the receiving side", 16, RED, 700)
p += callout_rows(714, 396, ["Required: finite mounted receiver, same occurrence,", "support and eligible LOCK.", "Next: reproduce the forward refusal and exact Return."], 24)
write("b", "Station 26 and the remaining step", "B · The .13 Relating family  /  CR-290 Station and Gauge detail", p)

# C: one source-accurate Door TWO and one authored-placement relation.
door = D["gallery"][1]
P = project(120, 243, 76, 45)
c = panel(26, 113, 624, 414, "G-02 · Door TWO from its own frame", "Plan XZ in A · prepared signed rotation −32.275644°")
for row in door["pockets"]:
    c += polygon([P(k) for k in row["footprint"]], TEAL, "#d4eade")
    end = P(row["center"])
    optics = row["optics"]["A"]
    eye = P(optics["eye"]["origin"])
    light = P(optics["projection"]["origin"])
    good = optics["directedReceiving"]
    c += line([eye, end], AMBER, 2, "5 4")
    c += line([light, end], TEAL if good else RED, 1.5, "2 4", arrow=True)
    c += dot(end, TEAL if good else RED, 5, f'P{row["ordinal"]}', 12, 13)
    c += dot(light, TEAL if good else RED, 3)
c += line([P(door["face"][0]), P(door["face"][1])], TEAL, 4)
c += dot(P(D["world"]["eye"]), TEAL, 4, "Eye", -35, 8)
c += text(50, 350, "Long dashes: Eye.", 13, SOFT)
c += text(50, 372, "Short arrows: selected Light.", 13, SOFT)
c += text(50, 413, "P1 · Finite center. Light arrives on the wrong side (+.397367).", 14, RED)
c += text(50, 444, "P2 · Both signed arrivals pass the prepared receiving predicate.", 14, TEAL)
c += text(50, 478, "Both surveyed. A directed ordinary receiver remains unavailable.", 14)
c += panel(670, 113, 424, 414, "P-01 · Original Purchase → held Door", "Supplying and receiving roles keep their signed A/B frames")
c += box(696, 183, 155, 62) + box(914, 183, 155, 62)
c += text(708, 220, "Authored point", 14, TEAL, 650) + text(928, 220, "Held Cross", 14, TEAL, 650)
c += line([(851,214),(869,214)], RED, 3, "2 4") + line([(896,214),(912,214)], RED, 3, "2 4")
c += text(696, 275, "Open  ·  same-occurrence directed transform", 15, RED, 700)
c += callout_rows(696, 314, ["Bind ordered tangents, origins, scale and direction.",
                             "Retain mark, File/revision, grant, section, Seat,",
                             "Holding and held Door across both signed charts.",
                             "A common coordinate or seat cannot appoint a mate.",
                             "Consumer: ordinary receiving FIVE beside TWO/FIVE."])
write("c", "Door TWO and the authored receiving joint", "C · Shared Aperture family  /  geometric incidence remains distinct from ordinary authority", c)

# D: both measures and two crease addresses.
d = panel(26, 113, 545, 414, "W-01 · Five through the two crease addresses", "Local native FOUR · PRETEND numbering starts at upper left")
grid = lambda u,v: (115+77*u, 488-77*v)
for i in range(5):
    d += line([grid(i,0),grid(i,4)], "#bed0c6", 1)
    d += line([grid(0,i),grid(4,i)], "#bed0c6", 1)
for i,j in product(range(4), repeat=2):
    x,y=grid(i+.5,j+.5)
    d += text(x, y+22, 1+i+4*(3-j), 13, SOFT, anchor="middle")
d += line([grid(0,4),grid(4,0)], TEAL, 2)
five,six,two,corner = grid(.5,2.5),grid(1.5,2.5),grid(1.5,3.5),grid(1,3)
d += line([five,six,two], AMBER, 3, "7 5") + line([five,two], SOFT, 1, "2 4")
for pt,label,dx,dy in [(five,"FIVE",-52,4),(six,"SIX center",10,5),(two,"TWO",10,-8),(corner,"(1,3) corner",-73,-10)]:
    d += dot(pt, AMBER if pt != corner else SOFT, 4, label, dx,dy)
d += panel(594, 113, 500, 414, "Head trial and retained Tail comparison", "Same local Cross; change the trial, then freeze both addresses")
for x,y,s in [(615,194,"Phase"),(735,194,"Native EX-TENT"),(920,194,"Canvas px")]:
    d += text(x,y,s,14,INK,650)
for i,row in enumerate([("ZERO",".037831865","1.324398"),("HALF",".037703606","1.336899"),
                        ("ONE",".037606339","1.350093")]):
    for x,s in zip([615,735,920],row):
        d += text(x,229+36*i,s,15)
    d += line([(615,240+36*i),(1070,240+36*i)],"#d6e0da",1)
d += text(615,348,"At 22.5° the signed Across correction remains −.034347826.",14,RED,650)
d += callout_rows(615,380,["1.232135 px from O to P; 1.324398 px from P to first Q.",
                           "Canvas: 552 × 212 intrinsic pixels; depth retained for inverse.",
                           "Native Fold: +30°, FIVE fixed, TWO moving.",
                           "Return via HALF and ZERO; original numbered drawing stays open."],28)
write("d", "Head, Tail, Fold and the independent measures", "D · Hairpin and two Tail PINNINGS family  /  no new material Tail", d)

# E: qualified reference custody plus the prepared optical paths.
e = panel(26, 113, 625, 414, "C-01 · seated NINTH optics", "Side section Z/Y in A · actual registered rays, prepared incidence")
side = lambda p: (100+(p[2]+3.4)*102, 461-p[1]*41)
for name,color in [("eye",TEAL),("aimed_light",AMBER),("five_control",RED)]:
    ray=D["optics"][name]
    e+=line([side(ray["from"]),side(ray["toward"])],color,2,"5 4" if name!="eye" else None)
    for hit in ray["hits"]:
        if hit:
            e+=dot(side(hit["point"]),color,4 if hit["inside"] else 6)
for letter,name,dx,dy in [("Eye","eye",-40,18),("Light","aimed_light",-41,-12),("FIVE control","five_control",13,17)]:
    e+=dot(side(D["optics"][name]["from"]),TEAL if name=="eye" else RED if name=="five_control" else AMBER,5,letter,dx,dy)
e+=text(47,494,"FIVE control misses both finite faces before the upper opening.",14,RED)
e += panel(672,113,422,414,"H-01 · qualified source and Hailing","Receiving FIVE and a separate occurrence-specific offer")
e += callout_rows(691,192,["WITHIN: Voice/Slate still misses the finite face.",
                            "OVER ACROSS: Cage reaches its own origin.",
                            "Door Netting: Eye meets Glass before opaque Monitor;",
                            "the reverse eye stops at the far Monitor.",
                            "The separate prepared Light misses the Netting faces."])
e += text(691,368,"Original saved lesson  ·  open",16,RED,700)
e += callout_rows(691,397,["Needs its own authorized joined section and Hailing.",
                            "A separately seeded supplier has its own occurrence.",
                            "No encounter, disclosure or passage follows from a plate."],23)
write("e","Receiver views and Hailing boundaries","E · Hailing and Consoling family  /  signed optics and independent receiving authority",e)

# F: continuity register shows both native frames without replacing the old Folios.
f = panel(26,113,1068,414,"Continuing order across FOUR, HALFs and the winding","F · registered addresses and separate successor conditions")
f += line([(82,220),(248,220),(414,220)],TEAL,3)
for x,label in [(82,"FIRST TOUCH"),(248,"HALF joint"),(414,"OUT BY ONE")]:
    f += dot((x,220),TEAL,5) + text(x,254,label,13,INK,600,"middle")
f += text(72,288,"Reopening recovers the two HALF references; a local Cross needs a fresh election.",14)
f += line([(72,317),(1042,317)],"#dee4db",1)
for i in range(17):
    x=81+i*55
    f += dot((x,373),AMBER if i<16 else TEAL,4)
    if i in [0,2,7,8,16]:
        row = D["stations"][i]
        f += text(x,402,i,15,INK,650,"middle") + text(x,427,f'sample {row["sample"]}',12,SOFT,400,"middle")
f += line([(81,373),(961,373)],AMBER,1)
f += text(75,465,"17 positions and 16 intervals. At 7 → 8, sample 12 gives way to 96. Return to 7.",14)
f += text(75,498,"TEN needs a directed successor and wrap. Machine ZERO has its own receiver.",15,RED,650)
write("f","Continuity, the winding and elected Retainings","F · Continuity and Lockings family  /  source order does not furnish material succession",f)

# G: conceptual wiring, not a fabricated installed pose.
g = panel(26,113,1068,414,"R-01 · directed supports and separate operations","Schematic from the signed offices · diagram spacing carries no physical measure")
chains = [
    (62, "Terminal", "Preceding Tail"), (232, "FIVE", "Held Door / authored mate"),
    (402, "SIX", "Signed receiving YT"), (572, "Seat / Stanchion", "Installed support"),
    (742, "W / M", "Common pin and strokes"), (912, "Cup · Collar · Valve", "Sailcloth and contact")]
for x,left,label in chains:
    g+=box(x,217,146,80,"#fbf8ee")+text(x+8,248,left,14,TEAL,650)+text(x+8,274,label,11,SOFT)
for x in [208,378,548,718,888]:
    g+=line([(x,254),(x+8,254)],RED,2,"2 3")+line([(x+16,254),(x+24,254)],RED,2,"2 3")
g+=text(58,179,"Read from the verified preceding occurrence. Each gap requires its own evidence.",15)
g+=text(58,352,"Open support and permissions",16,RED,650)
g+=callout_rows(58,383,["Loaded Seat / Stanchion and W/M common support; Cup, Collar, Valve and Sailcloth are individual joints.",
                       "Keep 27→28 receiving, H24, Gauge and U13 native addresses distinct.",
                       "Retain the signed SOUNDING resource check and permissioned Bell and Lanterning."],30)
g+=text(58,494,"No automatic LOCK, Tail advancement, material TURN or physical claim.",15,INK,650)
write("g","Receiving supports, postures and permission","G · Postures and Lanterning family  /  keep source and authority at each named end",g)

# Dedicated source Opening plate, using the native Civic sampled centerline.
o = panel(26,113,630,414,"O-01 · THE into PUBLIC in one XZ curve","Civic XZ in A · XT toward XT is the source Bearing")
bend = lambda p:(126+239*p[0],468-176*p[2])
rows=D["civic_letters"][:9]
for i,row in enumerate(rows):
    o+=line([bend(p) for p in row["points"]],TEAL if i<3 else AMBER,4)
    mid=bend(row["points"][len(row["points"])//2])
    o+=text(mid[0]+(0 if i<5 else 13),mid[1]+(-17 if i<5 else 6),f'{row["glyph"]}{i+1:02}',12,TEAL if i<3 else AMBER,700)
joint=bend(rows[2]["points"][-1])
c9=bend(rows[8]["points"][-1])
o+=dot(joint,RED,6,"03 / 04 shared point",13,18)+dot(c9,TEAL,6,"C₉",12,-10)
o+=line([joint,(joint[0]+59,joint[1]-24)],SOFT,1,arrow=True)+line([c9,(c9[0],c9[1]-38)],SOFT,1,arrow=True)
o+=axes(93,485)
o+=panel(680,113,414,414,"Groundward and backside offices","Sections shown schematically beside the measured XZ")
o+=line([(724,201),(1017,201)],SOFT,1)
o+=dot((745,201),TEAL,5,"T₁ THERE",0,26)+dot((860,181),TEAL,5,"H₂ HERE",0,28)+dot((1000,224),AMBER,5,"E₃ OVER",-26,25)
o+=line([(749,195),(857,180),(942,167),(998,223)],AMBER,2,"6 4",arrow=True)
o+=text(702,272,"FROM ZERO → tilt TOWARD ONE → THROUGH TWO",13,INK,650)
o+=callout_rows(702,313,["THREE .837741427    /    SIX 1.675482854",
                        "NINE 2.513224280 EX-TENT, sampled developed.",
                        "03/04 (.8, 0, .214359354), tangent (.866025404, 0, .5).",
                        "C₉ (1.6, 0, 1.6), tangent (0, 0, 1)."],26)
o+=line([(704,434),(767,411)],TEAL,2,arrow=True)+text(778,420,"XT → XT · civic XZ",13,TEAL,650)
o+=line([(704,468),(767,475)],AMBER,2,"5 4",arrow=True)+text(778,475,"YT Bar · own signed frame",13,AMBER,650)
o+=text(702,510,"Separate origins. Need the signed mating axes and elected RE-STEP.",12,RED,650)
write("opening","Opening curvature and THERE–HERE ENGAGING-MENTING","Dedicated source plate  /  THREE and SIX through NINE count Letters rather than angles",o)

# Dedicated Bunting plate, linked whole curvature and receiver section.
l = panel(26,113,634,414,"L-02 · the Letter-bearing String and COB","Ordered 25 Letters on the measured placed chord · axonometric A")
wire = lambda p:(372+48*(p[0]-3)+19*(p[2]+3),351-45*p[1]+12*(p[2]+3))
l += line([wire(p) for p in D["coil_points"]],TEAL,2.5)
l += dot(wire(D["bunting"]["u13"]["point"]),AMBER,6,"U13 CENTER · sample 72",12,24)
l += dot(wire(D["bunting"]["n18"]["trailing"]["point"]),RED,5,"N₁₈→M₁₉ at 18/25",12,-9)
l += dot(wire(D["stations"][8]["point"]),TEAL,4,"prepared winding",10,-10)
l += callout_rows(52,192,["Prepared NEXT TWO · dense 72 at U13 CENTER .50",
                         "Elected FIVE · distinct local Purchase address",
                         "A (3, −.75, −4.5)  /  B (6, .52, 1.15)"],23)
l += line([(55,262),(218,262)],TEAL,2)+text(230,267,"Letter-bearing String",12,TEAL)
l += line([(55,285),(218,285)],AMBER,2,"5 4")+text(230,290,"prepared COB relation",12,AMBER)
for i,row in enumerate(D["civic_letters"]):
    x=54+23.4*i
    tone=AMBER if i==12 else RED if i in (17,18) else TEAL
    l += text(x,455,row["glyph"],16,tone,700,"middle")+text(x,475,i+1,10,SOFT,400,"middle")
for i in range(27):
    x = 54+23.4*24*i/26
    l += line([(x,490),(x,494 if i%5 else 498)],SOFT,1)
l += text(52,518,"26 filed Bar intervals → 25 Letters awaits a signed metric correspondence.",13)
l += panel(684,113,410,414,"Receiving section through CENTER","Workshop dimensions, separate from the placed chord")
l += polygon([(739,216),(1011,216),(1011,344),(739,344)],TEAL,"#edf4e9")
l += line([(805,337),(805,246),(951,246),(951,337)],AMBER,3,"5 4")
l += dot((878,280),TEAL,6,"U13 CENTER",10,23)
l += line([(878,280),(970,280)],TEAL,2,arrow=True)
l += text(912,268,"ZEROETH",12,TEAL)
l += line([(850,240),(878,221),(912,244)],AMBER,2,"4 3",arrow=True)
l += text(795,198,"180° moving comparison",13,SOFT)
l += callout_rows(705,373,["Two tines, finite forward .60 and inverse .40.",
                        "Need actual opened faces and finite sweep.",
                        "Need same Letter ASSENT and Cage → Gallery mount."],24)
l += text(705,476,"Installed maximum UP remains open.",15,RED,700)
write("bunting","Projectioning Law through the Bunting","Dedicated whole curvature and receiver section  /  prepared NEXT TWO and elected FIVE are separately addressed",l)

# Static navigation and printable text equivalents use the same joint register.
register = json.loads((ROOT / "register.json").read_text())
assert register["executable"] == D["executable"]
joint_rows = register["joints"]
names = [
    ("a", "A · One working Machine", "The fixed A pose maps the detailed joints to the public stock, seat, Gallery and prepared coil."),
    ("b", "B · Station and Gauging", "The prepared 24–28 register peaks at 26, +.050 EX-TENT. The final support remains open."),
    ("c", "C · Purchase and Gallery", "Door TWO and the authored receiving joint are measured separately. See the sixteen results below."),
    ("d", "D · Head, Tail and Fold", "Five through Six and Two is the bent route. The straight mirror path meets vertex (1,3). Both native and canvas measures retain their units."),
    ("e", "E · Receiving and Hailing", "Read independent optics from NINTH and the unbound saved-lesson receiving joint. The finite opaque Monitor is a stop."),
    ("f", "F · Continuity and Lockings", "The prior HALF references and the 17-position prepared winding return. An actual terminal and TEN/ ZERO reception still require their own receipts."),
    ("g", "G · Physical Supports", "The six-unit signed conditional course ends before actual installed support, consent and movement."),
    ("opening", "Opening · THREE and SIX through NINE", "Nine ordered Letters share one continuous XZ bend. The 03/04 tangent and the distinct XT/YT frames retain their source."),
    ("bunting", "Bunting · Curvature and receiving section", "The full 25-Letter order, N18/M19, U13, sample 72 and the Workshop return carry as prepared readings."),
]
source_base = f'https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/{D["executable"]}/'
standing_appliance = "../../../../development.md#standing-appliance"
prior_links = {"opening": "../fourth/plates/c.html", "bunting": "../fourth/plates/f.html"}
page = ['<!doctype html><html lang="en"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">'
        '<title>Machine Atlas · CR-290</title><link rel="stylesheet" href="atlas.css"></head><body>',
        '<a href="#pose-a" class="skip">Skip to the whole Machine</a>',
        '<header><div class="mast"><a href="../README.md">THE MACHINE ATLAS</a>'
        '<span>CR-290 · AT REST YELLOW</span></div><div class="hero">'
        '<div><p class="eyebrow">Engineering Platings</p><h1>From the whole Machine<br>to the receiving joint</h1>'
        '<p>Station 26 is the prepared +.050 EX-TENT maximum. The Gold Cross stays held while the next authorized receiving transform is open.</p></div>'
        '<div class="actions"><a class="button" href="#pose-a">Start at Plating A</a>'
        '<a href="README.md">Source register and text equivalents</a>'
        '<a href="../fourth/index.html">Fourth Inspectioning</a></div></div></header>',
        '<nav aria-label="Atlas plates">']
for key,title,_ in names:
    page.append(f'<a href="#pose-a">{key.upper()}</a>' if key == "a"
                else f'<a href="#plate-{key}">{escape(title.split(" · ")[0])}</a>')
page.append('<a href="camera.html">Camera THREE UP</a><a href="ledge-gap.html">Ledge and GAP</a><a href="gallery-bearings.html">Eight Door Bearings</a><a href="common-eight.html">Both HALVES · CR-291</a></nav><main>')
for key,title,caption in names:
    section = "pose-a" if key == "a" else "plate-"+key
    prior = prior_links.get(key, f"../fourth/plates/{key}.html")
    drawing = f'<img src="plates/{key}.svg" alt="{escape(caption)}" width="1120" height="592">'
    if key == "a":
        drawing = ('<div style="position:relative">' + drawing
                   + '<a href="camera.html" style="position:absolute;left:50.8%;top:38.35%;'
                   'padding:.12em .32em;background:#fffefa;border:1px solid #08736c;border-radius:.2rem;'
                   'font-size:clamp(.65rem,1.2vw,.88rem);line-height:1.2" '
                   'aria-label="K-01, TABLE Camera above the fixed whole Machine">K-01</a></div>')
    page.append(f'<article class="plate" id="{section}" tabindex="-1"><div class="plate-head">'
                f'<h2>{escape(title)}</h2><a href="{prior}">Prior source pose</a></div>'
                f'<figure>{drawing}<figcaption>{escape(caption)}</figcaption></figure>')
    if key == "a":
        page.append('<div class="pose-links" aria-label="Whole-Machine joints">')
        for row in joint_rows:
            j=row["id"]
            page.append(f'<a id="overview-{j}" href="#joint-{j}"><strong>{j}</strong> {escape(row["title"])}</a>')
        page.append('<a id="overview-K-01" href="camera.html"><strong>K-01</strong> Camera THREE UP and Door TWO</a>'
                    '<a id="overview-K-02" href="ledge-gap.html"><strong>K-02</strong> PRETENDING ledge, GAP and UP OVER</a>'
                    '<a id="overview-K-03" href="gallery-bearings.html"><strong>K-03</strong> Eight Door Bearings and the four HALFs</a>'
                    '<a id="overview-K-04" href="common-eight.html"><strong>K-04</strong> Both HALVES through common EIGHT</a></div>')
    else:
        for row in (r for r in joint_rows if r["plate"] == key):
            j=row["id"]
            endpoints = " → ".join(row["ends"])
            page.append(f'<section class="joint" id="joint-{j}" tabindex="-1"><div class="joint-head">'
                        f'<h3>{j} · {escape(row["title"])}</h3><span class="{row["evidence"]}">{row["evidence"].capitalize()}</span></div>'
                        f'<p class="ends">{escape(endpoints)}</p><p>{escape(row["boundary"])}</p>'
                        f'<p><strong>Next evidence</strong> {escape(row["next"])}</p>'
                        f'<div class="links"><a href="{source_base}{row["source"]}">Exact source</a>'
                        f'<a href="{standing_appliance}">Standing Appliance access</a>'
                        f'<a href="#overview-{j}">Return to A · {j}</a></div></section>')
        if key == "c":
            page.append('<div class="links"><a href="gallery-bearings.html">K-03 · Native H and centered M Gallery bearings</a></div>')
            page.append('<details open><summary>Sixteen surveyed Pocketings</summary>'
                        '<table><thead><tr><th>Door</th><th>Pocketing 1</th><th>Pocketing 2</th></tr></thead><tbody>')
            for door in D["gallery"]:
                cells = []
                for pocket in door["pockets"]:
                    if door["door"] == "ROOMING/01":
                        value = "Signed locative receipt" if pocket["ordinal"] == 1 else "Signed successor receipt"
                    elif pocket["shell_margin"] < 0:
                        value = f'Shell limit {pocket["shell_margin"]:.9f} EX-TENT; ordinary receiver absent'
                    elif not pocket["optics"]["A"]["directedReceiving"]:
                        value = 'Light wrong-side at finite center; ordinary receiver absent'
                    else:
                        value = 'Directed prepared optics; ordinary receiver absent'
                    cells.append(f'<td>{escape(value)}</td>')
                page.append(f'<tr><th scope="row">{door["door"]}</th>{"".join(cells)}</tr>')
            page.append("</tbody></table></details>")
        if key in {"b", "c", "e", "opening", "bunting"}:
            page.append('<div class="links"><a href="camera.html">K-01 · Camera origin, reach and signed Return</a></div>')
        if key in {"b", "c", "e"}:
            page.append('<div class="links"><a href="ledge-gap.html">K-02 · Both Regardings of the ledge and GAP</a></div>')
        if key in {"c", "d"}:
            page.append('<div class="links"><a href="common-eight.html">K-04 · Both HALVES, Wall and authored Purchase</a></div>')
        if key == "bunting":
            page.append('<div class="links"><a href="#joint-C-01">Both approaches and their finite optics</a>'
                        '<a href="#joint-F-01">Letter-bearing winding and successor order</a>'
                        '<a href="#joint-P-01">Elected FIVE and held Door</a></div>')
    page.append('</article>')
page.append('<footer>Numbered Wall executable <code>'
            + D["executable"] + '</code><a href="#pose-a">Return to the whole Machine</a></footer></main></body></html>')
(ROOT / "index.html").write_text("\n".join(page)+"\n", encoding="utf-8")

# K-01: the three native views and the interactive reading use the same captured source.
camera_file = ROOT / "camera-evidence.json"
camera = json.loads(camera_file.read_text())
optics = camera["optics"]
door_two = camera["doors"][1]


def circle(x, y, radius, color, dash=""):
    dashed = f' stroke-dasharray="{dash}"' if dash else ""
    return (f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{radius:.3f}" fill="none" '
            f'stroke="{color}" stroke-width="1.5"{dashed}/>')


plan = lambda p:(56+43*p[0], 350+39*p[2])
section = lambda p:(633+46*p[2], 487-47*p[1])
detail = lambda p:(878+122*(p[0]-6), 399-124*(p[1]-3.02))
k = panel(26, 113, 419, 414, "Plan · fixed material and four entries", "A plan, +X right and +Z down")
k += '<defs><clipPath id="k01-plan"><rect x="39" y="168" width="390" height="236"/></clipPath></defs><g clip-path="url(#k01-plan)">'
for door in camera["doors"]:
    k += line([plan(p) for p in door["corners"]+[door["corners"][0]]],
              TEAL if door["id"] == door_two["id"] else "#b4c5bb", 2)
k += "</g>"
table = plan(optics["structural_table"])
k += circle(*table, 1.5*39, TEAL) + circle(*table, .32*39, TEAL, "3 4")
k += dot(table, TEAL, 4, "TABLE", 8, -8)
post = plan(camera["post"][0])
k += circle(*post, 1.3*39, AMBER, "5 4")
held = camera["corners"]["A"]
k += line([plan(p) for p in held["circuit"]], TEAL, 2)
for diagonal in held["diagonals"].values():
    k += line([plan(diagonal["from"]),plan(diagonal["toward"])], AMBER, 2, "5 4")
for i,row in enumerate(held["entrances"]):
    at = plan(row["from"])
    center = plan(held["regard"]["target"])
    k += line([at,center], TEAL, 1, "2 4", True)
    k += dot(at, TEAL, 4, str(i+1), -12 if i<2 else 9, -8)
k += line([plan(p) for p in camera["bar"]], TEAL, 3)
k += dot(plan(camera["bar"][-1]), TEAL, 4, "YT", 7, 13)
eye = camera["signed"]["A"]["eye"]
aperture = door_two["aperture"]["charts"]["A"]["hit"]
k += line([plan(eye),plan(aperture)], AMBER, 2, "6 4", True)
k += dot(plan(aperture), TEAL, 5, "Door TWO", 7, -10)
for item in door_two["pockets"]:
    k += dot(plan(item["center"]), AMBER, 4, f'P{item["ordinal"]}', 10, 13)
k += dot(post, TEAL, 5)
k += line([post,(94,214),(53,214)], SOFT, 1)
k += text(51, 187,"Post, Cylinder and Seat",13,TEAL,700)
k += callout_rows(49, 433, ["1 lower-left · XT toward XT; turning corner",
                            "2 upper-left · 3 upper-right · 4 lower-right",
                            "Diagonal A: 1→3 · Diagonal B: 2→4.",
                            "Door TWO: 4.6 EX-TENT, UV (.5, .795122)."], 23)
k += panel(463, 113, 330, 414, "Section · TABLE and optical sources", "A side, depth Z along and +Y up")
k += line([section(p) for p in camera["post"]], SOFT, 2)
k += line([section(p) for p in camera["stanchion"]], TEAL, 5)
k += dot(section(camera["seat"]), TEAL, 4, "Seat / Stanchion", 9, 14)
camera_at = section(optics["invariant_camera"])
structural = section(optics["structural_table"])
finished = section(optics["finished_table"])
k += line([camera_at,finished], TEAL, 2, None, True)
k += line([(structural[0]-23,structural[1]),(structural[0]+44,structural[1])], TEAL, 2)
k += dot(camera_at, TEAL, 5, "TABLE Camera", 8, -7)
k += text(camera_at[0]+10, camera_at[1]+29, "3.00 structural", 12, SOFT)
k += text(camera_at[0]+10, camera_at[1]+48, "2.98 finished", 12, SOFT)
k += text(structural[0]+11, structural[1]+22, "TABLE 3.00 / 3.02", 12, TEAL,650)
for label,key in [("Glass","cb:glass"),("Monitor","cb:monitor")]:
    low,high = camera["boxes"][key]
    a0,b0=section(low),section(high)
    k += box(a0[0],b0[1],max(2,b0[0]-a0[0]),a0[1]-b0[1],
             "#b4d7d2" if label=="Glass" else RED, TEAL if label=="Glass" else RED)
ninth = section(camera["ninth"]["opening"])
for name,value in [("Eye", eye),("Light",camera["signed"]["A"]["light"])]:
    origin=section(value)
    k += line([origin,ninth], TEAL if name=="Eye" else AMBER, 2, "5 4" if name=="Light" else None, True)
    k += dot(origin, TEAL if name=="Eye" else AMBER, 5, name, -11 if name=="Eye" else 10, -12)
k += dot(ninth, TEAL, 4, "NINTH", 4, -8)
seam_pt = section(camera["seam"][0])
k += dot(seam_pt, SOFT, 3)
k += line([seam_pt,(seam_pt[0]+41,seam_pt[1]+27)],SOFT,1)
k += text(seam_pt[0]+45,seam_pt[1]+34,"FOUR S-E-A-M",11,SOFT,650)
k += text(554,435,"Finite Glass and opaque Monitor",12,RED,650)
k += text(481,479,"SEVENTH Regard (Eye) / independent Light",12)
k += text(481,507,"Transverse FOUR S-E-A-M at their own office",12,SOFT)
k += panel(811, 113, 283, 414, "Through Station 26", "Raised overlay around TABLE CENTER")
k += text(832,178,"1.30 traversal · 1.50 Gauge",15,TEAL,680)
rows = camera["gauge"]["A"]["comparisons"]
for radius, color in [(1.50,TEAL),(1.30,AMBER)]:
    curve = [detail([6+radius*cos(a*pi/180),3.02+radius*sin(a*pi/180),-2]) for a in range(46)]
    k += line(curve,color,2,"5 4" if radius==1.3 else None)
center = detail(camera["gauge"]["A"]["center"])
k += line([center,(center[0]+191,center[1])],SOFT,1,None,True)
k += line([center,(center[0],center[1]-146)],SOFT,1,None,True)
k += text(center[0]+8, center[1]-146, "UP",12,SOFT)
for row in rows:
    trial=detail(row["raised_traversal"])
    gauge_point=detail(row["raised_gauge"])
    accent=RED if row["station"]==26 else SOFT
    k += line([center,trial,gauge_point], accent, 1, "4 4")
    k += dot(trial, AMBER, 4)
    k += dot(gauge_point, TEAL, 4, str(row["address"]), 6, -7)
k += text(834,423,"+180° about +Y, then +90° about +X.",13,SOFT)
k += text(834,446,"Opposite signed turns recover the original.",12,SOFT)
k += text(834,473,"24–28 · 0 / 3 / 6 / 9 / 12",13,TEAL,650)
k += text(834,501,"26 max +.050 · 27→28 support open",13,RED,650)
write("camera","Camera THREE UP · Door TWO · Station 26",
      "K-01 · native plan, vertical section and raised bearing comparison",k,
      "Exact Camera entering cut 876644ca")

camera_html = ROOT / "camera.html"
html = camera_html.read_text()
payload = json.dumps(camera, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
html, count = re.subn(r'(<script type="application/json" id="camera-evidence">).*?(</script>)',
    lambda m: m[1] + payload + m[2], html, flags=re.S)
assert count == 1
camera_html.write_text(html)

# K-02: the same frozen passive body in two equal-scale projections, plus section and plan.
gap_file = ROOT / "ledge-gap-evidence.json"
gap = json.loads(gap_file.read_text())
throat = gap["throat"]
frozen = (3, throat, -3)
gap_left = gap["pointIds"]["Wall L inner"]
gap_right = gap["pointIds"]["Wall R inner"]


def minus(a, b):
    return tuple(x-y for x, y in zip(a,b))


def scalar(a, b):
    return sum(x*y for x, y in zip(a,b))


def vector_cross(a,b):
    return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])


def normalized(a):
    size = scalar(a,a)**.5
    return tuple(x/size for x in a)


def same_scale(origin, at, scale):
    forward = normalized(minus(frozen,origin))
    across = normalized(vector_cross(forward,(0,1,0)))
    up = vector_cross(across,forward)
    return lambda p:(at[0]+scale*scalar(minus(p,frozen),across),
                     at[1]-scale*scalar(minus(p,frozen),up))


def trace_view(x, title, key):
    y=113
    picture=panel(x,y,522,198,title,"Same held center · 210 plot units per EX-TENT")
    at=(x+252,222)
    project_view=same_scale(gap["views"][key]["origin"],at,210)
    picture += f'<defs><clipPath id="{key}-frame"><rect x="{x+15}" y="162" width="492" height="112"/></clipPath></defs><g clip-path="url(#{key}-frame)">'
    for face in gap["wallSkin"]:
        picture+=polygon([project_view(p) for p in face],"#9db4a8","#e7eee4",.65)
    for i,face in enumerate(gap["cuts"]):
        picture+=polygon([project_view(p) for p in face["corners"]],TEAL,"#d5e8dd",1.6)
    picture+=circle(*at,210*gap["radius"],AMBER,"5 4")
    for label,value in zip(("L","R"),(gap_left,gap_right)):
        end=project_view(value)
        picture+=dot(end,RED,4)
        picture+=text(end[0]+(-15 if label=="L" else 8),end[1]-7,label,11,RED,700)
    picture+=dot(at,TEAL,5)
    picture+=line([project_view([3,gap["contact"][0],-3]),project_view([3,gap["contact"][1],-3])],RED,2,"3 4")
    picture+='</g>'
    picture+=text(x+18,279,"COB .38 diameter · red marks are the two inner edges",12,SOFT)
    reading = ("Along sweep: center hidden at y 2.673145–2.891738."
               if key=="ledge" else "Along sweep: center sight remains clear of retained Footing.")
    picture+=text(x+18,299,reading,12,RED if key=="ledge" else TEAL,650)
    return picture


sheet=trace_view(26,"FROM the PRETENDING ledge","ledge")
sheet+=trace_view(572,"FROM DOWN UNDER","under")

sheet+=panel(26,326,370,205,"Shared plan · X and Z","Regard moves. Walls, Seat and datum stay.")
floor_plan=lambda p:(138+105*(p[0]-3),437+45*(p[2]+3))
for name,side in [("ledge","Ledge view"),("under","Down-under view")]:
    origin=floor_plan(gap["views"][name]["origin"])
    sheet+=line([origin,floor_plan(frozen)],AMBER,1.5,"5 4",True)
    sheet+=dot(origin,AMBER,4)
    label=(55,421) if name=="ledge" else (154,392)
    leader=(label[0]+16,label[1]+5) if name=="ledge" else (label[0]-4,label[1]+5)
    sheet+=line([origin,leader],AMBER,1)
    sheet+=text(*label,side,12,AMBER,650)
for i,face in enumerate(gap["cuts"]):
    sheet+=polygon([floor_plan(p) for p in face["corners"]],TEAL,"#d5e8dd")
    sheet+=dot(floor_plan(face["origin"]),TEAL,4)
sheet+=dot(floor_plan(frozen),RED,5)
sheet+=text(165,451,"Post / Seat / GAP",11,RED,650)
sheet+=box(275,396,100,73,"#edf4e9")
sheet+=line([(283,454),(366,454)],TEAL,2)
sheet+=polygon([(302,417),(333,417),(347,439),(316,439)],TEAL,"#d5e8dd")
sheet+=dot((324,428),AMBER,3)
sheet+=text(284,414,"mm scale",10,SOFT,650)
sheet+=text(284,465,"Lip",10,TEAL,650)
sheet+=text(341,429,"FOUR",9,TEAL,650)
sheet+=text(44,470,"Historical divisions 1 / 31 · 22.5° between",12,SOFT)
sheet+=text(44,494,"Separate PRETEND mm ledge · y = −30",12,TEAL,650)
sheet+=text(44,513,"20 mm FOUR, lip at depth 10 mm · support unbound",11,SOFT)

sheet+=panel(409,326,335,205,"Enlarged throat · X / UP","At z = −3 · 275 plot units per EX-TENT")
cross_section=lambda p:(570+275*(p[0]-3),431-275*(p[1]-throat))
for inner in (gap_left,gap_right):
    side=1 if inner[0]>3 else -1
    end=tuple(a+b for a,b in zip(inner,(.070*side,.070,0)))
    sheet+=line([cross_section(inner),cross_section(end)],TEAL,5)
    sheet+=dot(cross_section(inner),RED,5)
sheet+=circle(*cross_section(frozen),275*gap["radius"],AMBER,"4 3")
sheet+=line([cross_section(gap_left),cross_section(gap_right)],RED,1)
sheet+=dot(cross_section(frozen),TEAL,5)
sheet+=text(425,493,"Inside span .281803713  /  body .380000000",12,SOFT)
sheet+=text(425,515,"Bilateral margin −.049098144 EX-TENT",13,RED,650)

sheet+=panel(757,326,337,205,"UP OVER the Traversaling Seat","Separate detached quarter-sweep · Z / UP")
seat_view=lambda p:(884+124*(p[2]+3),446-43*(p[1]-1))
for name,bounds in gap["stock"].items():
    a,b=bounds
    shape=[(3,a[1],a[2]),(3,a[1],b[2]),(3,b[1],b[2]),(3,b[1],a[2])]
    sheet+=polygon([seat_view(p) for p in shape],TEAL,"#d5e8dd")
sheet+=line([seat_view(p) for p in gap["seat"]["path"]],AMBER,2,"5 4",True)
sheet+=dot(seat_view(gap["pointIds"]["Seat"]),TEAL,4,"Pan",7,-5)
sheet+=dot(seat_view(gap["pointIds"]["UP OVER exit"]),AMBER,4,"Passive center",8,-5)
sheet+=text(778,500,"Bare Pan min +.023995413",12,TEAL,650)
sheet+=text(778,521,"No measured join from Seat finish to GAP",12,RED,650)
write("ledge-gap","PRETENDING ledge · GAP · UP OVER",
      "K-02 · two Regardings, a shared plan and the measured historical throat",
      sheet,"Exact source 876644ca + historical 1/31")

ledge_html=ROOT/"ledge-gap.html"
source_html=ledge_html.read_text()
payload=json.dumps(gap,ensure_ascii=False,separators=(",",":")).replace("<","\\u003c")
source_html,count=re.subn(r'(<script type="application/json" id="ledge-gap-evidence">).*?(</script>)',
    lambda m:m[1]+payload+m[2],source_html,flags=re.S)
assert count==1
ledge_html.write_text(source_html)

# K-03: the centered construction, offset approach and rendered bearings.
gallery = json.loads((ROOT / "gallery-bearings-evidence.json").read_text())
gn = gallery["native"]
world_min,world_max = gn["eight"]
gl = panel(26,113,616,418,"Native plan · eight cuts and four HALFs",
           "A · X across, Z onward · solid H rays / dashed M rays")
# Use a single scale on the two plan axes.
gallery_plan = lambda x,z:(153+39.5*x,232-39.5*z)


def outline(bounds, trace):
    a,b=bounds
    return [trace(a[0],a[2]),trace(b[0],a[2]),trace(b[0],b[2]),trace(a[0],b[2]),trace(a[0],a[2])]


gl += line(outline(gn["eight"],gallery_plan),TEAL,2.5)
gl += line(outline(gn["six"],gallery_plan),SOFT,1,"5 4")
H,M,C = [gallery_plan(*gallery[n]) for n in ("H","M","C")]
tag_offsets=[(6,-7),(9,-7),(-25,-7),(-34,4),(-28,18),(-5,18),(5,18),(9,4)]
for i,(metric,row) in enumerate(zip(gallery["metrics"],gn["arcs"])):
    q=gallery_plan(*metric["q"])
    finite=gallery_plan(row["center"][0],row["center"][2])
    lo,hi,v,w=row["ordered"]
    gl += line([H,q],TEAL,1.6)
    gl += line([M,q],AMBER,1,"5 4")
    gl += line([gallery_plan(lo[0],lo[2]),gallery_plan(hi[0],hi[2])],
               RED if metric["delta"]<0 else SOFT,3)
    gl += dot(finite,RED if metric["delta"]<0 else SOFT,3)
    dx,dy=tag_offsets[i]
    gl += dot(q,TEAL,5,f"Q{i+1}",dx,dy)
gl += line([H,M,C],INK,2.5)
for label,position,dx,dy in [("H",H,-17,18),("M",M,5,-13),("C",C,8,-8)]:
    gl += dot(position,INK,5,label,dx,dy)
gl += callout_rows(51,210,["EIGHT solid", "SIX dotted", "Q = first cut", "FACE = finite FOUR"],22)
gl += line([(50,354),(117,354)],TEAL,2)+text(48,373,"H · native Post",12,TEAL,650)
gl += line([(50,392),(117,392)],AMBER,2,"5 4")+text(48,411,"M · plan center",12,AMBER,650)
gl += text(48,439,"H→M = M→C",13,INK,650)
gl += text(48,460,"√2.5 EX-TENT each",12,SOFT)
gl += text(48,487,"Red Door faces lie past",12,RED,650)
gl += text(48,506,"their own EIGHT cut.",12,RED,650)
gl += panel(658,113,436,256,"Door TWO · linked vertical section",
            "Z / UP · Eye, Light and TABLE Camera have separate origins")
side = lambda p:(870+60*p[2],345-25*p[1])
door_two=gn["arcs"][1]
eye=gn["fixed"]["eye"]["origin"]
light=gn["fixed"]["light"]["origin"]
cam=gn["fixed"]["table_camera"]["invariant_camera"]
opening=door_two["center"]
post=gn["fixed"]["post"]
gl += line([side(p) for p in post],SOFT,1.6)
gl += line([side(cam),side(opening)],TEAL,2,None,True)
gl += line([side(eye),side(door_two["chart"]["A"]["hit"])],AMBER,2,"5 4",True)
for q in door_two["pockets"]:
    gl += line([side(light),side(q["center"])],RED if q["ordinal"]==1 else AMBER,1.3,"2 4",True)
for p,label,dx,dy in [(eye,"Eye",6,-5),(light,"Light",7,-3),(cam,"Camera",7,-7),(opening,"Door center",9,3)]:
    gl += dot(side(p),TEAL,4,label,dx,dy)
for i,q in enumerate(door_two["pockets"]):
    gl += dot(side(q["center"]),AMBER,3,f"P{i+1}",5,17)
gl += text(934,190,"Eye 4.600000",12,AMBER,650)
gl += text(934,209,"TABLE aim 6.201198",12,TEAL,650)
gl += text(934,227,"TABLE down ∥ face",12,SOFT)
gl += panel(658,384,436,147,"FOUR–SIX · which boundary comes first?",
            "One ruler per H bearing · red beyond the EIGHT intersection")
for j,i in enumerate([3,4,5]):
    metric=gallery["metrics"][i]
    y=449+24*j
    start,end=779,971
    stop=start+(end-start)*metric["cut"]/4.6
    gl += text(678,y+5,metric["name"],13,INK,650)
    gl += line([(start,y),(stop,y)],TEAL,2)
    gl += line([(stop,y),(end,y)],RED,2,"4 4")
    gl += dot((stop,y),TEAL,4)+dot((end,y),RED,4)
    gl += text(981,y+5,f'{metric["delta"]:.6f}',12,RED,650)
write("gallery-bearings","Eight Door Bearings · HALF through EIGHT",
      "K-03 · the fixed Horse Stanchion, centered construction and own finite Door targets",
      gl,"Exact entering build 67a515ca")


def browser_arc(row, metric):
    a = row["chart"]["A"]
    pockets = [{"index":p["ordinal"],"center":p["center"],"ordered":p["ordered"],
                "shell":p["shell"],"directed":p["optics"]["A"]["directed"],
                "signedLight":p["optics"]["A"]["light"]["receiving"]["signed"],
                "transport":{"t":p["transported_two"]["parameter"],
                             "hit":p["transported_two"]["finite_hit"]}}
               for p in row["pockets"]]
    return {**metric, "index":row["index"],"source":row["source"],"center":row["center"],
            "ordered":row["ordered"],"eyeHit":a["hit"],"eyeRange":row["door_cut"]["parameter"],
            "cameraRange":row["table_aim"]["A"]["aimed"]["ray"]["cut"]["parameter"],
            "receipts":row["receipts"],"pockets":pockets,
            "outside":[p.count("outside")
                       for p in [metric["finiteCorners"],*metric["finitePockets"]]]}


browser_gallery = {
    "H":gallery["H"],"M":gallery["M"],"shell":[world_min[::2],world_max[::2]],
    "fixed":{"eye":gn["fixed"]["eye"]["origin"],"light":gn["fixed"]["light"]["origin"],
             "camera":gn["fixed"]["table_camera"]["invariant_camera"],
             "seat":gn["fixed"]["seat"],"post":gn["fixed"]["post"]},
    "twoBearing":gn["arcs"][1]["bearing"],"pixels":gallery["pixels"]["A"],
    "metrics":[browser_arc(row,metric) for row,metric in zip(gn["arcs"],gallery["metrics"])]
}
browser_path=ROOT/"gallery-bearings.html"
source_html=browser_path.read_text()
payload=json.dumps(browser_gallery,ensure_ascii=False,separators=(",", ":")).replace("<","\\u003c")
source_html,count=re.subn(r'(<script type="application/json" id="gallery-bearings-evidence">).*?(</script>)',
    lambda m:m[1]+payload+m[2],source_html,flags=re.S)
assert count==1
browser_path.write_text(source_html)

# K-04: reproduce both HALF operations and display their different first boundaries.
half_doc = json.loads((ROOT / "common-eight-evidence.json").read_text())
doors = half_doc["gallery"]
even_doors = [row for row in doors if row["angular"]]
lo,hi=half_doc["face"]
whole=panel(26,113,579,420,"One native Seat · two ways toward HALF",
            "Native A, XZ · centered EIGHT and offset H remain separately indexed")
plot = lambda p:(158+38*p[0],228-38*p[2])
box_path = [[lo[0],1.63,lo[1]],[hi[0],1.63,lo[1]],[hi[0],1.63,hi[1]],
            [lo[0],1.63,hi[1]],[lo[0],1.63,lo[1]]]
whole += line([plot(p) for p in box_path],TEAL,2.4)
h = [half_doc["H"][0],1.63,half_doc["H"][1]]
m = [half_doc["M"][0],1.63,half_doc["M"][1]]
c = [half_doc["C"][0],1.63,half_doc["C"][1]]
for i,door in enumerate(doors):
    q=plot(door["Q"])
    whole += line([plot(m),q],"#9aaba0",1,"3 4")
    whole += dot(q,TEAL,4,"Q"+str(i+1),8 if i<2 or i>=6 else -20,-6 if i<4 else 15)
    a,b,_,_=door["ordered"]
    col=RED if door["name"]=="FOUR" else SOFT
    whole += line([plot(a),plot(b)],col,3.0)
    if not door["angular"]:
        continue
    linear=door["own"]["opening"]["p"]
    angular=door["angular"]["opening"]["p"]
    whole += line([plot(h),plot(linear)],TEAL,2.1)
    whole += line([plot(h),plot(angular)],AMBER,1.8,"5 4")
    whole += dot(plot(linear),TEAL,4)
    whole += dot(plot(angular),RED if door["angular"]["opening"]["state"]=="outside" else AMBER,4)
for route in half_doc["shellCourses"][:2]:
    whole += line([plot(p) for p in route["points"]], "#597486", 1.3, "8 4")
four=doors[3]
whole += line([plot(c),plot(four["Q"])], "#896b9b", 1.5, "3 4")
whole += line([plot(c),plot(four["center"])], "#896b9b", 1.5)
whole += dot(plot(four["center"]),TEAL,4,"D4",-23,18)
whole += line([plot(h),plot(m),plot(c)],INK,2)
whole += dot(plot(h),INK,5,"H",6,17)+dot(plot(m),INK,5,"M",4,-11)+dot(plot(c),INK,5,"C",8,-7)
whole += text(47,204,"Solid · edge midpoint",13,TEAL,650)
whole += text(47,227,"Dashed · angular HALF",13,AMBER,650)
whole += text(47,250,"Red · jamb miss",13,RED,650)
whole += text(47,273,"Violet · C to Q4 and D4",12,"#896b9b",650)
whole += text(47,418,"H→M = M→C",13,INK,650)
whole += text(47,442,"√2.5 EX-TENT each",12,SOFT)
whole += callout_rows(47,492,["EIGHT to ONE wraps.", "Every odd Q has its opposite."],19)
whole += text(512,198,"Elevation A",12,INK,650)
height_y=lambda y: 442-32*y
whole += line([(531,height_y(0)),(531,height_y(6))],"#8b9b91",1)
for height,label,color,label_y in [
    (6,"Camera","#896b9b",250),(3,"TABLE","#896b9b",346),
    (1.63,"Eye",TEAL,382),(1,"Seat",AMBER,414),(0,"Ground",SOFT,448)
]:
    y=height_y(height)
    whole += dot((531,y),color,3)
    whole += line([(533,y),(540,label_y-4)],color,1)
    whole += text(543,label_y,label,11,color,650)
whole += text(512,470,"+Y · EX-TENT",10,SOFT,500)


whole += panel(625,113,469,216,"Each angular HALF reaches a different jamb address",
               "Linear u=.5 in all four cases · margins to nearer jamb, EX-TENT")
for n,row in enumerate(even_doors):
    show=row["angular"]["opening"]
    y=189+n*34
    whole+=text(646,y,row["name"],14,INK,650)
    whole+=text(760,y,f'u {show["uv"][0]:+.6f}',14)
    whole+=text(916,y,f'{show["horizontal"]:+.6f}',14,RED if show["horizontal"]<0 else TEAL,650)
    whole+=line([(645,y+12),(1074,y+12)],"#dce4db",1)
whole += panel(625,347,469,186,"FOUR → FIVE · same point, unresolved connection",
               "Detached face example with fixed Seat · no signed authoring mate")
for x,label in [(645,"Own Wall"),(803,"Finite face"),(962,"Authored FIVE")]:
    whole+=box(x,415,110,42)+text(x+8,441,label,13,TEAL,650)
whole += line([(755,436),(803,436)],AMBER,2,"5 4",True)
whole += line([(913,436),(931,436)],RED,2,"2 4")+line([(944,436),(962,436)],RED,2,"2 4")
whole += text(650,484,"Face-only t=1 outward; t=0 at that face on Return.",12)
whole += text(650,509,"Original Line, datum and ordered signed mate still required.",12,RED,650)
write("common-eight","Both HALVES through the common EIGHT",
      "CR-291 · K-04 · same Horse Stanchion, opposite marks and the bounded Wall/FIVE inquiry",
      whole,"Verified successor 8bcf1b3e")

common_path=ROOT/"common-eight.html"
html=common_path.read_text()
half_doc["light"]=gn["fixed"]["light"]["origin"]
payload=json.dumps(half_doc,ensure_ascii=False,separators=(",", ":")).replace("<","\\u003c")
html,count=re.subn(r'(<script type="application/json" id="common-eight-evidence">).*?(</script>)',
    lambda match:match[1]+payload+match[2],html,flags=re.S)
assert count==1
inspection = json.loads((ROOT / "eight-bearing-inspection.json").read_text())
inspection_payload = json.dumps(inspection, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
html,count=re.subn(r'(<script type="application/json" id="eight-bearing-inspection">).*?(</script>)',
    lambda match:match[1]+inspection_payload+match[2],html,flags=re.S)
assert count==1
common_path.write_text(html)
