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
from fractions import Fraction as F
r=load(out/'controls.json')
pairs=load('docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye/gallery/controls.json')['pairs']
root=Path('docs/architecture/inspectioning/one-working-machine')
arc=load(root/'motor-witness.json')['composition']['arc']
coil=load(root/'operating-witness.json')['assembly']['coil']
def eq(a,b):
 assert abs(a-b)<1e-10,(a,b)
def signed(p):
 eq(dist(A(C(p)),p),0)
 return dict(A=p,B=C(p),inverse=A(C(p)))
def yaw(d):return degrees(atan2(d[0],d[2]))
up=[0,1,0]
n=unit(sub(pairs[0]['points'][0],E))
right=cross(up,n)
cup=r['cup']
collar=r['fittings']['collar'][0][0]
valve=r['valve']['flap']['site']
section=r['valve']['references']['Station 24']
def local(p):
 return [dot(sub(p,collar),a) for a in (right,up,n)]
def transport(p):
 x,y,z=sub(p,cup)
 q=add(collar,add(mul(right,x),add(mul(up,y),mul(n,z))))
 eq(dist(add(cup,local(q)),p),0)
 return q
cloth=[transport(p) for p in r['fittings']['sail'][0][:4]]
x,y,z=local(valve)
gap=z-local(cloth[0])[2]
eq(dot(n,r['valve']['route']['direction']),0)
foot=sub(valve,mul(n,gap))
nearest=min(cloth,key=lambda p:dist(p,foot))
eq(dist(nearest,cloth[1]),0)
dx=x-local(nearest)[0]
dy=y-local(nearest)[1]
assert dx>0 and dy<0
eq(hypot(dx,dy,gap),dist(nearest,valve))
clothTest=dict(normal=n,right=right,collarLocalValve=local(valve),planeZ=local(cloth[0])[2],
 corners=[signed(p) for p in cloth],gap=gap,projection=signed(foot),excess=[dx,dy],
 nearest=signed(nearest),finiteDistance=dist(valve,nearest),halfResidual=.5+gap,
 excessOver49=-gap-.49,overCross=.5+gap-.009625,parallel=True,mount=None)
rooms={}
lo,hi=atlas['six']
for i,row in enumerate(pairs,1):
 a,b=row['points']
 d=unit(sub(a,E))
 eq(dist(a,E),1.5)
 eq(dist(add(E,mul(d,dist(E,b))),b),0)
 az,entered,cut=r['ledger'][i-1]
 eq(yaw(d),entered)
 eq(dist(unit(sub(cut,E)),d),0)
 center=[4.5,1.63,-2.5]
 eq(yaw(unit(sub(cut,center)))%360,az%360)
 t=min(((hi if d[k]>0 else lo)[k]-E[k])/d[k] for k in (0,2))
 wall=add(E,mul(d,t))
 def depth(p):return dot(sub(p,E),d)
 def course(o,f):
  return dict(depths=[dot(sub(p,o),f) for p in [valve,cup,collar,*cloth]],
    pockets=[dot(sub(p,o),f) for p in (a,b)],stock=solids(o,f,dist(o,b)))
 table=[6,6,-2]
 rooms[i]=dict(yaw=entered,centered=az,opposite=(i+3)%8+1,flanks=[(i+k-1)%8+1 for k in (3,5)],
    direction=d,wall=signed(wall),eye=course(E,d),table=[course(table,unit(sub(p,table))) for p in (a,b)],
    pocketSpan=dist(a,b),delta=sub(b,a),detent=None)
for i in (4,5,6):
 w=rooms[i]['wall']['A']
 axis=0 if i!=6 else 2
 eq(w[axis],lo[axis])
 p=w.copy()
 p[axis]+=w[1]
 p[1]=0
 inv=p.copy()
 inv[1]=p[axis]-lo[axis]
 inv[axis]=lo[axis]
 eq(dist(inv,w),0)
 rooms[i].update(fold=signed(p),unfold=inv)
a,b,c=[rooms[i]['fold']['A'] for i in (4,5,6)]
eq(dist(a,b),stock['cb:monitor'][1][0]-stock['cb:monitor'][0][0])
offset=a[0]-E[0]
d2,d8=[rooms[i]['direction'] for i in (2,8)]
z2=E[2]+offset*d2[2]/d2[0]
z8=E[2]-offset*d8[0]/d8[2]
sections=[z2-a[2],a[2]-c[2],c[2]-b[2],a[2]-z8,z8-b[2]]
for x0,y0 in zip(sections,[.09,1.17,1.23,1.73,.67]):eq(x0,y0)
theta=rooms[2]['yaw']-rooms[4]['yaw']
t=offset/dot(d2,[cos(radians(theta)),0,-sin(radians(theta))])
assert t<0
for row in rooms.values():
 row['foldDepths']=[dot(row['direction'],sub([a[0],0,z0],E)) for z0 in [z2,a[2],c[2],z8,b[2]]]
fold=dict(z2=z2,z8=z8,segments=sections,transverseExtension=c[0]-a[0],spin=theta,rotatedDepth=t,
      localOnly=[section[1]+offset,valve[1]+offset],eightResidual=sections[3]-rooms[8]['pocketSpan'])
mm=[1040,1100,1170,1190,1200,1230,1275,1320,1495,1630]
eq(valve[1]-section[1],.15)
eq(collar[1],(1230+1320)/2000)
assert 20+40+45+45==150==4*375//10==3*50 and 150-125==25
assert 1170+1230==1730+670==2400 and 1730-1170+670==1230
assert 1200-1170==1230-1200==30 and 1320-1230==90 and 1730-1720==5+5
lengths=[0]
for p,q in zip(coil,coil[1:]):lengths.append(lengths[-1]+dist(p,q))
stations=[]
for j,(p,q) in enumerate(zip(arc['points'],arc['trial'])):
 k=48-3*j
 eq(dist(p,r['pipe'][4+j]['point']),0)
 eq(q[1]-p[1],j*(4-j)/80)
 eq(coil[k][1]-coil[48][1],j/32)
 eq(lengths[k]/lengths[-1],k/144)
 letter=r['letters'][floor(25*k/144)]
 stations.append(dict(station=24+j,pipe=signed(p),trial=signed(q),departure=sub(q,p),angle=j*11.25,
    sample=k,coil=signed(coil[k]),rise=j/32,fraction=str(F(k,144)),letter=letter['id'],glyph=letter['letter'],room=None))
letters=[]
for l in r['letters']:
 s=l['samples']
 addr=l['index']
 ends=[s[0]['point'],s[-1]['point']]
 if addr==3:assert ends==r['detent']['forward']
 letters.append(dict(id=l['id'],letter=l['letter'],purchase=[s[0]['purchase'],s[-1]['purchase']],
  endpoints=ends,inverse=ends[::-1],filedE=addr==3,station=[j['station'] for j in stations if j['letter']==l['id']],room=None))
for i,(l,cage) in enumerate(zip(letters,r['cages'],strict=True)):
 for j,(name,toe) in enumerate([('from','leadingToe'),('toward','trailingToe')]):
  frame=cage[name]
  eq(frame['address'],(i+j)/25)
  eq(dist(frame['origin'],l['endpoints'][j]),0)
  t,u,v=frame['basis']
  eq(dist(cross(t,u),v),0)
  eq(dist(add(frame['origin'],mul(v,.5)),cage[toe]),0)
 l['interval']=[i/25,(i+1)/25]
 if i:
  prev=r['cages'][i-1]
  l['centerGap']=dist(prev['toward']['origin'],cage['from']['origin'])
  l['toeGap']=dist(prev['trailingToe'],cage['leadingToe'])
eq(dist(coil[72],[3,-.75,-4.5]),0)
cuts=[p['point'][1] for p in r['section']['axial_cuts']]+[r['valve']['native_pan'][1][1]]
for u,v,w in zip(cuts,cuts[1:],[.06,.04,.06]):eq(v-u,w)
assert r['detent']['addresses']==[3] and r['detent']['inverse']==r['detent']['forward'][::-1]
p=r['touch']['inauguralRegistrations']['pair'][1]
eq(dist(mul(add(*[b['A'] for b in p['nativeBar']]),.5),p['two']['A']),0)
assert p['authoredOccurrence'] is None and r['states'][-1]['head']['character']=='I'
assert all(s['turn'] is None for s in r['states'])
assert len(r['browser'])==3 and all(b['paired'] and b['retained'] and b['returned'] and b['turn']==0 for b in r['browser'])
assert r['viewport']['finitePoint']==r['touch']['presentation']['finitePoint']
outcome=dict(rooms=rooms,fold=fold,cloth=clothTest,levelsThousandths=mm,stations=stations,letters=letters,sectionCuts=cuts)
print(fold,dx,dy,gap,dist(nearest,valve))
rays={}
for rec in r['reacquired']:
 if 'presentation' not in rec:
  assert rec['release'] and rec['retry'] and rec['turn']==0
  continue
 ray=rec['presentation']['rayA']
 o,v=ray['origin'],ray['direction']
 hits=[add(o,mul(v,(p[2]-o[2])/v[2])) for p in stock['cb:glass']+[stock['cb:monitor'][0]]]
 assert all(p[0]<stock['cb:glass'][0][0] for p in hits[:2])
 m=signed(hits[2])
 for k in ('A','B'):
  eq(dist(m[k],rec['presentation']['finitePoint'][k]),0)
  assert ', '.join(f'{x:.6f}' for x in m[k]) in rec['displayed']
 rays[rec['input']]=dict(glassPlaneHits=hits[:2],monitor=m,particularPixel=None)
outcome['rays']=rays
(out/'geometry.json').write_text(json.dumps(outcome,indent=2)+'\n')
