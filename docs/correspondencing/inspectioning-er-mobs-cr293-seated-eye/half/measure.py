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
def near(x,y): assert abs(x-y)<1e-9,(x,y)
def same(p,q):near(dist(p,q),0)
def along(p,v,s):return add(p,mul(v,s))
def length(ps):return sum(dist(p,q) for p,q in zip(ps,ps[1:]))
def inside(p,box):return all(l<=x<=h for x,l,h in zip(p,*box))
row=a['rows'][0]
live=r['ordinary']
for k in ['reference','door','actual','occasion','source','camera']:
 if k!='door':assert row[k]==live[k]
assert live['course']==[27,28,27] and live['turn']==0 and all(live[k] for k in ['scopeRefused','purchaseRefused','returned','focus','staleRefused','foreignRefused'])
for chart in a,b:
 assert chart['rows'][0]==chart['rows'][2]
 for q in chart['rows']:
  assert q['halves']['road'] is q['halves']['entered_half'] is q['material_step'] is q['receiving_face'] is None
for x,y in zip(a['rows'],b['rows']):
 for k in ['seat','bar','reference']:same(A(y[k]),x[k])
 same(A(y['station']['reference']),x['station']['reference'])
# First two signed SEAM intervals. Extents are cumulative.
parts=load('priv/grounding/twentieth/twentieth-c-relationings.json')['seam']['halfSections'][:2]
p,q=[s['path'] for s in parts]
same(p[-1],q[0])
seam=p+q[1:]
for path in p,q:near(length(path),.5)
near(length(seam[::-1]),1)
assert inside(seam[0],stock['cb:monitor'])
events=[]
for k in ['cb:monitor','cb:glass']:
 for z in [v[2] for v in stock[k]]:
  for i,(u,v) in enumerate(zip(seam,seam[1:])):
   if v[2]<=z<u[2]:
    t=(z-u[2])/(v[2]-u[2])
    pt=along(u,sub(v,u),t)
    assert inside(pt,stock[k])
    events.append(dict(stock=k,point=pt,distance=length(seam[:i+1])+dist(pt,u),tangent=unit(sub(v,u))))
events.sort(key=lambda x:x['distance'])
assert len(events)==3
chain=row['halves']['inverse'][::-1]
near(length(chain),1)
curve=dict(halves=[length(p),length(q)],chord=dist(seam[0],seam[-1]),inverse=seam[::-1],
 seatedChord=dist(chain[0],chain[-1]),jointGap=dist(p[-1],chain[1]),crossings=events,
 incoming=unit(sub(p[-1],p[-2])),entering=unit(sub(q[1],q[0])),terminal=unit(sub(q[-1],q[-2])))
# Finite pipe, without conflating the transverse ribbon or L7 addresses.
u,v=[s['station']['reference'] for s in a['rows'][:2]]
pipe=dict(chord=dist(u,v),idealArc=1.3*pi/16,tangent=unit(sub(v,u)),trialChord=dist(*[s['station']['trial'] for s in a['rows'][:2]]),
 ribbonChord=dist(*[x['center'] for x in a['sections']]))
assert sum(c['boundary'] for c in r['cells'])==16
def valid(f,x):
 # Convex ordered polygon in its own plane, with outward normal.
 n=f['basis'][2];corners=f['corners']
 return abs(dot(n,sub(x,f['center'])))<1e-9 and all(dot(n,cross(sub(k,j),sub(x,j)))>=-1e-9 for j,k in zip(corners,corners[1:]+corners[:1]))
faces=a['faces']
for f,g in zip(faces,b['faces']):
 assert f['stations']==[27,28] and valid(f,f['center'])
 for x,y in zip(f['corners'],g['corners']):same(A(y),x)
# Conditional trial only. Choose a directed normal approach to the first exterior facet.
face=faces[0]
P=face['center']
U,W,N=face['basis']
T=mul(N,-1)
O=along(P,T,-.5)
end=along(P,T,1)
def local(x):return [dot(sub(x,P),e) for e in (U,W,N)]
def world(l):return add(P,add(mul(U,l[0]),add(mul(W,l[1]),mul(N,l[2]))))
for x in [O,P,end]+face['corners']:same(world(local(x)),x)
def hit(o,d,f):
 n=f['basis'][2];den=dot(d,n)
 if abs(den)<1e-10:return None
 t=dot(sub(f['center'],o),n)/den
 if t>=-1e-10 and valid(f,along(o,d,t)):return t
def hits(fs,o,d):
 return sorted((s,f['address']) for f in fs if (s:=hit(o,d,f)) is not None)
approach=hits(faces,O,T)
near(approach[0][0],.5)
assert approach[0][1]==face['address']
# Include boundary facets on the inside of the pipe. Ignore unexposed internal partitions.
boundary=[]
for c in r['cells']:
 if not c['boundary']:continue
 poly=c['corners'];n=unit(cross(sub(poly[1],poly[0]),sub(poly[-1],poly[0])))
 boundary.append(dict(address=c['id'],corners=poly,center=poly[0],basis=[None,None,n]))
crossings=hits(boundary,O,T)
near(crossings[0][0],.5)
other=along(E,sub(P,E),.9)
same(unit(sub(P,E)),unit(sub(other,E)))
def gate(owner,face_id,pt,d,origin):
 return owner=='A' and face_id==face['address'] and valid(face,pt) and dist(pt,P)<1e-9 and dot(d,N)<0 and dist(origin,pt)<1e-9
trials=dict(geometricOnly=gate('A',face['address'],P,T,P),foreign=gate('B',face['address'],P,T,P),
 depth=gate('A',face['address'],other,T,other),wrongFace=gate('A',faces[1]['address'],P,T,P),
 reverse=gate('A',face['address'],P,N,P),unchanged=gate('A',face['address'],P,T,O))
assert trials['geometricOnly'] and sum(trials.values())==1
assert not valid(face,other)
same(along(end,T,-1),P);same(along(P,T,-.5),O)
near(dist(along(O,T,1),end),.5)
assert min(x[1] for f in faces for x in f['corners'])>max(x[1] for x in seam)
# Straight course between end-edge midpoints of the finite facet
f0,f1=[mul(add(i,j),.5) for i,j in [face['corners'][:2],face['corners'][2:]]]
assert valid(face,f0) and valid(face,f1)
for reach in [.28,.5]:assert not valid(face,along(f0,unit(sub(f1,f0)),reach))
trial=dict(face=face['address'],fromPoint=O,contact=P,signedApproach=T,conditionalEnd=end,localBounds=[local(x) for x in face['corners']],
 inverse=[end,P,O],coincidentProjection=other,depthDifference=dist(P,other),facetMidline=dist(f0,f1),exposedHits=crossings,
 addressChecks=trials,actualSupport=None,receipt=None,purchase=None)
# Detached FOUR lower-edge fold, with sensitivity to a hypothetical spherical load.
seat=stock['cb:seat']
def fold(t):return [1.5+1.63*sin(t),1.63*cos(t),-2.7]
intervals=[]
for radius in [0,.01,.02]:
 times=[acos((seat[i][1]+sign*radius)/1.63) for i,sign in [(1,1),(0,-1)]]
 for t in times:
  x,y,z=fold(t)
  assert seat[0][0]<x<seat[1][0] and seat[0][2]<z<seat[1][2]
  same([1.5+(x-1.5)*cos(t)-y*sin(t),(x-1.5)*sin(t)+y*cos(t),z],fold(0))
 intervals.append(dict(trialRadius=radius,forward=[-degrees(t) for t in times],points=[fold(t) for t in times],reverse=[-degrees(t) for t in times[::-1]]))
samples=load('docs/architecture/inspectioning/one-working-machine/register.json')['deformationTrial']
t=F(1,8);line=F(str(samples[1]))/2;quad=t*(1-t)/5
assert quad-line==F(1,320)
aim=unit(sub(row['camera']['toward'],E))
depth=dot(sub(P,E),aim)
assert depth<0
onAxis=[along(E,aim,z) for z in [1.5,3.228035085]]
for x in onAxis:same(unit(sub(x,E)),aim)
assert not valid(face,onAxis[0]) and not valid(face,onAxis[1])
trial.update(seatedDepth=depth,positiveDepthControl=onAxis)
assert not hits(boundary,q[0],curve['entering'])
eqGap=min(pt[1] for c in boundary for pt in c['corners'])-max(pt[1] for pt in seam)
assert eqGap>0
trial['seamVerticalGapAtLeast']=eqGap
result=dict(curved=curve,pipe=pipe,conditional=trial,sweep=intervals,installedLoad=None,
 eighth=dict(straight=float(line),quadratic=float(quad),halfGap=float((quad-line)/2),observation=None,uncertainty=None))
(out/'geometry.json').write_text(json.dumps(result,indent=2)+'\n')
print(curve['chord'],curve['jointGap'],events,pipe,crossings,trial['facetMidline'],trial['depthDifference'],[i['forward'] for i in intervals])
