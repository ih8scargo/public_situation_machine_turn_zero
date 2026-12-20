"""Plot the served native readings and the retained ordered Workshop platforms."""
from math import dist
import json
from pathlib import Path
p = Path(__file__).resolve()
d = json.loads(p.with_suffix('.json').read_text())
w = json.loads((p.parents[4]/'docs/architecture/inspectioning/one-working-machine/operating-witness.json').read_text())['assembly']
v = d['variants'][1]
def B(q): return [q[0]+3,q[2]+5.02,.4-q[1]]
def at(a,b,t): return [x+t*(y-x) for x,y in zip(a,b)]
def check(a,b): assert dist(a,b)<1e-9
def cut(g,key,face,axis):
    r=g[key]
    a=g[face]
    t=(a[0][axis]-r['origin'][axis])/r['direction'][axis]
    q=[x+t*y for x,y in zip(r['origin'],r['direction'])]
    inside=all(min(row)<=x<=max(row) for j,(x,row) in enumerate(zip(q,zip(*a))) if j!=axis)
    assert t>0 and not inside
    return q
check(B(d['issuer']['sacral']),v['visit']['sacral'])
for k in ('eye','light'):
    for f in ('front','back'):
        q=cut(d['issuer']['glass'],k,f,2)
        check(B(q),cut(v['visit']['glass'],k,f,1))
        print(k,f,q)
for name,row in d['archive']['through'].items():
    print(name,[(row[f]['parameter'],row[f]['inside']) for f in ('near','far')])
for row in d['variants']:
    assert row['registration']==row['seam']['hailing_reference']
    for a,b in zip(row['issuing_traces'],row['traces']):
        for k in ('from','toward'): check(B(a[k]),b[k])
        check(at(b['from'],b['toward'],b['hit']['parameter']),b['hit']['point'])
pads=w['footings']
start=w['frames'][0]['origin']
assert [r['station'] for r in pads]==[12,24,36,48]
for j,r in enumerate(pads):
    q=r['contact']
    prev=pads[j-1]['contact'] if j%2 else w['frames'][j//2]['origin']
    jump=dist(q,prev)
    assert abs(jump-dist(B(q),B(prev)))<1e-10
    if j<2: assert round(jump,6)==[.999114,.616885][j]
    assert abs(dist(*r['platform'][:2])-.25)<1e-10
    print(r['station'],q,B(q),jump)
ink,green,red,blue,muted='#18364a','#007568','#ae411c','#4355a0','#566875'
s=['<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="956" viewBox="0 0 1280 956">',
   '<rect width="100%" height="100%" fill="#fbfaf4"/>']
def text(x,y,t,c=ink,z=18):
    s.append(f'<text x="{x}" y="{y}" fill="{c}" font-family="DejaVu Sans" font-size="{z}">{t}</text>')
def line(points,c=ink,b=2):
    xy=' '.join(f'{x:.3f},{y:.3f}' for x,y in points)
    s.append(f'<polyline points="{xy}" fill="none" stroke="{c}" stroke-width="{b}"/>')
def dot(x,y,c): s.append(f'<circle cx="{x}" cy="{y}" r="6" fill="{c}"/>')
text(40,50,'XXV    /    THERE–HERE      •      Registered faces and finite passage',ink,30)
text(40,86,'1aaea2ec    /    synthetic local replay      A   TURN 2, opening 1       B   saved TWO, 30° input       AT REST YELLOW',muted)
for y in (112,486,880):line([(40,y),(1240,y)],'#b6c5c2')
for i,(name,rows) in enumerate([('A   /   issuing',v['issuing_traces']),('B   /   receiving',v['traces'])]):
    x=45+620*i
    text(x,153,name+'     •     SEVENTH cuts along J06',ink,21)
    for val in (-1,0,1,2,3):
        xx=x+82+(val+1)*111
        line([(xx,202),(xx,410)],'#d2d9d9')
        text(xx-6,192,str(val),muted)
    for j,r in enumerate(rows):
        y=228+j*51
        u=3*r['hit']['parameter']
        color=green if u>=0 else red
        text(x,y+5,f'{j+1:02}')
        line([(x+193,y),(x+526,y)],blue,4)
        if u<0:line([(x+193+111*u,y),(x+193,y)],red)
        dot(x+193+111*u,y,color)
        text(x+207+111*u,y-10,f'{u:+.5f}',color,16)
    text(x,450,'Blue = selected [0, 3]      Green = through      Rust = behind',muted,16)
text(45,530,'Lily Pads    /    A elevation X,Y   •   B X′,−Z′',ink,21)
for i in range(2):
    pts=[w['frames'][i]['origin']]+[q['contact'] for q in pads[2*i:2*i+2]]
    plan=lambda q:(135+(q[0]-3.5)*342,835-(q[1]-1.1)*125)
    line(list(map(plan,pts)),muted)
    for j,q in enumerate(pts):
        x,y=plan(q)
        if j:
            line([(x-42.75,y),(x+42.75,y)],green,5)
            text(x-18,y-13,'/'+str((2*i+j)*12),green)
        else:dot(x,y,ink)
text(45,860,'Separate starts   •   horizontal 342 px/u   •   vertical 125 px/u',muted,16)
text(665,530,'Paired edges    /    A X,Y    •    equal scale',ink,21)
for j,r in enumerate(d['paired']):
    x=690+j*143
    for points,c in [(r['prior'],'#b6c5c2'),(r['corners'],blue)]:
        line([(x+50+(q[0]-5.5)*45,686-(q[1]-1.63)*45) for q in points+points[:1]],c,3)
    text(x+6,828,f"L {r['left']}   R {r['right']}",blue)
text(665,860,'Grey = initial FOUR    •    blue = preview    •    45 px/u',muted,16)
text(40,924,'B common line    X′ 8.498361    Y′ 4.064114    Z′ +0.77 → −3.23     /     no accepted interval or loaded support',ink,19)
p.with_suffix('.svg').write_text('\n'.join(s+['</svg>','']))
