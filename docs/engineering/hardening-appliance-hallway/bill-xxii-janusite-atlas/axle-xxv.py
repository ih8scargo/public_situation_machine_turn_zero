"""Reconstruct the prepared recurrence. No saved Pocketing or TURN is issued."""
from pathlib import Path
from math import dist, sqrt
import json, re

out = Path(__file__).resolve().with_suffix('.svg')
root = out.parents[4]
lib = root / 'lib/public_situation_machine_turn_zero'
def read(path):
    return json.loads((root/path).read_text())

base = 'docs/architecture/inspectioning/'
rest = read(base+'gobs-bill-fourteen-seat/witness.json')['rest']
w = read(base+'one-working-machine/operating-witness.json')
chart = read('priv/grounding/twentieth/lawful-relationings.json')['chart']
def sub(p,q):
    return [x-y for x,y in zip(p,q)]
def dot(p,q):
    return sum(x*y for x,y in zip(p,q))
def b(p):
    d = sub(p,chart['native'])
    return [t+dot(d,col) for t,col in zip(chart['table'],zip(*chart['basis']))]
def inverse(q):
    return [t+dot(sub(q,chart['table']),axis) for t,axis in zip(chart['native'],chart['basis'])]

assert rest['mountedSupport'] is None and rest['mountedBinding'] is None
assert rest['seat']['A'] == w['datum']['seat']
tripod = [rest['sacrum'],rest['hips']['left'],rest['hips']['right']]
for row in tripod+[rest['seat']]:
    assert dist(b(row['A']),row['B']) < 1e-12
for owner in 'AB':
    s,l,r = [row[owner] for row in tripod]
    u,v = sub(l,s),sub(r,s)
    print(owner,'tripod area',sqrt(dot(u,u)*dot(v,v)-dot(u,v)**2)/2)
print('sacral record separation',dist(rest['sacrum']['A'],w['datum']['sacral']))
fixture = (lib/'workshop/rail_recovery.ex').read_text()
def center(name):
    return json.loads(re.search(r'\{"'+name+r'", (\[[^]]+\])',fixture)[1])
x,y = [sub(center(n),center('Square-Axle')) for n in ('XT-left-elbow','YT-below-XT')]
assert x[0] == y[0] < 0 and abs(sub(y,x)[1]+.7)<1e-12
coil = w['assembly']['coil']
foot = w['datum']['axleFoot']
assert foot == [3,0,-3] and w['datum']['seat']==[3,1,-3]
pitch = sub(coil[0],coil[96])
def station(i):
    level,k = divmod(i,8)
    return [a+level*d for a,d in zip(coil[96-12*k],pitch)]
points = [station(i) for i in range(17)]
for i,p in enumerate(points):
    assert dist(inverse(b(p)),p)<1e-12
    assert abs(p[1]+1-i/8)<1e-12
    assert abs(dist([p[0],p[2]],[foot[0],foot[2]])-1.5)<1e-12
    if i:
        previous = points[i-1]
        dx,_,dz = sub(previous,foot)
        assert dist(p,[3+(dx+dz)/sqrt(2),previous[1]+.125,-3+(dz-dx)/sqrt(2)]) < 1e-12
        dx,_,dz = sub(p,foot)
        assert dist(previous,[3+(dx-dz)/sqrt(2),p[1]-.125,-3+(dz+dx)/sqrt(2)]) < 1e-12
assert dist(points[0],points[8]) > .99
rail = read(base+'machine-atlas/third/rail-source.json')['samples']
assert len(rail)==169
print('archived 40..168',rail[-1]['distance']-rail[40]['distance'])
for i,p in enumerate(points):
    print(i,96-12*(i%8),i//8,*[round(t,6) for t in p+b(p)])

arch = lib/'architecture'
for module,token in [('operative_stringing','"extent" => 1.5'),
                     ('computatorium','footing_turn: 0.125'),
                     ('furnishing_surface','[0, arc["developed"] * fraction]'),
                     ('at_rest_finite_registration','road["developed"] - (b - a)')]:
    assert token in (arch/(module+'.ex')).read_text()
svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1060 730"><rect width="1060" height="730" fill="#112334"/><g font-family="sans-serif" fill="#eff6fb">']
def label(x,y,t,n=16,c='#eff6fb'):
    svg.append(f'<text x="{x}" y="{y}" fill="{c}" font-size="{n}">{t}</text>')
def line(x,y,u,v,c='#527185'):
    svg.append(f'<path d="M{x} {y} L{u} {v}" stroke="{c}" stroke-width="2"/>')
def mark(x,y,c):
    svg.append(f'<circle cx="{x}" cy="{y}" r="5" fill="{c}"/>')
gold,cyan='#ffc675','#6be1cf'
label(40,46,'XXV    /    ONE axle     •     signed prepared stations',28)
label(40,80,'A plan    +X right, +Z down',18,cyan)
label(422,80,'A elevation    +Y up',18,cyan)
label(780,80,'Historical fixture    X,Y',18,gold)
for cx,cy in [(200,256),(570,256)]:
    line(cx-148,cy,cx+148,cy)
    line(cx,cy-148,cx,cy+148,gold)
mark(200,256,gold)
svg.append('<circle cx="200" cy="256" r="123" stroke="#527185" fill="none"/>')
for i,(px,py,pz) in enumerate(points):
    dx,dz = px-3,pz+3
    if i<8:
        mark(200+82*dx,256+82*dz,cyan)
        label(193+99*dx,261+99*dz,str(i))
    mark(570+82*dx,256-82*py,cyan)
    label(578+82*dx,260-82*py,str(i),12)
line(938,124,938,365,gold)
line(803,165,1002,165)
for name,p in [('XT',x),('YT',y)]:
    mark(938+p[0]*120,165-p[1]*120,gold)
    label(862,170-p[1]*120,name)
label(785,332,'Both at X = −0.75')
label(785,357,'ΔY = −0.70   •   ΔX = 0')
label(40,449,'0 / 8 / 16 share a plan point',17)
label(422,449,'Three heights    −1, 0, +1 u',17)
label(780,449,'Right offset unresolved',17,gold)
line(40,474,1020,474)
label(40,512,'XT left     •     YT TO XT straight central return     •     YT right',21,gold)
label(40,552,'YT TOWARD XT depends on the elected occurrence. The circle shows the prepared coil in plan.')
label(40,584,'The straight gold axis is seen end-on in plan. The fixture uses its own origin and scale.')
label(40,628,'Stringing    1.5 per new Pocketing                 Chaining    D / 8 reserved, 7D / 8 remaining',18,cyan)
label(40,681,'Source geometry only    /    no mounted support, physical issue or executive TURN')
out.write_text('\n'.join(svg+['</g></svg>'])+'\n')
