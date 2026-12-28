"""Python 3 from the b856ed39 checkout. No database or owner records needed."""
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
r=load(out/'controls.json');d=r['DATA'];Y=1.75;J=[3,Y,0];H=[3,Y,-3]
aff=lambda a,b,t:add(a,mul(b,t))
def rect(z,w):
 return [[3+x*w,Y,z+k*w] for x,k in [(-1,-1),(1,-1),(1,1),(-1,1)]]
def face(box):
 a,b=box
 return [[x,Y,z] for x,z in [(a[0],a[2]),(b[0],a[2]),(b[0],b[2]),(a[0],b[2])]]
def hit(o,f,corners):
 cuts=[]
 for i,(a,b) in enumerate(zip(corners,corners[1:]+corners[:1])):
  k=0 if a[0]==b[0] else 2
  if abs(f[k])<1e-12:continue
  t=(a[k]-o[k])/f[k];q=aff(o,f,t)
  if t>1e-10 and min(a[2-k],b[2-k])-1e-10<=q[2-k]<=max(a[2-k],b[2-k])+1e-10:
   assert dist(aff(q,f,-t),o)<1e-10 and dist(A(C(q)),q)<1e-10
   cuts.append(dict(t=t,point=q,chartB=C(q),edge=[i+1,(i+1)%4+1],joints=[a,b]))
 return sorted(cuts,key=lambda q:q['t'])
def stock(o,f):
 cuts=[]
 for name,(l,h) in [(k,v['bounds']) for k,v in atlas['stock'].items()]:
  if not l[1]<=o[1]<=h[1]:continue
  a=hit(o,f,face([l,h]))
  if a:cuts.append(dict(name=name,first=a[0],last=a[-1],grazing=o[1] in (l[1],h[1])))
 return sorted(cuts,key=lambda x:x['first']['t'])
def trial(owner,z,turn):
 origin=[3,Y,z];frames=dict(four=rect(z,2),localSix=rect(z,3),localEight=rect(z,4),fixedSix=face(atlas['six']),fixedEight=face(atlas['eight']))
 rows=[]
 for i,pair in enumerate(r['pairs']):
  source=d['charts'][owner][pair['id']]
  f=source['bearing']
  if owner=='B':f=[f[0],-f[2],f[1]]
  f=mul(f,turn)
  assert abs(angle(mul(sub(pair['centres'][0],D['eye']),turn),f))<1e-10
  pairpoints=[aff(origin,f,dist(D['eye'],x)) for x in pair['centres']]
  hits={k:hit(origin,f,poly) for k,poly in frames.items()}
  boundary=hits['four'][0];t=boundary['t']
  assert 1.5<t<dist(origin,pairpoints[1])
  rows.append(dict(id=pair['id'],origin=origin,f=f,pockets=pairpoints,hits=hits,
   before=t-1.5,beyond=dist(boundary['point'],pairpoints[1]),stock=stock(origin,f),seatedStock=stock([3,1.63,z],f)))
 return dict(frames=frames,rows=rows)
plans=dict(A=trial('A',-3,1),B=trial('B',3,-1),parallelB=trial('B',3,1))
for a,b in zip(plans['A']['rows'],plans['B']['rows']):
 q=a['hits']['four'][0];x=b['hits']['four'][0]
 assert dist(sub(mul(J,2),q['point']),x['point'])<1e-10
 print(a['id'][-2:],q['edge'],*[round(v,6) for v in q['point']],round(q['t'],6),round(a['beyond'],6),*[round(a['hits'][k][0]['t'],6) for k in ['fixedSix','fixedEight']],x['edge'],[c['name'] for c in a['stock']])
print('five',plans['A']['rows'][4]['stock'])
civic=[]
path=load('docs/architecture/inspectioning/one-working-machine/operating-witness.json')['assembly']['coil']
assert path==d['path']
def at(path,t):
 lengths=[dist(a,b) for a,b in zip(path,path[1:])]
 length=fsum(lengths);s=t*length
 for a,b,h in zip(path,path[1:],lengths):
  if s<=h+1e-12:return aff(a,unit(sub(b,a)),s)
  s-=h
for a,b,ref in zip(*d['civic'],[2.914614088,2.066528282,0,2.737082061,2.132193027]):
 i=a['index'];f=(i-.5)/25
 p,q=at(path,f),at(path[::-1],f)
 assert max(dist(p,a['samples'][4]['point']),dist(q,b['samples'][4]['point']),dist(p,at(path[::-1],1-f)))<1e-10
 assert abs(dist(p,q)-ref)<1e-9
 civic.append(dict(id=a['id'],ordinal=i,letter=a['letter'],boundary=i+1,f=f,before=p,reversed=q,displacement=dist(p,q),returnError=dist(p,at(path[::-1],1-f))))
print('civic',[q['displacement'] for q in civic])
for i,t in enumerate(d['stations']):
 a=radians(45*i);pred=[3+1.5*cos(a),-1+i/8,-3-1.5*sin(a)]
 assert dist(pred,t['point'])<1e-10
# Each hinge is parallel to +X. s gives the sign of the flat Z reach.
def leaf(root,s,length,t,span=(1,5)):
 a=radians(t);c=cos(a);b=sin(a)
 def point(x,l):return [x,Y+l*b,root+s*l*c]
 ends=[point(span[0],length),point(span[1],length)]
 boxes=[]
 for name,v in atlas['stock'].items():
  lo,hi=v['bounds'];xl=max(span[0],lo[0]);xh=min(span[1],hi[0])
  if xl>xh:continue
  lower,upper=0,length
  for origin,slope,k in [(Y,b,1),(root,s*c,2)]:
   if abs(slope)<1e-12:
    if not lo[k]<=origin<=hi[k]:upper=-1
   else:
    start,end=sorted([(lo[k]-origin)/slope,(hi[k]-origin)/slope])
    lower,upper=max(lower,start),min(upper,end)
  if lower<=upper+1e-12:boxes.append(dict(stock=name,along=[lower,upper],x=[xl,xh]))
 inv=[[x,Y+(y-Y)*c-s*(z-root)*b,root+s*(y-Y)*b+(z-root)*c] for x,y,z in ends]
 assert all(dist(p,point0)<1e-10 for p,point0 in zip(inv,[[x,Y,root+s*length] for x in span]))
 return dict(axis=[[x,Y,root] for x in span],signedDegrees=-s*t,free=ends,contacts=boxes,
  developed=length,arc=length*a,chord=2*length*sin(a/2),undo=inv)
hinges=[]
for t in [0,15,30,45,60,75,90]:
 adj=[leaf(-1,1,1,t),leaf(1,-1,1,t)]
 within={k:[leaf(z,-1,2,t),leaf(z,1,2,t)] for k,z in [('A',-3),('B',3)]}
 outer={k:[leaf(z-2,1,2,t),leaf(z+2,-1,2,t)] for k,z in [('A',-3),('B',3)]}
 whole={k:leaf(z-2,1,4,t) for k,z in [('A',-3),('B',3)]}
 sep=lambda a:dist(a[0]['free'][0],a[1]['free'][0])
 assert abs(sep(adj)-2*(1-cos(radians(t))))<1e-10
 assert abs(sep(within['A'])-4*cos(radians(t)))<1e-10
 hinges.append(dict(t=t,adjoining=adj,within=within,outer=outer,whole=whole,gap=sep(adj),withinGap=sep(within['A']),outerGap=sep(outer['A'])))
# Reversal about 1.750 is an involution, but neither floor nor native ceiling is its mate.
reflection=lambda p:[p[0],2*Y-p[1],p[2]]
assert reflection(reflection([3,0,-3]))==[3,0,-3]
for run in r['runs']:
 assert run['exactReturn'] and run['turn']==0 and run['build']=='b856ed39b3025baecf32bd5f88ec65ee7554e5ce'
 for frame,i in zip(run['frames'],[1,2,3,4,5,6,7,0,1],strict=True):
  w=frame['camera'];assert dist(w[12:15],D['eye'])<1e-10
  assert angle(mul(w[8:11],-1),plans['A']['rows'][i]['f'])<1e-9
 assert dist(run['frames'][0]['camera'],run['frames'][-1]['camera'])<1e-10
for p in d['snapshots']:assert p['unchanged'] and p['head']==d['snapshots'][0]['head']
assert d['snapshots'][0]==d['snapshots'][-1]
err=[]
for t in [0,45,270,360,630,720]:
 a=radians(t);point=[3+1.5*cos(a),-1+t/360,-3-1.5*sin(a)]
 err.append(dict(degrees=t,point=point,relative=t/360,ground=point[1],inverse=(point[1]+1)*360))
data=dict(plans=plans,hinges=hinges,civic=civic,helix=err,post=atlas['fixed']['post'],J=J,U13=r['U13'],horse=d['charts']['A']['ROOMING/05']['horse'])
(out/'geometry.json').write_text(json.dumps(data,indent=1)+'\n')
