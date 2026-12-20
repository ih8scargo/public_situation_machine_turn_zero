"""Draw the retained native samples. ZERO dimensions from co-building engineering report."""
import json
from pathlib import Path
from math import dist, cos, sin, pi

p = Path(__file__)
d = json.loads(p.with_suffix('.json').read_text())
a, b = d['turns']
for key in ['authoredHead', 'roadRegistration', 'sourceInterval']:
    assert a['section'][key] == b['section'][key]
assert a['toes'] == b['toes'] and a['material'] != b['material']
assert b['pin'] == b['anchored']['inheritedProjectioning'] != b['anchored']['return']
assert len(d['reads']) == 40 and d['inverse'] < 1e-10
ink, blue, red, grey = '#102f42', '#007673', '#bb461c', '#697b87'
out = ['<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="900" viewBox="0 0 1080 900">',
       '<title>Bill XXV • ZERO, Wall and paired preview</title><rect width="1080" height="900" fill="#faf9f4"/>']
def label(x, y, s, n=17, c=ink):
    out.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans" font-size="{n}" fill="{c}">{s}</text>')
def line(points, color=grey, width=2, dash='none'):
    data = ' '.join(f'{x:.3f},{y:.3f}' for x,y in points)
    out.append(f'<polyline points="{data}" fill="none" stroke="{color}" stroke-width="{width}" stroke-dasharray="{dash}"/>')
def dot(q, color):
    out.append(f'<circle cx="{q[0]:.3f}" cy="{q[1]:.3f}" r="5" fill="{color}"/>')

label(40,42,'JANUSITE    /    BILL GREEN XXV                                      20 DEC 2026    •    fe2348ca    /    PRETEND',16,blue)
label(40,91,'One Wall   /   signed returns',36)
for y in (115,485,824):
    line([(40,y),(1040,y)],ink,1)
label(40,147,'01    A plan    +X →   +Z ↑',20)
stock = d['stock']
zero = d['charts']['A']['tenth']['zero']
post = stock['post'][0]
assert dist(post,zero) == 1
def plan(q):
    return 207+47*(q[0]-4.5),315-47*(q[2]+2.5)
line(list(map(plan,stock['ringsA'][0])),grey,2,'6 5')
for r in (.58,.45):
    line([plan([3+r*cos(i*pi/8),0,-2+r*sin(i*pi/8)]) for i in range(17)],blue)
for q,name,c in [(zero,'ZERO',blue),(post,'axle',ink),(stock['base'],'SIX',grey),
                 (a['toes'][0],'Toe',red),(b['pin'],'H',red)]:
    x,y = plan(q)
    dot((x,y),c)
    label(x+(33 if name=='ZERO' else 10),y+(20 if name=='Toe' else -7),name,14,c)
label(388,147,'02    Card SIX    /    display units',20)
for i,side in enumerate('AB'):
    ch = d['charts'][side]['wall']
    assert ch['contact']['inside'] and not ch['outside']['inside']
    for u,v in zip(d['charts']['A']['wall']['face'],ch['face']):
        x,y,z = u
        assert dist(v,u if i==0 else [x+3,z+5.02,.4-y]) < 1e-10
    m,n = d['motors'][i::2]
    assert m['rows'][0]['wall'] == m['rows'][2]['wall'] != m['rows'][1]['wall']
    assert [r['wall'] for r in m['rows']] == [r['wall'] for r in n['rows']]
    cx = 540+330*i
    label(cx-136,194,side+'    '+('HERE' if not i else 'ACROSS'),18,blue)
    for row,color in zip(m['rows'],[grey,red]):
        pts = [(cx+.87*(x-300),305+.87*(y-320)) for x,y in row['wall']]
        line(pts,color,3)
        dot(pts[0],color)
    label(cx-136,401,'25°  →  40°  →  25°',18)
    label(cx-136,435,'●  first path point',15,grey)
label(40,516,'03    Paired edges    /    A (+Z up, +Y right)     •     B (+Y up, −Z right)',20)
for i,e in enumerate(d['edges'][:5]):
    f = d['edges'][i+5]
    assert e['side']=='A' and f['side']=='B' and max(e['residual'],f['residual'])<1e-10
    for (x,y,z),v in zip(e['points'],f['points']):
        assert dist([x+3,z+5.02,.4-y],v)<1e-10
    cx = 137+200*i
    label(cx-70,558,'L %+.0f°    R %+.0f°'%tuple(e['fold']),16)
    for sample in (d['edges'][0],e):
        q = [(cx+31*(y-1.63),665-31*(z+1)) for x,y,z in sample['points']]
        line(q+[q[0]],grey,1,'4 4' if sample!=e else 'none')
    line([q[0],q[3]],blue,4)
    line([q[1],q[2]],red,4)
    label(cx-72,789,'grip X   %.1f / %.1f'%(e['grips'][0][0],e['grips'][1][0]),15)
label(40,853,'Head a   /   retained Toe (3, 2.861, −3.194)     •     filed return (3, 2.4, −3) above axle',17)
label(40,882,'H   /   computational terminal only      •      Bar seam +X      •      No mounted flap or acquired Tail',16,grey)
p.with_suffix('.svg').write_text('\n'.join(out+['</svg>','']))
