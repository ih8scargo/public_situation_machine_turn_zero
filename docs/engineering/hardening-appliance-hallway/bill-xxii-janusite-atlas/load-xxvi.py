"""CR-129. Python + NumPy, no live material. Row vectors in native EX-TENTS."""
from pathlib import Path
import json
import numpy as np
p=Path(__file__).resolve()
def read(k):return json.loads(p.with_name(k+'.json').read_text())
A=lambda q:np.asarray(q,dtype=float)
norm=np.linalg.norm
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
x,y,z=np.eye(3)
root=np.sqrt(2.)
out=(y+z)/root
D=A([x,-z,y])
def sign(q):return A(q)@D+[3,5.02,.4]
def unit(v):return v/norm(v)
def gauge(v):
    i,j,k=v
    c=A([i,j-k,root*k])
    eq(c@A([x,y,out]),v)
    return c
def turn(a):
    c,s=np.cos(np.radians(a)),np.sin(np.radians(a))
    return A([[1,0,0],[0,c,s],[0,-s,c]])
def gap(q,base,direction):
    t=(q-base)@direction
    return [t,norm(q-base-t*direction)]
src=read('load-xxvi-sources')
seat=read('seat-cob-xxvi-sources')
seated=read('seat-cob-xxvi')
ring=read('ring-xxvi')
K=A([3,1.1,-1])
W=K+1.3*y
S=A(ring['S'])
COB=A(ring['cob']['point'])
assert np.isclose(norm(COB-S),4.5*root)
result=dict(owners={},opposed={},mount=None,load=None,arrival=None)
def opposed(l,r):
    L=K+(-2+.4*l)*x
    R=K+(2+.4*r)*x
    a=L-4*y@turn(9*l)
    b=R-4*y@turn(9*r)
    n=unit(np.cross(R-L,a-L))
    signed=(b-L)@n
    eq(signed,4*np.sin(np.radians(9*(r-l))))
    eq((sign(b)-sign(L))@(n@D),signed)
    eq((b-R)@turn(-9*r),-4*y)
    eq((a-L)@turn(-9*l),-4*y)
    return dict(left=a,right=b,normal=n,signed=signed,vector=signed*n,span=norm(R-L))
pairs=result['opposed']
for d in range(-3,4):pairs[d]=opposed(-d,d)
for d in [-1,1]:
    eq(pairs[d]['signed'],d*(np.sqrt(5)-1))
    eq(pairs[3*d]['signed'],d*(np.sqrt(5)+1))
    eq(pairs[3*d]['signed']-pairs[d]['signed'],2*d)
v=pairs[3]['vector']-pairs[1]['vector']
eq(norm(v),np.sqrt(12-8*np.cos(np.radians(18))))
eq(pairs[3]['vector']@turn(18)-pairs[1]['vector'],2*pairs[1]['normal'])
motion=pairs[3]['right']-pairs[1]['right']
result['comparison']=dict(normalDifference=v,length=norm(v),rightTravel=motion,ordered=gauge(motion),
                          alongOUT=motion@out,perpendicular=norm(motion-(motion@out)*out))
for name,row in src.items():
    a,b=[row['charts'][s] for s in 'AB']
    crosses=a['halves']
    before,C,after=[A(q['center']) for q in crosses]
    along=A(crosses[1]['onward'])
    lateral=np.cross(along,y)
    frame=A([along,y,lateral])
    eq(frame@frame.T,np.eye(3))
    eq([before,after],[C-.5*along,C+.5*along])
    eq(C,S+2*y+2*z)
    eq(COB,C+2.5*root*out)
    eq(C,W+1.23*y)
    eq(a['fifth']['pointingable']['origin'],W)
    eq(row['pointing']['outComparison'],[W,W+.5*out])
    eq(row['pointing']['reciprocalComparison'],[W,W-.5*out])
    for f,h in zip(crosses,b['halves']):
        q=A(f['vertices'])
        eq(sign(q),h['vertices'])
        coords=(q-f['center'])@frame.T
        eq(coords[:,0],np.zeros(4))
        eq(coords[:,1],[-.01,-.01,.01,.01])
        eq(abs(coords[:,2]),[.06]*4)
    through=A([C-.01*root*out,C+.01*root*out])
    eq((through-C)@y,[-.01,.01])
    assert max(abs((through-C)@lateral))<.06
    assert max(abs((through-C)@along))<.5
    # Actual first and last Road legs. The two terminal reservations keep distinct origins.
    last=A(row['tail']['point'])
    road=A(row['road']['path'])
    eq(last,road[-1])
    eq(row['tail']['from'],road[-2])
    eq(row['tail']['direction'],unit(last-road[-2]))
    here=A([last-.01*unit(last-road[-2]),last])
    there=A([a['glass']['from'],a['glass']['toward']])
    eq(sign(there),[b['glass']['from'],b['glass']['toward']])
    eq(last,row['head']['toward'])
    eq(last,row['needles']['toward']['point'])
    eq(last,a['tail'])
    eq(row['needles']['entry'],a['pin'])
    assert row['needles']['acquired'] is None
    assert a['fifth']['fifthPoint'] is None and a['following']['tip'] is None
    assert a['fifth']['establishedAt']==seat[name]['charts']['A']['cob']['first_xt_lineage']['receiver_occasion']
    F=A(a['following']['fifth'])
    eq(sign(F),b['following']['fifth'])
    # Continuous boundary of the actual HALF centerline, then its full clipped rectangular stock.
    wallLimits=[]
    for reach,low in [(.5*along[2],2.53),(.5*along[2]+.06*along[0],2.52)]:
        k=np.degrees(np.arctan(reach/low))/9
        margin=lambda h:reach-low*np.tan(np.radians(9*h))
        eq(margin(k),0)
        assert margin(k-.001)>0>margin(k+.001)
        wallLimits.append([k,margin(k-.001),margin(k+.001)])
    # Keep the Needle origin and calculate the signed bearing required to aim at seated TWO.
    aim=unit(S-last)
    axis=A(row['needles']['toward']['axis'])
    toward=-axis
    angle=np.degrees(np.arctan2(norm(np.cross(toward,aim)),toward@aim))
    eq(last+norm(S-last)*aim,S)
    eq(sign(last)+norm(S-last)*(aim@D),sign(S))
    eq(gap(S,last,aim)[1],0)
    atH=dict(needed=aim,receiverComponents=A(row['needles']['toward']['basis'])@aim,
        extent=norm(S-last),fromInwardNormalDegrees=angle,unturned=gap(S,last,toward),
        fromReversedTail=gap(S,last,-A(row['tail']['direction'])),unused=6-norm(S-last))
    eq(aim,-A([11,0,9])/np.sqrt(202))
    eq(norm(S-last)*aim@D,sign(S)-sign(last))
    # First intersection with working Wall along H→S, in the finite upper reference.
    t=(K[2]-last[2])/aim[2]
    cut=last+t*aim
    assert 0<t<norm(S-last) and cut[0]>5
    atH.update(wall=cut,wallExcess=cut[0]-5)
    # Compare with every rigid position without moving the seated target or electing WIDTH.
    atH['positions']={}
    for k in range(-5,6):
        normal=z@turn(9*k)
        t=(K-last)@normal/(aim@normal)
        Q=last+t*aim
        reach=Q[0]-5-.4*k
        height=(Q-K)@(y@turn(9*k))
        eq(sign(S)-(norm(S-last)-t)*(aim@D),sign(Q))
        assert t<0 or reach>0
        atH['positions'][k]=[t,reach,height]
    # Continuous failure on [-5,5]. Right excess decreases strictly even at 45 degrees.
    assert (11/9)*.53*2*np.pi/20<.4
    stop=np.degrees(np.arctan((last[2]+1)/.53))/9
    atH.update(lastForward=stop,leastForwardExcess=last[0]-5-.4*stop)
    assert atH['leastForwardExcess']>0
    # The Through ray in the corridor frame passes inside each actual stock section.
    # Check both side walls of ONE, never scaling or replicating the stock.
    eq(norm(after-before),1)
    for f in crosses:
        coords=(A(f['vertices'])-C)@frame.T
        assert abs(coords).max()<=.5+1e-9
    # With the fixed Eye no ONE-side enlargement or change of chair can absorb the difference.
    seatBase=A(seat[name]['charts']['A']['seat']['sacral'])
    hips=seat[name]['charts']['A']['seat']['hips']
    hip=A([hips['left'],hips['right']])
    eq(norm(hip[1]-hip[0]),.35)
    eq(seatBase[1],K[1])
    for cut in [here,there]:
        eq(norm(cut[1]-cut[0]),.01)
        eq((sign(cut)-[3,5.02,.4])@D.T,cut)
    ticks={}
    for direction,tick in row['ticks'].items():
        s=1 if direction=='forward' else -1
        identity=tick['source']
        assert identity['file']==row['file'] and identity['authored_revision']==row['revision']
        assert identity['road_revision']==row['road']['registration'] and identity['holding']=='personal'
        assert identity['turn']==a['fifth']['openingMaterial']['turn']==1
        assert tick['arrival'] is None
        m=A(tick['displacement']['world'])
        coeff=tick['displacement']['ordered']
        eq(gauge(m),[coeff[key] for key in ['across','up_by','out_by']])
        eq(norm(m),.9/2/120**2)
        eq(tick['point']['a'],tick['origin']+m)
        eq(sign(tick['point']['a']),tick['point']['b'])
        eq(A(tick['point']['a'])-m,tick['origin'])
        if s<0:
            eq(tick['origin'],last)
            eq(320*m,here[0]-here[1])
        ticks[direction]=dict(motion=m,coefficients=gauge(m),alongOUT=m@out,offAxis=norm(np.cross(out,m)))
    # Fixed Screen, applied only as a diagnostic line. Test the native tilted rail.
    wall={}
    for k in range(-3,4):
        normal=z@turn(9*k)
        t=(K-C)@normal/(along@normal)
        Q=C+t*along
        h=(Q-K)@(y@turn(9*k))
        wall[k]=dict(t=t,h=h,inside=bool(abs(t)<=.5 and abs(h)<=4 and abs((Q-K)@x-.4*k)<=2))
    assert [k for k,q in wall.items() if q['inside']]==[0]
    # Signed inverse owner placement including the retained Chair offset.
    room=ring['rooms'][name]
    U=A(room['basis']);G=A([3,0,-3])
    path=np.vstack([S,C,COB,through,here,there,F])
    placed=room['G']+room['scale']*(path-G)@U
    eq(G+(placed-room['G'])@U.T/room['scale'],path)
    for lo,hi in row['pan'][:1]:
        intrusion=A(seated['stock']['seatIntrusion'])
        assert np.all(intrusion>lo) and np.all(intrusion<hi)
    result['owners'][name]=dict(aim=atH,wallLimits=wallLimits,hipChord=norm(hip[1]-hip[0]),sacralToW=norm(W-seatBase),through=through,here=here,there=there,hereB=sign(here),
        thereB=sign(there),separation=norm(last-there[1]),wall=wall,ticks=ticks,
        loadCourse=[COB,C,S],reverseSix=COB-6*out,shortfall=norm(S-COB)-6,
        distancesFromCrossing={k:gap(q,C,-out) for k,q in dict(SeatEye=S,FIFTH=F,Needle=last,Cross=W,Glass=there[1]).items()},
        seatedFromFifth=norm(S-F),fromCross=norm(S-C),roomComparison=placed)
assert src['alpha']['revision']!=src['beta']['revision']
p.with_suffix('.json').write_text(json.dumps(result,indent=2,default=lambda v:v.tolist())+'\n')
print('Both signed openings, paired terminal cuts, four OAG ticks, seven folded positions and clearance passed.')
