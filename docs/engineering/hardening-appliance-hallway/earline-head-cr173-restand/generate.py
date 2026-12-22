"""Plate the ordinary discrepancy, detached corrections and elected Lanterning."""
import importlib.util
import json
from pathlib import Path

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location("round_one_plate",HERE.parent/"earline-head-cr168-platings/generate.py")
base=importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
INK,MUTED,TEAL,YELLOW,RED=base.INK,base.MUTED,base.TEAL,base.YELLOW,base.RED
PALE="#ccd8de"
DATA=json.loads((HERE/"evidence.json").read_text())


class Sheet(base.Sheet):
    def card(self,y,height):
        self.rectangle(18,y,354,height,"#fff",PALE,8)

    def heading(self,y,label,color=INK):
        self.text(30,y,label,16,color,690)

    def note(self,y,copy):
        self.paragraph(30,y,copy,40)

    def dot(self,x,y,color):
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')

    def save(self,filename):
        (HERE/filename).write_text("\n".join([*self.elements,"</svg>"])+"\n")


def ordinary():
    sheet=Sheet("Door 1 · ordinary Return",
                "Prepared Door center, actual separate election, temporary lock and partial Return.",1000)
    sheet.text(22,91,"Seated NINTH · exact native 93b55e5f",14,MUTED)
    sheet.card(112,164)
    sheet.heading(139,"First missed handoff",RED)
    sheet.note(166,"At first TOUCH, the prepared Pocket center is already present. Door 1 control stays hidden until WITHIN.")
    sheet.text(30,242,"Declared center in chart A",13,TEAL,650)
    sheet.text(30,263,"(4.160936, 1.63, −2.050143)",14)
    sheet.card(289,281)
    sheet.heading(315,"Desktop SWIRL and separate election",TEAL)
    phases=[
        ("SWIRL","WITHIN · Door 1 still unselected"),
        ("Select","ROOMING/01 · no prospect or LOCK"),
        ("Prepare","Pocket 1 at [0,0] · LOCK empty"),
        ("LOCK","Token present · Detent empty"),
        ("Unlock","Token cleared · [0,0] retained"),
        ("Withdraw","Prospect cleared · Door selected"),
    ]
    for i,(action,reading) in enumerate(phases):
        y=351+i*35
        sheet.text(30,y,action,14,INK,680)
        sheet.text(113,y,reading,13,TEAL)
    sheet.card(584,140)
    sheet.heading(611,"Partial native Return",RED)
    sheet.note(641,"Entering camera restores. Door 1 remains selected. Reselect NINTH separately. TURN stays 0.")
    sheet.card(738,212)
    sheet.heading(765,"Phone and accessible readback",TEAL)
    sheet.note(793,"Two portrait attempts and one landscape attempt stayed seated after touch SWIRL.")
    sheet.note(860,"First TOUCH is readable as status. Prior portrait AKIMBO detail 562.89 px across a 390 px viewport.")
    sheet.save("ordinary.svg")


def correction():
    sheet=Sheet("Correct THIS Particular","Detached comparison with immutable prior position and two ordered proposals.",920)
    sheet.text(22,91,"Chart A and reciprocal B · detached PRETEND",14,MUTED)
    sheet.card(112,201)
    sheet.heading(139,"Monitor Pointer to Table bore",TEAL)
    sheet.text(30,169,"Prior A (3, 2.39615, −1.01)",14)
    sheet.text(30,194,"Bore A (6, 3.02, −2)",14)
    sheet.text(30,220,"ΔA (3, +.62385, −.99)",14)
    sheet.text(30,246,"ΔB (3, −.99, −.62385)",14)
    sheet.text(30,277,f'{DATA["correctingSameParticular"]["distanceToBore"]:.9f} EX-TENTS · no mounted join',14,RED)
    sheet.card(329,236)
    sheet.heading(357,"Same prior FROM through both changes",TEAL)
    for index,(label,value) in enumerate([
        ("Original",0),("Displaced preview",.20),("Correction 1",.10),("Correction 2",.04)
    ]):
        y=393+44*index
        sheet.text(30,y,label,14,INK,650)
        sheet.line(179,y-5,333,y-5,PALE)
        sheet.dot(179+154*value/.20,y-5,TEAL if index==0 else YELLOW)
        sheet.text(30,y+19,f'{value:+.2f} EX-TENT along detached axis',12,MUTED)
    sheet.card(582,280)
    sheet.heading(609,"Retain and compare",RED)
    sheet.note(639,"Both proposal changes preserve the original. Resetting the proposal, withdrawing, and BACK have different scope.")
    sheet.note(737,"Same-occurrence loaded fit remains UNKNOWN. Earlier detached Cloth edge +.11, then −.09 after a .20 shift.")
    sheet.save("correction.svg")


def sounding():
    sheet=Sheet("Elected RE-SOUNDING",
                "Human-approved disclosure, optional Lanterning, and owner-local qualified consequence boundary.",863)
    sheet.text(22,91,"Read first · sound only by election",14,MUTED)
    sheet.card(112,277)
    sheet.heading(138,"C Panel and Sounding Cup",TEAL)
    sheet.note(167,"What I furnished. What stands. What would change. Signed direction and reason held.")
    sheet.note(244,"Keep the same outreading available in silence, with Hailing inspected on demand.")
    sheet.note(320,"The Storybooked Bell follows an elected Hailing. Current accessible witness uses the status text.")
    sheet.card(404,208)
    sheet.heading(431,"Exact refusal · consequential Cross",RED)
    sheet.note(461,"Recover the exact authored File and elected same-Pocketing prospect.")
    sheet.note(533,"Qualified next FROM must retain prior standing, origin, Tail and authorization.")
    sheet.card(628,187)
    sheet.heading(656,"Independent Returns",TEAL)
    sheet.note(685,"Gobbs builds the bounded increment. Head A replays the same ordinary encounter.")
    sheet.note(753,"Tail B brings its own retained source. Human may withhold or appoint the next act.")
    sheet.save("sounding.svg")


ordinary()
correction()
sounding()
