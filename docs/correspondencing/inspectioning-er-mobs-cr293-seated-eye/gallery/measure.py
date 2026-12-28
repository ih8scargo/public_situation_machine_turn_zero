"""Python 3 from the be6262be checkout. No database or owner records needed."""
from pathlib import Path
from math import *
import json
out=Path(__file__).parent
load=lambda f:json.loads(Path(f).read_text())
atlas=load('docs/architecture/inspectioning/machine-atlas/source-world.json')
D=load('priv/grounding/eighteenth/direct-arrival.json')
doors=load('priv/grounding/eighteenth/responsive-registration.json')['doors']
law=load('priv/grounding/twentieth/lawful-relationings.json')
grid=next(s for s in law['squares'] if s['id']=='constitutional:HERE')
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
E,S,H,G=[D[k] for k in ['eye','seat','sacral','landinging']]
stock={k:v['bounds'] for k,v in atlas['stock'].items()}
M=mul(add(*stock['cb:monitor']),.5)
B=D['monitor']['origin'];N=D['monitor']['normal']
def shoot(o,d,x,n):
 t=dot(sub(x,o),n)/dot(d,n)
 y=add(o,mul(d,t))
 assert dist(A(C(y)),y)<1e-12 and dist(sub(y,mul(d,t)),o)<1e-12
 return dict(t=t,A=y,B=C(y))
def solids(o,d,end=100):
 cuts=[]
 for name,(l,h) in stock.items():
  start,stop=0,end
  for a,b,c,v in zip(l,h,o,d):
   if abs(v)<1e-12:
    if not a<=c<=b:stop=-1
   else:
    x,y=sorted([(a-c)/v,(b-c)/v]);start=max(x,start);stop=min(y,stop)
  if stop>start+1e-10:cuts.append([start,stop,name])
 return sorted(cuts)
lo,hi=stock['cb:monitor'];left,right=[lo[0],B[1],B[2]],[hi[0],B[1],B[2]]
corners=[[x,y,B[2]] for x,y in [(lo[0],lo[1]),(hi[0],lo[1]),(hi[0],hi[1]),(lo[0],hi[1])]]
def project(cam,q):
 m=cam['world'];a=cam['projection'];d=sub(q,cam['origin'])
 x,y,z=[dot(d,m[i:i+3]) for i in [0,4,8]];z=-z
 X,Y=a[0]*x,a[5]*y
 return dict(point=q,depth=z,ndc=[X/z,Y/z] if z else None,
  margins=[z+X,z-X,z+Y,z-Y,z-cam['near'],cam['far']-z])
def clip(cam,poly):
 for k in range(6):
  result=[]
  for x,y in zip(poly,poly[1:]+poly[:1]):
   a,b=[project(cam,q)['margins'][k] for q in (x,y)]
   if a>=0:result.append(x)
   if (a>=0)!=(b>=0):result.append(add(x,mul(sub(y,x),a/(a-b))))
  poly=result
 return poly
def coverage(xs):
 if not xs:return dict(span=0,limits=None,residual=None)
 a,b=max(left[0],min(xs)),min(right[0],max(xs))
 return dict(span=max(0,b-a)/W,limits=[a,b] if a<=b else None,residual=[min(xs)-left[0],max(xs)-right[0]])
def stockpath(o,q):
 return solids(o,unit(sub(q,o)),dist(o,q))
W=hi[0]-lo[0];h=hi[1]-lo[1];T=[6,6,-2]
r=load(out/'controls.json')
P=r['pairs'];p=grid['boundary'][0];u,v,n=[grid[k] for k in ['u','v','normal']]
vertex=add(add(p,u),mul(v,3));gap=[add(vertex,mul(u,i)) for i in [-.24,0,.24]]
def wrap(x):return (x+180)%360-180
def yaw(d):return degrees(atan2(d[0],d[2]))
def spin(q,t):
 x,y,z=sub(q,S);c,s=cos(radians(t)),sin(radians(t))
 return add(S,[c*x+s*z,y,-s*x+c*z])
def xyz(frame):return mul(frame['world'][8:11],-1)
def limits(o):
 rays=[]
 for label,q in zip(['L','C','R'],gap):
  d=unit(sub(q,o));hit=shoot(o,d,B,N);pt=hit['A']
  inv=shoot(o,unit(sub(pt,o)),vertex,N)
  assert dist(q,inv['A'])<1e-10
  rays.append(dict(label=label,edge=q,screen=pt,afterGap=hit['t']-dist(o,q),stock=stockpath(o,pt),undo=inv))
 reverse=[]
 for q in [left,B,right]:
  d=unit(sub(q,o));hit=shoot(o,d,vertex,N);reverse.append(dict(screen=q,atGap=hit,stock=stockpath(o,q)))
  assert dist(shoot(o,unit(sub(hit['A'],o)),B,N)['A'],q)<1e-10
 ends=[rays[i]['screen'] for i in [0,2]]
 a,b=ends
 assert abs(a[1]-b[1])<1e-10
 bound=coverage([q[0] for q in ends])
 if not lo[1]<=a[1]<=hi[1]:bound['span']=0
 return dict(rays=rays,boundaries=reverse,plane=bound)
trials=[limits(o) for o in [E,T]]
print([t['plane'] for t in trials])
assert abs(trials[0]['plane']['span']-.144146987)<1e-9 and trials[1]['plane']['span']==0
def sight(cam,target):
 o=cam['origin'];f=xyz(cam);cut=trials[int(dist(o,T)<1e-9)]
 ends=[q['screen'] for q in cut['rays'][::2]]
 poly=clip(cam,corners)
 a,b=ends
 if b[0]<a[0]:a,b=b,a
 segment=[] if not cut['plane']['span'] else clip(cam,[[max(a[0],left[0]),a[1],B[2]],[min(b[0],right[0]),a[1],B[2]]])
 return dict(aim=angle(f,sub(target,o)),basis=[cam['world'][:3],cam['world'][4:7],f],
  edge=[project(cam,q) for q in [left,B,right]],gap=[project(cam,q) for q in gap],
  projectedEnds=[project(cam,q) for q in ends],face=coverage([q[0] for q in poly]),
  surviving=coverage([q[0] for q in segment]),first=stockpath(o,target))
ids=[1,2,3,4,5,6,7,0,1];rows=[];yaws=[]
for row in P:
 a,b=row['points'];d=unit(sub(a,E));g=yaw(d);native=degrees(atan2(d[2],d[0]))
 assert abs(wrap(g+native-90))<1e-10
 assert abs(dist(E,a)-1.5)<1e-10 and abs(dist(a,b)-1.7280350850198272)<1e-10
 assert dist(C(a),row['pointsB'][0])<1e-10 and dist(A(row['pointsB'][1]),b)<1e-10
 rows.append(dict(id=row['id'],gallery=g,native=native,wrong=wrap(native-g),d=d,depth=[dist(E,a),dist(E,b)],delta=sub(b,a)))
 yaws.append(g)
start=P[1]['points'][0];q=start;total=0;turns=[]
for i,j in zip(ids,ids[1:]):
 a,b=P[j]['points'];step=wrap(yaws[j]-yaws[i]);total+=step
 first=spin(q,step);offset=sub(b,a);second=add(first,offset)
 inverse=spin(sub(second,offset),-step)
 wrong=sub(spin(second,-step),offset)
 assert max(dist(first,a),dist(second,b),dist(inverse,q))<1e-10
 turns.append(dict(to=j+1,step=step,raw=yaws[j]-yaws[i],cumulative=total,one=first,two=second,
  residual=dist(first,a),angle=wrap(yaws[1]+total-yaws[j]),undo=dist(inverse,q),wrongOrder=dist(wrong,q)))
 q=first
falseTurn=wrap(sum(yaws[i] for i in ids[1:]))
print('angles',total,falseTurn,dist(q,start),dist(spin(start,falseTurn),start),rows[4],turns[3])
assert abs(total+360)<1e-9
results={}
for run in r['walks']:
 measurements=[]
 for i,sample in zip(ids,run['course'],strict=True):
  row=P[i];a,b=row['points'];door=sample['doorFrame']
  assert door['door']==row['id'] and max(dist(x,y) for x,y in zip(door['points'],[a,b]))<1e-10
  check={}
  for k,target in [('doorFrame',door['target']),('one',a),('two',b),('other',b),('tableOne',a),('tableTwo',b),('inverse',door['target'])]:
   cam=sample[k];assert dist(cam['origin'],T if k.startswith('table') else E)<1e-9
   check[k]=sight(cam,target)
  check['deltaChart']=dist(sample['other']['world'],sample['two']['world'])
  check['deltaEye']=dist(sample['one']['world'],sample['two']['world'])
  check['deltaTable']=angle(xyz(sample['tableOne']),xyz(sample['tableTwo']))
  check['deltaReturn']=dist(door['world'],sample['inverse']['world'])
  measurements.append(check)
  if i==4:print(run['input'],door['native'],check['deltaTable'],check['one']['edge'][2],check['tableTwo']['face'])
 print('max',max(x[k]['aim'] for x in measurements for k in ('one','two','tableOne','tableTwo')),max(x['deltaEye'] for x in measurements))
 results[run['input']]=measurements
assert len({q['head']['revision'] for q in r['saves']})==1 and all(q['restored'] for q in r['saves'])
# Compose the map between successive camera frames, including the pivot translation.
def mat(cam):
 w=cam['world'];return [w[i:i+3] for i in [0,4,8,12]]
def local(cam,q):
 a,b,c,o=mat(cam);return [dot(sub(q,o),i) for i in [a,b,c]]
def world(cam,x):
 a,b,c,o=mat(cam);return add(o,add(mul(a,x[0]),add(mul(b,x[1]),mul(c,x[2]))))
errors={}
for run in r['walks']:
 course=run['course'];err={}
 for k in ['doorFrame','one','two','tableOne','tableTwo']:
  poses=[s[k] for s in course];seed=poses[0]
  points=[E,S,G,left,right,vertex]+P[1]['points']
  carried=[local(seed,q) for q in points];peak=0
  for a,b in zip(poses,poses[1:]):
   carried=[local(b,world(a,q)) for q in carried]
   peak=max(peak,max(dist(q,local(b,x)) for q,x in zip(carried,points)))
  err[k]=dict(peak=peak,returnMatrix=dist(seed['world'],poses[-1]['world']),returnAngle=angle(xyz(seed),xyz(poses[-1])))
  assert max(err[k].values())<1e-9
 errors[run['input']]=err
 for sample in course:
  assert sample['other']['chart']!=sample['two']['chart']
  assert sample['two']['pocket']=='2' and sample['one']['pocket']=='1'
  assert sample['one']['native']==[] or sample['one']['door']=='ROOMING/01'
 for rec in results[run['input']]:
  assert max(rec['deltaChart'],rec['deltaEye'],rec['deltaReturn'])<1e-9
  assert max(rec[j]['aim'] for j in ['one','two','doorFrame','tableOne','tableTwo'])<1e-9
 five=results[run['input']][3]
 assert five['one']['edge'][2]['depth']<0 and abs(five['one']['edge'][2]['ndc'][0])<1
 assert five['one']['first'][0][2]=='cb:seat-back'
 assert five['one']['face']['span']==0 and five['tableTwo']['face']['span']==0
# Detached pivot. Local x to viewer right, y up, z away. Rotate +z to +x around y.
panels=[]
for i,(xs,shift) in enumerate([([0,4],0),([0,4],-2),([-2,2],0)]):
 before=[[0,y,z] for z,y in [(xs[0],-2),(xs[1],-2),(xs[1],2),(xs[0],2)]]
 after=[[z+shift,y,-x] for x,y,z in before]
 undo=[[-z,y,x-shift] for x,y,z in after]
 assert undo==before
 panels.append(dict(original=before,rotated=after,shift=shift,margins=[after[0][0]+3,3-after[1][0]],inverse=undo))
assert panels[1]['rotated']==panels[2]['rotated'] and panels[1]['original']!=panels[2]['original']
print('pose',max(max(s.values()) for run in errors.values() for s in run.values()))

(out/'geometry.json').write_text(json.dumps(dict(panels=panels,frameErrors=errors,rows=rows,turns=turns,wrongTurn=falseTurn,trial=trials,measurements=results),indent=1)+'\n')
