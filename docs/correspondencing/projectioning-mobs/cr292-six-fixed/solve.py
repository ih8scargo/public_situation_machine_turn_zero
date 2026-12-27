"""CR-292. Run with Python 3, NumPy and SciPy. The original native witness stays unchanged."""
from pathlib import Path
import numpy as np, json, csv, math, sys
from decimal import Decimal as D,getcontext
from scipy.optimize import linprog
from itertools import product
root=Path(__file__).resolve().parent
out=Path(sys.argv[1]);out.mkdir(exist_ok=True,parents=True)
w=json.loads((root/'witness.json').read_text())
getcontext().prec=64
def pack(d):
    return json.dumps(d,default=lambda a:a.tolist() if hasattr(a,'tolist') else str(a),allow_nan=False,ensure_ascii=False,separators=(',',':'))
def write(name,rows):
    with (out/(name+'.csv')).open('w',newline='') as f:
        c=csv.DictWriter(f,fieldnames=list(rows[0]));c.writeheader()
        for row in rows:c.writerow({k:pack(v) if isinstance(v,(list,np.ndarray,dict)) else v for k,v in row.items()})
a=lambda x:np.array(x,float)
norm=lambda v:np.linalg.norm(v,axis=-1)
unit=lambda v:v/norm(v)
err=lambda x,y:float(np.max(abs(a(x)-y)))
def check(x,y):
    r=err(x,y);assert r<1e-9,(r,x,y);return r
rot=a([[1,0,0],[0,0,1],[0,-1,0]])
B=lambda p:a(p)@rot.T+[3,5.02,.4]
A=lambda p:(a(p)-[3,5.02,.4])@rot
def spin(points,h,t,axis=(1,0,0)):
    d=a(points)-h;u=a(axis)
    c,s=(0.,1.) if t==90 else (0.,-1.) if t==-90 else (math.cos(math.radians(t)),math.sin(math.radians(t)))
    return h+c*d-s*np.cross(u,d)+(1-c)*np.sum(d*u,axis=-1,keepdims=True)*u
ring=w['charts']['A']['ring'];R=a([z['point'] for z in ring]);RB=a([z['point'] for z in w['charts']['B']['ring']])
assert np.linalg.det(rot)==1 and np.linalg.det(rot*np.array([1,1,-1]))==-1
H=R[4];HB=RB[4];check(B(R),RB);check(A(RB),R)
F,M,C,E=a([q['point'] for q in w['course']]);head=a(w['head']['openingCenter']);corners=a(w['head']['opening'][:4]);check(corners.mean(axis=0),head)
d=C-F;check(d,[.49,.94,-.40]);check(d@rot.T,[.49,-.40,-.94])
half=.15*unit(d);calc=C-half
for i,pt in enumerate([M,C,E]):
    check(pt,C+(i-1)*half);check(a(w['course'][i+1]['vertices']).mean(0),pt)
check((M+E)/2,C)
for q in w['course'][1:]:
    corners0=a(q['vertices'])[:4]
    check(np.sort(norm(corners0-np.roll(corners0,1,0))),[.02,.02,.12,.12])
check(np.sort(norm(corners-np.roll(corners,1,0))),[.3]*4)
check(calc,head)
rootlen=D('1.2837').sqrt();r=D('1.34')-D('.15')*D('.49')/rootlen-D('1.275')
off=head[0]-3-1.275;decimalHeadRemainder=r;additional=r*rootlen/D('.49')
U=D('1.275');assert (D('1.23')+D('1.32'))/2==U
reflection=[]
for q in [r,D('0'),D('-.049173'),D('.005'),D('.03827193')]:
    h=U+q;z=2*U-h
    assert abs((h-D('1.23'))-(D('.045')+q))<D('1e-61') and abs((D('1.32')-h)-(D('.045')-q))<D('1e-61')
    reflection.append(dict(offset=q,value=h,mirror=z,lower=h-D('1.23'),upper=D('1.32')-h))
check(w['collar'][0][0][1],1.275)
eye=a(w['eye']);mon=a([*eye[:2],w['stock']['cb:monitor'][0][2]]);cob=a(w['nativeCob']['point']);ch=a([cob[0],eye[1],cob[2]])
check(cob,w['cob']);check(norm(ch-mon),2.51);check(norm(eye-mon),1.99);check(3-norm(ch-mon),d[0])
check(np.dot(ch-mon,[d[0],0,0]),0);check((B(ch)-B(mon))@rot[0],0)
check(norm(a(w['nativeCob']['paths'])-cob),.19)
eyeMiss=norm(head-[head[0],eye[1],eye[2]])
u13=a(w['charts']['A']['walk']['u13']['point']);check(u13,w['coil'][72]);check(B(u13),w['charts']['B']['walk']['u13']['point'])
check(w['coil'][42],w['charts']['A']['gauge']['sample_42']['point'])
check(w['carrier']['A']['four_i']['departure'],.8713408778475684)
check(w['returnArc'],R[4:9]);check(w['post'],[[3,0,-3],[3,6,-3]])
cobOut=w['carrier']['A']['cob'][0];check(norm(a(cobOut['delta'])),.01)
assert cobOut['mounted_contact'] is None and w['refusal_count']==14
sc=[];ends=[]
for k,x in enumerate(ring):
    i=D('.49')+D('.0375')*k;j=D('1.43')-i
    assert i+j==D('1.43') and j==D('.49')+D('.0375')*(12-k)
    u=a([i,j,'-.40']);end=F+u;ends.append(end)
    L=(i*i+j*j+D('.16')).sqrt()
    sc.append(dict(station=k+20,id=x['id'],reciprocal=32-k,here=i,over=j,length=L,shorter=rootlen-L,trialA=end,trialB=B(end),nativeA=R[k],nativeB=RB[k],inverse=check(A(B(end)),end)))
check(ends[0],C);check(ends[-1],[4.79,.17,-3]);assert sc[6]['length']<sc[0]['length']
P=(ends[0]+ends[-1])/2;Q=a([P[0],.40,P[2]]);T=2*Q-P
check(P,ends[6]);check(P,[4.565,.395,-3]);check(B(P),[7.565,2.02,.005])
check(B(P)-B(Q),[0,0,.005]);check(spin(P,H,90),[4.565,3.60,.205]);check(spin(Q,H,90),[4.565,3.60,.20])
for i in range(3):assert D(['.34','.45','.56'][i])-D(['.32','.43','.54'][i])==D('.02')
write('Thirteen',sc);write('Collar',reflection)
print('Head',head,off,repr(eyeMiss),'decimal',r,additional,'lengths',rootlen,sc[6]['length'])
print('26',repr(.5-(R[6,2]-H[2])),'28',repr(norm(R[8]-spin(R[8],H,90))))
print('P Q',P,Q,spin(P,H,90),spin(Q,H,90))
# Native cells have two octagonal annuli split into eight ordered radial sectors.
from scipy.spatial import ConvexHull
cells=a([z['corners'] for z in w['cells']]);assert cells.shape==(96,8,3)
six,seventh,eight=np.split(cells,3)
check(norm(cells[:,:4]-np.repeat(R[:-1],8,axis=0)[:,None,:]),[.055,.055,.035,.035])
check(norm(cells[:,4:]-np.repeat(R[1:],8,axis=0)[:,None,:]),[.055,.055,.035,.035])
check(six[-8:,4:],seventh[:8,:4]);check(seventh[-8:,4:],eight[:8,:4])
faces=[[0,3,2,1],[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]]
planarity=max(abs((p[2]-p[0])@unit(np.cross(p[1]-p[0],p[3]-p[0]))) for row in cells for p in row[faces])
print('Max face warp',planarity)
assert planarity<1e-9
def halfspaces(c):
    return [ConvexHull(z).equations for z in c]
L6,L7,L8=map(halfspaces,[six,seventh,eight])
def interior(pt,group):
    return max((-max(h[:,:3]@pt+h[:,3]),i) for i,h in enumerate(group))
def interface(t):
    # A point in the solid stock on BOTH sides of the pivot. Test by inverse in the moving cells.
    angle=math.radians(t/2)
    pt=H+[.045,.002*math.cos(angle),-.002*math.sin(angle)]
    m,i=interior(pt,L6);n0,j=interior(spin(pt,H,-t),L7)
    if t>0: assert min(m,n0)>0,(t,m,n0)
    return dict(angle=t,witness=pt,fixed=w['cells'][i]['id'],moving=w['cells'][32+j]['id'],fixedInterior=m,movingInterior=n0)
joints=[interface(i/4) for i in range(361)]
write('Hinge',joints)
# Search strict interiors by maximizing common inscribed radius over cell halfspaces.
def intersect(t):
    moving=spin(seventh,H,t);planes=halfspaces(moving)
    best=-100;which=None;count=0
    for i,part in enumerate(moving):
        for j,other in enumerate(eight):
            if np.any(np.minimum(part.max(0),other.max(0))<np.maximum(part.min(0),other.min(0))-1e-12):continue
            count+=1;h=np.vstack((planes[i],L8[j]))
            q=linprog([0,0,0,-1],A_ub=np.column_stack((h[:,:3],np.ones(len(h)))),b_ub=-h[:,3],bounds=(None,None),method='highs',options={'primal_feasibility_tolerance':1e-10,'dual_feasibility_tolerance':1e-10})
            assert q.success
            p=q.x[:3];margin=-max(h[:,:3]@p+h[:,3])
            if margin>best:
                best=margin;which=[w['cells'][32+i]['id'],w['cells'][64+j]['id'],p]
    return dict(angle=t,candidates=count,margin=None if which is None else best,pair=which,verticalGap=float(moving[-8:,4:,1].min()-eight[:,:,1].max()),status='overlap' if best>1e-9 else 'boundary' if best>=-1e-9 else 'apart')
endtests=[intersect(t) for t in [0,.25,1,2,3,4,5,6,7,8,10,15,30,45,60,75,90]]
write('Eight',endtests)
print('EIGHT',[(x['angle'],x['status']) for x in endtests])
print('hinge',joints[180],joints[360])
# Closest point on bounded exposed quadrilaterals. Include both cut ends and inner bore.
def distances(q,c,offset):
    best=None
    for i,row in enumerate(c):
        for j in [2,4]+([0] if i<8 else [])+([1] if i>=len(c)-8 else []):
            f=row[faces[j]]
            z=unit(np.cross(f[1]-f[0],f[3]-f[0]));p=q-z*((q-f[0])@z)
            opts=[]
            if all(np.cross(v-u,p-u)@z>=0 for u,v in zip(f,np.roll(f,-1,axis=0))):opts.append(p)
            for u,v in zip(f,np.roll(f,-1,axis=0)):
                e=v-u;opts.append(u+e*np.clip(((q-u)@e)/(e@e),0,1))
            for pt in opts:
                l=float(norm(q-pt))
                if best is None or l<best['gap']:best=dict(gap=l,point=pt,id=w['cells'][offset+i]['id']+str(j))
    return best
closest=[];fix=[]
for k,q in zip(['P','Q','other'],[P,Q,T]):
    near=distances(q,seventh,32)
    for t in [0,45,90]:
        q1=spin(q,H,t);hit=distances(q1,spin(seventh,H,t),32);check(near['gap'],hit['gap'])
        check(spin(hit['point'],H,-t),near['point'])
        closest.append(dict(name=k,angle=t,position=q1,positionB=B(q1),**hit,pointB=B(hit['point']),eight=distances(q1,eight,64),six=distances(q1,six,0)))
print('P/Q to SEVEN',[(x['name'],x['gap'],x['id']) for x in closest[::3]])
write('Face',closest)
# Opposite ordering and membership are properties of the address, independent of the view.
bar=a([[q[0],eye[1],eye[2]] for q in w['bar']]);finiteMiss=norm(head-bar[1])
check(finiteMiss,1.138165426);assert head[0]>bar[1][0]
pivots=[];ledger=[];tracks=[];EIGHT=R[8:].copy();SIX=R[:5].copy()
for t in (0,.25,1,2,3,4,5,6,7,8,10,15,30,45,60,75,90):
    r=spin(R[4:9],H,t);rb=spin(RB[4:9],HB,t)
    wrong=spin(R[4:9],H,t,[0,0,1])
    check(r[0],H);check(rb[0],HB);check(norm(np.diff(r,axis=0)),norm(np.diff(R[4:9],axis=0)))
    vec=spin([P,Q,T],H,t);vb=spin(B([P,Q,T]),HB,t)
    check(norm(vec[0]-vec[1]),.005);check(norm(vec[0]-vec[2]),.01);check(B(vec),vb)
    if t==90:
        check(vec[0]-vec[1],[0,0,.005]);check(vb[0]-vb[1],[0,.005,0])
        check(norm(r[-1]-R[8]),1.30);check(r[2,1]-H[1],1.30*math.sin(math.pi/8))
        check(wrong[4]-H,[0,-(R[8,0]-H[0]),R[8,2]-H[2]])
    # Keep and inspect each coordinate including binary round-off.
    a0=np.vstack((R[4:9],[P,Q,T]));b0=np.vstack((RB[4:9],B([P,Q,T])))
    cur=np.vstack((r,vec));cb=np.vstack((rb,vb));inv=spin(cur,H,-t);invb=spin(cb,HB,-t)
    phase=[]
    for k,id0 in enumerate([z['id'] for z in ring[4:9]]+['P','Q','opposite']):
        phase.append(dict(id=id0,angle=t,A=a0[k],B=b0[k],trialA=cur[k],trialB=cb[k],backA=inv[k],backB=invb[k],errorA=check(inv[k],a0[k]),errorB=check(invb[k],b0[k]),commute=check(B(cur[k]),cb[k]),chartReturn=check(A(cb[k]),cur[k])))
    ledger+=phase
    tangent=spin([0,0,1],np.zeros(3),t)
    at28=unit([1,0,1]);t28=spin(at28,np.zeros(3),t)
    th=math.degrees(math.acos(np.clip(t28@at28,-1,1)))
    cyl=spin(seventh,H,t)
    assert np.array_equal(SIX,R[:5]) and np.array_equal(EIGHT,R[8:])
    pivots.append(dict(angle=t,r=r,rb=rb,wrong=wrong,tangent=tangent,t28=t28,angle28=th,gap=norm(r[4]-R[8]),rise=r[2,1]-H[1],remaining=.5-(r[2,1]-H[1]),vec=vec,vb=vb,delta=vec[0]-vec[1],deltaB=vb[0]-vb[1],residual=check(inv,a0),residualB=check(invb,b0),commute=check(B(cur),cb),stock=joints[round(4*t)],endtest=endtests[len(pivots)]))
write('Pivot',ledger)
write('Controls',[{k:p[k] for k in ('angle','tangent','t28','angle28','gap','rise','remaining','wrong','delta','deltaB','residual','residualB','commute')} for p in pivots])
# Angular trace and AABB lower bounds against the independent filed boxes.
for t in np.arange(0,90.25,.25):
    pts=spin(seventh,H,t).reshape(-1,3);lo,hi=pts.min(0),pts.max(0)
    box={key:float(norm(np.maximum(np.maximum(lo-a(v[1]),a(v[0])-hi),0))) for key,v in w['stock'].items()}
    tracks.append(dict(angle=t,moving28=spin(R[8],H,t),**box))
write('Sweep',tracks)
stepMotion=2*float(norm(seventh[:,:,1:]-H[1:]).max())*math.sin(math.radians(.125)/2)
bounds={k:min(m[k] for m in tracks)-stepMotion for k in w['stock']};assert min(bounds.values())>0
checks=[]
for chart0,h0 in [(R[4:9],H),(RB[4:9],HB)]:
    q=chart0.copy();errors=[]
    for times in range(100):
        for t in (45,45,-45,-45):q=spin(q,h0,t)
        errors.append(check(q,chart0))
    checks.append(max(errors))
print('Commutation, inverse, repeated actual transforms',max(z['commute'] for z in ledger),max(max(z['errorA'],z['errorB']) for z in ledger),checks)
print('Boxes, correction',bounds,stepMotion)
print('Finite Bar',finiteMiss,'tangent',pivots[-1]['wrong'][-1], 'Head gap',norm(head-M),err(head,calc))
print('28 arc',math.pi/2*(R[8,2]-H[2]),'wrong origin',norm(R[8]@rot.T-pivots[-1]['r'][4]),'double turn',norm(spin(R[8],H,180)-pivots[-1]['r'][4]))
# Plane 24 has a strict overlap witness all along the ideal trial. Excluding the end and Y=3.6 sector boundary,
# the remaining planes have more than .002 clearance about the radial test center.
slacks=[]
for hs in [L6[28],L7[4]]:
    m0=H+[.045,0,0];slack=-(hs[:,:3]@m0+hs[:,3])
    other=slack[(np.abs(hs[:,2])<1-1e-12)&(np.abs(hs[:,1])<1-1e-12)]
    assert min(other)>.002;slacks.append(min(other))
print('24 non-end center slack',slacks)
# Refine only a local, bracketed LP sign change.
lo=6.;hi=7.
for _ in range(16):
    m=(lo+hi)/2;result=intersect(m)
    if result['status']=='overlap':lo=m
    else:hi=m
print('EIGHT local bracket',lo,hi,intersect(lo)['margin'],intersect(hi)['margin'])
exact=dict(root=rootlen,remainder=decimalHeadRemainder,extra=additional,binary=off,head=head,mouth=M,exit=E,analytic=calc,recovered=check(calc,head),headMinusMouth=head-M,finiteBar=finiteMiss,infiniteLine=eyeMiss,correction=stepMotion,stockLower=bounds,repeated=checks,bracket=[lo,hi],planeSlack=slacks,warp=planarity)
compact=dict(R=R,sc=sc,ends=ends,ring=ring,phases=pivots,closest=closest,F=F,M=M,C=C,E=E,H=H,head=head,bar=bar,mon=mon,ch=ch,eye=eye,seat=w['seat'],camera=w['camera'],u13=u13,cob=cob,cobPaths=w['nativeCob']['paths'],out=cobOut,here=w['here']['here']['center'],collar=w['collar'],reflection=reflection,full=exact,author=w['owners']['local-a'],four=w['carrier']['A']['four_i'],pipe=w['pipe'],cells=cells,course=w['course'],opening=corners,coil=w['coil'],i8=w['coil'][42],post=w['post'],arc=w['returnArc'],stock=w['stock'],body={k:w['body'][k] for k in ('table','seat','cob','foot')})
(out/'geometry.json').write_text(pack(compact))
if (root/'plate.html').exists():
    (root/'study.html').write_text((root/'plate.html').read_text().replace('/*DATA*/',pack(compact)))
