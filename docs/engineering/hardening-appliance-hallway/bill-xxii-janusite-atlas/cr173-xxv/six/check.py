"""Run with Python 3 from any directory. Detached B-first tests only."""
import json
from math import dist
from pathlib import Path

here = Path(__file__).resolve().parent
source = json.loads((here.parent/'two-purchases/evidence.json').read_text())['finite']
table = source['table']
p, q = source['pointer_B'], table['bore_B']
radius = table['bore_radius']

def A(b):
    x, y, z = b
    return [x-3, .4-z, y-5.02]

def B(a):
    x, y, z = a
    return [x+3, z+5.02, .4-y]

assert dist(A(p), source['pointer_A']) < 1e-12
assert dist(A(q), table['bore_A']) < 1e-12

def cut(start, end, level, footprint):
    t = (.4-level-start[2])/(end[2]-start[2])
    assert -1e-12 <= t <= 1+1e-12
    b = [x+t*(y-x) for x,y in zip(start,end)]
    assert dist(B(A(b)), b) < 1e-12
    rho = dist(b[:2], q[:2])
    assert rho+footprint < table['outer_radius']
    return dict(t=t, B=b, A=A(b), margin=radius-rho-footprint)

def trial(footprint, shift, direct, expected):
    start = [q[0]+shift,q[1],q[2]]
    end = p if direct else [start[0], start[1], start[2]+.08]
    levels = table['levels']
    cuts = [cut(start,end,h,footprint) for h in reversed(levels)]
    inverse = [cut(end,start,h,footprint) for h in levels]
    for c,d in zip(cuts,reversed(inverse)):
        assert dist(c['A'], d['A']) < 1e-12 and abs(c['t']+d['t']-1)<1e-12
    assert abs(min(c['margin'] for c in cuts)-expected)<1e-9
    return dict(path_B=[start,end],radius=footprint,reverse=cuts,inverse=inverse)

cases = dict(oblique12=trial(.12,0,True,-.002557001),
             direct05=trial(.05,0,True,.067442999),
             normal12=trial(.12,0,False,.20),
             normal05=trial(.05,0,False,.27),
             shifted05=trial(.05,.30,False,-.03))
t = (radius-.12)/dist(q[:2],p[:2])
contact = cut(q,p,.4-(q[2]+t*(p[2]-q[2])),.12)
assert abs(contact['margin'])<1e-12 and 2.98<contact['A'][1]<3

# Synthetic held occurrence. Each adjustment records its prior FROM in hundredths.
marks = ((0,10),(10,5),(5,0))
identity = ('owner-B','ROOMING/01','file','folder',3,0,'tail-B')
def challenge(owner=identity, history=marks, term=7, duplicate=False,
              review=False, renew=False, cross=False):
    if owner != identity: return 'wrong occurrence'
    if history != marks: return 'broken adjustment chain'
    if review: return 'read only'
    if not renew: return 'no election'
    if term != 7: return 'stale TERM'
    if duplicate: return 'duplicate receipt'
    if not cross: return 'missing signed Cross'
    return 'loaded Detent unproved'

checks = {}
for args, expected in [
    ({},'no election'),(dict(review=True,term=6),'read only'),
    (dict(review=True,history=marks[::2]),'broken adjustment chain'),
    (dict(review=True,history=marks[::-1]),'broken adjustment chain'),
    (dict(renew=True,owner=('owner-A',)+identity[1:]),'wrong occurrence'),
    (dict(renew=True,term=6),'stale TERM'),
    (dict(renew=True,duplicate=True),'duplicate receipt'),
    (dict(renew=True),'missing signed Cross'),
    (dict(renew=True,cross=True),'loaded Detent unproved')]:
    assert challenge(**args) == expected
    checks[str(args)] = expected
print(json.dumps(dict(cases=cases,contact=contact,synthetic=checks),indent=2))
