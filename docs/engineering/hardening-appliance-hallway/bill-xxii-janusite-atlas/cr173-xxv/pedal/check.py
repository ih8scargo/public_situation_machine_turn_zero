"""B-first documentary Pedal checks. Python 3, no native commands."""
from pathlib import Path
from math import dist,sin,cos,radians,sqrt
import json,subprocess,sys
here=Path(__file__).resolve().parent
base=here.parents[1]
g='e17d7153bb0215859971074b728389fa3e398f6c'
path='docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/same-authored-material-cr163-a-b.json'
record=json.loads(subprocess.check_output(['git','show',g+':'+path],cwd=here))['fresh_synthetic_restep']
ph=record['phases']
four=ph[3]['acquiredSquare']['B']
assert ph[2]['lockedSquare']['B']==four and ph[2]['locked']
assert [p['turn'] for p in ph]==[0,0,0,1,1,1,1]
assert all(p['acquiredSquare']['B']==four and not p['locked'] for p in ph[3:])
assert len({p['term'] for p in ph})==1 and record['debit_on_reciprocal_read']==0
assert [p['identity'] for p in record['before']]==[p['identity'] for p in record['after_exact_reload']]
road=record['road']['geometry']
assert road['reciprocal']==road['forward'][::-1]
def A(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]
def B(p):
    x,y,z=p
    return [x+3,z+5.02,.4-y]
def sub(a,b):return [x-y for x,y in zip(a,b)]
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def step(p,d,t):return [x+t*y for x,y in zip(p,d)]
def unit(v):return [x/sqrt(dot(v,v)) for x in v]
def normal(p,q,s,t):
    a,b=sub(q,p),sub(s,p)
    return unit([a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]])
def gap(x,y):return max(dist(p,q) for p,q in zip(x,y,strict=True))
assert gap(list(map(A,four)),record['acquired_receiver']['corners'])<1e-12
pivot=step(four[0],sub(four[2],four[0]),.5)
assert dist(A(pivot),road['forward'][-1])<1e-12
eye=[6,2.02,-1.23]
def pose(p,k):
    if not k:return p
    x,y,z=sub(p,[6,4.02,-.70])
    c,s=cos(radians(9*k)),sin(radians(9*k))
    return [6+x+.4*k,4.02+c*y-s*z,-.70+s*y+c*z]
def trial(l,r,four=four):
    stations=[l,r,r,l]
    moved=[pose(p,k) for p,k in zip(four,stations)]
    assert gap([pose(p,-k) for p,k in zip(moved,stations)],four)<1e-12
    n=normal(*moved)
    depth=dot(n,sub(moved[3],moved[0]))
    cut=None
    if l==r:
        ray=sub(pivot,eye)
        t=dot(n,sub(moved[0],eye))/dot(n,ray)
        hit=step(eye,ray,t)
        back=dot(n,sub(moved[0],pivot))/(-dot(n,ray))
        assert dist(hit,step(pivot,sub(eye,pivot),back))<1e-12
        uv=[dot(sub(hit,moved[0]),sub(v,moved[0]))/16 for v in (moved[1],moved[3])]
        cut=dict(t=t,reverse=back,uv=uv,edge=4*min(min(x,1-x) for x in uv),hit_B=hit)
    return dict(stations=[l,r],B=moved,A=list(map(A,moved)),normal_B=n,
        fourth_depth=depth,exact=moved==four,max_gap=gap(moved,four),
        grips=[1.2-.4*abs(i) for i in [l,r]],cut=cut)
tests=[trial(*lr) for lr in [(0,0),(0,1),(1,0),(1,1),(-1,-1),(4,4)]]
assert tests[0]['exact'] and all(not x['exact'] for x in tests[1:])
assert tests[3]['cut']['reverse']<0 and tests[-1]['grips'][0]<0
assert abs(tests[1]['fourth_depth'])>.01
# Independent proposed operand comparison, no native authorization.
def compare(fields):
    for k,v in expected.items():
        if fields.get(k)!=v:return k
    return 'matches historical control only'
expected=dict(owner='fixture',prior_FROM=road['forward'][0],receipt='fixture-prior',
    held=road['forward'][0],halves=['HERE','OVER'],through=4,corners=four,
    interval=road['interval'],support='fixture-only')
near=[p[:] for p in four]
near[1][0]+=1e-12
bad=dict(owner='other',prior_FROM=road['forward'][-1],receipt='later',
    held=road['forward'][-1],halves=['OVER','HERE'],through=0,corners=near,
    interval=road['interval'][::-1],support=None)
refused={k:compare({**expected,k:v}) for k,v in bad.items()}
assert all(k==v for k,v in refused.items()) and 0<gap(near,four)<1e-9
collar=json.loads((base/'cr158-hourglass/evidence.json').read_text())['charts']['B']
C=collar['center']
U,V,W=collar['axes']
S=step(step(C,V,.11),W,.20)
P=[11,3.02+sqrt(2),.4-3-sqrt(2)]
cs=sub(S,C)
cp=sub(P,C)
miss=dist(P,step(C,cs,dot(cp,cs)/dot(cs,cs)))
assert abs(miss-3.011990625)<1e-8
def oag(h):
    x,y,z=sub(P,h)
    return [-z-y,sqrt(2)*y,x]
heads=[oag(h) for h in ([6,4.02,-2],B(road['forward'][0]))]
assert abs(heads[0][0]-heads[1][0]-2)<1e-12
prior=here.parent/'six'
assert json.loads(subprocess.check_output([sys.executable,prior/'check.py']))==json.loads((prior/'results.json').read_text())
f22=subprocess.check_output([sys.executable,prior/'f22.py'],text=True)
turns=json.loads((base.parent/'gobbs-cr143-framing/ordinary.json').read_text())['turns']
first,second=turns[:2]
assert first['cornersB']==second['cornersB'] and first['material']!=second['material']
assert first['terminal']==second['pin']==second['terminal'] and first['pin']!=second['pin']
other=second['cornersB']
assert gap(list(map(A,other)),second['corners'])<1e-12
framing=trial(0,1,other)
assert gap(four,other)>0 and dist(A(pivot),second['terminal'])<1e-12
variant=json.loads((base/'pivot-xxv.json').read_text())['variants'][1]
assert variant['input']==30 and variant['mounted'] is None
screen=variant['screen']
assert dist(variant['tail'],pivot)<1e-12 and gap(screen,four)>0
pair=trial(0,1,screen)
assert abs(pair['max_gap']-.638435412)<1e-9 and abs(pair['fourth_depth']-.065922574)<1e-9
assert abs(trial(1,1,screen)['cut']['t']-1.184905725)<1e-9
print(json.dumps(dict(screen=screen,paired=pair,screen_vs_filed=gap(screen,four),moved_vs_filed=gap(pair['B'],four),framing=framing,distinct_corner_gap=gap(four,other),source=g,receiver_B=pivot,road_interval=road['interval'],developed=road['developed'],
    tests=tests,near_gap=gap(near,four),refused=refused,positive=compare(expected),
    C=C,S=S,P=P,miss=miss,heads=heads,F22=f22.splitlines()),indent=2))
