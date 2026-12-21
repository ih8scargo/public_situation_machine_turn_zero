"""CR-128 forward readback. Python 3 + NumPy. Run from Bill review root."""
from pathlib import Path
import numpy as np
import json, subprocess
p=Path(__file__).resolve()
rev='a84775c88b0f8630e149a62ee234061ad1bc8dc0'
def read(name):return json.loads(subprocess.check_output(['git','show',rev+':'+name]))
def local(name):return json.loads(p.with_name(name+'.json').read_text())
world=read('docs/architecture/geometry/diagrams/co-building-v7-witness.json')
parts={s['id'][3:]:s for s in world['parts']}
def data(name):return read('priv/grounding/'+name+'.json')
cards=data('eighteenth/configurationings')
law=data('twentieth/lawful-relationings')
ring=local('ring-xxvi')
stock=local('seat-cob-xxvi-sources')
A=lambda a:np.asarray(a,dtype=float)
norm=np.linalg.norm
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
x,y,z=np.eye(3)
chart=law['chart']
B=A(chart['basis'])
def sign(q):return (A(q)-chart['native'])@B+chart['table']
def native(q):return (A(q)-chart['table'])@B.T+chart['native']
def mesh(k):return A(parts[k]['source_mesh']['vertices'])
def bounds(k):
    v=mesh(k)
    return v.min(0),v.max(0)
def inside(k,q):
    lo,hi=bounds(k)
    return bool(np.all(q>lo) and np.all(q<hi))
Z,G=A(parts['local-unit']['points'])
O=A(law['seat'])
P=A(law['pivot'])
hips=data('eighteenth/civic-registration')['registration']['hips']
L,R=A(hips['left']),A(hips['right'])
eq(O,G+y)
eq(P,O+.1*y-.175*z)
eq(P[1],bounds('seat')[1][1])
eq(bounds('square-axle')[1][1],bounds('pivot-one')[0][1])
eq(bounds('pivot-one')[1][1],bounds('seat')[0][1])
assert (L-P)@x>0>(R-P)@x
out=dict(native=rev,triangleArea=norm(np.cross(L-P,R-P))/2,owners={},mounted=None,width=None)
wa,wb=mesh('wedge-A'),mesh('wedge-B')
for key,v in [('wedge-A',wa),('wedge-B',wb)]:
    eq(parts[key]['points'][:2],[Z,G])
    eq(v[[6,7]],A([Z,G])+parts[key]['actual_mount_offset'])
    eq(v[6],parts[key]['pivot']['origin'])
eq(wa[[6,7]],wb[[6,7]])
eq(wa[[6,7,3,4]],wb[[6,7,0,2]])
# Shared bevel face, two triangles. Opposite sides of the same plane.
m=wa[[6,7,3,4]]
area=sum(norm(np.cross(m[i]-m[0],m[i+1]-m[0]))/2 for i in [1,2])
eq(area,world['clearance']['wedge_miter_contact_area'])
normal=(x+y)/np.sqrt(2)
assert min((wa-m[0])@normal)>-1e-10 and max((wb-m[0])@normal)<1e-10
# At x=2.94 the rectangular patch is wholly within A's triangular face 0,1,2.
lo,hi=bounds('square-axle')
patch=A([[lo[0],i,j] for i in [wa[0,1],hi[1]] for j in [G[2],hi[2]]])
for q in patch:
    eq(q[0],wa[0,0])
    assert min((q-wa[0])[1:])>=0 and sum((q-wa[0])[1:])<=1
    assert np.all(q>=lo) and np.all(q<=hi)
eq(lo[0]-max(wb[:,0]),.02)
# Interior by strictly positive vertex weights, not an overlap of bounding boxes.
weights=A([.015,.455,.015,.015,.015,.455,.015,.015])
eq(sum(weights),1)
intrusion=weights@wa
assert inside('seat',intrusion)
def trial(t,v=wb):
    c,s=np.cos(np.radians(t)),np.sin(np.radians(t))
    return m[0]+(v-m[0])@A([[c,-s,0],[s,c,0],[0,0,1]])
eq(trial(90),world['wedge_trial']['pose_mesh']['vertices'])
eq(trial(-90,trial(90)),wb)
# B rotates clockwise. The first possible Seat contact is lower left in XY.
# In B's inverse frame that corner reaches the upper face y=.18.
corner=A([bounds('seat')[0][0],bounds('seat')[0][1],G[2]])
def margin(t):return trial(-t,corner)[1]-wb[0,1]
a,b=0,90
for _ in range(60):
    mid=(a+b)/2
    if margin(mid)>0:a=mid
    else:b=mid
root=(a+b)/2
q=trial(-root,corner)
eq(q[1:],wb[0,1:])
assert wb[1,0]<q[0]<wb[0,0] and margin(root-.001)>0>margin(root+.001)
out['stock']=dict(miter=m,area=area,axlePatch=patch,seatIntrusion=intrusion,
    clockwiseSeatLimit=root,seatCorner=corner,source=q,neighbors=[margin(root+j) for j in [-.001,.001]])
# Use both filed paths. No connecting segment across a missing registration.
def rail(course,key):
    paths=[A(next(c for c in cards['configuration'] if c['course']==course and c['ordinal']==i)[key][0]) for i in range(10)]
    for f,g in zip(paths,paths[1:]):eq(f[-1],g[0])
    return np.vstack([f[:-1] for f in paths]+[paths[-1][-1:]])
line=rail('here','paths')
back=rail('across','across')
eq(sign(line),back)
eq(line[0],P)
eq(line,np.linspace(line[0],line[-1],81))
T=A(world['three'])
def at(k,axis):
    t=(k-P[axis])/(line[-1,axis]-P[axis])
    assert 0<t<1
    point=P+t*(line[-1]-P)
    eq(native(back[-1]+(1-t)*(back[0]-back[-1])),point)
    return dict(card=10*t,A=point,B=sign(point))
cuts=[at(i,1) for i in [2.4,2.98,3,3.02,4]]
# Inscribed disk of the filed 16-sided Table. Test both skins.
vertices=mesh('table')
lip=vertices[vertices[:,1]==vertices[:,1].min()]
eq(len(lip),32)
eq(np.sort(np.linalg.norm(lip[:,[0,2]]-T[[0,2]],axis=1)),[.32]*16+[1.5]*16)
radius=1.5*np.cos(np.pi/16)
for row in cuts[1:4]:
    row['diskMargin']=radius-norm((row['A']-T)[[0,2]])
    row["boreMargin"]=norm((row["A"]-T)[[0,2]])-.32
    assert min(row["diskMargin"],row["boreMargin"])>0
W=A(data('twentieth/twentieth-c-relationings')['seam']['halfSections'][0]['path'][0])
def square(c,u,v):return A([c,c+4*u,c+4*u+4*v,c+4*v])
here=square(W-2*x,x,-z)
floor=here-2.4*y
eq(floor,data('nineteenth-registration')['planes'][0]['boundary'][:4])
apron=A(cards['folding']['down'])
def frame(f):
    u,v=(f[1]-f[0])/4,(f[3]-f[0])/4
    M=A([u,v,np.cross(u,v)])
    eq(M@M.T,np.eye(3))
    eq(f[2],f[0]+4*(u+v))
    return M
def change(f,g,q):return (q-f[0])@frame(f).T@frame(g)+g[0]
eq(change(apron,floor,apron),floor)
eq(change(floor,apron,change(apron,floor,line)),line)
eq(change(sign(apron),sign(floor),back),sign(change(apron,floor,line)))
# Registration by ordered corners is an algebraic comparison only.
down=at(apron[0,2],2)
assert down['A'][0]>5
out['course']=dict(cuts=cuts,apron=apron,here=here,floor=floor,apronMiss=down,
    chartRotation=frame(apron).T@frame(floor),translation=floor[0]-apron[0]@frame(apron).T@frame(floor))
# In the retained fixture W is a source endpoint, not a fitted target.
prior=local('lock-xxvi-sources')
eq(W,A(prior['alpha']['bar']).mean(0)+1.3*y)
K=W-1.3*y
eq(G,here.mean(0)-2.4*y)
eq(wa[:,0].max(),G[0]-.06)
eq(wb[:,0].max(),G[0]-.08)
eq(G+5/22*(W-G),G+5/11*z+6/11*y)
def meet(k):
    a=np.radians(9*k)
    n=np.cos(a)*z-np.sin(a)*y
    up=np.cos(a)*y+np.sin(a)*z
    t=(K-G)@n/((W-G)@n)
    Q=G+t*(W-G)
    seatward=sign(W)+(1-t)*(sign(G)-sign(W))
    eq(seatward,sign(Q))
    h=(Q-K)@up
    eq(Q,K+.4*k*x+(-.4*k)*x+h*up)
    return dict(t=t,reverse=1-t,point=Q,height=h,X=-.4*k,margin=1.2-.4*abs(k),
                finite=bool(0<=t<=1 and abs(h)<=4 and abs(.4*k)<=2))
out['wall']={k:meet(k) for k in range(-5,6)}
assert [k for k,v in out['wall'].items() if v['finite']]==list(range(-5,1))
eq(meet(0)['point'],W)
out['neighbors']=[meet(k) for k in [-.001,.001]]
assert meet(-.001)['t']<1<meet(.001)['t']
# Owner metric frames are separate comparisons. Do not attach TURN 2 to TURN 1.
for key,row in stock.items():
    e=row['charts']['A'];f=row['charts']['B']
    ca=e['cob'];cb=f['cob']
    first=ca['first_xt_lineage']
    eq(first['first_xt'],[G,W])
    eq(first['zero_to_one'],[Z,G])
    eq(first['first_xt'],native(cb['first_xt_lineage']['first_xt']))
    eq(ca['pin'],here.mean(0))
    eq(e['seat']['sacral'],P)
    eq(e['seat']['seat'],O)
    eq(e['seat']['from'],line[0])
    eq(f['seat']['from'],back[0])
    eq(e['seat']['table'],T+.02*y)
    for side,point in [('left',L),('right',R)]:
        eq(e['seat']['hips'][side],point)
        eq(f['seat']['hips'][side],sign(point))
    assert ca['turn']==row['source']['turn']==1 and row['file']['id']==key
    assert row['source']==prior[key]['subject'] and row['file']==prior[key]['file']
    assert first['fold'] is None and ca['mounting'] is None
    F=A(ca['reference'])
    eq(F,prior[key]['receiver'])
    eq(F[:2],ca['second_xt'])
    eq(ca['tail'],F.mean(0))
    for field in ('pin','second_xt','xt_to_xt','head','tail','reference'):
        eq(sign(ca[field]),cb[field])
    eq(A(ca['xt_to_xt'])[1]-ca['pin'],6*frame(F)[0])
    eq((F[:2]-ca['tail'])@frame(F).T,[[-2,-2,0],[2,-2,0]])
    # Receiver cut along III–IV remains distinct from first XT's W.
    H=F.mean(0)
    I=A(prior[key]['eye']['hit']['point'])
    def cut(s):
        a=np.radians(9*s)
        M=A([[1,0,0],[0,np.cos(a),np.sin(a)],[0,-np.sin(a),np.cos(a)]])
        moved=K+.4*s*x+(F-K)@M
        eq(K+(moved-K-.4*s*x)@M.T,F)
        n=frame(moved)[2]
        t=(moved[0]-I)@n/((H-I)@n)
        Q=I+t*(H-I)
        uv=(Q-moved[0])@frame(moved).T/4
        eq(sign(Q),sign(H)+(1-t)*(sign(I)-sign(H)))
        return dict(t=t,reverse=1-t,uv=uv[:2],inside=bool(0<t<1 and min(uv[:2])>0 and max(uv[:2])<1))
    # Same station, independent sections. A shared station need not give one contact.
    hits={k:cut(k) for k in range(-5,6)}
    assert hits[-1]['inside'] and hits[1]['t']>1
    eq(hits[0]['t'],1)
    for k in [-3,-2,-1,0]:
        hits[k]["distanceToFirstCut"]=norm(I+hits[k]["t"]*(H-I)-out["wall"][k]["point"])
        assert hits[k]["distanceToFirstCut"]>1
    room=ring['rooms'][key]
    assert room['phase']['turn']==2 and room['phase']['file']==row['file']
    assert room['receiver']==ring['rooms'][room['receiver']['file']['id']]['phase']
    D=A(room['basis']);scale=room['scale'];origin=A(room['G'])
    def place(q):return origin+scale*(q-G)@D
    pts=np.vstack([G,O,P,L,R,W,m,patch,intrusion,corner,here,floor,apron,F])
    eq((place(pts)-origin)@D.T/scale+G,pts)
    eq(place(O)-room["chair"],[.04,-.1452,0] if key=="alpha" else [0,0,-.04])
    out['owners'][key]=dict(holding=room['phase']['holding'],comparisonOnlyTurn2=room['phase'],
        peer=room['receiver'],scale=scale,chart=place(pts),seatMinusChair=place(O)-room['chair'],
        first=place(A([G,W])),second=place(F[:2]),cuts=hits,receiverOccasion=first['receiver_occasion'])
assert stock['alpha']['file']!=stock['beta']['file']
assert stock['alpha']['source']['revision']==stock['beta']['source']['revision']
assert out['owners']['alpha']['receiverOccasion']!=out['owners']['beta']['receiverOccasion']
p.with_suffix('.json').write_text(json.dumps(out,indent=2,default=lambda q:q.tolist())+'\n')
print('Two signed Files, 81 paired rail points, 11 Wall positions, 2 metric comparisons passed.')
