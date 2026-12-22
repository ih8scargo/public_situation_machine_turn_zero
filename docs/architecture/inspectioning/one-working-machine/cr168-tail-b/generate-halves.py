"""Render the continuing signed HALFs, tip and bodily comparison sheets."""
from importlib.util import module_from_spec, spec_from_file_location
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = spec_from_file_location("first_plates", HERE / "generate.py")
style = module_from_spec(spec)
spec.loader.exec_module(style)
Sheet, project = style.Sheet, style.projection
BLUE, GOLD, GRID, INK, MUTED, RUST = (
    style.BLUE, style.GOLD, style.GRID, style.INK, style.MUTED, style.RUST
)
D = json.loads((HERE / "half-tip-evidence.json").read_text())


def groundward():
    s=Sheet("HALFs · TAIL B","Two Groundward HALFs","Signed B plan · fixed Ground and Bar plane",865)
    s.rect(20,117,350,288,"#f0f3eb",GRID,5)
    s.text(31,143,"+Y′ toward Monitor · exact longitudinal scale",13,MUTED)
    positions=[165+75*(q[1]-2.02) for q in D["ground"]["B"]]
    s.path([(165-75*1.5,219),(positions[-1],219)],GRID,2)
    for i,color in enumerate([BLUE,GOLD],1):
        s.path([(positions[i],219),(positions[i+1],219)],color,5)
    for i,(x,name) in enumerate(zip(positions,["G","ZERO","Rim","Bar"])):
        s.dot((x,219),INK,4)
        s.text(x,200,name,13,INK,700,"middle")
        s.text(x,245,["0","1","1.50","2"][i],13,MUTED,650,"middle")
    s.text(47,250,"Far rim",13,MUTED)
    s.text(32,290,"ZERO → monitorward rim = .50",14,BLUE,700)
    s.text(32,313,"Rim → Bar plane = .50",14,GOLD,700)
    s.text(32,356,"Reverse both legs in −Y′.",14,INK)
    s.text(32,380,"Ground circle radius 1.50 · K radius 2.00.",13,MUTED)
    s.note(432,"Same extent · different ends",[
        "Monitorward gap: .500000 EX-TENT.",
        "W → P far-side miss: .515385 EX-TENT.",
        "The two gaps differ by exactly 1/65."
    ])
    s.note(567,"Detached sensitivity · preserve actual P",[
        "P depth −19/6 would give .500000.",
        "P shift +1/120 gives endpoint shift +1/65.",
        "Reciprocal line parameter = −11/13."
    ],GOLD)
    s.lines(20,715,[".020 − 1/65 = .004615385.",
                    "The remainder has no fitted tip transport.",
                    "The G and K disks remain separate."])
    s.finish("half-groundward.svg")


def tip():
    s=Sheet("COB TIP · TAIL B","Purchasing within .10","Detached allowance and the source tip patch",847)
    s.rect(20,115,350,204,"#f0f3eb",GRID,5)
    s.text(32,141,"R58 · Tail at Table receiving address",14,INK,700)
    row=D["tip"]
    # Project directly from the ordered finite section's local width and UP.
    def patch(v):
        return (195+1750*v[0],218-1750*v[1])
    s.path([patch(v) for v in row["localVertices"]],BLUE,2,"#d9e9df",True)
    s.path([patch([-.06,0,0]),patch([.06,0,0])],GRID,1)
    for y,label in [(201,"+.01"),(235,"−.01")]:
        s.text(311,y+4,label,13,BLUE,700)
    s.text(92,271,".12 width · .02 thickness",14,INK,650)
    s.text(32,300,"Local UP = −Z′ · face normal = +X′",13,MUTED)
    s.lines(20,355,["The two .01 sides are opposite along UP.",
                    "Both project to zero onto Groundward +Y′.",
                    "Their HERE / OVER ACROSS assignment",
                    "needs a registered transported section."])
    s.note(447,"Proposed .10 on each side · WITHIN",[
        ".09 + .01 + 1.30 + .01 + .09 = 1.50.",
        "The two .01 purchases sit inside .10 each.",
        "The actual 1.30 Bar offset lies along Z′."
    ],GOLD)
    s.note(585,"Historical CR-074",[
        ".90 − (.01 + .01) = .88.",
        "Earlier same-number measures retain",
        "separate source, phase and direction."
    ],BLUE)
    s.lines(20,733,["Prepared helix · successor receiver unbound.",
                    "Finite patch and loaded acquisition stay split."],13,MUTED)
    s.finish("half-tip-allowances.svg")


def sacral():
    s=Sheet("SACRAL THREE · TAIL B","Sacral and both Hip points","B source coordinates · projection and inverse",856)
    s.rect(20,117,350,271,"#f0f3eb",GRID,5)
    limbs=D["body"]; O=limbs["sacralB"]
    p=project((0,1),O,(179,250),550)
    triangle=[limbs["leftB"],limbs["sacralB"],limbs["rightB"]]
    s.path([p(x) for x in triangle],BLUE,2,"#d9e9df",True)
    for q,label,dx,dy in [(triangle[0],"Left Hip",-39,25),(triangle[1],"P · Sacral",-31,-14),(triangle[2],"Right Hip",-28,25)]:
        x,y=p(q)
        s.dot((x,y),BLUE)
        s.text(x+dx,y+dy,label,14,BLUE,700)
    s.text(32,143,"B X′/Y′ plan · depth listed below",13,MUTED,650)
    s.text(32,359,"Both Hip points z′ = −.780 · P z′ = −.700",13,MUTED)
    s.text(20,424,"B · signed position",16,INK,700)
    s.lines(20,452,["Left (6.187101, 1.898320, −.78)",
                    "P (6, 1.845000, −.70)",
                    "Right (5.842419, 1.959097, −.78)",
                    "Hip span .35 EX-TENT."])
    s.note(557,"Keep the two directed courses",[
        "K→P has ΔY′ = −2.175 in the Bar normal.",
        "W→P includes ΔZ′ = +1.30.",
        "The fixed Seat remains separate."
    ],GOLD)
    s.note(696,"First missing support",[
        "A surveyed three-point mount and the",
        "same carried mark in both phases."
    ])
    s.finish("half-sacral.svg")


def standing():
    s=Sheet("ONE COB · TAIL B","The same HALF on Return","HEAD holding · TAIL advancing · one election",891)
    s.rect(20,116,350,180,"#f0f3eb",GRID,5)
    s.text(32,143,"ONE movement · same elected occurrence",14,INK,700)
    s.lines(32,171,["HEAD holds UP OVER FROM HERE.",
                    "TAIL may advance DOWN UNDER.",
                    "Reciprocal read restores the source frame.",
                    "The material HALF transfer is still open.",
                    "C1 and C2 stay finite, ordered and unbound."])
    s.note(321,"ROOMING and 3.50 comparison",[
        "HALF of FOUR + Ground radius = 3.50.",
        "1.10 and 2.40 have midpoint 1.75.",
        "Both UP receivers are 3.506435 apart.",
        "The .006435 residual gives no mount."
    ],BLUE)
    s.note(469,"Prospective OUT and acquired UP",[
        "Whole ONE OUT · PRETENDING for PRETENDING.",
        "HALF OUT toward UP BY ONE is appointed.",
        "Fitted support, elected stock and lawful",
        "RE-STEP are required to acquire Standing."
    ],GOLD)
    s.note(617,"Keep the adverse witnesses",[
        "Detached −90° at G returns exactly.",
        "The native fold and contact pair remain NIL.",
        "No TURN from preview, repeat or Return."
    ])
    s.lines(20,766,["Straight Ribbon · C2 then C1 on Return.",
                    "Detent, Cross LOCK and RE-CLASP have",
                    "their separately guarded source offices."],13,MUTED)
    s.finish("half-standing.svg")


if __name__ == "__main__":
    groundward()
    tip()
    sacral()
    standing()
