"""Run in 308797dc with the native Tail export as argv[1]."""
import json,sys,subprocess
import numpy as np
def read(rev,path):
    return json.loads(subprocess.check_output(['git','show',rev+':'+path+'.json']))
def same(x,y):
    np.testing.assert_allclose(x,y,atol=1e-9,rtol=0)
def clip(a,b,box):
    lo,hi=0.,1.
    for x,v,l,h in zip(a,b-a,box.min(0),box.max(0)):
        if abs(v)<1e-12:
            if not l<=x<=h:return None
        else:
            u,w=sorted(((l-x)/v,(h-x)/v))
            lo,hi=max(lo,u),min(hi,w)
    return (lo,hi) if lo<=hi else None
j=json.load(open(sys.argv[1]))
rev='308797dcc710d8fc67f826a3ec72331436018f93'
d='docs/architecture/inspectioning/'
stock=read(rev,d+'machine-atlas/source-world')['stock']
owners=read('654c215345a47517455e42f55a3b20eac0ae2c5f','docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/house-xxvi')['apertures']
S=np.array(j['runs']['A']['eye'])
P=np.array(j['placed'])
Q=np.array(j['stations'])
same(P,read(rev,d+'one-working-machine/operating-witness')['assembly']['coil'])
same(Q[0],P[96]);same(P[96:]-P[:49],np.tile([0,-1,0],(49,1)))
for name,f in j['runs']['A']['cuts'].items():
    print(name,f[0]['parameter'],f[0]['point'],f[0]['inside'])
    for i in (0,1):same(f[i]['parameter'],j['runs']['B']['cuts'][name][i]['parameter'])
t=j['there']
same(np.array(t['preparedThere']['corners'])-t['translation'],t['originatingThere']['corners'])
print('there',t['translation'])
for key,o in owners.items():
    R=np.array(o['basis']);G=np.array([3,0,-3]);k=o['scale']
    def loc(p):return o['G']+(np.array(p)-G)@R*k
    a=loc(S);b=loc(Q[0])
    same(a,o['eye']);same(G+(loc(P)-o['G'])@R.T/k,P)
    print(key,a,b,'return',a-b)
    for part in ['cb:seat','cb:seat-back','cb:square-axle']:
        box=loc(stock[part]['bounds'])
        def interval(p):return clip(a,loc(p),box)
        hits=[i for i,q in enumerate(Q) if interval(q)]
        print(part,hits)
        if part!='cb:seat':continue
        cuts=[interval(p) for p in P]
        changes=sum(x is None and y is not None for x,y in zip(cuts,cuts[96:]))
        assert changes==37 and cuts[0] is None
        l,h=cuts[96]
        same([1-h,1-l],clip(b,a,box))
        same(l,j['runs']['A']['cuts']['lower'][0]['parameter'])
        print('cuts',l,h,'length m',np.linalg.norm(b-a)*(h-l),'changed',changes)
    doors=read(rev,'priv/grounding/eighteenth/civic-registration')['wedgings']
    passing=[]
    for i,door in enumerate(doors,1):
        corners=np.array(door['opening'][:4])
        v=corners.mean(0)-S
        t=(-1-S[2])/v[2]
        p=S+t*v
        if 0<=t<=1 and 1<=p[0]<=5 and -1.6<=p[1]<=2.4:
            passing.append(i)
            same(loc(p),loc(S+v)+(1-t)*(a-loc(S+v)))
            glass=np.array(o['corners'])
            axis=np.argmin(np.ptp(glass,axis=0))
            rays=loc(corners)-a
            u=(glass[0,axis]-a[axis])/rays[:,axis]
            assert np.all((u>0)&(u<1))
            margin=max(a[1]+u*rays[:,1])-min(glass[:,1])
            assert margin<0
            print('FOUR',i,'best glass margin mm',1000*margin)
    assert passing==[2,3]
