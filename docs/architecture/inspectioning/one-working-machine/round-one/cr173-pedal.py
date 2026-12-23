"""Verify a redacted native capture, including signed finite incidence and adverse geometry."""
import json
import sys
from math import atan2, degrees, dist, hypot, isclose, radians, sin, cos, sqrt
from pathlib import Path

base = Path(__file__)
d = json.loads(base.with_suffix('.json').read_text())
if len(sys.argv) == 2:
    assert d == json.loads(Path(sys.argv[1]).read_text())

def sub(a,b):
    return [x-y for x,y in zip(a,b,strict=True)]

def dot(a,b):
    return sum(x*y for x,y in zip(a,b,strict=True))

def cross(a,b):
    x,y,z=a
    u,v,w=b
    return [y*w-z*v,z*u-x*w,x*v-y*u]

def unit(v):
    return [x/hypot(*v) for x in v]

def near(a,b):
    assert dist(a,b)<1e-10

def B(p):
    x,y,z=p
    b=[x+3,z+5.02,.4-y]
    near(p,[b[0]-3,.4-b[2],b[1]-5.02])
    return b

before,after=d['before'],d['after']
assert before['charts']==after['signed_corners']
assert d['expected_plane']==after['plane']
assert d['sequence']==[8,9] and (before['preceding'],after['turn'])==(0,1)
assert d['term']==before['draft_revision']==after['draft_revision']
assert d['pointer']['cubicalReservation']['extent']==d['marks']==26
assert d['resolution']==dict(for_here=6,for_over_across=6,through=4,
                           prepared_fraction=None,supported_accommodation=None)
plane=d['expected_plane']
u,v,n=plane['basis']
c=plane['center']
near(c,d['pointing']['point'])
near(n,d['pointing']['axis'])
near(cross(u,v),n)
assert all(isclose(hypot(*x),1) for x in (u,v,n))
corners=plane['corners']
assert corners==before['charts']['A']
for p,q,(i,j) in zip(corners,before['charts']['B'],[(-2,-2),(2,-2),(2,2),(-2,2)],strict=True):
    near(B(p),q)
    near([dot(sub(p,c),e) for e in (u,v,n)],[i,j,0])
print('min Y, center plane constant',min(p[1] for p in corners),dot(c,n))
for field in ('head','tail','road','half'):
    for p,q in zip(d['charts']['A'][field],d['charts']['B'][field],strict=True):
        near(B(p),q)
    if field=='half':
        assert [dist(p,q) for p,q in zip(d['charts']['A'][field],d['charts']['A'][field][1:])]==[.5,.5]
        continue
    p,q=d['charts']['A'][field]
    delta=sub(q,p)
    depth=dot(sub(p,c),n)
    t=-depth/dot(delta,n)
    hit=[x+t*y for x,y in zip(p,delta)]
    margin=min(2-abs(dot(sub(hit,c),axis)) for axis in (u,v))
    near(hit,c)
    assert isclose(t,1) and isclose(margin,2)
    print(field,'depth, t, reverse t, margin, min Y',depth,t,1-t,margin,min(p[1],q[1]))
assert after['reservation']=={k:d['road'][k] for k in after['reservation']}
# Independent Groundward trial, measured in seated right/forward coordinates.
atlas=json.loads(base.with_name('cr173-pointer-collar.json').read_text())
legs=set()
for i,row in enumerate(atlas['gallery']):
    t=radians(45*i)
    e=[sin(t),cos(t)]
    u=[cos(t),-sin(t)]
    l,r=([3*(x+s*y) for x,y in zip(e,u)] for s in (-1,1))
    near([(x+y)/2 for x,y in zip(l,r)],[3*x for x in e])
    near([3*e[0],2+3*e[1],3.02],row['table'][2]['rfh'])
    assert isclose(dist(l,r),6) and isclose(abs(l[0]*r[1]-l[1]*r[0])/2,9)
    for x,y in (l,r):
        assert isclose(hypot(x,y),3*sqrt(2))
        legs.add((round(x,9),round(y,9)))
assert len(legs)==8
C=atlas['C']['A']
S=[x+.11*y+.20*z for x,y,z in zip(C,*atlas['basis'][1:])]
P=json.loads(base.with_name('cr173-loaded-at-rest.json').read_text())['comparisons']['FIVE']['A'][0]
cs,sp=sub(S,C),sub(P,S)
def pitch(a):
    return degrees(atan2(a[1],hypot(a[0],a[2])))
print('CS SP CP, line miss, turn, pitch delta',dist(C,S),dist(S,P),dist(C,P),
      hypot(*cross(unit(cs),sub(P,C))),degrees(atan2(hypot(*cross(cs,sp)),dot(cs,sp))),pitch(cs)-pitch(sp))
print('receiver gap to FIVE',dist(c,P))
