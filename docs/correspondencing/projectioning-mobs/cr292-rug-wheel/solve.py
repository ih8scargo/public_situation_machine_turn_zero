"""CR-292 geometry replay. Python 3 standard library. No browser, account or network."""
from pathlib import Path
from math import dist, pi, sin, cos, hypot, sqrt
from itertools import accumulate
from decimal import Decimal
import json

here=Path(__file__).resolve().parent
W=json.loads((here/'witness.json').read_text())
A,B=(W['charts'][c] for c in 'AB')
def add(a,b):return [x+y for x,y in zip(a,b,strict=True)]
def sub(a,b):return [x-y for x,y in zip(a,b,strict=True)]
def mul(q,a):return [q*x for x in a]
def dot(a,b):return sum(x*y for x,y in zip(a,b,strict=True))
def cross(a,b):return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
def unit(a):return mul(1/hypot(*a),a)
def V(p):x,y,z=p;return [x,z,-y]
def toB(a):return add(V(a),[3,5.02,.4])
def toA(a):x,y,z=a;return [x-3,.4-z,y-5.02]
def expect(a,b,t=1e-10):
    e=dist(a,b) if isinstance(a,(tuple,list)) else abs(a-b)
    assert e<t,(a,b,e)
def departure(points):
    a,b,c,d=points
    return dot(unit(cross(sub(b,a),sub(c,a))),sub(d,a))
def signed_face(P):
    a,b,c,d=P
    normal=unit(cross(sub(b,a),sub(c,b)))
    edges=[sub(P[(i+1)%4],p) for i,p in enumerate(P)]
    assert all(dot(cross(e,edges[(i+1)%4]),normal)>1e-9 for i,e in enumerate(edges))
    expect(dot(normal,sub(d,a)),0,1e-9)
    return normal

C=W['civic'];I=[8,11,16,23]
assert W['inscription'].replace(' ','')==''.join(x['name'] for x in C)=='THEPUBLICSITUATIONMACHINE'
assert [x['index'] for x in C if x['name']=='I']==I
assert [x['index'] for x in C if x['word']=='SITUATION']==list(range(10,19))
assert [q['id'] for q in C]==['inscription-letter-'+str(i) for i in range(1,26)]
for c in C:expect(c['point'],c['trial'])
P=W['coil'];steps=[0]+list(accumulate(dist(a,b) for a,b in zip(P,P[1:])))
expect(W['length'],steps[-1]);assert len(P)==145
def prefix(t):
    d=steps[-1]*t
    k=next((i for i,y in enumerate(steps[1:]) if y>=d),143)
    return add(P[k],mul((d-steps[k])/(steps[k+1]-steps[k]),sub(P[k+1],P[k])))
for i,p in enumerate(P):
    # Filed direction is the reverse of prepared NEXT.
    theta=i*2*pi/96
    expect(p,[3+1.5*cos(theta),-i/96,-3+1.5*sin(theta)])
    expect(prefix(i/144),p)
    expect(toA(toB(p)),p)
assert I!=[8,11,16,8]
for case,points,z in [('civic',[C[i-1]['point'] for i in I],-.9053559326390332),
        ('placed',[prefix((i-.5)/25) for i in I],.8713408778475663)]:
    expect(departure(points),z)
    expect(departure(list(map(toB,points))),z)
    expect(departure([points[i] for i in [2,1,0,3]]),-z)
    print(case,'fourth departure',departure(points),'parallelogram',dist(add(points[0],points[2]),add(points[1],points[3])))
for D in (2,4,8):
    rows={x['i']:x for x in W['bands'][str(D)]}
    for i,x in rows.items():
        expect(x['p'],prefix((i-.5)/25))
        assert x['id']==C[i-1]['id'] and x['invalid']+len(x['accepted'])==4*D
        for f in [x['front'],x['rear']]+x['accepted']:
            q=f['ordered_four']; n=signed_face(q)
            expect(n,f['normal'])
            expect(V(n),signed_face(list(map(toB,q))))
            expect(signed_face([q[j] for j in [2,1,0,3]]),mul(-1,n))
        a,u,n=x['glyph']['basis']
        expect(cross(a,u),n);expect(dot(a,u),0)
    expect(rows[18]['edge'][1],rows[19]['edge'][0])
    gap=dist(rows[18]['toes'][1],rows[19]['toes'][0])
    expect(gap,{2:.253790793650498,4:.295837492391425,8:.319059502739062}[D])
    t=7/24;k=int((t-.28)*25*D);lo=.28+k/(25*D);hi=lo+1/(25*D)
    a,b=prefix(lo),prefix(hi);linear=add(a,mul((t-lo)/(hi-lo),sub(b,a)))
    print(D,'I side passes',sum(len(rows[i]['accepted']) for i in I),'Toe gap',gap,'nearest',min(dist(a,P[42]),dist(b,P[42])),'blend',dist(P[42],linear),'glyph plane',departure([rows[i]['glyph']['point'] for i in I]))
expect(departure([rows[i]['glyph']['point'] for i in I]),1.50349349168287)
for j,(x,y) in enumerate(zip(A['ring'],B['ring'],strict=True)):
    assert x['id']==y['id']=='cb:yt-pipe/station/'+str(20+j)
    expect(toB(x['point']),y['point']);expect(x['azimuth'],225+j*11.25)
assert len(A['ring'])==13 and W['station']==26
for q in A['gauge']['comparisons']:expect(q['radial_gap'],.2)
expect(P[42],A['gauge']['sample_42']['point']);expect(P[72],A['gauge']['u13']['point'])
expect(dist(P[42],P[45]),.2957072888608985)
expect(toB(W['compare']['A']['held']['point']),W['compare']['B']['held']['point'])
expect(dist(W['compare']['A']['held']['point'],W['compare']['A']['held']['reference']),.0425)
assert W['refusal_count']==14
print('I8 at 42,45',P[42],P[45],'U13',P[72])
t=W['table'];p=A['five']['point'];direction=unit(A['five']['offset'])
for e in (0,.01,.02):
    v=mul(e,direction);q=add(p,v);expect(v[1],e/2);expect(V(v)[2],-e/2)
    expect(sub(q,v),p);expect(toA(toB(q)),q)
    r=hypot(q[0]-6,q[2]+2);assert r>t['radius'] and q[1]>t['top']
    print('OUT',e,'rise height tangential radial miss',v[1],q[1]-t['top'],hypot(v[0],v[2]),r-t['radius'])
for p in W['pivots'].values():expect(p['body']['camera'],W['camera']);expect(p['panel']['camera'],W['camera'])
for q in W['wrist'].values():expect(q['inverse'],0);expect(q['from'],W['wrist']['0']['from'])
expect(W['axis']['sacralFromSeat'],[0,.1,-.175]);expect(dist(W['camera'],W['light']),sqrt(9+2.37**2+1))
print('Offset treated as point adds',dist(toB([1,0,0]),V([1,0,0])))
for i,g in enumerate(W['cuts'],1):
    expect(g['inverse_error'],0)
    for j,q in enumerate(g['pockets']):
        hit=q['cut'].get('state')=='crossing'
        assert hit==(i in (5,6))
        if not hit:continue
        u=sub(q['center'],W['eye']);r=u[0]/-u[2]
        for side,d in [('entry',.34),('exit',.4)]:
            expect(q['cut'][side]['point'],[3+r*d,1.63,-3-d])
        original=[3+r*.39,1.63,-3.39]
        for d in (.34,.36,.38,.39,.4):
            for x in (3+r*d,original[0]):
                trial=[x,1.63,-3-d];screen=[x,d+.06,-1]
                assert abs(x-3)>.06 and 1<=x<=5 and .40<=screen[1]<3.54
                inverse=[screen[0],trial[1],-3-(screen[1]-.06)]
                expect(inverse,trial);expect(sub(inverse,sub(trial,original)),original)
        margin=.01-(.13-.09975)*.4/(-u[2])
        assert margin>0
        assert g['probes'][7*j+3]['state']=='crossing' and not g['probes'][7*j+5]['state']
        print('CAP',i,j+1,'upper .00025 rear',margin)
for a,b in [('1.23','1.32'),('0.02000001','0.02000002'),('-.21','.409'),('.3','.3')]:
    delta=abs(Decimal(a)-Decimal(b)); print('pair',a,b,'px',delta*56,'swap',delta*Decimal(2).sqrt())
print('Signed source checks passed.')
assert [r['letters'] for r in W['references']]==[25,26]
assert [len(s) for s in W['references'][1]['centering']]==[13,0,13]
assert W['extent']['ordered_signed_measure'] is None
assert [round(r['extent']/.02) for r in W['stack']]==[3,2,3]
for chart in 'AB':
    E=W['e'][chart]['return_course']
    assert E['signed_inverse']==E['signed'][::-1]
    assert E['predecessor_pin'] is E['succeeding_xt'] is E['detent'] is None
    expect(E['signed'][1],W['e']['A']['return_course']['signed'][1] if chart=='A' else toB(W['e']['A']['return_course']['signed'][1]))
Q=[r['points'] for r in W['joins']]
print('Four consecutive source gaps',[dist(v[-1],w[0]) for v,w in zip(Q,Q[1:])])
expect(dist(Q[0][-1],Q[1][0]),2.4)
assert all(abs(dist(*line)-6)<1e-10 for line in Q[1:])

# December 27 continuation. Angles use a right-handed convention about A +Y.
from math import asin, tan, radians, degrees
def plus_y(v,a):
    x,y,z=v
    c,s=cos(a),sin(a)
    return [c*x+s*z,y,c*z-s*x]
def bounds(points):
    return [[fn(v) for v in zip(*points)] for fn in (min,max)]
def inside(b,p):
    return all(u-1e-12<=v<=w+1e-12 for u,v,w in zip(*[b[0],p,b[1]]))
def midpoint(a,b):return mul(.5,add(a,b))
def center(q):return [sum(v)/len(q) for v in zip(*q)]
def chart(p):return dict(A=p,B=toB(p),error=dist(p,toA(toB(p))))
def assert_chart(p):expect(toA(toB(p)),p)
def cut(start,direction,face):
    a,b,c,d=face
    u,v=sub(b,a),sub(d,a)
    n=unit(cross(u,v))
    t=dot(n,sub(a,start))/dot(n,direction)
    p=add(start,mul(t,direction))
    uv=[dot(sub(p,a),e)/dot(e,e) for e in [u,v]]
    return dict(t=t,point=p,uv=uv,inside=all(0<=s<=1 for s in uv),forward=t>=0)
G,S,E=W['body']['foot'],W['seat'],W['eye']
H=W['here']['here']
L=midpoint(*W['seam'])
r=dist(*W['seam'])/2
expect(r,2);expect(G,[3,0,-3]);expect(L,[3,1.1,-1])
expect(H['center'],add(G,[0,2.4,0]))
g4=[sub(p,sub(H['center'],G)) for p in H['corners']]
mid=[midpoint(g4[i-1],g4[i]) for i in range(4)]
expect(signed_face(g4),[0,1,0])
def up(p):
    x,y,z=sub(p,G)
    return add(L,[x,-z,y])
def down(p):
    x,y,z=sub(p,L)
    return add(G,[x,z,-y])
for p in g4+mid:
    expect(down(up(p)),p)
    expect(dist(p,G),r if p in mid else r*sqrt(2))
    assert_chart(p)
expect(up(mid[0]),W['seam'][0])
expect(up(mid[2]),W['seam'][1])
stock=W['stock'];fore=A['fore']['forward']
assert list(map(toB,fore))==B['fore']['forward'] or max(dist(toB(x),y) for x,y in zip(fore,B['fore']['forward']))<1e-12
expect(dist(*fore),.12);expect(dist(center(fore),G),.06)
rp=W['computers']['rp-computer']; rpbox=bounds([p for path in rp['paths'] for p in path])
expect(rpbox[0],[2.6,.12,-3.4]);expect(rpbox[1],[3.4,.85,-2.6])
# Compare the full paths, not just their center. Every line segment is inside the convex hull.
radial_max=max(hypot(x-G[0],z-G[2]) for path in rp['paths'] for x,y,z in path)
assert radial_max<1.15<r
assert min(p[1] for path in rp['paths'] for p in path)>0
assert max(dist(p,G) for p in fore)<r
expect(W['scene']['seat-underside']['origin'],[3,1.04,-3])
expect(stock['cb:seat'][0][1]-stock['cb:square-axle'][1][1],.10)
assert W['cylinder']['installed'] is None
assert W['volume']['diameter']==6 and W['volume']['base']!=G
# Source-preserving upright comparison and optical intersections.
monitor=stock['cb:monitor'];M=E[:2]+[monitor[0][2]]
C=[W['cob'][0],E[1],W['cob'][2]]
h=W['head']['openingCenter']; old=cut(M,[0,0,1],W['head']['opening'][:4])
assert old['t']<0 and not old['inside']
expect(dist(M,C),2.51);expect(sub(toB(C),toB(M)),[0,2.51,0])
assert inside(monitor,M) and not inside(stock['cb:glass'],M)
expect(E[1]-center(monitor)[1],-.77)
# Quarter-turn tests. A point on the pan is not a free-bearing witness.
P0=W['sacral'];pivot=[G[0],P0[1],G[2]]
def turn(p,a):return add(pivot,plus_y(sub(p,pivot),a))
orbit=[]
for i in range(5):
    a=i*pi/2
    p=turn(P0,a); f=plus_y([0,0,1],a)
    expect(turn(p,-a),P0);expect(dist(p,pivot),.175)
    expect(turn(E,a),E);expect(plus_y(f,-a),[0,0,1])
    assert inside(stock['cb:seat'],p) and not inside(stock['cb:seat-back'],p)
    orbit.append(dict(deg=i*90,p=chart(p),eye=chart(E),co=f,compensated=plus_y(f,-a),error=dist(turn(p,-a),P0)))
expect(dist(orbit[0]['p']['A'],orbit[2]['p']['A']),.35)
expect(orbit[-1]['p']['A'],P0)
# Pan rotated beneath fixed back. The projected corner enters its footprint.
corner=turn([3.35,1.1,-3.35],pi/4)
assert corner[2]<stock['cb:seat-back'][0][2]
assert inside(stock['cb:seat-back'],[corner[0],1.1,-3.37])
assert stock['cb:seat'][1][1]==stock['cb:seat-back'][0][1]
T,K=W['body']['chord'];delta=sub(S,K)
expect(add(T,delta),G);expect(sub(S,delta),K);expect(sub(K,T),[0,1,0])
assert all(f['contact'] is None for f in W['body']['feet'])
radius=max(dist(p,W['nativeCob']['point']) for path in W['nativeCob']['paths'] for p in path)
expect(radius,.19)
# Finite NINTH. Front face read in signed coordinates, not DOM pixels.
n=W['ninth']; O=n['origin']; flat=n['readable']['corners'];bb=bounds(flat)
w,hf=[(b-a)/2 for a,b in zip(*bb)][:2]
expect(center(flat),O);expect(w,.85);expect(hf,.37)
expect(signed_face(flat),n['readable']['normal'])
clip=[[O[0]+i*sqrt(w*w-hf*hf),O[1]+j*hf,O[2]] for j in [-1,1] for i in [-1,1]]
for q in clip:
    expect(dist(q,O),w);assert inside(bb,q)
    assert_chart(q)
for i in range(360):
    a=radians(i)
    q=add(O,[-hf*cos(a),hf*sin(a),0]);assert inside(bb,q)
    local=[dot(sub(q,O),e)*r/hf for e in n['readable']['basis'][:2]]
    expect(add(G,[local[0],0,-local[1]]),add(G,[r*cos(a),0,-r*sin(a)]))
ap=[cut(E,sub(n['eighth_reference'],E),face) for face in n['aperture']]
assert all(t['inside'] and t['forward'] for t in ap)
assert not cut(E,sub(n['eighth_reference'],E),flat)['inside']
expect(ap[1]['point'][2]-ap[0]['point'][2],.12)
# Reciprocal surface retains material order. Only the parameter frame reverses.
wall=W['wall']['face'];u,v,normal=wall['basis']
expect(signed_face(wall['corners']),normal);expect(center(wall['corners']),wall['center'])
rear=[mul(-1,u),v,mul(-1,normal)]
expect(cross(*rear[:2]),rear[2])
for p in wall['corners']:
    b=sub(p,wall['center']);s=[dot(b,x) for x in wall['basis']]
    expect([dot(b,x) for x in rear],[-s[0],s[1],-s[2]])
    expect(hypot(*s),.45*sqrt(2))
    assert_chart(p)
# TENTH and banked-UP rehearsal in their own charts.
def half(p):return [8-p[0],4-p[1]]
for p in [[0,0],[4,0],[4,4],[0,4],[4,2],[.125,.375]]:expect(half(half(p)),p)
expect(half([4,2]),[4,2])
for q in W['sample']:
    t,y=q['tangent'],q['up'];expect(dot(t,y),0);expect(hypot(*t),1);expect(hypot(*y),1)
q=W['sample'][1];expect(q['up'][0],-.03228780701204363)
assert len(set(s['up'][0] for s in W['sample']))==3
def rotate(d,y,a):
    return add(add(mul(cos(a),d),mul(sin(a),cross(y,d))),mul(dot(d,y)*(1-cos(a)),y))
t,y,o=q['tangent'],q['up'],q['point'];x=cross(y,t)
sample4=[add(o,add(mul(i,x),mul(j,t))) for i,j in [(-2,2),(2,2),(2,-2),(-2,-2)]]
for axis in [y,t]:
    for p in sample4:
        expect(add(o,rotate(rotate(sub(p,o),axis,pi/2),axis,-pi/2)),p)
expect(rotate(t,y,pi/2),x);expect(rotate(t,t,pi/2),t)
for cid,c in W['carrier'].items():
    expect(c['four_i']['departure'],.8713408778475663)
    assert c['four_i']['coplanar'] is False and c['cob'][0]['mounted_contact'] is None
    expect(c['cob'][0]['up'],.005)
assert W['emerging']['mounted_e'] is None and W['emerging']['outgoing_course'] is None
cards={x['id']:x for x in W['cards']}
assert len(cards)==20 and len(W['cuts'])==8
for k,v in cards.items():assert cards[v['reciprocal']]['reciprocal']==k
for name,row in W['owners'].items():
    assert name[-1].upper()==row['original_chart'] and row['pocket']==row['face']['source']
    assert_chart(row['point'])
    assert dist(row['point'],row['reference'])>0
assert dist(toA(W['owners']['local-b']['point']),W['owners']['local-a']['point'])>.03
# Full-precision derived readings embedded in the paired browser study.
result=dict(ground=g4,mids=mid,upright=list(map(up,g4)),center=L,orbit=orbit,corner=corner,
    monitor=M,ch=C,old=old,headOffset=sub(h,M),box=rpbox,rpMax=radial_max,reverse=rear,
    clip=clip,visible=2*asin(hf/w)/pi,ap=ap,radius=radius,bankSquare=sample4,
    translation=delta,lowGap=K[1]-radius-W['table']['top'],camera=W['camera'])
# Continue with the registered ground circle and native parent.

# Audit the filed ground radius against both trials. Rigid rotation cannot scale a rim.
ground=W['footCircle']['A']; expect(ground['center'],G);expect(ground['radius'],1.5)
expect(W['footCircle']['B']['center'],toB(G))
rg=ground['radius']
for m in mid:
    expect(dist(m,G)-rg,.5)
    native=add(G,mul(rg/r,sub(m,G)))
    expect(dist(up(native),L),rg)
    expect(add(G,mul(rg/r,sub(down(up(m)),G))),native)
# Upright plane and parent are at Z=-1. Test the original before choosing display scale.
y0=W['parent'][0][1];low=L[1]-r;top=L[1]+r
cuts=[[L[0]+sign*sqrt(r*r-(L[1]-y0)**2),y0,L[2]] for sign in (-1,1)]
for q in cuts:expect(dist(q,L),r)
expect(y0-low,1.3);expect(bb[0][1]-top,.44)
result.update(groundRadius=rg,rawCuts=cuts,parentLoss=y0-low,flatGap=bb[0][1]-top,
              nativeToUpright=r/rg,groundToFit=hf/rg)
for a in W['owners'].values():
    p=a['reference']
    for dim,u,d in zip([.30,.20],a['face']['basis'],a['address']):
        p=add(p,mul(dim*d,u))
    expect(p,a['point'])
# Check the retained column and two cap contours, independent of the lower Door.
wheel=W['wheel'];hub=wheel['wheel'];cap=midpoint(wheel['outer'][0],wheel['outer'][16])
expect(sub(cap,hub),[0,0,.12])
def project(p):
    return add(E,mul((O[2]-E[2])/(p[2]-E[2]),sub(p,E)))
for name,radius in [('outer',.17),('ring',wheel['bore'])]:
    for p in wheel[name]:
        expect(dist(p,cap),radius)
        v=project(p)
        assert inside(bounds(W['parent']),v) and not inside(bb,v)
        expect(dist(v,project(cap)),radius*3.125)
        expect(add(E,mul(.32,sub(v,E))),p)
expect(project(hub),[3,1.13,-1]);expect(project(cap),[3,1.22375,-1])
expect(bb[0][1]-(project(cap)[1]+.17*3.125),1.785)
# Separate nominal Monitor-to-Eye setback trial from the civic M-to-C reading.
nominal=[M[0],M[1],O[2]]
barTrial=[[p[0],E[1],E[2]] for p in W['bar']]
expect(sub(toB(E),toB(nominal)),[0,-2,0])
expect(dist(h,barTrial[1]),1.138165426,1e-9)
result.update(hubHit=project(hub),capHit=project(cap),cap=cap,barTrial=barTrial,
              finiteBarMiss=dist(h,barTrial[1]),barLineMiss=hypot(h[1]-E[1],h[2]-E[2]))
print(json.dumps(result,ensure_ascii=False))
