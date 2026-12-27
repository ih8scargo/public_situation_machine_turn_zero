"""CR-292 / 26. Continue the a7cd6767f section and LP tests on the native export."""
from pathlib import Path
import json, math, sys
import numpy as np
import mpmath as mp
from decimal import Decimal as D, getcontext
from scipy.optimize import linprog
from scipy.spatial import ConvexHull
root=Path(__file__).resolve().parent
w=json.loads((root/'witness.json').read_text())
mp.mp.dps=70
getcontext().prec=64
a=lambda x:np.array(x,float)
norm=lambda v:np.linalg.norm(v,axis=-1)
unit=lambda v:v/norm(v)
err=lambda x,y:float(np.max(abs(a(x)-y)))
def check(x,y):
    r=err(x,y);assert r<1e-12,(r,x,y);return r
rot=a([[1,0,0],[0,0,1],[0,-1,0]])
B=lambda p:a(p)@rot.T+[3,5.02,.4]
A=lambda p:(a(p)-[3,5.02,.4])@rot
def spin(points,h,t,axis=(1,0,0)):
    d=a(points)-h;u=a(axis)
    c,s=(0.,1.) if t==90 else (0.,-1.) if t==-90 else (math.cos(math.radians(t)),math.sin(math.radians(t)))
    return h+c*d-s*np.cross(u,d)+(1-c)*np.sum(d*u,axis=-1,keepdims=True)*u

C=a(w['centers']); peer=a(w['peer']); S=a(w['sections']); H=C[24]; pivot=w['pivot']
assert C.shape==(33,3) and S.shape==(33,16,3) and len(w['regions'])==8
assert w['tail']['historical_v7_points'][2:35]==w['centers']
gallery=a(w['tail']['points'])
assert len(gallery)==83 and np.array_equal(gallery[45:77],C[:32])
assert np.array_equal(gallery[77],C[0]) and not np.array_equal(gallery[77],C[32])
assert w['centers'][20:]==[i['point'] for i in w['charts']['A']['ring']]
assert w['peer'][20:]==[i['point'] for i in w['charts']['B']['ring']]
for i,g in enumerate(w['regions']):check(g['points'],C[4*i:4*i+5])
assert np.linalg.det(rot)==1 and np.linalg.det(rot*np.array([1,1,-1]))==-1
check(C[24:29],w['returnArc']);check(w['post'],[[3,0,-3],[3,6,-3]])
check(norm(S-C[:,None,:]),[.055]*8+[.035]*8)
rows=[]; sc=pivot['remainders']['scissors']
def digits(x):return mp.nstr(x,42)
def ideal(i):
    s=mp.sinpi(mp.mpf(i)/16);q=mp.cospi(mp.mpf(i)/16)
    return [3+mp.mpf('1.3')*s,mp.mpf('3.6'),-3+mp.mpf('1.3')*q]
def residual(u,v):
    return list(map(digits,(mp.mpf(x)-y for x,y in zip(u,v))))
def screen(x,h,b=False):
    dx,dy,dz=x-h
    return a([146+130*dx,150+130*dz if b else 150-130*dy])
for i,(x,y) in enumerate(zip(C,peer)):
    check(B(x),y);check(A(y),x);check(w['returned'][i],x)
    ix=ideal(i);iy=[ix[0]+3,ix[2]+mp.mpf('5.02'),mp.mpf('.4')-ix[1]]
    check(ix,x);check(iy,y)
    r=dict(index=i,tail_v7_index=i+2,galleryIndex=45+i,galleryMinusPipe=gallery[45+i]-x,region=[g['id'] for j,g in enumerate(w['regions']) if 4*j<=i<=4*j+4],
           degrees=11.25*i,A=x,B=y,idealA=list(map(digits,ix)),idealB=list(map(digits,iy)),
           nativeMinusIdealA=residual(x,ix),nativeMinusIdealB=residual(y,iy),backA=A(y),backDelta=A(y)-x,
           sourceBack=w['returned'][i],station=None,scissors=None,quarter=None)
    # Apply this view to the full native family on paper only. No new ordinary control.
    r['insetA']=screen(x,H);r['insetB']=screen(y,peer[24],True);check(r['insetA'],r['insetB'])
    r['insideCanvas']=bool(0<=r['insetA'][0]<440)
    r['depthFrom24']=x[2]-H[2]
    r['sectionIndex']=i
    r['sectionReturnError']=check(A(B(S[i])),S[i])
    r['uprightXUp']=x[:2]
    if i>=20:
        r['station']=w['charts']['A']['ring'][i-20]['id'];k=i-20
        j=52-i;v=D('.49')+D('.0375')*k;u=D('1.43')-v
        assert 52-j==i and u==D('.49')+D('.0375')*(j-20)
        assert (sc[k]['station'],sc[k]['reciprocal'],D(sc[k]['from_here']),D(sc[k]['from_across']))==(i,j,v,u)
        r['scissors']=dict(reciprocal=j,here=v,across=u,squared=v*v+u*u+D('.16'))
    if i>=24:
        r['quarter']=56-i
        assert 56-r['quarter']==i and r['quarter']!=j
    rows.append(r)
assert [r['index'] for r in rows if not r['insideCanvas']]==list(range(5,12))
assert len({round(r['insetA'][0]) for r in rows})==17
assert [i for i in range(20,33) if rows[i]['scissors']['reciprocal']==i]==[26]
assert [i for i in range(24,33) if rows[i]['quarter']==i]==[28] and rows[30]['quarter']==26
assert rows[26]['scissors']['squared']==D('1.18245')!=rows[20]['scissors']['squared']==D('1.2837')
assert rows[0]['degrees']!=rows[32]['degrees'] and C[0,0]!=C[32,0]
spans=[]
for i,j in [(0,12),(12,24),(0,20),(0,24),(20,24),(20,32),(24,32),(0,32)]:
    n=j-i;arc=mp.mpf('1.30')*n*mp.pi/16;chord=mp.mpf('2.60')*n*mp.sinpi(mp.mpf(1)/32)
    native=mp.fsum(mp.sqrt(mp.fsum((mp.mpf(x)-mp.mpf(y))**2 for x,y in zip(pair[0],pair[1]))) for pair in zip(C[i:j],C[i+1:j+1]))
    spans.append(dict(start=i,stop=j,angle=n*11.25,arc=digits(arc),chord=digits(chord),native=digits(native),nativeMinusChord=digits(native-chord)))
pairs=[]
for i in range(20,24):
    j=48-i;check(rows[i]['insetA'],rows[j]['insetA']);assert C[j,2]>C[i,2]
    pairs.append([i,j,C[j,2]-C[i,2]])
assert pivot['charts']['A']['six'][2]['point']==w['centers'][22]
frames=[];trial=C[24:29];Y=peer[24:29]
for m in (0,1,2,1,0):
    t=45*m;fa,fb=(pivot['charts'][ch]['frames'][m] for ch in 'AB')
    x=spin(trial,H,t);y=spin(Y,peer[24],t);back=spin(x,H,-t)
    check(x,[s['raised'] for s in fa['stations']]);check(y,[s['raised'] for s in fb['stations']])
    check(x[0],H);check(B(x),y);check(back,trial)
    wrong=spin(trial,a([0,0,0]),t);tangent=spin(trial,H,t,(0,0,1))
    check(tangent[-1],fa['tangent_control_28'])
    if t:assert norm(x[-1]-wrong[-1])>1 and norm(tangent[-1]-x[-1])>.5
    frames.append(dict(degrees=t,A=x,B=y,back=back,maxInverse=err(trial,back),maxChart=err(B(x),y),
                  offset28=norm(x[-1]-C[28]),rise26=x[2,1]-H[1],inset=[screen(v,H) for v in x],
                  tangentTrial=tangent[-1],wrongOrigin=wrong[-1]))
check(frames[2]['offset28'],1.30);check(frames[4]['A'],trial)
# Each sector preserves both ordered octagons. Compare with the native faces independently.
cells=[]
for i in range(20,32):
    for j in range(8):
        k=(j+1)%8
        cells.append(dict(id=f'cb:yt-pipe/cell/{i}/{j}/face/',corners=S[i:i+2,[j,k,k+8,j+8]].reshape(8,3)))
w['cells']=cells;R=C[20:]
check([q['corners'] for q in cells],w['faces'])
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

contact=[]
for t in [0,.01,6.84,6.85,45,90]:
    g=interface(t);z=intersect(t)
    if t:
        src=next(i for i in pivot['ring_stock_trials'] if i['angle']==t)
        assert src['six_interference'] and (z['status']=='overlap')==src['eight_interference']
    contact.append(dict(joint24=g,eight=z))
# Project onto each finite plane, clamp to polygon edges, include both cuts and bore.
def distances(q,c,offset,cut=None):
    best=None
    for i,row in enumerate(c):
        for j in ([0] if cut else [2,4]+([0] if i<8 else [])+([1] if i>=len(c)-8 else [])):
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

miss=[]
for k,t in enumerate((0,45,90)):
    fa=pivot['charts']['A']['frames'][k];fb=pivot['charts']['B']['frames'][k]
    for name,q0 in zip(('trial','reference','opposite'),([4.565,.395,-3],[4.565,.4,-3],[4.565,.405,-3])):
        q=spin(q0,H,t);check(q,fa['half'][name]);check(B(q),fb['half'][name]);check(spin(q,H,-t),q0)
        d=dict(angle=t,source=name,A=q,B=B(q),first=distances(q,eight[:1],64,True),
               annulus=distances(q,eight[:8],64,True),fixed=distances(q,eight,64),
               moving=distances(q,spin(seventh,H,t),32),six=distances(q,six,0))
        if name=='trial':
            for key in ['fixed','moving']:
                result=fa[key+'_slice'];check(d[key]['gap'],result['distance'])
                check(d[key]['point'],result['point'])
                d[key]['producerFace']=result['address']
                # The corner is a member of both end and outer faces. Test actual shared edge.
                row=d[key]['id'].split('/')
                assert result['address'].split('/')[:-1]==row[:-1]
                assert {row[-1],result['address'].split('/')[-1]}=={'1','2'}
                idx=(int(row[2])-20)*8+int(row[3])
                u,v=cells[idx,[4,5]]
                if key=='moving':u,v=spin([u,v],H,t)
                e=v-u
                check(u+e*np.clip(((result['point']-u)@e)/(e@e),0,1),result['point'])
        miss.append(d)
check(miss[6]['A']-miss[7]['A'],[0,0,.005]);check(miss[6]['B']-miss[7]['B'],[0,.005,0])
check(norm(miss[6]['A']-miss[8]['A']),.01)
assert w['carrier']['A']['cob'][0]['mounted_contact']==None
check(norm(a(w['carrier']['A']['cob'][0]['delta'])),.01)
eye=w['eyeBar'];left,right=a(eye['ordered_bar']);head=a(eye['head'])
assert head[0]>right[0];check(norm(head-right),eye['finite_head_miss'])
check(eye['eye'],w['eye']);check(eye['offset'],[0,0,-2]);check(eye['stock_offset'],[0,0,-1.99])
assert eye['mounted_ribbon_joint'] is None
remainder=D('1.34')-D('.15')*D('.49')/D('1.2837').sqrt()-D('1.275')
assert abs(remainder-D(pivot['remainders']['head_x_remainder']))<D('1e-45')
for ch in 'AB':
    check(w['charts'][ch]['walk']['u13']['purchase'],.5)
    assert w['charts'][ch]['walk']['u13']['point']!=w['charts'][ch]['gauge']['sample_42']['point']
for own in w['owners'].values():
    l0,l1=a(own['line']);check((l0+l1)/2,own['reference'])
    # The elected point in each local chart is independent of the origin of the Line.
    assert norm(a(own['reference'])-own['point'])>0 and own['first_missing']
proof=w['proof'];successor=proof['successor'];term=proof['term']
assert term['region']['pocket']==proof['first']['pocket'] and term['region']['turn']==0
assert successor['predecessor']['occasion']==proof['first']['sequence']==4 and successor['occasion']==5
assert successor['materialReceipt'] is None and term['count']==len(w['inscription'])==28
join=successor['through']
for u in ['from','toward']:
    check(B(join[u]),join[u+'B']);check(A(join[u+'B']),join[u])
for i in range(10):
    here,across=w['cards'][i],w['cards'][10+i]
    assert here['reciprocal']==across['id'] and across['reciprocal']==here['id']
assert [k['index'] for k in w['computatorium']['rail']['stations']]==list(range(10))
r=dict(executable=w['executable'],revision=w['pipeRevision'],tolerance=1e-12,stations=rows,spans=spans,
        seam32minus0=C[-1]-C[0],maxCornerOffset=norm(S[0]-S[32]).max(),sharedPixels=pairs,journey=frames,
        sectionTrials=contact,finite=miss,headX=remainder,ideal26Remainder=digits(mp.mpf('.5')-mp.mpf('1.3')*mp.sinpi(mp.mpf(1)/8)))
data=json.dumps(r,ensure_ascii=False,allow_nan=False,default=lambda x:x.tolist() if hasattr(x,'tolist') else str(x),indent=1)+'\n'
(root/'dial.json' if len(sys.argv)<2 else Path(sys.argv[1])).write_text(data)
print('33 addresses, 8 runs, two reflections, both signed returns, 96 cells, stock & receiver controls passed')
print('24, EIGHT',[(v['joint24']['angle'],v['eight']['status'],v['eight']['margin']) for v in contact])
print(miss[6]);print('26 remainder',r['ideal26Remainder'])
