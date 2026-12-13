"""Generate the signed static atlas from exact Git objects and the independent native replay."""
from hashlib import sha256
from html import escape
import json
from math import dist
from pathlib import Path
from subprocess import check_output

BASE = Path(__file__).resolve().parent
HALL = "docs/engineering/hardening-appliance-hallway/one-appliance/"
BILL = "570513d426981c8ab9483a69a2ef75ba93033485"
EXEC = "7da5cc0fc079b9426536b7c28b0c4153db8a8e10"
HUMAN = "d891792e20bd96a361e2b0507d5a7afca722431c"
CURRENT_BILL = "fe10484e8b8c13ca042d53c4b620afa842d22a6d"
INK, MUTED, PAPER, LINE = "#182940", "#42566b", "#f4f7fb", "#ced9e4"
STATES = {
    "Registered": ("#14594d", "#e6f5ef"),
    "Prepared": ("#24559e", "#e9f1fc"),
    "Appointed": ("#5e3f8c", "#f0eaf9"),
    "Held": ("#82520d", "#fff1d8"),
    "Refused": ("#a1383b", "#fbecee"),
}


def git(*args):
    return check_output(["git", *args], cwd=BASE)


def pin(commit, path):
    contents = git("show", f"{commit}:{path}")
    return {"commit": commit, "path": path, "blob": git("rev-parse", f"{commit}:{path}").decode().strip(),
            "sha256": sha256(contents).hexdigest()}


def b_point(p):
    x, y, z = p
    return [x + 3, z + 5.02, .4 - y]


def b_vector(p):
    x, y, z = p
    return [x, z, -y]


def b_inverse(p):
    x, y, z = p
    return [x - 3, .4 - z, y - 5.02]


NATIVE = json.loads((BASE / "native.json").read_bytes())
FT = HALL + "groundward-fitmenting/registrations.json"
FITTING = json.loads(git("show", f"{BILL}:{FT}"))
ATTACH = FITTING["groundward_attachment"]
HERE = FITTING["here_here"]
CUP = NATIVE["cloth"]
WAIST = NATIVE["waistband"]
HIP = ATTACH["three_PITTONING_localities"]
PAIR = ATTACH["prepared_pair_to_pocketing_and_inverse"]
WSTACK = dict(
    ground=HERE["grounded_HERE"]["center_A"],
    reliable=HERE["reliable_HERE"]["center_A"],
    monitor=HERE["monitor"]["center_A"],
    elevation=HERE["nominal_upright"]["center_A"],
    seat=[3, 1, -3],
    zero=[3, 0, -2],
    sacral=HIP["sacral"]["A"],
    eye=PAIR["Eye"]["start_A"],
    perch=NATIVE["regard"]["ninth_a"],
    anchored_next=WAIST["centers_a"][-1],
)
DATA = {
    "executable": EXEC,
    "geometry": NATIVE["geometry"],
    "status": STATES,
    "coordinates": {"point_B_from_A": "(x+3,z+5.02,.4-y)", "vector_B_from_A": "(dx,dz,-dy)",
                    "point_A_from_B": "(X-3,.4-Z,Y-5.02)"},
    "source_inventory": {
        "Human": pin(HUMAN, "docs/correspondencing/earline-conjoint-filing-and-human-furnishing-2026-12-12.md"),
        "groundward_sections": pin(BILL, FT),
        "Bill_Needle_Mixing": pin(CURRENT_BILL, HALL + "needle-mixing-conjoint/README.md"),
        "standing": pin(EXEC, "docs/architecture/constitutional-operationings/developmental-inscriptionings.md"),
        "attachment": pin(EXEC, "docs/architecture/geometry/human-here-landingings.md"),
        "directions": pin(EXEC, "docs/architecture/constitutional-operationings/prepositioning-register.md"),
        "cloth": pin(EXEC, "lib/public_situation_machine_turn_zero/architecture/collar_registration.ex"),
        "waistband": pin(EXEC, "lib/public_situation_machine_turn_zero/architecture/transverse_regarding.ex"),
        "grounding": pin(EXEC, "lib/public_situation_machine_turn_zero/grounding.ex"),
        "regard": pin(EXEC, "lib/public_situation_machine_turn_zero/architecture/upstanding_regarding.ex"),
    },
    "stack": {name: {"A": point, "B": b_point(point)} for name, point in WSTACK.items()},
    "section": {"hips": HIP, "prepared_pair": PAIR,
                "three_ray_comparisons_degrees": [row["included_degrees"] for row in ATTACH["wedges"]["wedges"]],
                "receiver_to_sample5_corner_max": WAIST["sample_5_max_corner_delta"],
                "cloth_width": dist(CUP["native_a"][0], CUP["native_a"][1]),
                "cloth_height": dist(CUP["native_a"][1], CUP["native_a"][2]),
                "cloth_transport": CUP["relative_bearing"],
                "cloth_max_corner_A_to_B_error": max(dist(b_point(a), b) for a, b in zip(CUP["second_a"], CUP["second_b"])),
                "anchored_point_max_A_B_A_error": max(dist(value, b_inverse(b_point(value))) for value in WSTACK.values())},
    "signed_cases": {"prepared_eye_return_length": PAIR["Eye"]["length"],
                     "prepared_light_return_length": PAIR["Light"]["length"],
                     "ordinary_closed_light_inside": False,
                     "cloth_cob_wedging_mount": None, "loaded_cloth_law": None,
                     "eye_socket_extent": ATTACH["mounted_eye_socket_extents"],
                     "physical_folder_attachment": ATTACH["physical_folder_attachment"]},
}

assert WAIST["square_source_indices"] == [0, 1, 4, "receiving"]
assert DATA["section"]["anchored_point_max_A_B_A_error"] < 1e-12
assert DATA["section"]["cloth_max_corner_A_to_B_error"] < 1e-12
assert all(dist(b_vector(ray["forward_A"]), ray["forward_B"]) < 1e-11 for ray in PAIR.values())


class Plate:
    """Draw labelled diagram primitives in a single viewBox."""

    def __init__(self, title, subtitle, height=780):
        self.height = height
        self.parts = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 {height}" role="img" aria-labelledby="title">',
                      f'<title id="title">{escape(title)}</title>',
                      '<style>text{font-family:system-ui,Arial,sans-serif} .mono{font-family:monospace}</style>']
        self.rect(0, 0, 1200, height, PAPER, radius=0)
        self.rect(0, 0, 1200, 112, INK, radius=0)
        self.text(42, 53, title, 32, "#ffffff", 720)
        self.text(42, 85, subtitle, 16, "#c9d8eb")
        self.footer()

    def add(self, value):
        self.parts.append(value)

    def rect(self, x, y, w, h, fill="#ffffff", stroke="none", radius=12):
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{fill}" stroke="{stroke}"/>')

    def text(self, x, y, value, size=16, color=INK, weight=450, anchor="start"):
        self.add(f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{color}" text-anchor="{anchor}">{escape(str(value))}</text>')

    def line(self, a, b, color=MUTED, width=2, dash=False):
        x, y = a
        u, v = b
        code = ' stroke-dasharray="6 5"' if dash else ""
        self.add(f'<line x1="{x:.2f}" y1="{y:.2f}" x2="{u:.2f}" y2="{v:.2f}" stroke="{color}" stroke-width="{width}"{code}/>')

    def arrow(self, a, b, color, dash=False):
        self.line(a, b, color, 2.4, dash)
        x, y = b
        length = dist(a, b)
        u, v = (x - a[0]) / length, (y - a[1]) / length
        self.polygon([b, (x - 9*u + 4*v, y - 9*v - 4*u), (x - 9*u - 4*v, y - 9*v + 4*u)], color, color)

    def polygon(self, points, fill, stroke, width=2):
        coords = " ".join(f"{x:.2f},{y:.2f}" for x, y in points)
        self.add(f'<polygon points="{coords}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>')

    def dot(self, x, y, color, radius=5):
        self.add(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" fill="{color}" stroke="white" stroke-width="1.3"/>')

    def badge(self, x, y, label):
        color, fill = STATES[label]
        width = 18 + 7.3 * len(label)
        self.rect(x, y, width, 23, fill, radius=7)
        self.text(x + 9, y + 16, label, 13, color, 690)

    def card(self, x, y, w, h, status, heading, items):
        color, fill = STATES[status]
        self.rect(x, y, w, h, "#ffffff", LINE)
        self.rect(x, y, 4, h, color, radius=2)
        self.badge(x + 14, y + 10, status)
        self.text(x + 14, y + 55, heading, 19, INK, 690)
        for row, line in enumerate(items):
            self.text(x + 14, y + 78 + 21*row, line, 14, MUTED)

    def footer(self):
        y = self.height - 43
        self.line((36, y-13), (1164, y-13), LINE, 1)
        for x, status in zip([38, 180, 315, 461, 570], STATES):
            self.badge(x, y, status)
        self.text(1162, y + 16, "EARLINE · CONJOINT ATLAS · EXACT 7da5cc0f", 13, MUTED, 660, "end")

    def write(self, file):
        (BASE / file).write_text("\n".join(self.parts + ["</svg>"]) + "\n")


def family_plate():
    p = Plate("Geometry, material and authority", "Family stack and directed relationships · grouped by office and locality")
    for x, title in [(40,"Supporting geometry"), (430,"Material and signed coordinates"), (820,"Filing and Human authority")]:
        p.text(x, 150, title, 19, INK, 700)
    rows = [
        (169,
         ("Registered","Ground ZERO and Seat ONE",["Standinging circle · persistent HERE Square","Foot, sacral PINNING and paired hips"]),
         ("Registered","Originating references",["XT TO XT · inherited prior opening","ZEROETH Bearinging and current TERM"]),
         ("Registered","REAL REAL Computer",["Holding → Folder path → exact descriptor","Authenticated resource has no World point"])),
        (330,
         ("Prepared","TWO, THREE and FOUR faces",["Eye / Cross at TWO · SEAM at THREE","Reliable HERE and separate Monitor"]),
         ("Prepared","Authored String and Road",["Head → Tail ALONG THROUGH the Road","THROUGH ALONG the signed crossing"]),
         ("Registered","Filed custody and PINNING",["The receipt binds material and locality","Selected comparison keeps its own office"])),
        (491,
         ("Held","Support and recurring FOUR",["Wheel/Seat, Valve/Collar and loaded transfer","Actual common receiver and sweep needed"]),
         ("Appointed","Cloth → COB → WEDGING",["Four corner addresses point OUT FROM","Four Squares retain their ordering"]),
         ("Prepared","NINTH and reciprocal Regard",["A → B → A reads the same Standing","Return carries no material purchase"])),
    ]
    for y, one, two, three in rows:
        for x, box in [(40,one),(430,two),(820,three)]:
            p.card(x,y,340,122,*box)
    green, _ = STATES["Registered"]
    blue, _ = STATES["Prepared"]
    purple, _ = STATES["Appointed"]
    for a,b,color,dash in [((770,230),(820,230),green,False),((770,392),(820,392),green,False),
                            ((208,291),(208,330),blue,False),((600,452),(600,491),purple,True),
                            ((770,555),(820,555),blue,False)]:
        p.arrow(a,b,color,dash)
    p.text(41,654,"Solid arrows show named support, source or readback. The dashed arrow marks a Human appointment awaiting the finite joint.",15)
    p.text(41,683,"Height, chart, authority and event order each have their own record. See the family register for exact source IDs.",15,MUTED)
    p.write("01-families.svg")


def measured_axes(p, x, y, w, h, horizontal, vertical, x_range, y_range):
    def point(a,b):
        return (x+(a-x_range[0])*w/(x_range[1]-x_range[0]),
                y+h-(b-y_range[0])*h/(y_range[1]-y_range[0]))
    p.rect(x,y,w,h,"#ffffff",LINE,6)
    p.text(x+10,y+20,vertical,14,MUTED,640)
    p.text(x+w-11,y+h-12,horizontal,14,MUTED,640,"end")
    return point


def seated_plate():
    p = Plate("Seated HERE and OVER ACROSS THERE", "Sagittal sections · labeled World coordinates in A and reciprocal B")
    pa = measured_axes(p,48,168,526,346,"A Z →","A Y ↑",[-5,0],[-.4,4.3])
    pb = measured_axes(p,626,168,526,346,"B Y →","−B Z ↑",[.02,5.02],[-.8,3.9])
    geo = STATES["Registered"][0]
    prep = STATES["Prepared"][0]
    held = STATES["Held"][0]
    for f, left, right, ground, reliable, monitor in [(pa,-5,-1,0,2.4,-1),(pb,.02,4.02,-.4,2,4.02)]:
        f0 = f(left,ground)
        f1 = f(right,ground)
        p.line(f0,f1,geo,3)
        p.line(f(left,reliable),f(right,reliable),prep,3)
        p.line(f(monitor,ground),f(monitor,reliable),held,2,True)
    markers = [
        ("Ground foot", "ground", (-14,18)), ("World ZERO", "zero", (10,18)),
        ("Seat ONE", "seat", (-75,21)), ("Sacral PINNING", "sacral", (-122,-8)),
        ("Eye TWO", "eye", (-75,-11)), ("Reliable HERE", "reliable", (-97,-10)),
        ("Prepared NEXT receiver", "anchored_next", (9,-12)), ("NINTH Perch", "perch", (-83,-11)),
    ]
    for label,key,offset in markers:
        exact = DATA["stack"][key]
        color = prep if key in ["anchored_next", "perch","reliable"] else geo
        a, b = exact["A"], exact["B"]
        for (sx,sy) in (pa(a[2],a[1]),pb(b[1],-b[2])):
            p.dot(sx,sy,color,6)
            p.text(sx+offset[0],sy+offset[1],label,13,color,650)
    p.card(48,538,526,130,"Registered","Three different Landinging offices",[
        "The circular seated locality and the persistent HERE Square are distinct.",
        "THIS NEXT APPROACHING LANDINGING remains OVER ACROSS THERE.",
    ])
    p.card(626,538,526,130,"Held","Evidence for situated Human support",[
        "Hip span .35, signed sacral reference and modeled Pan are separate.",
        "Actual common Seat support and acquired Footing need finite evidence.",
    ])
    p.write("02-seated-section.svg")


def cloth_plate():
    p = Plate("Sail Cloth, COB and the four Squares", "Four measured source purchases · three addressed WEDGING intervals · one held attachment")
    g, gf = STATES["Registered"]
    bl, bf = STATES["Prepared"]
    pu, pf = STATES["Appointed"]
    h, hf = STATES["Held"]
    draw = measured_axes(p,47,167,445,240,"A X →","A Y ↑ · Z = −3.49",[2.35,3.65],[1.62,2.23])
    points = [draw(x,y) for x,y,_ in CUP["native_a"]]
    p.polygon(points,gf,g)
    for i,(x,y) in enumerate(points):
        p.dot(x,y,g,7)
        p.text(x+10,y-12,f"/{i}",15,g,680)
    p.text(68,450,"Native .96 × .22 · four ordered corners",16,g,680)
    p.text(68,482,"Rigid transport −1.25° · inverse residual 4.44×10⁻¹⁶",15,MUTED)
    p.rect(530,167,620,368,"#ffffff",LINE)
    p.text(548,201,"THROUGHBY COB · named Human appointment",18,pu,690)
    p.line((548,231),(1124,231),pu,2,True)
    p.text(548,261,"Waistband squares, schematic order",16,INK,680)
    centers = [588,746,912,1081]
    for j, x in enumerate(centers):
        p.rect(x-27,305,54,54,bf,bl,4)
        p.text(x,386,["Sample /0","Sample /1","Sample /4","Receiver"][j],14,bl,680,"middle")
        if j < 3:
            stop = centers[j+1]
            p.arrow((x+29,332),(stop-30,332),bl)
            p.text((x+stop)/2,315,["WEDGING 1","WEDGING 2","WEDGING 3"][j],12,bl,680,"middle")
    p.text(548,431,"Intervening samples /2 and /3 remain ordered in the center trace.",15,MUTED)
    p.text(548,458,"Sample /5 and Receiver share a center. Their corners differ.",15,h,680)
    p.text(548,485,"Largest corresponding corner difference · 2.828427 native units.",15,h)
    p.card(47,561,1103,104,"Held","Four-to-three fitted correspondence",[
        "Which ordered Cloth edges act THROUGHBY COB at each WEDGING, with what load, receiving face, phase and exit?"
    ])
    p.write("03-cloth-and-wedgings.svg")


def optics_plate():
    p = Plate("SIXTH and SEVENTH OVER ACROSS", "Prepared optical sections alongside separately appointed Resolutionings")
    a = measured_axes(p,47,161,528,292,"A Z →","A Y ↑",[-3.55,-.45],[.8,4.15])
    b = measured_axes(p,624,161,528,292,"B Y →","−B Z ↑",[1.47,4.57],[.4,3.75])
    g, _ = STATES["Registered"]
    bl, _ = STATES["Prepared"]
    red, _ = STATES["Refused"]
    purple, _ = STATES["Appointed"]
    for name, color in [("Eye",g),("Light",bl)]:
        ar = PAIR[name]
        for chart in ["A","B"]:
            origin,target = ar["start_A"],ar["stop_A"]
            coords = a
            extract = lambda v: (v[2],v[1])
            if chart=="B":
                origin,target = b_point(origin),b_point(target)
                coords = b
                extract = lambda v: (v[1],-v[2])
            start, stop = coords(*extract(origin)), coords(*extract(target))
            p.arrow(start,stop,color,True)
            p.dot(*start,color,6)
            p.text(start[0]-11,start[1]-11,name,14,color,680,"end")
            p.dot(*stop,purple,7)
    p.text(224,411,"Pocketing · Eye 1.500 · Light 2.540",14,purple,680)
    p.text(797,411,"B preserves both rays and their source",14,purple,680)
    p.card(47,474,528,140,"Appointed","FROM HERE · SIXTH TOWARD the particular",[
        "Invariant Groundward frame through the selected WEDGE.",
        "Prepared Eye and Light reach this one finite receiver.",
    ])
    p.card(624,474,528,140,"Held","FROM THERE · SEVENTH TOWARD HERE",[
        "Return THROUGH FIVE with the particular receiver and support.",
        "Signed inverse ≠ occupied reverse passage; socket transfer held.",
    ])
    p.text(48,662,"Closed fixed Light misses its own finite Crossing. The prepared pair keeps a different source and phase.",16,red,690)
    p.write("04-reciprocal-resolutioning.svg")


def human_plate():
    p = Plate("Coming-Aboard and working FROM HERE", "Human action order · actual computer and material share one honest readback")
    cards = [
        (40,158,"Registered","Come Aboard",["Take the Seat with COB alongside.","The Doll accompanies PRETENDING."]),
        (430,158,"Prepared","Regard the Gallery",["Keep HERE while Regarding THERE.","Back out before another ROOMING entry."]),
        (820,158,"Prepared","Confirm the Pocketing",["Elect Door, then address and LOCK.","A locative confirmation carries its own receipt."]),
        (40,406,"Registered","Recover the authored File",["Browse Folder and confirm the origin.","Label a comparison as a comparison."]),
        (430,406,"Prepared","Fashion one TERM",["Use the String editor at the elected address.","Keep draft and previous acquired Standing visible."]),
        (820,406,"Prepared","Regard OVER ACROSS, Return",["Read the same source TOWARD NINTH in B.","Return to the entering Regard and source."]),
    ]
    for x,y,status,heading,lines in cards:
        p.card(x,y,340,155,status,heading,lines)
    bl,_ = STATES["Prepared"]
    for y in [235,482]:
        for x in [380,770]:
            p.arrow((x+2,y),(x+48,y),bl)
    p.line((990,313),(990,358),bl)
    p.line((990,358),(210,358),bl)
    p.arrow((210,358),(210,405),bl)
    p.card(40,594,1120,94,"Held","Explicit qualification and Refusal remain at the act",[
    ])
    p.text(57,674,"Optional source reading can stay closed. Consent, eligibility, refusal and Return remain available where the Human acts.",15,MUTED)
    p.write("05-human-course.svg")


for build in [family_plate, seated_plate, cloth_plate, optics_plate, human_plate]:
    build()
(BASE / "data.json").write_text(json.dumps(DATA, indent=2, ensure_ascii=False, sort_keys=True) + "\n")
