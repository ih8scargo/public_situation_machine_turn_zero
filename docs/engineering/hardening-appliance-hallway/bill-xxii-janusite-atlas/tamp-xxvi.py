"""Run at review root. Frozen inputs only. Units EX-TENT, degrees."""
import json, math
from pathlib import Path
import numpy as np
from subprocess import check_output
p=Path(__file__).resolve()
A=lambda a:np.asarray(a,dtype=float)
norm=np.linalg.norm
x,y,z=np.eye(3)
def check(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
def read(path):
    return json.loads(check_output(['git','show',rev+':'+path]))
raw=json.loads(p.with_name('lock-xxvi-sources.json').read_text())
rev=raw['native']
g=read('priv/grounding/nineteenth-registration.json')
tw='priv/grounding/twentieth/'
pocket=read(tw+'twentieth-c-relationings.json')['pockets'][1]
chart=read(tw+'lawful-relationings.json')['chart']
B=A(chart['basis'])
def sign(q):return (q-chart['native'])@B+chart['table']
def rot(k):
    c,s=np.cos(np.radians(k)),np.sin(np.radians(k))
    return A([[1,0,0],[0,c,s],[0,-s,c]])
def yaw(k):
    c,s=np.cos(np.radians(k)),np.sin(np.radians(k))
    return A([[c,0,-s],[0,1,0],[s,0,c]])
r=raw['alpha']
K=A(r['seam']).mean(0)
H=A(pocket['center'])
ray=A(pocket['edge'])-pocket['sourceEye']
check(ray,[5.5,0,4.5])
ray/=norm(ray)
check(ray,pocket['signedRay'])
check(H,A(pocket['sourceEye'])+ray*pocket['distance'])
theta=math.degrees(math.atan2(ray[0],ray[2]))
base=A(pocket['basis'])*A([[-1],[1],[-1]])
U,V,N=base@yaw(theta)
check([U,V,N],[[-20/101,0,-99/101],y,[99/101,0,-20/101]])
def rectangle(u,v):return A([-u-v,u-v,u+v,-u+v])
for name in ['alpha','beta']:
    check(H,raw[name]['tail'])
    check(H+2*rectangle(U,V),raw[name]['receiver'])
    check(sign(H)+2*rectangle(U@B,V@B),sign(A(raw[name]['receiver'])))
check(np.cross(U@B,V@B),N@B)
out=dict(native=rev,theta=theta,offset=2*theta-90,H=H,B=sign(H),basis=[U,V,N],
         acrossErrorsAtDegrees={str(t):4*norm(base[0]@yaw(t)-U)
                                for t in [-theta,45,theta-.001,theta,theta+.001]},
         planes={},joint=None,width=None)
def move(q,k):return K+.4*k*x+(q-K)@rot(9*k)
def face(F,l,h):return A([move(q,l if i in (0,3) else h) for i,q in enumerate(F)])
def defect(F):return norm(F[0]+F[2]-F[1]-F[3])
bow=g['bow']
mid=A(bow['points'][len(bow['points'])//2])
center=(A(bow['from'])+bow['toward'])/2
out['bow']=dict(chordCenter=center,nativeMid=mid,up=center+norm(mid-center)*y)
gauge=A(raw['gauge'])
check(gauge[1],g['eyes']['A'])
half=A([[6,3.02,-2],[6,3.02,-2.5]])
out['half']=[half,sign(half)]
# Compare the exact X intervals at the intersection of two planes containing X.
def cut(C,v,k):
    w=y@rot(9*k)
    M=np.stack([v,-w],axis=1)[1:]
    if abs(np.linalg.det(M))<1e-10:return None
    t,h=np.linalg.solve(M,(K-C)[1:])
    q=C+t*v
    check(q+.4*k*x,move(K+h*y,k))
    check(sign(q+.4*k*x),sign(move(K+h*y,k)))
    lo,hi=max(1,1+.4*k),min(5,5+.4*k)
    return dict(v=t,wall=h,interval=[lo,hi],ends=[q+(lo-3)*x,q+(hi-3)*x],
                margin=1.2-.4*abs(k),inside=abs(t)<=2+1e-10 and abs(h)<=4+1e-10)
for plane in g['planes']:
    C,v,u=A(plane['center']),A(plane['v']),A(plane['u'])
    check(np.cross(u,v),plane['normal'])
    check(u,x)
    check(v@x,0)
    F=A(plane['boundary'][:4])
    check(norm(F[1]-F[0]),4)
    check((F+v).mean(0),C+v)
    check(sign(F+v)-sign(F),np.tile(v@B,(4,1)))
    record=out['planes'][plane['id']]={}
    for a in [-1,0,1]:
        P=C+a*v
        check((F+a*v)-a*v,F)
        samples={k:cut(P,v,k) for k in range(-5,6)}
        # Solve Wall angle at the finite V boundaries.
        roots=[]
        for edge in [-2,2]:
            delta=P+edge*v-K
            k=(math.degrees(math.atan2(delta[2],delta[1]))+90)%180-90
            k/=9
            if abs(k)<=5 and norm(delta)>1e-10:
                row=cut(P,v,k)
                if row and row['inside']:
                    check(row['v'],edge)
                    roots.append([k,edge,row,[cut(P,v,k+j)['v']-edge for j in [-.001,.001]]])
        record[a]=dict(center=P,B=sign(P),cuts=samples,boundary=roots,
                       hits=[k for k,d in samples.items() if d and d['inside']])
    record['commutatorAtFive']=norm(v@rot(45)-v)
    record['halfResidual']=norm(.5*v-(half[1]-half[0]))
    # Is there a rotation of the reliable V into the Bar direction?
    for k in range(-5,6):
        check((v@rot(9*k))@x,0)
        check(norm(v-.4*k*x),math.hypot(1,.4*k))
lower=K-2*y+2*rectangle(x,y)
check(lower[2],r['seam'][1])
out['pairs']=[]
for l in range(-5,6):
    for h in range(-5,6):
        f=face(lower,l,h)
        check(face(f,-l,-h),lower)
        check(defect(f),defect(sign(f)))
        check(defect(f),8*abs(math.sin(math.radians(4.5*(h-l)))))
        check(norm(f[2]-f[3]),4+.4*(h-l))
        out['pairs'].append([l,h,.4*(h-l),defect(f),1.2-.4*max(abs(l),abs(h))])
assert sum(abs(d)<1e-9 for _,_,_,d,_ in out['pairs'])==11
out['unitGrip']=[]
for D in [2,2.499,2.5,2.501,3]:
    f=face(lower,-D/2,D/2)
    out['unitGrip'].append([D,.4*D-1,defect(f),norm(f[2]-f[3]),norm(f[1]-f[0])])
# Original finite OAG segment against both folded halves at every rigid station.
def gap(k):
    n=z@rot(9*k)
    return (gauge-K)@n
out['OAG']={k:gap(k) for k in range(-5,6)}
assert all(max(d)<0 for d in out['OAG'].values())
out['nearGap']=max(max(d) for d in out['OAG'].values())
# The earlier Bar and working Bar are the same stock in two placements.
historic=A(g['seam'])
stock=A(r['bar'])+1.3*y
check(historic,A(r['seam'])+1.3*y)
check(stock,[[1.8,2.4,-1],[4.2,2.4,-1]])
check(sign(stock)-sign(A(r['bar'])),np.tile(-1.3*z,(2,1)))
check(g['cross'],historic.mean(0))
native=g['planes'][1]
v=A(native['v'])
C=A(native['center'])
assert (C-[3,2.4,-3])@v>0
out['seam']={}
for a in [0,1]:
    P=C+a*v
    row=cut(P,v,0)
    check(row['ends'],historic)
    check(stock,P+row['v']*v+A([-1.2*x,1.2*x]))
    out['seam'][a]=dict(v=row['v'],A=stock,B=sign(stock),edgeMargin=2-abs(row['v']))
out['signedGaps']={}
for k in [-5,-3,-1,-.001,0,.001,1,3,5]:
    normal=z@rot(9*k)
    gap=(stock-K)@normal
    check(gap,np.full(2,-1.3*np.sin(np.radians(9*k))))
    check((sign(stock)-sign(K))@(normal@B),gap)
    out['signedGaps'][k]=gap[0]
# Rotate the carried upper Wall edge markers at historic height.
# They land in the original inclined plane iff their signed distances vanish.
out['both']=0
normal=A(native['normal'])
for l,h,_,_,margin in out['pairs']:
    q=A([move(stock[0],l),move(stock[1],h)])
    residual=(q-C)@normal
    check((sign(q)-sign(C))@(normal@B),residual)
    if max(abs(residual))<1e-9:
        assert l==h==0
        out['both']+=1
assert out['both']==1
office=read('docs/architecture/inspectioning/one-working-machine/fourteenth-gauge-office.json')
section=office['returnSection']
check(gauge,[section['fromThere'],section['towardTwo']])
ends=[]
for bound in A(section['seatBack']['bounds']):
    t=(bound[2]-gauge[0,2])/(gauge[1,2]-gauge[0,2])
    q=gauge[0]+t*(gauge[1]-gauge[0])
    low,high=A(section['seatBack']['bounds'])
    assert np.all(q>=low-1e-9) and np.all(q<=high+1e-9)
    check(sign(q),sign(gauge[1])+(1-t)*(sign(gauge[0])-sign(gauge[1])))
    ends.append([t,q,sign(q)])
out['seatBack']=ends
check([e[0] for e in ends],A([9,15])/49)
p.with_suffix('.json').write_text(json.dumps(out,indent=2,default=lambda v:v.tolist())+'\n')
for name,rec in out['planes'].items():
    for a in [-1,0,1]:print(name,a,rec[a]['hits'],[(round(k,6),t,d['wall'],res) for k,t,d,res in rec[a]['boundary']])
    print(rec['halfResidual'])
for k in ['unitGrip','nearGap','acrossErrorsAtDegrees','bow']:print(k,out[k])
