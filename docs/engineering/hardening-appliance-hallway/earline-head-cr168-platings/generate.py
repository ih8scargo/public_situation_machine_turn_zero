"""Regenerate the Head A CR-168 annotation plates using only the filed evidence."""

import json
from pathlib import Path
from textwrap import wrap
from xml.sax.saxutils import escape

DIRECTORY = Path(__file__).resolve().parent
EVIDENCE = json.loads((DIRECTORY / "evidence.json").read_text())
WIDTH = 390
INK = "#162934"
MUTED = "#425869"
TEAL = "#075d58"
YELLOW = "#8a4b00"
RED = "#a02932"


class Sheet:
    def __init__(self, title, description, height):
        self.title = title
        self.height = height
        self.elements = [
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{WIDTH}" height="{height}" '
            f'viewBox="0 0 {WIDTH} {height}" role="img" aria-labelledby="title description">',
            f'<title id="title">{escape(title)}</title>',
            f'<desc id="description">{escape(description)}</desc>',
            '<style>text{font-family:system-ui,sans-serif}</style>',
        ]
        self.rectangle(0, 0, WIDTH, height, "#f3f6f7")
        self.text(22, 30, "CR-168   /   ROUND ONE PLATINGS", 13, TEAL, 650)
        self.text(22, 64, title, 25, INK, 700)

    def rectangle(self, x, y, width, height, fill, stroke="none", radius=0):
        self.elements.append(
            f'<rect x="{x:.2f}" y="{y:.2f}" width="{width:.2f}" height="{height:.2f}" '
            f'rx="{radius}" fill="{fill}" stroke="{stroke}"/>'
        )

    def line(self, x1, y1, x2, y2, color, dashed=False):
        dash = ' stroke-dasharray="4 4"' if dashed else ""
        self.elements.append(
            f'<line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}" '
            f'stroke="{color}" stroke-width="1.5"{dash}/>'
        )

    def text(self, x, y, value, size=14, fill=INK, weight=450):
        self.elements.append(
            f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" fill="{fill}" font-weight="{weight}">'
            f'{escape(value)}</text>'
        )

    def paragraph(self, x, y, value, columns=42):
        for offset, line in enumerate(wrap(value, width=columns, break_long_words=False)):
            self.text(x, y + offset * 19, line)

    def save(self, filename):
        self.elements.append("</svg>")
        (DIRECTORY / filename).write_text("\n".join(self.elements) + "\n")


def overlap(rect, viewport):
    """Clip a measured border box to the browser viewport for display."""
    x1 = max(rect["x"], 0)
    y1 = max(rect["y"], 0)
    x2 = min(rect["x"] + rect["w"], viewport["w"])
    y2 = min(rect["y"] + rect["h"], viewport["h"])
    return x1, y1, max(0, x2 - x1), max(0, y2 - y1)


def aperture_plate(orientation):
    native = EVIDENCE["ordinary"][orientation]
    sample = native["first"]
    name = orientation.capitalize()
    screen = sample["viewport"]
    size = sample["canvas"]["w"]
    diagram_height = 365
    scale = min(330 / screen["w"], diagram_height / screen["h"])
    width, height = screen["w"] * scale, screen["h"] * scale
    x, y = (WIDTH - width) / 2, 126
    after = y + height
    sheet = Sheet(f"{name} NINTH Aperture", f"{name} viewport measured on the ordinary route.", after + 316)
    sheet.text(22, 91, f'{screen["w"]} × {screen["h"]} CSS px   /   {native["input"]}', 15, MUTED)
    sheet.rectangle(x, y, width, height, "#e4ebef", "#9bafb9", 6)

    def box(rect, color, stroke):
        left, top, w, h = overlap(rect, screen)
        if w > 0 and h > 0:
            sheet.rectangle(x + left * scale, y + top * scale, w * scale, h * scale, color, stroke, 3)

    box(sample["canvas"], "#b5d9d7", TEAL)
    box(sample["controls"]["understage"], "#f1d5ad", YELLOW)
    here = sample["controls"]["here"]
    if here:
        box(here, "#285647", "#285647")
    sheet.text(22, after + 29, f'Aperture  {size:g} × {size:g} CSS px', 17, TEAL, 650)
    sheet.text(22, after + 54, f'{sample["shorterUse"]}% of the shorter viewport dimension', 14)
    sheet.rectangle(22, after + 69, 13, 13, "#f1d5ad", YELLOW, 2)
    sheet.text(44, after + 81, "Understage summary, visible portion", 14)
    sheet.text(22, after + 108, "Displayed control qualifications", 16, INK, 650)
    if orientation == "portrait":
        contrast = EVIDENCE["contrast"][0]["ratio"]
        sheet.paragraph(22, after + 132,
                        f"Flat controls measured {contrast:.2f}:1. Recover readable text on its actual background.")
    else:
        sheet.paragraph(22, after + 132,
                        "Understage starts above the captured viewport. The HERE marker is inside the square.")
    sheet.paragraph(22, after + 196,
                    "COB Regard control hidden in this NINTH sample. The 3D COB needs a separate identity check.")
    sheet.text(22, after + 266, "Measured screen layout · 277d9cba", 13, MUTED)
    sheet.text(22, after + 290, "Physical phone feel and speech unexecuted", 13, MUTED)
    sheet.save(f"aperture-{orientation}.svg")


def stage_plate():
    stage = EVIDENCE["finiteNear"]
    sheet = Sheet("Near Aperture and RE-STEP",
                  "Signed A side section and ordered comparison of preview, native LOCK and explicit RE-STEP.", 691)
    sheet.text(22, 90, "Chart A   /   Y–Z   /   unequal plot scales", 14, MUTED)
    sheet.rectangle(18, 108, 354, 251, "#fff", "#ccd8de", 8)
    opening = stage["opening"]
    eye = stage["eye"]
    ray_end = stage["intersection"]
    plot = lambda z, y: (78 + 83 * (z + 3), 318 - 45 * y)
    x, y = plot(eye[2], eye[1])
    end_x, end_y = plot(ray_end[2], ray_end[1])
    near_x, near_y = plot(opening["z"], opening["bottom"])
    _, upper = plot(opening["z"], opening["top"])
    sheet.line(x, y, end_x, end_y, RED)
    sheet.line(near_x, upper, near_x, near_y, TEAL)
    sheet.line(near_x, near_y, end_x, end_y, RED, dashed=True)
    sheet.rectangle(x - 3, y - 3, 6, 6, INK, radius=3)
    sheet.rectangle(end_x - 3, end_y - 3, 6, 6, RED, radius=3)
    sheet.text(43, y + 21, "Eye +Z", 13)
    sheet.text(near_x + 9, upper + 12, "Near section", 13, TEAL)
    sheet.text(end_x + 9, end_y + 4, f't +{stage["signedT"]:g} · MISS', 14, RED, 650)
    sheet.text(43, 329, f'{abs(stage["margin"]):g} EX-TENTS below finite opening', 14, RED, 650)

    notes = [
        ("01   Stage preview", "ROOMING/01 exposes two particular Pocketings. Other seven refuse."),
        ("02   Guarded native LOCK", "Native selected source and the Projectioning Cross bind separately."),
        ("03   Deliberate confirmation", "Short touch refused at TURN 0. An eligible synthetic keyboard action gave TURN 1."),
    ]
    for index, (label, note) in enumerate(notes):
        y = 386 + index * 77
        sheet.text(22, y, label, 16, TEAL, 650)
        sheet.paragraph(22, y + 24, note)
    sheet.paragraph(22, 630, "Held joint · same-occurrence mounted passage and whole Guide support.")
    sheet.save("stage-and-guard.svg")


if __name__ == "__main__":
    aperture_plate("portrait")
    aperture_plate("landscape")
    stage_plate()
