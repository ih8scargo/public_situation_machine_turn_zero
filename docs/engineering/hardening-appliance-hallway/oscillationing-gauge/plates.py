"""Generate the paired plan and aperture plates from the checked numerical record."""
import json
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent
D = json.loads((ROOT / "witness.json").read_text())
CSS = """
svg{background:#132927;color:#edf2e9;font:17px system-ui,sans-serif;fill:#edf2e9}
text{paint-order:stroke;stroke:#132927;stroke-width:3px;stroke-linejoin:round}
.title{font-size:29px;font-weight:700}.head{font-size:21px;font-weight:650}
.muted{fill:#b4cbc4}.gold{fill:#f2bf76}.mint{fill:#8ee1c9}.rose{fill:#efaaaa}
.line{fill:none;stroke:#84c8b8;stroke-width:1.4}.thin{fill:none;stroke:#65827c;stroke-width:1}
.dashed{stroke-dasharray:6 5}.datum{fill:#b48849;fill-opacity:.22;stroke:#f2bf76}
.iris{fill:#143f3a;fill-opacity:.58;stroke:#8ee1c9;stroke-width:2}
"""


def wrap(title, description, content, height):
    return '\n'.join([f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1320 {height}" role="img" aria-labelledby="t d">',
                      f'<title id="t">{escape(title)}</title><desc id="d">{escape(description)}</desc>',
                      f'<style>{CSS.strip()}</style>', *content, '</svg>', ''])


def label(x, y, words, css="", anchor="start"):
    return f'<text class="{css}" x="{x}" y="{y}" text-anchor="{anchor}">{escape(words)}</text>'


def path(points, css="", other=""):
    coordinates = " ".join(f"{x:.3f},{y:.3f}" for x,y in points)
    return f'<polyline points="{coordinates}" class="{css}" {other}/>'


def circle(point, r, color, extra=""):
    x, y = point
    return f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{r:.3f}" fill="{color}" {extra}/>'


def rectangle(corners, project, css):
    outline = [project(p) for p in [*corners, corners[0]]]
    return path(outline, css)


def terminal(x, y, p):
    return label(x, y, "[" + ", ".join(f"{v:.4f}".rstrip("0").rstrip(".") for v in p) + "]", "muted")


def gauge_plan():
    out = [label(36, 49, "Oscillationing Airiness Gauge · the held plan", "title"),
           label(36, 78, "Equal-scale horizontal sections. Native elevations stay in each signed point address.", "muted"),
           path([(660, 102),(660, 605)], "thin")]
    for side, panel in [("A",0), ("B",660)]:
        s = 48
        dx, dz = (0, 0) if side == "A" else (3, 5.02)

        def project(p):
            y = p[2] if side == "A" else p[1]
            return panel + 79 + (p[0] - dx) * s, 473 - (y - dz + 5.5) * s

        c = {k:v[side] for k,v in D["centers"].items()}
        ring = project(c["SIX_axis_foot"])
        table = project(c["finished_table"])
        eye = project(c["Eye"])
        shaft = project(D["Needle_to_rims"]["shaft"]["SIX_base"]["nearest_on_centerline"][side])
        near = project(D["Needle_to_rims"]["shaft"]["SIX_base"]["nearest_on_circle"][side])
        rail = project(c["Rail_foot"])
        cob = project(c["COB"])
        out.extend([label(36+panel, 122, f"VIEW {side} · " + ("+X right, +Z up the plate" if side=="A" else "+X right, +Y up the plate"), "head"),
                    circle(ring, 3*s, "none", 'stroke="#8ee1c9" stroke-width="2"'),
                    circle(table, 1.5*s, "#725837", 'fill-opacity=".43" stroke="#f2bf76" stroke-width="2"'),
                    circle(table, 1*s, "none", 'stroke="#bc9b68" stroke-dasharray="5 6"'),
                    circle(table, 2*s, "none", 'stroke="#bc9b68" stroke-dasharray="5 6"'),
                    path([eye, table],"thin dashed"), path([shaft, near],"line dashed"),
                    circle(rail, 5, "#85debe"), circle(table, 5, "#f2bf76"), circle(shaft, 5, "#efaaaa"),
                    circle(cob, 5, "#efaaaa"), circle(ring, 4, "#85debe"),
                    label(table[0]+10, table[1]-10, "THREE · Table", "gold"),
                    label(rail[0]-10, rail[1]+27, "Rail / projected Eye", "mint","end"),
                    label(shaft[0]-12, shaft[1]-18, "Needle shaft", "rose", "end"),
                    label(cob[0]+12,cob[1]-7,"COB AT REST","rose"),
                    label(ring[0]+6,ring[1]+21,"SIX axis","mint"),
                    label(38+panel, 489, "Finished Table", "gold"), terminal(241+panel,489,c["finished_table"]),
                    label(38+panel, 518, "Held seated Eye", "mint"), terminal(241+panel,518,c["Eye"]),
                    label(38+panel, 547, "S-E-A-M center"), terminal(241+panel,547,c["WEDGING_SEAM_center"]),
                    label(38+panel, 576, "SIX roof center"), terminal(241+panel,576,c["SIX_axis_roof"])])
    out.extend([label(36, 633, "The two SIX rings have the same projected circle, separated by 6 extents. The rail shares the roof elevation but misses its rim by 1.418861.", "muted"),
                label(36, 660, "Dashed Needle line is a plan comparison. The actual finite shaft-to-base-rim separation is 1.316036.", "muted")])
    return wrap("Paired A and B Gauging plan", "Signed horizontal projections compare the held Table, Pillar, COB, Needle and two SIX rings.", out, 690)


def aperture():
    out = [label(36,49,"NINTH · four 45° cornering WEDGINGS", "title"),
           label(36,78,"Gold points outward FROM WITHIN. Mint reads inward in the Flat. The signed Eye ray has independent depth.", "muted"),
           path([(660, 108),(660, 595)],"thin"),
           '<defs><marker id="ar" markerWidth="9" markerHeight="8" refX="8" refY="4" orient="auto"><path d="M0 0L8 4L0 8Z" fill="#f2bf76"/></marker>'
           '<marker id="rt" markerWidth="9" markerHeight="8" refX="8" refY="4" orient="auto"><path d="M0 0L8 4L0 8Z" fill="#8ee1c9"/></marker></defs>']
    front = D["actual_opening_sections"][0]
    width = 129
    for side, panel, direction in [("A",0,-1),("B",660,1)]:
        mid = front["center"][side]
        up_index, up_sign = (1,1) if side=="A" else (2,-1)
        cx, cy = panel+330, 323

        def project(p):
            return cx + direction * width * (p[0]-mid[0]), cy - up_sign*width*(p[up_index]-mid[up_index])

        out.extend([label(36+panel, 121, f"VIEW {side} · " + ("held reader" if side=="A" else "opposite-side read"),"head"),
                    rectangle(front["corners"][side], project, "iris"),
                    rectangle(D["NINTH_opening_inscribed_trial"]["corners"][side], project,"line dashed"),
                    circle((cx,cy), 4, "#8ee1c9")])
        for c in D["corners"]:
            x, y = project(c["trial_front_half"][side])
            sign = 1 if x > cx else -1
            up = 1 if y > cy else -1
            meta = (cx + sign*151, cy + (103 if up > 0 else -126))
            out.extend([
                path([(x, y), (x+sign*50,y+up*50)], other='fill="none" stroke="#f2bf76" stroke-width="2" marker-end="url(#ar)"'),
                path([(x+sign*18, y+up*31), (x-sign*18,y-up*5)], other='fill="none" stroke="#8ee1c9" stroke-width="2" marker-end="url(#rt)"'),
                label(*meta, f'{c["corner"]} A', "head", "middle"),
                label(meta[0], meta[1]+24, f'45° OUT · {c["flat_compass_degrees"]:.0f}° A compass', "gold", "middle"),
                label(meta[0], meta[1]+46, "IN · reversible optical quadrant", "mint","middle")
            ])
        out.extend([label(panel+36, 530, "Native front and back 1.70 × .74 · depth .12", "muted"),
                    label(panel+36, 558, "Dashed .74 square is inscribed within the opening for comparison.", "muted"),
                    label(panel+36, 586, "Front center", "mint"), terminal(panel+165,586,mid)])
    out.extend([label(36, 635, "Four interior controls pass the two NINTH sections and projected EIGHT. All four exact front corners refuse finite entry.", "muted"),
                label(36, 662, "No native Gallery principal Slice intersects any of the four forward rays. Material Slice registration THROUGH SEVENTH remains open.", "muted")])
    return wrap("Paired NINTH cornering WEDGINGS", "Four signed corner diagonals in A and the mirrored aspect of the same addressed corners viewed from the opposite side in B.", out, 690)


(ROOT / "gauging-plan.svg").write_text(gauge_plan())
(ROOT / "ninth-corners.svg").write_text(aperture())
