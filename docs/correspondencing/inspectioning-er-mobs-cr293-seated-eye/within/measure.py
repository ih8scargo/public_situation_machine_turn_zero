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
owners=load(out/'controls.json')
s=load('priv/grounding/twentieth/twentieth-c-relationings.json')['seam']['halfSections']
q=s[1]['path']; f=s[2]['path']
P=q[-1]; d=unit(sub(P,q[-2])); n=[0,1,0]
same(P,f[0]);same(unit(sub(f[1],P)),d)
left=dist(q[-2],P);right=dist(f[1],P)
assert abs(dot(unit(sub(q[-2],q[-3])),d))<.999999999
if len(f)>2:assert abs(dot(unit(sub(f[2],f[1])),d))<.999999999
eq(left,.032629955);eq(right,.055312777)
def pair(p):
 same(A(C(p)),p)
 return [p,C(p)]
def cut(p,v,h,limit,origin=None):
 origin=p if origin is None else origin
 incidence=dot(n,v)
 if abs(incidence)<1e-9:return None
 t=(h-dot(n,sub(origin,p)))/incidence
 hit=at(origin,v,t)
 uv=[.5+(hit[0]-p[0])/4,.5-(hit[2]-p[2])/4]
 return dict(t=t,hit=pair(hit),uv=uv,inside=abs(t)<=limit and all(0<=u<=1 for u in uv))
hits=[cut(P,d,h,.5) for h in [.02,.005,-.005,-.02]]
assert all(x['inside'] for x in hits)
assert hits[0]['t']<hits[1]['t']<0<hits[2]['t']<hits[3]['t']
eq(2*hits[2]['t'],.014521239);eq(2*hits[3]['t'],.058084957)
assert cut(P,[1,0,0],.005,.5) is None
assert not cut(P,unit([1,-.0001,0]),.005,.5)['inside']
assert not cut(P,d,.005,.5,add(P,[2.1,0,0]))['inside']
assert cut(P,mul(d,-1),.005,.5)['t']>0
def wound(c):return unit(cross(sub(c[1],c[0]),sub(c[3],c[0])))
def pitch(a,p):
 x,y,z=p;u=radians(a)
 return [x,y*cos(u)-z*sin(u),y*sin(u)+z*cos(u)]
delta=hypot(.085*sin(radians(10)),.175-.085*cos(radians(10)))-.09
eq(delta,.002476858445)
def body(seat,a):
 sac=add(seat,[0,.1,-.7/4])
 m=at([0,.08,0],[sin(radians(10)),0,cos(radians(10))],.085)
 half=mul([cos(radians(10)),0,-sin(radians(10))],.35/2)
 eq(dot(m,half),0)
 before=[add(m,half),[0,0,0],sub(m,half)]
 x,sac,y=pts=[add(sac,pitch(a,b)) for b in before]
 for p,b in zip(pts,before):same(pitch(-a,sub(p,sac)),b)
 mid=mul(add(x,y),.5);v=unit(sub(y,x));eq(dist(x,y),.35)
 plan=sub(mid,seat);plan[1]=0
 length=hypot(*plan);u=unit(plan)
 if not a:eq(length,.09+delta)
 trials=[]
 for sign in [-1,1]:
  shifted=at(plan,u,sign*.01)
  same(at(shifted,u,-sign*.01),plan)
  trials.append(dict(vector=shifted,relativeToScalar=dot(shifted,u)-(.09+sign*.01),
                     alongSeatBack=at(plan,[0,0,-1],sign*.01)))
 sections=[cut(mid,v,h,.175) for h in [-.02,-.005,.005,.02,1.23-mid[1]]]
 if a:
  assert all(t['inside'] for t in sections[:4])
  assert sections[-1]['inside']==(a<0)
 else:assert not any(sections)
 return dict(points=pts,mid=mid,plan=plan,length=length,carry=trials,axis=v,
             incidence=v[1],rise=y[1]-x[1],cuts=sections)
records=[];wings=[]
for o in owners:
 row=o['charts']['A']['rows'][0];camera=row['camera'];survey=o['survey']
 same(unit(sub(camera['toward'],camera['eye'])),survey)
 yaw=degrees(atan2(survey[0],survey[2]));wing=mul(survey,.045);wings.append(wing)
 same(at(at(camera['eye'],survey,.045),survey,-.045),camera['eye'])
 bodies=[body(row['seat'],a) for a in [-45,0,45]]
 pins=[]
 for r in o['charts']['A']['rows']:
  h=r['choice']['elevation'];t=(h-P[1])/d[1]
  same(r['cut']['pin']['point'],[P[0],h,P[2]])
  assert r['actual'] is None and r['authored_i'] is None
  pins.append(dict(down=1.75-h,t=t,finite=abs(t)<=.5,axis=at(P,d,t),vertical=r['cut']['pin']['point'],COB=r['preview']))
 assert [p['finite'] for p in pins]==[True,False,True,True]
 for k,chart in o['charts'].items():
  convert=C if k=='B' else lambda p:p
  for b,test in zip(bodies,chart['hips']):
   for p,actual in zip(b['points'],test['out_reading']['after']):same(convert(p),actual)
   for p,back in zip(bodies[1]['points'],test['returned']):same(convert(p),back)
  for read in chart['rows']:
   c=read['cut'];square=c['seam']['square'];normal=c['seam']['square_normal']
   same(wound(square),normal);same(normal,V(n) if k=='B' else n)
   assert dot(wound(square[::-1]),normal)<0
   for i in range(4):eq(dist(square[i],square[i-1]),4)
   for face,h in zip(c['seam']['faces'],[hits[-1],hits[0]]):
    same(face['incidence']['point'],convert(h['hit'][0]))
    same(wound(face['boundary']),face['normal'])
   same(c['center'],convert(P))
   for t,p in zip([-.5,.5],c['before']['line']):same(convert(at(P,d,t)),p)
   anchor=[convert(p) for p in [[3,0,-3],[3,1,-3]]]
   for p,b in zip(c['stanchion']['before'],anchor):same(p,b)
   assert c['stanchion']['before']==c['stanchion']['after']
   shifted=[add(p,[.01,0,0]) for p in anchor]
   same(sub(*shifted),sub(*anchor));assert shifted!=anchor
 eye=camera['eye'];twin=at(P,unit(sub(P,eye)),.1)
 same(unit(sub(P,eye)),unit(sub(twin,eye)));eq(dist(twin,P),.1)
 records.append(dict(owner=o['label'],yaw=yaw,wing=wing,eye=eye,depthTwin=twin,bodies=bodies,pins=pins))
resultant=add(*wings);eq(hypot(*resultant),.011881989418)
eq(angle(wings[0],mul(wings[1],-1)),15.172915346)
excess=records[0]['bodies'][0]['rise']-.04;eq(excess,.002975731389)
samples=load('docs/architecture/inspectioning/one-working-machine/register.json')['deformationTrial']
eq(samples[1]/2,.01875);eq(.2*.125*.875,.021875)
# Independent comparison ledger, integer thousandths. Ranges are half open.
def key(o):
 return dict(owner=o['label'],first=o['first'],parent=o['eventOrder'],file=o['file'],
             head=o['head'],term=None,turn=o['turn'],origin=P,direction=d,
             stock='preceding',interval=[-5,5],survey=o['survey'])
token=key(owners[0])
def ledger(t,office):
 if t!=token:return None
 a,b=t['interval']
 common=[('preceding',a,b)]
 if office=='within':return [('preceding',-45,a),*common,('preceding',b,45)]
 return [('next',-50,a),*common,('next',b,50)]
def stock(rows):
 return {(name,i) for name,a,b in rows for i in range(a,b)}
def valid(rows,office):
 return rows==ledger(token,office) and len(stock(rows))==sum(b-a for _,a,b in rows)
within=ledger(token,'within');along=ledger(token,'along')
assert valid(within,'within') and valid(along,'along')
assert len(stock(within)&stock(along))==10 and len(stock(within+along))==180
assert len(stock(within))==90 and len(stock(along))==100
assert not valid(within+[within[0]],'within')
assert not valid(along+[along[1]],'along')
assert not valid([('next',-45,45),along[1]],'along')
assert owners[0]['head']==owners[1]['head']
for change in [dict(owner='B'),dict(first=2),dict(stock='next'),dict(direction=mul(d,-1)),
               dict(survey=owners[1]['survey']),dict(interval=[0,10]),dict(turn=1)]:
 assert ledger(token|change,'along') is None
assert ledger(key(owners[1]),'along') is None
marks=[dict(address=x,point=pair(at(P,d,x-.5)),downTrial=1.75-x) for x in [.455,.48,.495,.5,.505,.52,.545]]
report=dict(token=token,within=within,along=along,marks=marks,hits=hits,incidence=d[1],
            left=left,right=right,short=.045-left,extra=right-.045,unassigned=right-.055,
            delta=delta,excess=excess,difference=excess-delta,resultant=resultant,
            magnitude=hypot(*resultant),owners=records,receipt=None)
(out/'geometry.json').write_text(json.dumps(report,indent=2)+'\n')
print(d,records[0]['pins'][:2],resultant)
for b in records[0]['bodies']:print(b['plan'],b['length'],b['incidence'],[x and x['t'] for x in b['cuts']])
