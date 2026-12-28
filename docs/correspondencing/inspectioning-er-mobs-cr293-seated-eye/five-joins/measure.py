"""Run at the a010b4bb repository root. Reads the two signed controls beside this script."""
from pathlib import Path
from math import *
import json
here=Path(__file__).parent
load=lambda p:json.loads(Path(p).read_text())
c=load(here/'controls.json')
atlas=Path('docs/architecture/inspectioning/machine-atlas')
world=load(atlas/'source-world.json')
body=load(atlas/'third/human/body-witness.json')
civic=load('priv/grounding/eighteenth/civic-registration.json')['registration']['hips']
L=body['landmarks']
sub=lambda a,b:[x-y for x,y in zip(a,b)]
add=lambda a,b:[x+y for x,y in zip(a,b)]
mul=lambda a,k:[x*k for x in a]
dot=lambda a,b:sum(x*y for x,y in zip(a,b))
unit=lambda a:mul(a,1/hypot(*a))
cross=lambda a,b:[a[i-2]*b[i-1]-a[i-1]*b[i-2] for i in range(3)]
C=lambda p:[p[0]+3,p[2]+5.02,.4-p[1]]
A=lambda p:[p[0]-3,.4-p[2],p[1]-5.02]
def rect(x,z,w,h):return [x,z,x+w,z+h]
def overlap(p,q):return prod(max(0,min(p[i+2],q[i+2])-max(p[i],q[i])) for i in [0,1])
def footprint(k):return [p[i] for p in world[k] for i in [0,2]]
eight=footprint('eight');six=footprint('six')
r={'nativeEight':world['eight'],'fixedSix':world['six'],'nativePost':world['fixed']['post'],'area':{},'hip':{},'supports':c['faces'],'pair':[]}
for id,f in dict(here4=rect(1,-5,4,4),across4=rect(1,1,4,4),here6=rect(0,-6,6,6),across6=rect(0,0,6,6)).items():
 r['area'][id]=dict(bounds=f,fixedSix=overlap(f,six),nativeEight=overlap(f,eight))
assert [r['area'][k]['fixedSix'] for k in ('here4','across4')]==[14,0]
for key,row in enumerate(c['faces']):
 a=row['a'];b=row['b']
 assert max(dist(C(p),q) for p,q in zip(a['corners'],b['corners']))<1e-12
 assert max(dist(A(q),p) for p,q in zip(a['corners'],b['corners']))<1e-12
for chart in 'ab':
 s,t=[x[chart] for x in c['faces'][1:3]]
 assert s['center']==t['center'] and dot(s['normal'],t['normal'])==-1
 assert all(min(dist(p,q) for q in t['corners'])<1e-12 for p in s['corners'])
for side,name in [('L','left'),('R','right')]:
 old=L[side+'hip'];h=civic[name];a=L[side+'ankle'];k=L[side+'knee'];toe=L[side+'toe']
 p=L[side+'seat'];patch=body['contactPatches'][side]
 q=[h[0],p[1],h[2]]
 margins=[min(q[i]-min(x[i] for x in patch),max(x[i] for x in patch)-q[i]) for i in [0,2]]
 assert min(margins)>0
 u,v=.52,.57
 bend=lambda pt:degrees(acos((dist(pt,a)**2-u*u-v*v)/(2*u*v)))
 axis=unit(sub(a,h));d=dist(a,h);s=(u*u-v*v+d*d)/(2*d)
 center=add(h,mul(axis,s));radius=sqrt(u*u-s*s)
 radial=sub(k,center);e=unit(sub(radial,mul(axis,dot(radial,axis))));f=cross(axis,e)
 knees=[]
 for deg in (0,90,180,270,360):
  knee=add(center,mul(add(mul(e,cos(radians(deg))),mul(f,sin(radians(deg)))),radius))
  assert abs(dist(knee,h)-u)<1e-12 and abs(dist(knee,a)-v)<1e-12
  knees.append(dict(deg=deg,knee=knee,B=C(knee),shift=dist(knee,k)))
 assert dist(knees[0]['knee'],knees[-1]['knee'])<1e-12
 stock=next(t[3] for t in body['segments'] if t[1]==side+'ankle' and t[2]==side+'toe')
 r['hip'][side]=dict(archive=old,civic=h,projected=q,intermediate=add(q,[0,.04,0]),margins=margins,oblique=dist(p,h),plan=dist(old,h),vertical=dist(q,h),originalBend=bend(old),newBend=bend(h),center=center,radius=radius,sweep=knees,ankle=a,toe=toe,footRadius=stock,capsuleFloorGap=min(a[1],toe[1])-stock,load=None)
print(r['area']);print([(s,x['originalBend'],x['newBend'],x['margins'],x['capsuleFloorGap'],x['sweep'][0]) for s,x in r['hip'].items()])
# Distinct parent bearings from source, not equal detents.
rooms=load('priv/grounding/eighteenth/responsive-registration.json')['doors']
rad=lambda v:atan2(v[0],v[2])
def rotate(v,t):return [v[0]*cos(t)+v[2]*sin(t),v[1],-v[0]*sin(t)+v[2]*cos(t)]
pivot=[3,1,-3]
turn=lambda p,t:add(pivot,rotate(sub(p,pivot),t))
frames=c['gallery'][0]['visits']
poses={}
r['depth']=[]
for visit in frames:
 i=int(visit['door'][-1])-1
 before,picked,look,one,two,again,zero,table,back=visit['states']
 assert picked['matrix']==back['matrix'] and one['matrix']==again['matrix'] and look['matrix']==zero['matrix']
 a,b=[x['p'] for x in look['pockets']]
 poses[i]=(a,b)
 eye=look['camera']
 assert dist(eye,[3,1.63,-3])<1e-12
 axis=rooms[i]['bearing']
 assert dist(unit(sub(a,eye)),axis)<1e-12
 r['depth'].append(dict(door=i+1,one=dot(sub(a,eye),axis),two=dot(sub(b,eye),axis),screenGap=dist(*[x['css'] for x in look['pockets']]),matrixDifference=dist(one['matrix'],two['matrix']),tableClip=[not x['clip'] for x in table['pockets']],restored=True))
for i,(p,_) in sorted(poses.items()):
 for j,(a,b) in sorted(poses.items()):
  theta=remainder(rad(rooms[j]['bearing'])-rad(rooms[i]['bearing']),2*pi)
  delta=sub(b,a)
  forward=add(turn(p,theta),delta);undo=turn(sub(b,delta),-theta)
  wrong=sub(turn(b,-theta),delta)
  r['pair'].append(dict(source=i+1,target=j+1,degrees=degrees(theta),delta=delta,forward=dist(forward,b),inverse=dist(undo,p),wrong=dist(wrong,p)))
assert max(max(x['forward'],x['inverse']) for x in r['pair'])<1e-12
print('order',sum(x['wrong']>1e-12 for x in r['pair']),r['pair'][4],max(x['inverse'] for x in r['pair']))
print('depth',r['depth'][0],max(x['screenGap'] for x in r['depth']),max(x['matrixDifference'] for x in r['depth']))
r['light']=[]
target=[3,1.75,0];eye=L['eye']
for z in [-1.034,-1.025]:
 for mode,base,end in [('direct',eye,target),('translate',add(eye,[0,.04,0]),add(target,[0,.04,0])),('reAim',add(eye,[0,.04,0]),target)]:
  u=(z-base[2])/(end[2]-base[2]);q=add(base,mul(sub(end,base),u))
  r['light'].append(dict(z=z,mode=mode,t=u,hit=q,gap=1.75-q[1],out=dist(base,q),back=dist(q,end)))
r['trialGrid']=dict(origin=[.5,0,-6.5],axes=['+X','+Y','+Z'],pitch=1,seamX=4.5,owner=None,cage=None)
r['rail']=[x['cob_course'] for x in c['nav']]
assert r['rail']==[None]*20
r['missing']=[x['id'] for x in c['actuarial']['rows'] if x['registered'] is False]
assert r['missing']==['ALCOVE','GLASS','POINTING-BAR','JOINED-I','COB-RAIL']
# A trial grid is indexed independently within each owner. C only changes chart.
r['trialGrid']['indexTests']=[]
for owner in ['owner-1','owner-2']:
 for sign in [1,-1]:
  indices=range(8) if sign==1 else reversed(range(8))
  points=[[1+i,.5+j,-6+k] for i in indices for j in range(8) for k in range(8)]
  halves=[sum(p[0]<4.5 for p in points),sum(p[0]>4.5 for p in points)]
  assert halves==[256,256]
  r['trialGrid']['indexTests'].append(dict(trial=owner,direction=sign,halves=halves,first=points[0],last=points[-1],inverseError=max(dist(A(C(p)),p) for p in points),adopted=False))
r['trialGrid']['lines']=[[.5,0,-2.5],[4.5,0,-2.5],[8.5,0,-2.5]]
r['trialGrid']['seam']=[[4.5,0,-6.5],[4.5,0,1.5]]
r['trialGrid']['reciprocal']=[C(p) for p in reversed(r['trialGrid']['lines'])]
for face in c['faces']:
 points=face['a']['corners']
 box=[min(p[0] for p in points),min(p[2] for p in points),max(p[0] for p in points),max(p[2] for p in points)]
 face['nativeEightPlanOverlap']=overlap(box,eight)
assert sum(not x['registered'] for x in c['actuarial']['rows'])==5
assert len(c['firstProfiles'][-1]['cards'])==20
for card in c['firstProfiles'][-1]['cards']:
 assert card['cob_course'] is None and card['firstEqual']
 assert bool(card['closing'])==(card['ordinal'] in (2,5,9))
(here/'geometry.json').write_text(json.dumps(r,indent=1)+'\n')
