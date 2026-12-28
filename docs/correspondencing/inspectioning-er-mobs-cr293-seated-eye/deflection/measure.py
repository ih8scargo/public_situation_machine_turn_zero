"""Python 3 from the a246f4ed checkout. No database or owner records needed."""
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
r=load(out/'controls.json');native=r['REG'];sc=native['screen']
assert sc['center']==M and sc['faces']['A']['origin']==B
W,h=sc['dimensions'];gl,gh=stock['cb:glass']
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
def aperture(o,pair):
 paths=[]
 for pt in pair:
  d=unit(sub(pt,o));z=shoot(o,d,B,N)
  z.update(edge=pt,edgeDepth=dist(o,pt),through=z['t']>=dist(o,pt)-1e-10,
   verticalMargin=h/2-abs(z['A'][1]-B[1]),stock=stockpath(o,z['A']))
  paths.append(z)
 return dict(paths=paths,**coverage([q['A'][0] for q in paths]))
def glass(z):return [[x,2.4,z] for x in (gl[0],gh[0])]
trial={}
for name,o in [('Eye',E),('Table',native['camera'])]:
 trial[name]={}
 for k,pair in [('near',glass(gl[2])),('rear',glass(gh[2]))]+[('ninth'+str(i),[mul(add(a,d),.5),mul(add(b,c),.5)]) for i,(a,b,c,d) in enumerate(native['aperture'])]:
  row=aperture(o,pair);trial[name][k]=row
  print(name,k,round(row['span'],6),row['residual'],row['paths'][0]['A'],row['paths'][0]['through'])
obs={}
for walk in r['browser']:
 frames=walk['frames'];cam=frames[0]
 for t in frames:
  assert t['world']==cam['world'] and t['projection']==cam['projection'] and t['origin']==E
 assert frames[2]['chart']!=cam['chart']==frames[3]['chart']
 poly=clip(cam,corners);pts=clip(cam,[left,right])
 record=dict(screen=[project(cam,q) for q in corners],atCenter=[project(cam,q) for q in [left,B,right]],
  near=[project(cam,q) for q in glass(gl[2])],clipped=poly,rectangle=coverage([q[0] for q in poly]),
  middle=coverage([q[0] for q in pts]),stock=[stockpath(E,q) for q in [left,B,right]+poly],
  COB=project(cam,r['LAND']['landing']['cob_base']))
 obs[walk['door']]=record
 print(walk['door'],record['rectangle'],record['middle'],[(round(q['depth'],5),round(q['ndc'][0],5)) for q in record['atCenter']])
assert obs['ROOMING/01']['rectangle']['span']<1
pin=[]
for z in [gl[2],gh[2],lo[2],M[2],hi[2]]:
 q=shoot(E,unit(sub(B,E)),[3,2,z],N);q['normalOffset']=z-gl[2];pin.append(q)
assert dist(pin[0]['A'],pin[1]['A'])>.009
for q in pin:assert dist(shoot(E,unit(sub(q['A'],E)),B,N)['A'],B)<1e-10
assert abs(gh[2]-gl[2]-.009)<1e-10
assert r['REG']['fold'][0]==r['REG']['fold'][-1]
for f in native['fold']:
 for k in ['tip','pivot','five','screen_center','tip_return']:
  assert dist(C(f['charts']['A'][k]),f['charts']['B'][k])<1e-10
 assert f['inverse_residual']<1e-10 and f['directed_head']==None
a=r['prior']
assert abs(a[0]-a[1]-4*sqrt(2))<1e-10
assert all(v==r['saves'][0] for v in r['saves'])
assert len(set(q['bearing'] for q in r['saves'][0]))==3
assert all(q['head']==r['saves'][0][0]['head'] for q in r['saves'][0])
xt,s,yt=r['A']['marks'];assert xt==D['hips']['left'] and yt==D['hips']['right']
marks=[add(xt,[0,-.025,0]),s,add(yt,[0,.025,0])]
assert marks[0][1]<marks[2][1]
section=[]
for side in (1,3*sqrt(2),6):
 d=[0,side,side];end=add(G,d)
 section.append(dict(trialOrigin=G,end=end,developed=hypot(*d),inverse=sub(end,d)))
axes=[]
for q in corners:
 foot=[q[0],0,q[2]]
 axes.append(dict(A=[q,foot],B=[C(q),C(foot)],inverse=sub(q,sub(q,foot))))
 assert dot([1,0,0],sub(q,foot))==0
# Fit attack. Endpoints fill [0,1] even after one edge was clipped.
fraud={}
for k,row in obs.items():
 lim=row['rectangle']['limits']
 if lim:
  forced=[(x-lim[0])/(lim[1]-lim[0]) for x in lim]
  assert forced==[0,1] and row['rectangle']['span']<1
  fraud[k]=dict(forced=forced,falseScale=W/(lim[1]-lim[0]))
backRay=shoot(E,unit(sub(M,E)),[3,2,gh[2]],N)
assert abs(backRay['A'][1]-2.4+.009625)<1e-12
assert abs(C(backRay['A'])[2]+2-.009625)<1e-12
# A directed test segment is separate from the course through the stock.
for name,o in [('Eye',E),('Table',native['camera'])]:
 for tag,z in [('near',gl[2]),('rear',gh[2])]:
  q=trial[name][tag]
  q['backsolve']=[shoot(o,unit(sub(a,o)),[3,2,z],N)['A'] for a in [left,B,right]]
  q['edgeError']=[a[0]-b[0] for a,b in zip(q['backsolve'][::2],glass(z))]
  assert q['edgeError'][0]<0<q['edgeError'][1]
  for v0 in q['paths']:
   x=shoot(o,unit(sub(v0['A'],o)),[3,2,z],N)
   assert dist(v0['edge'],x['A'])<1e-10
  assert abs(q['span']-coverage([v0['A'][0] for v0 in reversed(q['paths'])])['span'])<1e-12
g=dict(forced=fraud,crossRay=backRay,frames=obs,trials=trial,pin=pin,centered=marks,Bmarks=list(map(C,marks)),sections=section,perpendiculars=axes)
(out/'geometry.json').write_text(json.dumps(g,indent=1)+'\n')
