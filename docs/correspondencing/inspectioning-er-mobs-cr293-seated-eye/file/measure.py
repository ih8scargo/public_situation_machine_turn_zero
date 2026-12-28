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
import re
raw=load(out/'courses.json')
doors=load('priv/grounding/eighteenth/responsive-registration.json')['doors']
pockets=load('priv/grounding/twentieth/twentieth-c-relationings.json')['pockets']
eye=pockets[0]['sourceEye'];up=[0,1,0]
fixed=[[3,0,-3],[3,1,-3],[3,1.1,-3.175],eye,[6,6,-2],[1,2.4,-1]]
for p in fixed:same(A(C(p)),p)
def yaw(v):
 x,y,z=v
 return [z,y,-x]
def normal(c):return unit(cross(sub(c[1],c[0]),sub(c[3],c[0])))
def points(s):
 return [[float(n) for n in m.split(', ')] for m in re.findall(r'\(([-0-9., ]+)\)',s) if m.count(',')==2]
def offset(p,axes,steps):
 for axis,x in zip(axes,steps):p=at(p,axis,x)
 return p
def flat(center,right):
 left=at(center,right,-2);xt=at(left,up,-2)
 end=at(center,right,4)
 bounds=[left,at(end,right,-2)]
 same(mul(add(*bounds),.5),center)
 same(at(xt,up,2),left)
 same(at(bounds[1],right,2),end)
 eq(dist(at(left,right,-2),left),2)
 return dict(I=center,R=right,L=left,XT=xt,bounds=bounds,normal=cross(right,up))
def inspect(row,k):
 bside=k!='a';native=A if bside else lambda p:p
 num=int(row['door'][-1]);d=doors[num-1];b=d['bearing'];frame=d['points']
 u=unit(sub(frame[0],frame[1]));n=mul(b,-1);axes=[u,up,n]
 same(cross(u,up),n);same(normal(frame),b);same(normal(frame[::-1]),n)
 assert dot(normal(frame[::-1]),b)<0
 displayed=points(row['receiving'])
 same(native(displayed[0]),eye)
 for obs,p in zip(displayed[2:],frame):same(native(obs),p)
 within=row['arrangement']=='WITHIN'
 one=offset(d['first'],axes,[.02,.03,.04])
 two=offset(one,axes,[-.01,.01,.03] if within else [.35-.04,-.02,-.01])
 assert 'enclosed no' in row['relation']
 assert ('projected overlap yes' in row['relation'])==within
 assert row['occasion']==1 and row['turn']==0 and 'actual NIL' in row['closure']
 assert '0.000022541120' in row['decimal']
 errors=[];sizes=[]
 for j,(posed,p,after) in enumerate(zip(row['placed'],[one,two],[row['first'],row['second']])):
  coords=[native(v) for v in points(posed)]
  final=[native(v) for v in points(after)]
  assert coords[:9]==final[:9] and len(coords)==10
  errors.append(dist(coords[0],p))
  same(coords[0],p)
  same(coords[-1],[p[0],1.70+j*.01,p[2]])
  same(final[-1],[p[0],1.76,p[2]])
  size=.5 if j and within else 1
  filed=at(eye,b,pockets[j]['distance'])
  for i,(x,y) in enumerate([(-.15,-.10),(.15,-.10),(.15,.10),(-.15,.10)]):
   same(coords[1+i],offset(p,axes,[size*x,size*y]))
   same(coords[5+i],offset(filed,axes,[x,y]))
  sizes.append(size)
  if size!=1:assert dist(coords[1],coords[2])<dist(coords[5],coords[6])-.14
 ray=unit(sub(one,eye));incidence=dot(ray,b)
 assert incidence>0
 def project(p):
  v=unit(sub(p,eye));t=dot(sub(frame[0],eye),b)/dot(v,b)
  hit=at(eye,v,t);same(at(hit,v,-t),eye)
  a,h=[dot(sub(hit,frame[0]),axis) for axis in [mul(u,-1),up]]
  return dict(hit=hit,t=t,local=[a,h],margin=min(a,.84-a,h,2.05-h))
 cut=project(one)
 assert cut['margin']>0 and project(at(one,u,.98))['margin']<0
 # Same ray hides distinct depths. A center hit cannot qualify the four edges.
 eq(dist(at(one,ray,.1),one),.1);same(project(at(one,ray,.1))['hit'],cut['hit'])
 marks=[offset(one,axes,[x,y]) for x,y in [(-.15,-.10),(.15,-.10),(.15,.10),(-.15,.10)]]
 cuts=[project(p) for p in marks]
 back=offset(one,axes,[-.02,-.03,-.04])
 same(back,d['first']);same(at(back,b,-1.5),eye)
 fixedTurn=[add(fixed[1],yaw(sub(p,fixed[1]))) for p in fixed]
 assert fixedTurn[:2]==fixed[:2] and fixedTurn[-1]!=fixed[-1]
 return dict(owner=k,door=num,plan=row['arrangement'],axes=axes,one=one,two=two,displayError=errors,
             outlineScale=sizes,trialSegment=marks[:2],tangent=u,incidence=incidence,center=cut,
             cornerCuts=cuts,normalGap=dot(sub(frame[0],one),b),inverseResidual=dist(back,d['first']),
             material=None,pin=None)
matrix=[]
for k,count in [('a',16),('b',16),('c',4),('file',2)]:
 group=raw[k];rows=group['rows'][:-1]
 assert len(rows)==count and group['rows'][-1]['firstRetained']
 assert len(set((r['door'],r['arrangement']) for r in rows))==count
 for i in range(0,count,2):
  assert rows[i]['placed'][0]==rows[i+1]['placed'][0]
  assert rows[i]['placed'][1]!=rows[i+1]['placed'][1]
 matrix.extend(inspect(row,'a' if k=='file' else k) for row in rows)
first,last=raw['file']['source']
assert first==last and first['revision']==raw['native'][0]['revision']
table=raw['native'][0]['table'];five=raw['native'][0]['five']
same(table['origin'],fixed[4]);right=yaw(table['axes'][0]);eq(five['quarter_degrees'],90)
T=flat(five['purchase'],right)
for a,b in zip(T['bounds'],five['midpoint']):same(a,b)
for a,b in zip(five['endpoint'],five['inverse']):same(a,b)
F=flat(table['target'],yaw(mul(doors[4]['bearing'],-1)))
for name in ['purchase','midpoint','inverse']:
 a,b=[x['five'][name] for x in raw['native']]
 if name=='purchase':same(A(b),a)
 else:
  for i,j in zip(a,b):same(A(j),i)
assert raw["reentry"]["same"] and raw["reentry"]["source"]==raw["file"]["source"]
for r in matrix:
 assert r["center"]["margin"]>0 and sum(c["margin"]<0 for c in r["cornerCuts"])==2
 a,b=r["trialSegment"];m=at(a,r["tangent"],.04)
 eq(dist(a,m),.04);eq(dist(m,b),.26)
 r["leadingTrial"]=[a,m];r["developed"]=None
for p in raw["native"]:
 assert p["headFields"]==["character","revision"] and p["prepare"]=="error"
 assert p["revision"]==first["revision"]
for k in ["a","b","c","file"]:
 group=raw[k];assert group["guards"][0]["swappedDoor"]=="read"
 row=group["rows"][-1];assert row["foreignRefused"] and row["reopened"]!=group["rows"][1]["placed"]
result=dict(matrix=matrix[:32],extra=matrix[32:],table=T,eye=F,angle=angle(right,F['R']),fixedB=list(map(C,fixed)))
(out/'results.json').write_text(json.dumps(result,indent=1)+'\n')
print(matrix[0],result['angle'])
