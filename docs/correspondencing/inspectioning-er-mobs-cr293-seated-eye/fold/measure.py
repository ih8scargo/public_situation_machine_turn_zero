"""Python 3 from the 6d966a38 checkout. No database or owner records needed."""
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
obs=load(out/'controls.json')
things=load('priv/grounding/eighteenth/configurationings.json')['things']
five=things['five']['paths'][0];screen=things['cross']['point']
p=grid['boundary'][0];u,v,n=[grid[k] for k in ['u','v','normal']]
def folded(x,y,t):
 h=max(0,x+y-4)/2
 a=h*(cos(radians(t))-1)
 return add(add(p,mul(u,x+a)),add(mul(v,y+a),mul(n,sqrt(2)*h*sin(radians(t)))))
assert dist(folded(2,2,0),five[-1])<1e-12
assert len(obs['SAVES'])==3 and all(r['restored'] and r['head']==obs['SAVES'][0]['head'] for r in obs['SAVES'])
def coordinates(pt,origin,right,up):
 d=sub(pt,origin)
 return [dot(d,k) for k in [right,up,unit(cross(right,up))]]
def compare(q):
 return dict(HERE=coordinates(q,five[-1],u,v),TWO=coordinates(q,screen,[1,0,0],[0,1,0]))
def chart(k,q):return C(q) if k=='B' else q
def back(k,q):return A(q) if k=='B' else q
evidence={}
for k in 'AB':
 a=obs[k];assert a['mounted']==None and a['face']['receiver']==None
 assert dist(chart(k,five[-1]),a['center'])<1e-10
 steps=[];links=[];rail=[]
 for f in a['folds']:
  t=f['angle'];tip=folded(4,4,t)
  assert f['mounted_hinge']==f['acquired_face']==None and f['inverse_residual']<1e-10
  for q,(x,y) in zip(f['after'],[(0,0),(4,0),(4,4),(0,4)]):
   assert dist(back(k,q),folded(x,y,t))<1e-10
  cells=[]
  for r in f['squares']:
   i,j=map(int,r['id'].split('/')[1:])
   order=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
   pts=[chart(k,folded(x,y,t)) for x,y in order]
   assert dist(chart(k,folded(i+.5,j+.5,t)),r['center'])<1e-10
   assert all(abs(dist(x,y)-1)<1e-10 for x,y in zip(pts,pts[1:]+pts[:1]))
   cells.append(dict(square=r['id'],corners=pts,undo=[chart(k,folded(x,y,0)) for x,y in order],
    diagonal=dist(pts[0],pts[2]),other=dist(pts[1],pts[3]),receipt=None))
  steps.append(dict(angle=t,cells=cells,tip=chart(k,tip),signed=compare(tip),
   gap=dist(tip,five[-1]),chord34=dist(p,folded(3,4,t)),chord43=dist(p,folded(4,3,t))))
 assert steps[0]==steps[-1]
 assert abs(steps[4]['signed']['HERE'][2]-sqrt(8))<1e-10
 for i,c in enumerate(a['rail']):
  x,y=c['path'];l,h=c['interval']
  assert c['cob_course']==None and abs(dist(x,y)-.6)<1e-10 and abs(h-l-.6)<1e-10
  assert dist(back(k,x),obs['A']['rail'][i]['path'][0])<1e-10
  if i:assert a['rail'][i-1]['path'][1]==x
  rail.append(dict(card=c['card'],delta=sub(y,x),inverse=[y,x],receiver=None))
 for i,(x,y) in enumerate(zip(a['circuit'],a['circuit'][1:])):
  x,y=x['point'],y['point']
  assert abs(dist(x,y)-1)<1e-10
  for c in a['rail']:
   s,e=c['path']
   pair=[dist(x,s),dist(y,e)];reverse=[dist(x,e),dist(y,s)]
   assert min(max(pair),max(reverse))>=.2-1e-10
   links.append(dict(interval=i,card=c['card'],entryExit=pair,reverse=reverse,receiver=None))
 assert len(links)==160
 tail=a['detent']['folded_tail']
 def embed(q):return add(p,add(mul(u,q[0]),add(mul(v,q[1]),mul(n,q[2]))))
 tip=back(k,rail[-1]['inverse'][0])
 evidence[k]=dict(folds=steps,links=links,rail=rail,terminal=compare(tip),terminalToFive=sub(tip,five[-1]),
  trialTail=compare(embed(tail)),trialHeads=[compare(embed(s['folded_head'])) for s in a['detent']['samples']],issued=None)
for a,b in zip(obs['A']['folds'],obs['B']['folds']):
 for x,y in zip(a['after'],b['after']):
  assert dist(C(x),y)<1e-10 and dist(A(y),x)<1e-10
  assert dist(A(C(x)),x)<1e-10 and dist(C(A(y)),y)<1e-10
for i in range(16):
 for j in range(10):
  q=evidence['A']['links'][10*i+j];r=evidence['B']['links'][10*i+j]
  assert dist(q['entryExit'],r['entryExit'])<1e-10
lo,hi=0,90
for _ in range(55):
 mid=(lo+hi)/2
 if folded(4,4,mid)[1]>0:lo=mid
 else:hi=mid
# Detached one-sided fixture. Direction and zero are test inputs only.
guards=[]
for owner in ['A','B']:
 for sign in [-1,1,None]:
  for t in [0,134.999,135,135.001,270,360,-1]:
   for step in [-1,1]:
    candidate=owner=='A' and 0<=t<=135 and step==sign
    guards.append(dict(owner=owner,fixtureSign=sign,degrees=t,step=step,preview=candidate,issued=None))
assert sum(r['preview'] for r in guards)==6
(out/'geometry.json').write_text(json.dumps(dict(evidence=evidence,guards=guards,zeroY=hi),indent=1)+'\n')
print('ground',hi,'five',compare(five[-1]),'terminal',evidence['A']['terminalToFive'])
for row in evidence['A']['folds']:print(row['angle'],row['signed']['HERE'],row['chord34'],row['tip'][1])
print('tail',evidence['A']['trialTail'],'head',evidence['A']['trialHeads'][0])
print('min',min(max(q['entryExit']) for q in evidence['A']['links']))
