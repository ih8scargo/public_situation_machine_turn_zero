"""Generate the Head A Two Squares supplement using the committed readback."""
import json
from pathlib import Path

from generate import INK, MUTED, RED, TEAL, YELLOW, Sheet

DATA = json.loads(Path(__file__).with_name("two-squares-evidence.json").read_text())


def arrow(s, start, end, y, color):
    s.line(start, y, end, y, color)
    direction = 1 if end > start else -1
    for dy in (-4, 4):
        s.line(end - direction * 7, y + dy, end, y, color)


def signed(value):
    return f"{value:+.6f}".replace("-", "−")


sheet = Sheet(
    "Two Squares and OAG",
    "Named HERE and prospective THERE, with independent native OAG and TAMPING evidence.",
    816,
)
sheet.text(22, 92, "NINTH · Presentationing proposal", 15, MUTED)
for x, number, stroke in [(24, "HERE HERE", TEAL), (199, "THERE", YELLOW)]:
    sheet.rectangle(x, 109, 108, 108, "#fff", stroke, 5)
    sheet.text(x + 9, 172, number, 15, stroke, 650)
sheet.text(24, 240, "Own Groundward origin", 13, TEAL)
sheet.text(199, 240, "Prospective Landinging", 13, YELLOW)
sheet.paragraph(23, 268, "Square symbols show offices. Mounted boundaries and reciprocal ownership need their own evidence.")
sheet.text(22, 344, "OAG · Center → support 1", 17, INK, 650)
witness = DATA["ordinaryOag"]["witnesses"][0]
for row, (label, key) in enumerate([("ACROSS", "across"), ("UP BY", "up_by"), ("OUT BY", "out_by")]):
    y = 389 + row * 27
    if row == 0:
        sheet.text(160, 365, "Forward", 12, MUTED)
        sheet.text(267, 365, "Swapped", 12, MUTED)
    sheet.text(26, y, label, 14, INK, 650)
    sheet.text(156, y, signed(witness["forward"][key]), 14, TEAL)
    sheet.text(264, y, signed(witness["reverse"][key]), 14, RED)
sheet.paragraph(23, 465, "Oblique basis. Same two Table marks in A and B. Exact Return in touch and keyboard.")
sheet.text(22, 540, "Separate native TAMPING", 17, INK, 650)
arrow(sheet, 41, 348, 573, TEAL)
arrow(sheet, 348, 41, 602, RED)
sheet.text(55, 565, "PUSH · one EX-TENT prepared", 13, TEAL)
sheet.text(55, 624, "PULL · exact original Square", 13, RED)
sheet.paragraph(23, 657, "HERE stayed fixed. Both endpoint oversteps refused. This is a display Return.")
sheet.paragraph(23, 723, "Table mark–TERM binding and installed OAG motion remain open.")
sheet.text(23, 788, "Native comparison · 277d9cba", 13, MUTED)
sheet.save("two-squares-oag.svg")

bellows = Sheet(
    "Bellows and ONE Table",
    "Signed finite window outcomes from the common Eye line and scope of the fixed SIX reference.",
    806,
)
bellows.text(22, 92, "Common S → W · comparison in A", 15, MUTED)
bellows.rectangle(18, 108, 354, 230, "#fff", "#bacbd2", 7)
for x,title in [(30,"Section"),(114,"Opening"),(214,"Section t"),(291,"Reverse")]:
    bellows.text(x, 136, title, 13, MUTED, 650)
for i, item in enumerate(DATA["bellows"]["rows"]):
    y = 173 + i * 43
    hit = item["opening"]["forward_hit"]
    t = item["section"]["t"]
    fields = [f'{item["angle"]}°', "HIT" if hit else "MISS", f"{t:.6f}", signed(1-t)]
    for index, (x, value) in enumerate(zip([32,118,207,284], fields)):
        bellows.text(x, y, value, 13, (TEAL if hit else RED) if index==1 else INK, 650 if index==1 else 450)
bellows.text(22, 372, "24° / 36° · BIG and LITTLE", 17, INK, 650)
bellows.paragraph(22,397,"Both assignments remain open. The same line in reverse preserves both finite misses.")
bellows.text(22,467,"12° · edge versus CENTER",17,INK,650)
bellows.paragraph(22,492,"The common ray lands inside near the opening’s upper edge. The Table incidence remains separate.")
bellows.text(22,570,"ONE Table · fixed SIX at THREE",17,INK,650)
bellows.paragraph(22,595,"Table: 1.50 + 1.50 = THREE. Keep the fixed reference separate from Collar SIX and projected reach.")
bellows.paragraph(22,671,"UP OVER about Bar, then UP AROUND ABOUT about the upturned Table. Fitted axis and arc metric open.")
bellows.text(22,772,"Independent Eye, Light and material offices",13,MUTED)
bellows.save("bellows-table.svg")
