"""Plot the elected optical comparison and the signed R59/Gauge controls."""
import html
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
record = json.loads((HERE / "optical.json").read_text())
aimed = record["directedReceiverComparisons"][0]["A"]
five = record["FIVE"]
blue, orange, green, rose = "#205b9a", "#9a6115", "#157062", "#a34554"

out = ['''<svg xmlns="http://www.w3.org/2000/svg" width="1100" height="525" viewBox="0 0 1100 525" role="img" aria-labelledby="title desc">
<title id="title">Cabinet Work · optical passages and reciprocal FIVE</title>
<desc id="desc">Signed projections compare independent Eye and Light to the elected Pocketing and the separate FIVE and Gauge orientations.</desc>
<style>
text{font-family:system-ui,sans-serif;fill:#26364a;font-size:12px}.title{font-size:25px;font-weight:650}.panel{font-size:16px;font-weight:650}
.label{font-size:12px;font-weight:620;paint-order:stroke;stroke:#fff;stroke-width:3px}
</style>
<defs><marker id="end" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
<path d="M0 0 L10 5 L0 10Z" fill="context-stroke"/></marker></defs>
<rect width="1100" height="525" fill="#eff3f7"/>
<text x="26" y="37" class="title">Cabinet Work · directed optics and reciprocal FIVE</text>
<text x="26" y="61">Exact native comparison · 213dce21 · one extent per grid interval</text>''']


def labels(x, y, title, style=""):
    out.append(f'<text x="{x:.1f}" y="{y:.1f}" class="{style}">{html.escape(title)}</text>')


def plot_panel(left, title, subtitle, axes, domain, segments, marked, boxes=()):
    out.append(f'<rect x="{left}" y="82" width="510" height="396" rx="12" fill="white" stroke="#cbd7e6"/>')
    labels(left + 17, 111, title, "panel")
    labels(left + 17, 134, subtitle)
    u0, u1, v0, v1, scale = domain
    x0 = left + (510 - (u1 - u0) * scale) / 2
    y0 = 445

    def position(point):
        return x0 + (point[axes[0]] - u0) * scale, y0 - (point[axes[1]] - v0) * scale

    for i in range(u0, u1 + 1):
        x = x0 + (i-u0)*scale
        out.append(f'<path d="M{x} {y0} V{y0-(v1-v0)*scale}" stroke="#e0e8f0"/>')
        labels(x - 5, y0 + 18, str(i))
    for i in range(v0, v1 + 1):
        y = y0 - (i-v0)*scale
        out.append(f'<path d="M{x0} {y} H{x0+(u1-u0)*scale}" stroke="#e0e8f0"/>')
        labels(x0 - 21, y + 4, str(i))
    for low, high, color in boxes:
        a, b = position(low), position(high)
        out.append(f'<rect x="{min(a[0],b[0])}" y="{min(a[1],b[1])}" width="{abs(b[0]-a[0])}" height="{abs(b[1]-a[1])}" fill="{color}" fill-opacity=".32" stroke="{color}"/>')
    for p, q, color, dashed in segments:
        a, b = position(p), position(q)
        dash = ' stroke-dasharray="5 4"' if dashed else ''
        out.append(f'<path d="M{a[0]:.2f} {a[1]:.2f} L{b[0]:.2f} {b[1]:.2f}" stroke="{color}" stroke-width="2.5" marker-end="url(#end)"{dash}/>')
    for point, label, color, dx, dy in marked:
        x, y = position(point)
        out.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}" stroke="white"/>')
        labels(x + dx, y + dy, label, "label")


eye, light, target = aimed["eye"]["origin"], aimed["projection"]["origin"], aimed["target"]
plot_panel(25, "Elected optical comparison · World A", "Right +Z, up +Y · projection across X", (2, 1), (-4, 1, 0, 4, 68),
           [(eye, target, blue, False), (light, target, orange, False),
            (target, aimed["eye"]["aperture"]["point"], blue, True)],
           [(eye, "Seated Eye", blue, -20, 24), (light, "Projectioning Light", orange, 8, -8),
            (target, "First Pocketing", green, -20, -19),
            (aimed["eye"]["aperture"]["point"], "Monitor extension", blue, -36, 27)])
two, three, four, fifth = five["orderedR59"]["A"]
near = five["gaugeHitsSeatBack"]["start"]
plot_panel(565, "R59 and the retained Gauge · World A", "Right +X, up +Z · elevation omitted", (0, 2), (2, 8, -4, 0, 66),
           [(two, three, blue, False), (fifth, four, green, False), (four, three, green, False),
            (*five["gaugeReturnSection"]["A"], rose, False)],
           [(two, "TWO · Eye", blue, -40, -10), (three, "THREE · Table", green, -46, 22),
            (four, "FOUR", green, -8, -13), (fifth, "FIVE", green, 8, 5),
            (near, "Gauge enters Seat back", rose, 9, 17)],
           [(*five["nativeSeatBackBounds"], rose)])
labels(26, 506, "These are source comparisons. Fitted COB optics, seated reciprocal receiver and Nodding Rail remain open.")
out.append("</svg>")
(HERE.parent / "optical-regards.svg").write_text("\n".join(out) + "\n")
