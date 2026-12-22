"""Regenerate two signed inspection SVGs for the continuing CR-173 supplement."""
import json
from pathlib import Path
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"earline-head-cr168-platings"))
from generate import Sheet, INK, MUTED, RED, TEAL, YELLOW

data=json.loads((HERE/"evidence.json").read_text())


class Plate(Sheet):
    def __init__(self,title,description,height):
        super().__init__(title,description,height)
        self.elements=[x.replace("CR-168","CR-173") for x in self.elements]

    def point(self,x,y,color):
        self.elements.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4" fill="{color}"/>')

    def chain(self,points,color,dash=False):
        for a,b in zip(points,points[1:]):
            self.line(*a,*b,color,dash)

    def note(self,y,title,detail,color=INK):
        self.text(22,y,title,16,color,650)
        self.paragraph(22,y+25,detail,41)

    def save(self,filename):
        (HERE/filename).write_text("\n".join([*self.elements,"</svg>"])+"\n")


def seam():
    plate=Plate("Held Stitch, two W sweeps","Side section on the fixed +X W axis with separate first stock contacts and U13 constraint.",678)
    plate.text(22,96,"Fixed W axis · side section A · EX-TENTS",14,MUTED)
    o=(295,133)
    plate.line(*o,67,133,TEAL)
    plate.line(*o,295,354,MUTED)
    plate.point(*o,INK)
    plate.text(306,139,"W",13,INK,650)
    plate.text(68,122,"HERE · −Z",14,TEAL)
    plate.text(302,353,"−Y",13,MUTED)
    plate.text(49,373,"Held faces, separate motion trials",13,MUTED)
    plate.line(*o,74,193,RED)
    plate.line(*o,168,314,YELLOW)
    plate.text(78,212,"15.154068° · Seat-back",13,RED)
    plate.text(73,335,"35.059427° · cabinet",13,YELLOW)
    plate.note(412,"U13 remains held",
               "Its locus is 4.102339 from W. Rigidly carrying it at just 5° would move it .357883.",TEAL)
    plate.note(515,"Same endpoint, different occupied paths",
               "The two 90° reference maps close on opposite faces. Their first encounters occur earlier, in different stock.",RED)
    plate.save("w-seam.svg")


def netting():
    plate=Plate("CATCHING THE COB","Plan of four native Bellows sections with a finite straight TIP comparison and an adverse outer edge.",720)
    plate.text(22,96,"Plan A · +X right · +Z down",14,MUTED)
    sections=data["netting"]["sections"][::2]
    project=lambda p:(167+(p[0]-3)*260,145+(p[2]+1.035)*290)
    for index,item in enumerate(sections):
        a,b,*_=item["sourceCorners"]
        plate.line(*project(a),*project(b),MUTED)
        c=project(item["centerA"])
        plate.point(*c,TEAL)
        plate.text(c[0]+8,c[1]+5,f"{index*12}°",13,TEAL)
    plate.chain([project(row["centerA"]) for row in sections],TEAL)
    cut=data["netting"]["analyticFixedRayWall"]
    center=project(cut["center"]["pointA"])
    entrance=project(sections[0]["centerA"])
    plate.line(*entrance,*center,RED,True)
    plate.point(*center,RED)
    plate.text(21,198,"Straight center",13,RED)
    plate.text(21,218,"leaves outer side",13,RED)
    plate.note(342,"Four registered sections · .62 × .62",
               "The Bellows bends 36° at radius .90. Its rails and the independent Civic tube retain their own endpoints.",TEAL)
    plate.note(451,"Finite entrance · adverse next interval",
               "The straight TIP center and four trial corners enter section 0. The straight course misses before the next section.",RED)
    plate.note(558,"Separate flat optical hit",
               "Eye and Light meet the prepared .30 × .20 Net section. The mounted receiver and actual catch remain open.",YELLOW)
    plate.save("netting.svg")


seam()
netting()
