"""Run from native 161fc1ba, with the XXV Second Witness Git object available."""
import json, subprocess
import numpy as np
from numpy.linalg import norm
from pathlib import Path
def read(path):
    return json.loads(Path(path+'.json').read_text())
def same(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
A=np.array
old=json.loads(subprocess.check_output(['git','show','31801b00e2541320d36f0da3fda59480fb7d1d6a:docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/second-xxv.json']))
law=read('priv/grounding/twentieth/lawful-relationings')
c=read('priv/grounding/eighteenth/civic-registration')
ct=read('priv/grounding/twentieth/twentieth-c-relationings')
world=read('docs/architecture/inspectioning/machine-atlas/source-world')
S=A(read('priv/grounding/twentieth/continuing-relationings')['wedging']['eye'])
W=A(c['cross']['point'])
P=A(law['pivot'])
G=A(world['fixed']['post'][0])
square=A(law['squares'][0]['boundary'][:4])
same(square.mean(0),G)
X=W-W[1]*(P-W)/(P[1]-W[1])
same(X,old['ground']['WP']['point'])
for name,face in [('worldSix',world['six']),('groundedHere',square)]:
    f=A(face)[:,[0,2]]
    margin=np.minimum(X[[0,2]]-f.min(0),f.max(0)-X[[0,2]]).min()
    same(margin,old['ground']['WP']['margins'][name])
    print(name,margin)
# Parametric sensitivity only. No moving source or new Motor state.
v=W-S
for door in c['wedgings']:
    q=A(door['opening'][:4]).mean(0)
    u=S-q
    roots=np.roots([v@v,2*v@u,u@u-36])
    assert norm(u)<6
    t=max(roots)
    same(norm(S+t*v-q),6)
    same(t<1,norm(W-q)>6)
    print(door['id'],norm(u),norm(W-q),t)
paths=ct['paths']['c-seam-quarter']
m,t=[A(p) for p in paths[:2]]
same(m[-1],P)
same(t[0],W)
same(m[0],W)
def angle(a,b):
    return np.degrees(np.arctan2(np.cross(a,b)[0],a@b))
def tangent(q):
    # All samples determine circle by least squares, in the YZ section.
    d=q[:,1:]
    y,z,k=np.linalg.lstsq(np.c_[2*d,np.ones(len(q))],(d*d).sum(1),rcond=None)[0]
    radius=np.sqrt(k+y*y+z*z)
    same(norm(d-[y,z],axis=1),radius)
    r=d[0]-[y,z]
    v=A([0,-r[1],r[0]])
    print('radius, lowest sample, full circle lower bound',radius,d[:,0].min(),y-radius)
    return v*np.sign(v@(q[1]-q[0]))
chord=angle(W-t[1],m[1]-W)
bend=angle(-tangent(t),tangent(m))
same([chord,bend],[old['bends']['secantChange'],old['bends']['tangentChange']])
print('chord and tangent',chord,bend)
tube=A(c['card']['paths'][0])
assert len(tube)==35
same(tube[-1]-np.cumsum(np.diff(tube,axis=0)[::-1],axis=0),tube[-2::-1])
print('tube length and bounds',norm(np.diff(tube,axis=0),axis=1).sum(),tube.min(0),tube.max(0))
for frame in ct['bellows']:
    def incidence(name):
        a,b,_,d=A(frame[name][:4])
        u,r,k=np.linalg.solve(np.stack([b-a,d-a,-v],axis=1),S-a)
        return bool(k>0 and 0<=u<=1 and 0<=r<=1)
    print(frame['angle'],incidence('section'),incidence('opening'))
for i,(a,b) in enumerate(zip(tube,tube[1:])):
    if a[1]*b[1]<0:
        z=a-a[1]*(b-a)/(b[1]-a[1])
        print('tube y=0 crossing',i,i+1,z)
        same(z[1],0)
        print("grounded-HERE signed margin",min(z[0]-1,5-z[0],z[2]+5,-1-z[2]))
for sq in law['squares']:
    for key in ['boundary','sourceBoundary']:
        if not sq.get(key):continue
        q=A(sq[key][:4])
        normal=np.cross(q[1]-q[0],q[3]-q[0])
        print(sq['id'],key,q.mean(0),normal/norm(normal))
print('W-P arc minimum dot',m[m[:,1].argmin()])
