from pathlib import Path
from math import *
import json
out=Path(__file__).parent
load=lambda f:json.loads(Path(f).read_text())
sub=lambda a,b:[x-y for x,y in zip(a,b)]
add=lambda a,b:[x+y for x,y in zip(a,b)]
mul=lambda a,k:[x*k for x in a]
dot=lambda a,b:sum(x*y for x,y in zip(a,b))
cross=lambda a,b:[a[i-2]*b[i-1]-a[i-1]*b[i-2] for i in range(3)]
unit=lambda a:mul(a,1/hypot(*a))
angle=lambda a,b:degrees(atan2(hypot(*cross(a,b)),dot(a,b)))
C=lambda p:[p[0]+3,p[2]+5.02,.4-p[1]]
V=lambda p:[p[0],p[2],-p[1]]
A=lambda p:[p[0]-3,.4-p[2],p[1]-5.02]
def eq(x,y):assert abs(x-y)<1e-9,(x,y)
def same(x,y):eq(dist(x,y),0)
def at(p,v,t):return add(p,mul(v,t))
# Run from repo root after collecting the browser DATA lines into courses.json.
prev=Path('docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye')
flat=load(prev/'center/controls.json')['charts']['A']['square']['flat']
doors=load('priv/grounding/eighteenth/responsive-registration.json')['doors']
source=load('priv/grounding/twentieth/twentieth-c-relationings.json')
pockets=source['pockets']
eye=pockets[0]['sourceEye'];seat=[3,1,-3];up=[0,1,0]
def rot(v,r):
 x,y,z=v
 return [x*cos(r)+z*sin(r),y,z*cos(r)-x*sin(r)]
def turn(p,r):return add(seat,rot(sub(p,seat),r))
def pair(p):
 same(A(C(p)),p)
 return [p,C(p)]
def normal(frame):return unit(cross(sub(frame[1],frame[0]),sub(frame[3],frame[0])))
same(normal(flat),up);same(normal(flat[::-1]),mul(up,-1))
L=dist(*flat[:2]);eq(L,4)
diag=sub(flat[2],flat[0]);eq(hypot(*diag),L*sqrt(2))
# Signed from upper right toward lower left. The half-side minus its 45-degree component.
E=L/2*(1-1/sqrt(2));offset=mul(unit(diag),-E)
# Full, unreduced signed bodily inputs.
a=radians(10)
sac=add(seat,[0,.1,-.700/4]);m=[.085*sin(a),.080,.085*cos(a)]
h=[.350/2*cos(a),0,-.350/2*sin(a)]
def pitch(p):
 x,y,z=p
 return add(sac,[x,(y+z)/sqrt(2),(z-y)/sqrt(2)])
xt,yt=[pitch(v) for v in [add(m,h),sub(m,h)]]
delta=hypot(m[0],m[2]-.175)-.09
excess=yt[1]-xt[1]-.04
ten=10*(excess-delta)
remain=.005-ten
lo=1.27+ten;hi=1.28-ten
eq((lo+hi)/2,1.275);eq(hi-lo,2*remain)
assert lo<1.275<hi and min(xt[1],yt[1])>1.1
# Crossing equality is a trial only. Opposite one-sided arrivals must remain distinct.
def condition(ids,y,ceiling,inside):
 if ids!=['first','second']:return None
 gaps=[ceiling-i for i in y]
 reached=[g<=0 and ok for g,ok in zip(gaps,inside)]
 return dict(gaps=gaps,either=any(reached),both=all(reached),
             simultaneous=all(inside) and gaps==[0,0],elected=False,actual=None)
trials=[]
for u,v in [(-1,-1),(0,-1),(-1,0),(0,0),(1,0),(1,1)]:
 y=[1.275+i*.005 for i in [u,v]]
 trials.append(condition(['first','second'],y,1.275,[True,True]))
 assert condition(['second','first'],y,1.275,[True,True]) is None
assert trials[1]['either'] and trials[2]['either'] and not trials[1]['both'] and not trials[2]['both']
assert trials[3]['simultaneous'] and not trials[4]['simultaneous']
assert not condition(['first','second'],[1.275]*2,1.275,[True,False])['both']
def inspect(row):
 door=next(d for d in doors if d['id']==row['chosen'])
 b=door['bearing'];frame=door['points'];r=radians(row['base']['angle'])
 same(rot(pockets[0]['signedRay'],r),b)
 same(row['base']['camera'],eye)
 same(mul(row['base']['matrix'][8:11],-1),b)
 same(row['survey']['center'],mul(add(frame[0],frame[2]),.5))
 same(row['survey']['first'],door['first'])
 assert row['views'][0]==row['views'][2]
 for view in row['views']:assert view['points']==row['base']['points']
 same(turn(eye,r),eye);same(turn(seat,r),seat)
 # Even a pure yaw leaves the vertical post unchanged. Guard an off-axis fixed corner too.
 assert dist(turn(flat[0],.1),flat[0])>.2
 for p,x in zip(pockets,row['base']['points']):
  same(turn(p['center'],r),x);same(turn(x,-r),p['center'])
  same(at(eye,b,p['distance']),x)
 one,two=row['base']['points']
 step=sub(two,one)
 same(turn(sub(two,step),-r),pockets[0]['center'])
 assert dist(turn(two,-r),pockets[0]['center'])>1.7
 # Near pocket intervenes for an opaque ray test, despite identical projected centers.
 same(unit(sub(one,eye)),unit(sub(two,eye)))
 assert dist(eye,one)<dist(eye,two)<row['survey']['door_distance']
 footprints=[[turn(p,r) for p in ref['footprint']] for ref in pockets]
 for poly in footprints:same(normal(poly),mul(b,-1))
 # No footprint can enclose the other in a common plane at these depths.
 gap=dot(step,b);eq(gap,1.728035085019828)
 # Trial placement flush to the first right edge. Zero shared margin, no positive overlap.
 edge=sub(footprints[0][1],footprints[0][0])
 same(add(footprints[0][3],edge),footprints[0][2]);eq(hypot(*edge),.30)
 w=rot(offset,r)
 residuals={name:mul(w,k-1) for name,k in [('existing',0),('omitted',0),('reversed',-1),('once',1),('double',2)]}
 same(turn(sub(add(one,w),w),-r),pockets[0]['center'])
 assert dist(add(one,mul(w,2)),add(one,w))>.58
 lowered=[one[0],lo,one[2]];upper=[one[0],hi,one[2]]
 # Numeric equality of an address is insufficient evidence of parentage.
 key=(row['key'],row['first'],door['id'],pockets[0]['key'])
 assert key!=('foreign',*key[1:]) and key!=(*key[:-1],pockets[1]['key'])
 return dict(door=door['id'],yaw=row['survey']['from_h'],rotation=degrees(r),
             fixed=pair(flat[0]),eye=pair(eye),moving=pair(one),second=pair(two),
             finiteFaces=footprints,depth=gap,aperture=frame,offsetTrial=w,residuals=residuals,
             lower=pair(lowered),upper=pair(upper),shellMargin=row['survey']['shell_distance']-dist(two,eye))
courses=load(out/'courses.json')
rows=[];survey={}
for owner in ['a','b','c']:
 visits=[v for v in courses['visits'] if v['key']==owner]
 assert len(visits)==(1 if owner=='c' else 17)
 for visit in visits:
  assert visit['first']==1 and 'actual NIL' in visit['marks']
  assert visit['view']==visits[0]['view']
  check=inspect(visit)
  if owner=='c':continue
  survey.setdefault(visit['chosen'],check)
  assert check==survey[visit['chosen']]
 if owner=='c':continue
 for start in [0,8]:
  loop=visits[start:start+9]
  assert len({v['chosen'] for v in loop[:8]})==8
  assert loop[0]['base']==loop[-1]['base']
 for i,v in enumerate(visits[:8]):
  for mode in ['WITHIN','ALONGSIDE WITH']:
   rows.append(dict(owner=owner,door=v['chosen'],arrangement=mode,visit=i+(17 if owner=='b' else 0),
      firstFailure='place or adjust ONE in this Door',pair='prepared views only',footings=[None,None],
      closure=None,upperOpening=None,actual=None,regardings=[0,2,1,2,0],back='FIRST and Standing unchanged'))
pairs=[]
for i in range(4):
 a,b=[survey['ROOMING/0'+str(j)] for j in (i+1,i+5)]
 x=a['lower'][0];y=b['upper'][0]
 mid=mul(add(x,y),.5);sep=sub(y,x)
 same(at(mid,sep,-.5),x);same(at(mid,sep,.5),y)
 eq(mid[1],1.275);assert hypot(*sep)>1
 pairs.append(dict(doors=[a['door'],b['door']],midpoint=pair(mid),signedSeparation=sep,
                   signedB=V(sep),distance=hypot(*sep),residualAfterReversal=angle(sub(a['moving'][0],eye),sub(eye,b['moving'][0]))))
eq(pairs[0]['residualAfterReversal'],15.172915346)
data=dict(build=visits[0]['build'],matrix=rows,diagonal=diag,trialE=E,offset=offset,doors=survey,
          pairedTrials=pairs,xt=xt,yt=yt,delta=delta,excess=excess,ten=ten,lo=lo,hi=hi,
          remaining=remain,together=2*remain,closureTrials=trials,installed=None)
print(pairs[0],[(k,x['shellMargin']) for k,x in survey.items()])
assert len(rows)==32
assert len(courses['check'])==9
for x in courses['check']:
 assert x['back']==['BUTTON','regard-rooming']
 assert len(x['older'])==4 and not any(o['visible'] for o in x['older'])
 assert x['capHidden']==(x['chosen'] not in ['ROOMING/05','ROOMING/06'])
 if not x['capHidden']:assert x['focusAfterCancel']=='at-rest-rooming-closure-start'
for row in rows:
 visit=courses['visits'][row['visit']]
 assert visit['key']==row['owner'] and visit['chosen']==row['door']
 assert visit['build']==data['build'] and 'Horse Stanchion fixed' in visit['geometry']
 row.update(build=visit['build'],first=visit['first'],prepared=visit['base']['points'],
            mark=visit['marks'],fixed=visit['geometry'],moving=visit['base']['angle'],
            inverse=-visit['base']['angle'],status='blocked before fashioning')
assert [k for k,v in survey.items() if v['shellMargin']<0]==['ROOMING/04']
# Interval controls, in thousandths of one EX-TENT.
central=set(range(495,505));previous=set(range(455,545))
nextWings=set(range(450,495))|set(range(505,550))
assert central<=previous and not central & nextWings and len(central|nextWings)==100
assert len(set(range(1230,1270)) & set(range(1255,1295)))==15
assert len(nextWings | previous)==100 # geographic union only, no stock identity inferred
for v in survey.values():
 # Reflect a face without changing its center. Reject its reversed normal.
 for poly in v['finiteFaces']:same(normal(poly[::-1]),mul(normal(poly),-1))
 # Fix parent THEN compare owner, face and depth. Equal projection is insufficient.
 address=('a',1,v['door'],pockets[0]['key'],v['moving'][0])
 def admit(candidate):return candidate==address
 for i,other in enumerate(['b',2,'another Door',pockets[1]['key'],v['second'][0]]):
  assert not admit(address[:i]+(other,)+address[i+1:])
(out/'results.json').write_text(json.dumps(data,indent=2)+'\n')
