"""Rebuild XXV plate from the separate Workshop, TURN and comparison records."""
from pathlib import Path
from math import dist
import json
p=Path(__file__).resolve()
d=json.loads(p.with_suffix('.json').read_text())
h=d['history']
road=d['roads'][1]
c=road['cages']
def B(q): return [q[0]+3,q[2]+5.02,.4-q[1]]
def A(q): return [q[0]-3,.4-q[2],q[1]-5.02]
def check(x,y): assert dist(x,y)<1e-9
def midpoint(a,b): return [(x+y)/2 for x,y in zip(a,b)]
def delta(a,b): return [x-y for x,y in zip(a,b)]
for k in ('xtToXt','xtTowardYt','ytTowardYt','ytToXt'):
    for x,y in zip(d['directions']['A'][k],d['directions']['B'][k]):
        check(B(x),y)
        check(A(y),x)
for face in 'AB':
    f=d['link']['charts'][face]
    check(f['terminal'],f['head'])
    check(f['head'],d['local'][face]['purchase_from'])
    assert f['return_residual']<1e-9
    hist=d['archived']['projectioning_reference'][face]
    assert len(hist['curvature']['positions'])==25 and len(hist['curvature']['intervals'])==24
    assert hist['correspondence'] is None
assert [r['amount'] for r in d['archived']['purchases']]==[.01,.01]
assert len(c)==25 and len(d['control27']['adjacency'])==26
gaps={}
for j,row in enumerate(c):
    assert row['interval']==[j/25,(j+1)/25]
    assert row['native']==row['projection'] and road['weight']==1
    n=row['native']
    for label,toe in [('from','leadingToe'),('toward','trailingToe')]:
        a=n[label]
        check(n[toe],[x+.5*z for x,z in zip(a['origin'],a['basis'][2])])
        check(A(B(n[toe])),n[toe])
    if j:
        prev=c[j-1]['native']
        check(prev['toward']['origin'],n['from']['origin'])
        gap=dist(prev['trailingToe'],n['leadingToe'])
        if gap>1e-9:gaps[j]=gap
assert list(gaps)==[5,6,10,15,16,20,21]
print(gaps)
for t in h['letters']:
    for toe in t['toes']:
        vertices=toe['solid']['vertices']
        check(midpoint(vertices[0],vertices[-1]),toe['point'])
        for a in zip(*vertices): assert abs(max(a)-min(a)-.04)<1e-10
ink,green,rust,blue,dim='#17374a','#006d64','#ac411c','#4058a6','#536776'
s=['<svg xmlns="http://www.w3.org/2000/svg" width="1360" height="1040" viewBox="0 0 1360 1040">',
   '<rect width="1360" height="1040" fill="#faf9f3"/>']
def label(x,y,t,col=ink,size=18):
    s.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans" font-size="{size}" fill="{col}">{t}</text>')
def line(ps,col=ink,w=2):
    pts=' '.join(f'{x:.3f},{y:.3f}' for x,y in ps)
    s.append(f'<polyline points="{pts}" fill="none" stroke="{col}" stroke-width="{w}"/>')
def dot(pt,col,r=5):
    s.append(f'<circle cx="{pt[0]}" cy="{pt[1]}" r="{r}" fill="{col}"/>')
label(42,50,'XXV    /    SIX GETTING STITCHED     •     Where the next purchase begins',ink,30)
label(43,85,'R28     /     9fb2c917     •     A TURN 2 holds opening 1     •     B prepared TWO     •     independent frames',dim)
for y in [108,250,607,796,971]:line([(42,y),(1318,y)],'#c6d1d0')
label(42,143,'01   COB offices   /   directed order only',ink,21)
for i,(name,ref) in enumerate([('Wall · FOUR','RAIL   (0, 0, +.5)'),('THROUGH PITON','profile held'),('TOWARD FIVE','surface held'),('SIX • return','room:six-arc'),('Next TWO–THREE','SEAM • WHERE')]):
    x=45+i*262
    label(x,185,name,green,20)
    label(x,218,ref,dim)
    if i<4:label(x+214,185,'→',ink,23)
label(42,289,'02   Shared YT   /   ROOM   •   X,Z',ink,21)
label(497,289,'03   Filed Road   /   X,Z   •   B X′,Y′',ink,21)
label(950,289,'04   Joint 15 → 16   /   Z,Y',ink,21)
plan=lambda q:(88+(q[0]-3)*64,527-(q[2]+.65)*54)
line([plan(q) for q in h['source']['points']],blue,3)
for j,t in enumerate(h['letters']):
    u,v=[plan(x['point']) for x in t['toes']]
    line([u,v],dim,3)
    dot(u,green)
    dot(v,rust)
    label(u[0]+13,u[1]-9,t['letter'])
dot(plan(h['inheritance']['two_cursor']),blue)
label(44,321,'cursor',blue,16)
label(44,568,'Leading',green);label(148,568,'Trailing',rust);label(252,568,'COB line',blue)
label(44,591,'X 64, Z 54 px/u   •   centers enlarged',dim,15)
plot=lambda q:(548+107*(q[0]-3),532-107*(q[2]+3))
line(list(map(plot,road['path'])),blue,4)
for j,x in enumerate(c):
    a=x['native']
    dot(plot(a['from']['origin']),ink,3)
    if j in gaps:
        z=plot(a['from']['origin'])
        dot(z,rust)
for q,name in [(road['path'][0],'HERE'),(road['path'][-1],'H')]:
    x,y=plot(q);dot((x,y),green,7);label(x+12,y+6,name,green)
label(495,568,'Rust • separated Toe pairs',rust)
label(495,591,'107 px/u   •   H = terminal and next Head',dim,15)
o=c[14]['native']['toward']['origin']
section=lambda q:(1060+(q[2]-o[2])*411,536-(q[1]-o[1])*411)
for q,col,name in [(c[14]['native']['trailingToe'],rust,'15 T'),(c[15]['native']['leadingToe'],green,'16 L')]:
    line([section(o),section(q)],col,3)
    x,y=section(q);dot((x,y),col);label(x+11,y,name,col)
dot(section(o),ink)
label(952,568,'Same center   •   Δ .204832 u')
label(952,591,'411 px/u   •   Toe = center + ½ normal',dim,15)
label(42,644,'05   Projectioning Sheet   /   25 source intervals in authored order   •   no spatial grid assigned',ink,21)
for j in range(26):
    x=54+50*j
    col=rust if j in gaps else dim
    line([(x,668),(x,714)],col,3 if j in gaps else 1)
    label(x-7,740,str(j),col,15)
    if j<25:label(x+16,700,c[j]['letter'],ink,23)
label(44,777,'26 boundaries    /    normalized .04 each    /    developed .143684503 u here    /    seven nonzero Toe gaps',dim)
label(42,833,'06   Recorded reference   /   personal   •   /01 pocketing /02 [0,0]   •   card-pretend/9 → /12',ink,21)
label(45,875,'H    A  (+5.498361, +1.630000, −.955886)      B  (+8.498361, +4.064114, −1.230000)',green,21)
label(45,916,'Returning String → aperture → recorded Landinging required → next floor XT TO XT → XT TOWARD YT cursor')
label(45,949,'R28 aperture center (3, 3, 0)   •   radius .4    /    No new floor, length, receipt or debit',rust)
label(45,1011,'BILL GREEN XXV     /     AT REST YELLOW      •      source addresses and inverse controls in toes-xxv.json and toes-xxv.py',dim,17)
p.with_suffix('.svg').write_text('\n'.join(s+['</svg>','']))
