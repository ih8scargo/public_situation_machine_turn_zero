"""Run in detached fbdb7ad8 native root. Intersect half-planes in opening UV."""
from itertools import combinations
import json, subprocess
import numpy as np
from numpy.linalg import norm, solve
A=np.asarray
def source(path,rev='HEAD'):
    return json.loads(subprocess.check_output(['git','show',rev+':'+path+'.json']))
def same(a,b):
    np.testing.assert_allclose(a,b,rtol=0,atol=1e-9)
atlas='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
owners=source(atlas+'house-xxvi','654c215345a47517455e42f55a3b20eac0ae2c5f')['apertures']
ins='docs/architecture/inspectioning/'
things={q['id']:A(q['paths'][0][:4]) for q in source(ins+'one-working-machine/composition')['things'] if q['id'] in ('square','gallery-door','gallery-floor')}
S=A(source('priv/grounding/twentieth/continuing-relationings')['wedging']['eye'])
civic=source('priv/grounding/eighteenth/civic-registration')
G=A([3,0,-3])
pane=A(source('priv/grounding/twentieth/twentieth-c-relationings')['paths']['c-pane-near'][0][:4])
faces=dict(square=things['square'],slate=things['gallery-door'],pane=pane)
for k in ('glass','monitor'):
    (x,y,z),(X,Y,Z)=source(ins+'machine-atlas/source-world')['stock']['cb:'+k]['bounds']
    for d,name in [(z,k),(Z,k+'Exit')]:
        faces[name]=A([[x,y,d],[X,y,d],[X,Y,d],[x,Y,d]])
same(pane,faces['glass'])
faces["Cross"]=A(civic["cross"]["paths"][0][:4])
faces["FOUR"]=A([[1,2.4,-1],[5,2.4,-1],[5,-1.6,-1],[1,-1.6,-1]])
for k,o in owners.items():
    faces[k]=G+(A(o['corners'])-o['G'])@A(o['basis']).T/o['scale']
def ray(s,q,f):
    a,b,c,d=f
    e,g=b-a,d-a
    u,v,t=solve(A([e,g,s-q]).T,s-a)
    return t,s+t*(q-s),A([min(u,1-u)*norm(e),min(v,1-v)*norm(g)])
def inspect(q,k):
    t,h,m=ray(S,q,faces[k])
    for o in owners.values():
        def loc(p):return o['G']+(p-G)@A(o['basis'])*o['scale']
        same(loc(S),o['eye'])
        for a,b,r in [(S,q,t),(q,S,1-t)]:
            z,x,y=ray(loc(a),loc(b),loc(faces[k]))
            same(z,r)
            same(x,loc(h))
            same(y,m*o['scale'])
    print(k,round(t,7),np.round(h,7),np.round(m*owners.get(k,{}).get('scale',1),7))
def area(op,names):
    a,b,c,d=op
    basis=A([b-a,d-a])
    constraints=[[1,0,0],[-1,0,1],[0,1,0],[0,-1,1]]
    for name in names:
        f=faces[name]
        normal=np.cross(f[1]-f[0],f[3]-f[0])
        assert np.all(((op-f[0])@normal)*((S-f[0])@normal)<0)
        for p,q in zip(f,np.roll(f,-1,axis=0)):
            n=np.cross(p-S,q-S)
            n*=np.sign(n@(f.mean(0)-S))/norm(n)
            constraints.append([*(basis@n),(a-S)@n])
    H=A(constraints)
    pts=[]
    for p,q in combinations(H,2):
        v=np.cross(p,q)
        if abs(v[2])<1e-11:continue
        v=v/v[2]
        if min(H@v)>=-1e-10 and all(norm(x-v[:2])>1e-9 for x in pts):pts.append(v[:2])
    if len(pts)<3:return 0,None
    mean=np.mean(pts,axis=0)
    u=A(pts)-mean
    u=u[np.argsort(np.arctan2(u[:,1],u[:,0]))]
    value=abs(sum(np.linalg.det([p,q]) for p,q in zip(u,np.roll(u,1,axis=0))))/2
    return value*norm(np.cross(*basis)),a+mean@basis
for i in [2,3]:
    op=A(civic['wedgings'][i-1]['opening'][:4])
    print(i,'center')
    for k in faces:inspect(op.mean(0),k)
    for names in [[k] for k in faces]+[list(faces)[:-2],list(faces)]:
        size,probe=area(op,names)
        print(names,size)
        if names==['glass']:
            same(size,.109474123 if i==2 else 0)
            if i==2:
                print('probe',probe)
                for k in faces:inspect(probe,k)
    for k,o in owners.items():
        f=faces[k]
        same(f[:,2],f[0,2])
        bound=max(ray(S,q,f)[1][1] for q in op)
        print(k,'top relative to glass sill, m',(bound-min(f[:,1]))*o['scale'])
pieces=source(ins+'machine-atlas/third/conjoint/layering-zero')['pieces']
cell=A(next(q for q in pieces if q['id']=='gallery-door:1:ground')['faces'][7])
a,b=A(civic['card']['paths'][0][8:10])
same(cell[:,1],a[1])
cuts=[]
for p,q in zip(cell,np.roll(cell,1,axis=0)):
    t,u=solve(A([b-a,p-q]).T[[0,2]],(p-a)[[0,2]])
    if 0<=u<=1:cuts.append(t)
l,r=sorted(cuts)
print('cell',l,r,(r-l)*norm(b-a))
floor=things['gallery-floor']
same(floor[:,1],a[1])
assert min(floor[:,2]) < a[2] < max(floor[:,2])
l=max(l,(a[0]-max(floor[:,0]))/(a[0]-b[0]))
r=min(r,(a[0]-min(floor[:,0]))/(a[0]-b[0]))
print('common',l,r,(r-l)*norm(b-a))
same([l,r],[.1,.185717122])
for k,o in owners.items():
    def place(point):return o['G']+(point-G)@A(o['basis'])*o['scale']
    for t in (l,r):
        same(place(a+t*(b-a)),place(b)+(1-t)*(place(a)-place(b)))
    print(k,'seam length',norm(place(a)-place(b))*(r-l))
