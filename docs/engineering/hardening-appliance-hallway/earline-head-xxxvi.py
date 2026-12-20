"""Native root, pass JSON from the adjacent Elixir export as argv[1]."""
import json,sys,subprocess
import numpy as np
from numpy.linalg import norm
A=np.asarray
def same(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
j=json.load(open(sys.argv[1]))
atlas=json.loads(subprocess.check_output(['git','show','654c215345a47517455e42f55a3b20eac0ae2c5f:docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/house-xxvi.json']))
h,r,p,t=j['helix'],j['reliable'],j['pair'],j['there']
G=A(h['groundward']['center'])
ground=A(h['groundward']['boundary'][:4])
S=A(h['eye'])
D=A(h['ground_to_seam'])
same(G,[3,0,-3])
same(ground+D,r['here']['corners'])
same(np.mean(j['references']['HERE'],axis=0),G)
same(np.mean(j['references']['NEXT'],axis=0),G+[0,0,6])
same(r['monitor']['center'],[3,.4,-1])
same(p['pivot'],90)
M=A(p['seam_center'])
R=A([[1,0,0],[0,0,-1],[0,1,0]])
for name in ('lower','upper'):
    start=A(p[name])
    end=A(p['pivot_'+name])
    same((start-M)@R.T+M,end)
    same((end-M)@R+M,start)
    print(name,start.mean(0),end.mean(0))
lower=A(p['pivot_lower'])
same(lower[::-1],ground+[0,1.1,0])
same(lower[::-1]-A(r['here']['corners']),np.tile(M-r['guide']['origin'],(4,1)))
a,b=A(t['originatingThere']['corners']),A(t['preparedThere']['corners'])
stage=t['stage']
basis=A(stage['basis'])
n=basis[2]
depth=(a-stage['center'])@n
lift=max(0,t['upByOne']-min(depth))*n
same(b-lift,a)
same(b,atlas['squares']['prepared'])
same(lift,t['translation'])
same(min((b-stage['center'])@n),1)
for q in (a,b):
    coords=(q-stage['center'])@basis.T
    print('Stage center, worst signed lateral margin',q.mean(0),2-abs(coords[:,:2]).max(axis=0))
coil=A(j['placed'])
stations=A([s['point'] for s in h['stations']])
for pts in (j['references']['human-circle'],coil,stations):
    same(norm((A(pts)-G)[:,[0,2]],axis=1),1.5)
same(coil[:,1],-np.arange(145)/96)
same(stations[:,1],np.arange(17)/8-1)
same(stations[8:]-stations[:-8],np.tile(h['next_pitch'],(9,1)))
same(j['pitchB'],[0,0,-1])
same(stations[::8,0],4.5)
same(stations[::8,2],-3)
# Cast back up from each prepared station toward the fixed Eye. Keep t outside [0,1].
for key,o in atlas['apertures'].items():
    B=A(o['basis'])
    k=o['scale']
    def loc(x):
        y=o['G']+k*(x-G)@B
        same(G+(y-o['G'])@B.T/k,x)
        return y
    same(loc(S),o['eye'])
    for x,y,d in [(a,b,lift),(ground,ground+D,D),(ground,lower[::-1],M-r['guide']['origin']+D)]:
        same(loc(y)-k*d@B,loc(x))
    print(key,'lift, reliable, working',k*lift@B,k*D@B,k*(M-r['guide']['origin']+D)@B)
    for label,face in [('ground',ground),('working',lower),('mate',A(p['pivot_upper'])),('reliable',A(r['here']['corners']))]:
        c,d,_,f=loc(face)
        inside=[]
        for i,pt in enumerate(stations):
            x,y=loc(pt),loc(S)
            u,v,z=np.linalg.solve(A([d-c,f-c,x-y]).T,x-c)
            U,V,Z=np.linalg.solve(A([d-c,f-c,y-x]).T,y-c)
            same([u,v,z],[U,V,1-Z])
            same(x+z*(y-x),c+u*(d-c)+v*(f-c))
            if min(u,v,z)>=-1e-9 and max(u,v,z)<=1+1e-9:inside.append(i)
            if i==0:print(label,'station zero',u,v,z)
        print(key,label,inside)
stock=json.load(open('docs/architecture/inspectioning/machine-atlas/source-world.json'))['stock']
def clip(x,y,box):
    lo,hi=0,1
    for s,v,l,r in zip(x,y-x,*box):
        if abs(v)<1e-10:
            if not l<=s<=r:return
        else:
            u,w=sorted([(l-s)/v,(r-s)/v])
            lo,hi=max(lo,u),min(hi,w)
    if hi>lo:return A([lo,hi])
for k in ['cb:seat','cb:seat-back','cb:square-axle']:
    box=A(stock[k]['bounds'])
    for i,q in enumerate(stations):
        interval=clip(q,S,box)
        if interval is None:continue
        same(1-interval[::-1],clip(S,q,box))
        print(k,i,interval)
assembly=json.load(open('docs/architecture/inspectioning/one-working-machine/operating-witness.json'))['assembly']
same(assembly['coil'],coil)
for step,fr,to in zip(assembly['transitions'],assembly['frames'],assembly['frames'][1:]):
    same(A(fr['origin'])+step['displacement'],to['origin'])
    same(A(to['origin'])+step['inverse']['translation'],fr['origin'])
    same(step['angle'],-90)
    same(step['inverse']['angle'],90)
    for o in atlas['apertures'].values():
        B=A(o['basis'])
        k=o['scale']
        same(loc(A(to['origin']))-loc(A(fr['origin'])),k*A(step['displacement'])@B)
for f in assembly['footings']:
    square=A(f['platform'][:4])
    same(norm(square-np.roll(square,1,axis=0),axis=1),.25)
    same(square.mean(0),f['contact'])
    print(f['station'],square.mean(0))
print('Stage coordinate limits',coords.min(0),coords.max(0))
