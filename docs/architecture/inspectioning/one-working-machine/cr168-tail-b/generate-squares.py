"""Static CR-168 Two Squares, reciprocal Bellows and Table/OAG comparisons."""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import json
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = spec_from_file_location("first_plates", HERE / "generate.py")
style = module_from_spec(spec)
spec.loader.exec_module(style)
Sheet, projection = style.Sheet, style.projection
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
D = json.loads((HERE / "squares-evidence.json").read_text())


def squares():
    s = Sheet("A/B · TAIL B", "Two Squared Regardings", "B first · paired Landinging source and HERE", 830)
    s.rect(20,117,350,350,"#f0f3eb",GRID,5)
    pair = D["pairedSquares"]
    def plot(p):
        x,y,z = p
        return 161+29*(x-6)+12*(y-2.02), 322-14*(y-2.02)+27*(z-.4)
    ground = D["B"]["ground"]
    for row,color,fill in zip(pair,[BLUE,GOLD],["#d9e9df","#f4eee0"]):
        s.path([plot(p) for p in row["cornersB"]],color,2,fill,True)
        s.dot(plot(row["centerB"]),color,5)
    s.path([plot(p) for p in D["B"]["reliableHere"]["corners"]],BLUE,1.35,"none",True,"5 4")
    s.dot(plot(ground),INK,5)
    px,py=plot(ground)
    s.text(px+10,py+18,"Groundward",13,MUTED,600)
    s.text(240,149,"HERE candidate",14,BLUE,700)
    s.text(240,171,"THERE candidate",14,GOLD,700)
    s.text(34,443,"Dashed · reliable native HERE datum",13,MUTED)
    s.lines(20,496,["Historical ordered pair: 4 × 4 each.",
                    "Centers B: (7.5, 2.93, −2.7)",
                    "and (7.5, 3.93, −3.7).",
                    "Normals +Y′ and −X′ · orthogonal."])
    s.note(599,"THIS NEXT APPROACHING LANDINGING",
           ["THERE is still prospective. Each owner","recovers their own HERE on Return."],GOLD)
    s.lines(20,715,["REAL PRETEND filing mark retains its source.",
                    "Physical Monitor, inner aperture and",
                    "cabinet face retain separate boundaries."],13,MUTED)
    s.finish("two-squares.svg")


def bellows():
    s = Sheet("A/E · TAIL B", "Four Bellows windows", "B · identical ray through all opening planes", 845)
    for i,row in enumerate(D["bellows"]["comparisons"]):
        x=20+178*(i%2)
        y=118+201*(i//2)
        color=BLUE if row["hit"] else RUST
        s.rect(x,y,172,190,"#f0f3eb",GRID,5)
        s.text(x+12,y+24,f'{row["angle"]}°  {"HIT" if row["hit"] else "MISS"}',17,color,700)
        ray=row["windowCutB"]
        p=projection((0,2),ray,(x+68,y+75),245)
        s.path([p(c) for c in row["windowB"]],color,1.7,"#e1ebe4",True)
        s.dot(p(ray),color,4)
        s.text(x+12,y+137,"Section t / 1−t",13,MUTED,620)
        s.text(x+12,y+157,f'{row["sectionT"]:.6f} / {row["reverseSectionT"]:.6f}',13,INK)
        s.text(x+12,y+177,f'Window margin {row["windowMargin"]:+.5f}',13,color)
    s.lines(20,545,["B opening plane y = 4.01 EX-TENTS.",
                    "All .62 section faces intersect the line.",
                    "The window cut stays put on reversal."])
    s.note(623,"BIG / LITTLE · both assignments open",
        ["BIG 24° / LITTLE 36°",
         "BIG 36° / LITTLE 24°",
         "0° and 12° keep their ROOMING inquiry."])
    s.lines(20,756,["Bellows fan and bodily TWO closure unmounted.",
                    "SEVENTH Passageway stands separately."],13,MUTED)
    s.finish("bellows-reciprocal.svg")


def table():
    s=Sheet("F/G · TAIL B","ONE Table · FOUR Gauge","B section · reversible prepared comparison",917)
    first,raised,returned=D["table"]["native"]
    p=projection((0,2),first["pivotB"],(213,244),64)
    s.rect(20,117,350,256,"#f0f3eb",GRID,5)
    s.text(32,143,"+X right · +Z down",13,MUTED,620)
    s.path([p(point) for point in raised["rimB"]],BLUE,2.2,"#d7ebe1",True)
    s.path([p(point) for point in raised["boreB"]],BLUE,1.5,"#f0f3eb",True)
    s.path([p(point) for point in first["rimB"]],GOLD,2,dash="6 4")
    s.dot(p(first["pivotB"]),INK,4)
    s.text(238,197,"90° raised",14,BLUE,700)
    s.text(241,267,"0° edge-on",14,GOLD,700)
    s.text(32,347,"Rim radius 1.50 · bore radius .32 EX-TENTS",13,MUTED)
    s.lines(20,407,["Fixed finished center B (9, 3.02, −2.62).",
                    "The Bellows ray misses either Table by at",
                    "least 1.50 EX-TENTS in X′.",
                    "0° → 90° → 0° · exact rim and bore Return."])
    s.note(506,"THREE → FOUR",
           ["Fixed SIX reference arc at THREE.",
            "FOUR · Oscillationing Airiness Gauge.",
            "UP BY / OUT BY retain their signed offices."],BLUE)
    s.note(631,"PULL / PUSH · prepared endpoint controls",
           ["Hold FROM → +5 / +45°",
            "Hold TOWARD → −5 / −45°",
            "Same or reverse response awaits fitted arms."],GOLD)
    s.lines(20,782,["Body controls: UP OVER, then UP AROUND",
                    "ABOUT. Reordering displaces the ordered",
                    f'Needle by {D["table"]["orderedHistoricalPivot"]["orderDifference"]:.6f} EX-TENTS.',
                    "Common Bar–Table support remains open."],14)
    s.finish("table-oag.svg")


if __name__ == "__main__":
    squares()
    bellows()
    table()
