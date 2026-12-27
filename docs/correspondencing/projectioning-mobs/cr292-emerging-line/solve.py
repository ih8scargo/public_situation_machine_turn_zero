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
