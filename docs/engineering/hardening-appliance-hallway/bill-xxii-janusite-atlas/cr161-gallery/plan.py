"""Render the surveyed plan and signed 180° body comparison from the native witness."""
import json
import sys
from html import escape
from pathlib import Path

data = json.loads(Path(sys.argv[1]).read_text())
items = ['<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="720" viewBox="0 0 1200 720" role="img" aria-labelledby="title detail">',
         '<title id="title">CR-161 surveyed Gallery and two seated body templates</title>',
         '<desc id="detail">Eight measured door rays and plan jambs, selected opposed comparison, and two body projections. Opposed placement is a numerical comparison.</desc>',
         '<rect width="1200" height="720" fill="#f7f5ef"/>']
ink, muted, rule = "#192e38", "#445b61", "#cad4cf"
a_color, b_color = "#124f6d", "#a24624"

def text(x, y, value, size=14, color=ink, weight=400):
    items.append(f'<text x="{x}" y="{y}" fill="{color}" font-family="system-ui,sans-serif" font-size="{size}" font-weight="{weight}">{escape(value)}</text>')

def line(p, q, color=rule, width=1, dash=""):
    x1,y1=p
    x2,y2=q
    attrs = f' stroke-dasharray="{dash}"' if dash else ""
    items.append(f'<line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}" stroke="{color}" stroke-width="{width}" stroke-linecap="round"{attrs}/>')

def dot(p, color, radius=4):
    items.append(f'<circle cx="{p[0]:.2f}" cy="{p[1]:.2f}" r="{radius}" fill="{color}"/>')

def grid(x, y, top, x_vals, y_vals, x_label, y_label):
    for item in x_vals:
        p = x(item)
        line((p,top),(p,top+222))
        text(p-9,top+242,str(item),11,muted)
    for item in y_vals:
        q = y(item)
        line((x(min(x_vals)),q),(x(max(x_vals)),q))
        text(x(min(x_vals))-27,q+4,str(item),11,muted)
    text(x(max(x_vals))+8,top+242,x_label,11,muted)
    text(x(min(x_vals))-20,top-7,y_label,11,muted)

text(42,44,"CR-161  |  Surveyed Gallery and seated body geometry",29,ink,700)
text(42,70,"EX-TENTS in native chart A. Signed chart B and all ordered sections are in the companion evidence.",14,muted)
text(50,110,"Gallery plan  ·  X / Z",21,ink,700)
text(652,110,"Seated comparison  ·  X / Y",21,ink,700)
text(652,404,"Seated comparison  ·  Z / Y",21,ink,700)
origin = data["reference"]["gallery_eye_a"]
xp,zp = lambda x: 105+50*(x+2), lambda z: 138+50*(2-z)
plan = lambda p:(xp(p[0]),zp(p[2]))
for x in range(-2,9):
    line((xp(x),130),(xp(x),638))
    text(xp(x)-5,656,str(x),11,muted)
for z in range(-8,3):
    line((xp(-2), zp(z)), (xp(8), zp(z)))
    text(80,zp(z)+4,str(z),11,muted)
text(620-11,656,"+X",12,muted)
text(82,122,"+Z",12,muted)
for door in data["gallery"]["doors"]:
    begin,end = door["full"]["a"]
    lead = door["first"]["a"][1]
    jamb0,jamb1,*_ = door["perimeter_a"]
    table_center = door["table_a"]
    line(plan(begin),plan(end),"#607977",1.55)
    line(plan(jamb0),plan(jamb1),a_color,4)
    dot(plan(lead),"#73928c",3)
    dot(plan(end),a_color,4.5)
    dot(plan(table_center),"#c39b5b",3)
    px,pz=plan(end)
    text(px+11,pz-8,door["id"].split("/")[-1],14,a_color,700)
first=data["gallery"]["doors"][0]
line(plan(origin),plan(first["opposed_threshold_a"]),b_color,2.2,"6 5")
dot(plan(first["opposed_threshold_a"]),b_color,5)
dot(plan(origin),ink,7)
text(plan(origin)[0]+11,plan(origin)[1]+7,"seated Eye",13,ink,700)
text(51,700,"Blue jambs · measured; gold dots · prepared Table pivots; dashed rust · /01 opposed trial.",13,muted)
line((633,108),(633,673))
for j, dimension in enumerate((0,2)):
    top=132+294*j
    if dimension==0:
        x=lambda a: 701+85*(a-1)
        xvals=range(1,7)
    else:
        x=lambda a: 701+71*(a+6)
        xvals=range(-6,1)
    y=lambda a:top+220-47*a
    project=lambda p:(x(p[dimension]),y(p[1]))
    grid(x,y,top,xvals,range(0,5),"+X" if dimension==0 else "+Z","+Y")
    for name,body in data["body"].items():
        p=body["landmarks_a"]
        color=a_color if name.startswith("A ") else b_color
        dash="" if name.startswith("A ") else "5 4"
        for first,last in (("zero","seat"),("l","s"),("s","r"),("seat","eye"),("seat","screen")):
            width=2.7 if first in ("l","s") else 1.5
            line(project(p[first]),project(p[last]),color,width,dash)
        for l in ("l","s","r","seat","eye","screen"):
            dot(project(p[l]),color,3.7)
        edge0,edge1,*_=body["ninth_near_a"]
        line(project(edge0),project(edge1),color,3,dash)
    text(1040,top+14,"A template",12,a_color,650)
    text(1040,top+34,"Opposed trial",12,b_color,650)
items.append("</svg>")
print("\n".join(items))
