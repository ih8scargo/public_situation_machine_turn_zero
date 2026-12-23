"""Reciprocal F22 in B. Run from the review checkout with Python 3."""
from math import cos, sin, radians, dist
from pathlib import Path
import json

atlas = Path(__file__).resolve().parents[6]/'docs/architecture/inspectioning/one-working-machine/round-one'
def packet(name):
    return json.loads((atlas/('cr173-'+name+'.json')).read_text())

def B(a):
    x,y,z = a
    return x+3,z+5.02,.4-y

def A(b):
    x,y,z = b
    return x-3,.4-z,y-5.02

def rotate(b,h,angle):
    x,y,z = b
    c,s = cos(radians(angle)),sin(radians(angle))
    return x,h[1]+c*(y-h[1])-s*(z-h[2]),h[2]+s*(y-h[1])+c*(z-h[2])

tab = packet('two-purchases')['table']
q,p = B(tab['bore']),B(tab['pointer'])
lo,hi = tab['faces']
assert packet('loaded-at-rest')['comparisons']['wrist']['mounted_joint'] is None
states = packet('one-handle')['motion']['states']
pivots = []
for key in ('push','pull'):
    state = states[key]['native']['A']
    h,angle = B(state['held']),state['degrees']
    pivots.append(h)
    assert state['axis']==[1,0,0]
    for a in state['approaching']:
        assert dist(A(rotate(rotate(B(a),h,-angle),h,angle)),a)<1e-12
    print(key,dist(q,h))
wrong = dist(q,rotate(rotate(q,pivots[0],9),pivots[1],-9))
assert abs(wrong-.191872371)<1e-9
print('wrong pivot',wrong)

for shift,r,expected in [(0,.05,.27),(0,.12,.20),(.30,.05,-.03)]:
    top,guide = [B((6+shift,y,-2)) for y in (3.20,2.80)]
    assert max(A(guide)[1],A(p)[1])<lo
    for y in (hi,3,lo):
        def at(a,b):
            t = (.4-y-a[2])/(b[2]-a[2])
            assert 0<t<1
            return tuple(x+t*(z-x) for x,z in zip(a,b))
        b = at(top,guide)
        assert dist(b,at(guide,top))<1e-12
        assert abs(tab['radius']-dist(b[:2],q[:2])-r-expected)<1e-12
    print(shift,r,expected,expected-.01)
for reserve,target in [(.01,2.982479697),(0,2.980504944)]:
    t = (tab['radius']-.12-reserve)/dist(q[:2],p[:2])
    y = A(tuple(x+t*(z-x) for x,z in zip(q,p)))[1]
    assert abs(y-target)<1e-9
    print('reserve',reserve,y)
