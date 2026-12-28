"""Detached Station 25 controls. Run at repository root with the held Git object."""
import json
from subprocess import check_output
from math import dist, isclose
cut = '5de660e9ad4ef1d08a5252a492d86f964ed3b133'
def source(path):
    return json.loads(check_output(['git','show',cut+':'+path]))
atlas='docs/architecture/inspectioning/machine-atlas/'
w=source(atlas+'source-world.json')
body=source(atlas+'third/human/body-witness.json')
here=source('priv/grounding/twentieth/twentieth-c-relationings.json')['here']
eye=w['eye']
L=body['landmarks']
def sub(a,b): return [x-y for x,y in zip(a,b)]
def step(a,d,t): return [x+t*y for x,y in zip(a,d)]
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def clip(a,d,box,end=float('inf')):
    lo,hi=0,end
    for x,v,l,h in zip(a,d,*box):
        if not v:
            if not l<=x<=h: return
        else:
            p,q=sorted(((l-x)/v,(h-x)/v))
            lo,hi=max(lo,p),min(hi,q)
    if lo<=hi+1e-12: return lo,hi
def reciprocal(p): return [6-p[0],p[1],-6-p[2]]
for k,p in L.items():
    assert dist(reciprocal(p),body['reciprocalLandmarks'][k])<1e-10,k
head=step(eye,[0,1,-1],1.75-eye[1])
assert dist(head,[3,1.75,-3.12])<1e-12
assert sub(L['head'],eye)[1]<0
for a in (eye,head,L['head']):
    for rise in (1,0,-1):
        v=[0,rise,1]
        hits={k:clip(a,v,b['bounds']) for k,b in w['stock'].items()}
        print(a,rise,'ground',-a[1]/rise if rise else None,{k:t for k,t in hits.items() if t})
        if rise==-1:
            g=step(a,v,a[1])
            assert -6<=g[2]<=0 and dist(step(g,v,-a[1]),a)<1e-12
n=here['basis'][2]
def side(p): return dot(n,sub(p,here['center']))
upper=-side(eye)/n[2]
for key in ('Lknee','Rknee'):
    k=L[key]
    t=(1.04-eye[1])/(k[1]-eye[1])
    lower=(.35-t*(k[2]-eye[2]))/(1-t)
    print(key,lower,upper,upper-lower)
    for b in (lower-1e-5,lower,.650,upper,upper+1e-5):
        a=step(eye,[0,0,1],b)
        d=sub(k,a)
        u=-side(a)/dot(n,d)
        p=step(a,d,u)
        local=[dot(sub(p,here['center']),v) for v in here['basis']]
        back=here['center']
        for v,s in zip(here['basis'],local): back=step(back,v,s)
        assert dist(back,p)<1e-10 and dist(step(p,d,-u),a)<1e-10
        hits=[name for name,obj in w['stock'].items() if clip(a,d,obj['bounds'],1)]
        print(b,u,local,hits)
        assert ('cb:seat' in hits)==(b<=lower)
        assert (0<u<1 and abs(u)>1e-10)==(b<upper)
        if b==.650:
            assert not hits and max(map(abs,local))<.5
            # Distance to a closed segment is convex along a line.
            for name,f,g,r in body['segments']:
                axis=sub(L[g],L[f])
                def gap(s):
                    q=step(a,d,s)
                    v=max(0,min(1,dot(sub(q,L[f]),axis)/dot(axis,axis)))
                    return dist(q,step(L[f],axis,v))-r
                l,h=0,1
                for _ in range(90):
                    m=(2*l+h)/3
                    z=(l+2*h)/3
                    if gap(m)<gap(z): h=z
                    else: l=m
                if gap(l)<0:
                    h=l
                    l=0
                    for _ in range(60):
                        m=(l+h)/2
                        if gap(m)>0: l=m
                        else: h=m
                    print('capsule trial',name,h)
# One fixed synthetic Purchase, translated quarter-turn and exact inverse.
def pose(p): return [p[2]+6,p[1]+.02,1-p[0]]
def undo(p): return [1-p[2],p[1]-.02,p[0]-6]
for p in (eye,head,*L.values()):
    assert dist(p,undo(pose(p)))<1e-12
assert dist(sub(pose(head),pose(eye)),[-.12,.12,0])<1e-12
glass=w['stock']['cb:glass']['bounds']
assert clip(head,[0,0,1],glass) and not clip(eye,[0,0,1],glass)
assert not clip(step(head,[0,-1,0],1e-6),[0,0,1],glass)
assert not clip(head,[0,0,1],glass,2.085)
assert clip(head,[0,0,1],glass,2.086)
for mm in (1170,1240,1255,1260,1265,1280,1320):
    assert mm-1170+1320-mm==150
