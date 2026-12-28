from pathlib import Path
from math import *
import json
out=Path(__file__).parent
load=lambda f:json.loads(Path(f).read_text())
atlas=load('docs/architecture/inspectioning/machine-atlas/source-world.json')
D=load('priv/grounding/eighteenth/direct-arrival.json')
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
from fractions import Fraction as F
r=load(out/'controls.json')
a,b=[r['charts'][k] for k in 'AB']
prior=load('docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye/roundabout/geometry.json')
root=Path('docs/architecture/inspectioning/one-working-machine')
h=load(root/'register.json')['deformationTrial']
coil=load(root/'operating-witness.json')['assembly']['coil']
def eq(x,y):
 assert abs(x-y)<1e-10,(x,y)
def same(p,q):eq(dist(p,q),0)
def pair(p):
 same(A(C(p)),p)
 return dict(A=p,B=C(p),inverse=A(C(p)))
def yaw(v):return degrees(atan2(v[0],v[2]))
def wrap(d):return (d+180)%360-180
def Ht(t):return t*(1-t)/5
cams={}
for key,g in a['courses'].items():
 d=unit(sub(g['extended'],E))
 same(C(g['extended']),b['courses'][key]['extended'])
 old=prior['rooms'][str(int(key[-2:]))]
 eq(old['yaw'],yaw(d))
 same(d,old['direction'])
 cams[key]=dict(yaw=yaw(d),centered=g['centered'],rear=wrap(yaw(d)+180))
rows=[]
for direction in (1,-1):
 seq=[]
 for j in (range(5) if direction==1 else range(4,-1,-1)):
  u,v=a['stations'][j],b['stations'][j]
  old=prior['stations'][j]
  assert u['id']==v['id']=='cb:yt-pipe/station/'+str(24+j)
  assert u['letter']==v['letter']==old['glyph']+old['letter'].split('-')[-1]
  assert u['sample']==v['sample']==old['sample']==48-3*j
  assert u['detent']==v['detent']==None
  for name,prev in [('reference','pipe'),('trial','trial')]:
   same(u[name],old[prev]['A'])
   same(A(v[name]),u[name])
  same(sub(u['trial'],u['reference']),[0,h[j],0])
  same(add(v['trial'],[0,0,h[j]]),v['reference'])
  eq(u['signed_up'],Ht(F(j,4)))
  eq(v['signed_up'],h[j])
  eq(u['helical_up'],coil[u['sample']][1]-coil[48][1])
  eq(v['helical_up'],j/32)
  theta=yaw(sub(u['reference'],S))
  eq(theta,u['bearing']-90)
  tests=sorted([(wrap(c[side]-theta),key,side) for key,c in cams.items()
                for side in ('yaw','rear')],key=lambda z:abs(z[0]))
  seq.append(dict(station=24+j,theta=theta,sample=u['sample'],letter=u['letter'],up=h[j],
    rise=j/32,nearest=tests[0],allOffsets=tests,
    tableLocal=[dot(sub(u['reference'],a['table']['center']),e) for e in a['table']['basis']],
    cobSeparation=dist(u['reference'],a['courses']['ROOMING/01']['cob']['mark'])))
 rows.append(seq)
assert rows[0]==rows[1][::-1]
dh=[q-p for p,q in zip(h,h[1:])]
eq(sum(h),.125);eq(sum(dh),0);eq(sum(map(abs,dh)),.10)
counter=[]
for j in range(4):
 t=F(2*j+1,8)
 line=(F(str(h[j]))+F(str(h[j+1])))/2
 eq(Ht(t)-line,F(1,320))
 counter.append(dict(t=float(t),straight=float(line),quadratic=float(Ht(t)),observed=None))
# Glass plane intersection on the signed Eye ray, tested against finite faces.
def cut(end,z):
 d=sub(end,E)
 t=(z-E[2])/d[2]
 q=add(E,mul(d,t))
 same(sub(q,mul(d,t)),E)
 inside=all(l<=x<=u for x,l,u in zip(q[:2],*stock['cb:glass']))
 return dict(t=t,withinSight=0<=t<=1,insideGlassXY=inside,**pair(q))
def reading(end,opening):
 near,rear,monitor=[cut(end,z) for z in (-1.034,-1.025,-1.01)]
 uv=[(monitor['A'][j]-opening[0][j])/(opening[2][j]-opening[0][j]) for j in range(2)]
 return dict(near=near,rear=rear,monitor=monitor,uv=uv,inside=all(0<=k<=1 for k in uv),
  forward=unit(sub(end,E)),elevation=degrees(asin(unit(sub(end,E))[1])))
slices=[]
assert r['bellows']==load('priv/grounding/twentieth/twentieth-c-relationings.json')['bellows']
for i,s in enumerate(r['bellows']):
 p=s['reference']
 same(s['sight'][0],E)
 same(s['sight'][1],p)
 u,v,n=s['basis']
 same(cross(u,v),n)
 same(add(p,mul(u,.9)),[3.9,2.4,-1.035])
 for q in s['section']:
  local=[dot(sub(q,p),axis) for axis in (u,v,n)]
  same(list(map(abs,local)),[.31,.31,0])
  same(add(p,add(mul(u,local[0]),mul(v,local[1]))),q)
 op=s['opening']
 held=reading(r['bellows'][0]['reference'],op)
 own=reading(p,op)
 same(own['uv'],[.5,.5])
 assert held['inside']==(i<2)
 trial=add(p,[0,.05,0])
 same(sub(trial,[0,.05,0]),p)
 slices.append(dict(index=i,angle=s['angle'],original=pair(p),held=held,own=own,
    conditionalYT=reading(trial,op),inverse=pair(sub(trial,[0,.05,0])),elected=None))
for row in a['post']:eq(row['post_section']['margin'],-.59)
cases=[]
for j in range(4):
 y=[s['reference'][1] for s in r['bellows']]
 z=y.copy();z[j]+=.05
 cases.append(dict(trialIndex=j,before=y,after=z,back=y))
table=a['table']
marks=[pair(add(table['center'],mul(table['basis'][0],i-1.5))) for i in range(4)]
for x,y in zip(marks,marks[1:]):eq(dist(x['A'],y['A']),1)
q=a['square']
for j in range(2):same(mul(add(q['flat'][j],q['flat'][j+2]),.5),q['center'])
eq(dist(*q['raised_b']['endpoints']),6)
assert q['material_half_endpoints'] is None
# Detached interval reading only. No hardware endpoint or acquisition.
levels=[1169,1170,1190,1230,1245,1275,1320,1321]
steps=[dict(levelThousandths=x,accepted=1170<=x<=1320,offsetFromSixthThousandths=x-1230) for x in levels]
assert [x['accepted'] for x in steps]==[False]+[True]*6+[False]
assert [1230+x['offsetFromSixthThousandths'] for x in steps[::-1]]==levels[::-1]
# Seat interference during the detached FOUR rotation.
wall=prior['rooms']['4']['wall']['A']
seat=stock['cb:seat']
arc=[]
for bound in reversed(seat):
 theta=-acos(bound[1]/wall[1])
 p=[wall[0]-wall[1]*sin(theta),wall[1]*cos(theta),wall[2]]
 assert all(seat[0][j]<=p[j]<=seat[1][j] for j in (0,2))
 eq(hypot(p[0]-wall[0],p[1]),wall[1])
 arc.append(dict(degrees=degrees(theta),point=pair(p)))
# Original prepared references only.
first=load('docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye/inaugural/controls.json')['native']['touch']['chaining']
p,m,z=first['A']
eq(dist(p,m),.5);eq(dist(m,z),.5)
assert first['actualEndpoints'] is None and first['actualJoint'] is None
halves=dict(forward=[p,m,z],inverse=[z,m,p],arcLength=dist(p,m)+dist(m,z),chord=dist(p,z),materialReceipt=None)
assert all(row['cob']['mark']==[3,.52,-2.5] for row in a['courses'].values())
assert all(s['own']['inside'] for s in slices)
assert [s['own']['near']['withinSight'] for s in slices]==[False,True,True,True]
results=dict(half=halves,seatArc=arc,cameras=cams,forward=rows[0],reverse=rows[1],changes=dh,interiorSum=sum(h),
 net=sum(dh),variation=sum(map(abs,dh)),intermediates=counter,slices=slices,
 alternatives=cases,tableMarks=marks,steps=steps,materialJoin=None,roadReceipt=None)
(out/'geometry.json').write_text(json.dumps(results,indent=2)+'\n')
print([(x['theta'],x['nearest'],x['tableLocal']) for x in rows[0]])
print([(s['held']['uv'],s['conditionalYT']['uv'],s['own']['near']['A']) for s in slices])
