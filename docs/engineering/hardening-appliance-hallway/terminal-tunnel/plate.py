"""Render the A/B source-pair plate and 16 ordered geometric readbacks."""
from html import escape
import csv
import json
from pathlib import Path

root = Path(__file__).resolve().parent
data = json.loads((root / "recovery.json").read_text())
standings = data["standings"]


def coord(point):
    return ", ".join(f"{value:.6f}".rstrip("0").rstrip(".") for value in point)


with (root / "sixteen.tsv").open("w") as file:
    writer = csv.writer(file, delimiter="\t", lineterminator="\n")
    writer.writerow(["order", "source", "office", "A Eye", "A target", "B Eye", "B target", "read"])
    reading = {
        "from": "Source CENTER and ordered basis",
        "through": "Exact upper-right; strict finite interior excludes boundary",
        "toward": "Same source CENTER from opposite sign; compare held NINTH and TENTH scope",
        "return": "Restore exact entry snapshot; listed geometric reference is the originating trial",
    }
    for block, square in enumerate(standings):
        for step, stage in enumerate(("from", "through", "toward", "return"), 1):
            entry = square["route"][stage]
            writer.writerow([block * 4 + step, square["id"],
                             stage.upper(), coord(entry["eye"]["a"]), coord(entry["focus"]["a"]),
                             coord(entry["eye"]["b"]), coord(entry["focus"]["b"]), reading[stage]])

svg = ['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 906" role="img" aria-labelledby="title desc">
<title id="title">Four Squares through reciprocal Regarding</title>
<desc id="desc">Four distinct source faces and their upper-rights. A reads from positive normal, B from the opposite side. The native rectangle retains its aspect. Crossed diagonals remain ordered.</desc>
<style>
 text{font-family:system-ui,sans-serif;fill:#e9efeb} .caption{fill:#b7c9bf;font-size:14px}
 .face{fill:#24453f;stroke:#7cbcb0;stroke-width:1.4}
 .across{stroke:#e3b765;stroke-width:1.8}.opposite{stroke:#85c5d8;stroke-width:1.5;stroke-dasharray:4 3}
 .rule{stroke:#364b45}.main{fill:#ffd58b;font-size:16px;font-weight:650}
</style>
<rect width="1080" height="906" fill="#142521"/>
<text x="44" y="49" font-size="28" font-weight="700">FOUR Squares · sourced reciprocal Regard</text>
<text x="44" y="78" class="caption">Same ordered local upper-right and signed inverse. The standing of each face keeps its own appointed office.</text>
<text x="355" y="116" class="main">A · FIVE–SIX–NINE · UP THROUGH TENTH</text>
<text x="718" y="116" class="main">B · SIX–FIVE–NINE · OUT FROM TENTH</text>
''']
for row, item in enumerate(standings):
    y = 217 + row * 169
    svg += [
        f'<path class="rule" d="M44 {y - 80}h992"/>',
        f'<text x="44" y="{y - 21}" font-size="18" font-weight="650">{escape(item["label"])}</text>',
        f'<text x="44" y="{y + 5}" class="caption">{item["width"]:.2f} × {item["height"]:.2f} · {item["angle"]:.6f}° from local +u</text>',
    ]
    half_u = item["width"] * 13
    half_v = item["height"] * 13
    for side, cx, sign in (("a", 500, 1), ("b", 864, -1)):
        end = cx + sign * half_u
        start = cx - sign * half_u
        upper = y - half_v
        lower = y + half_v
        svg += [
            f'<rect class="face" x="{cx-half_u}" y="{upper}" width="{2*half_u}" height="{2*half_v}"/>',
            f'<path class="across" d="M{start} {lower} L{end} {upper}"/>',
            f'<path class="opposite" d="M{start} {upper} L{end} {lower}"/>',
            f'<circle cx="{end}" cy="{upper}" r="4.5" fill="#ffd58b"/>',
            f'<text x="{cx}" y="{y+70}" class="caption" text-anchor="middle">[{coord(item["upper_right"][side])}]</text>',
        ]

svg.append('''<path class="rule" d="M44 814h992"/>
<text x="44" y="849" class="caption">● Local upper-right · gold A diagonal from lower-left · dashed B diagonal from upper-left</text>
<text x="44" y="875" class="caption">Scales are equal across source faces. Outlines show finite geometry and comparisons. The mounted TENTH binding is absent.</text>
</svg>''')
(root / "four-squares.svg").write_text("\n".join(svg) + "\n")
