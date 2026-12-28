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
def eq(x,y):assert abs(x-y)<1e-9,(x,y)
def same(x,y):eq(dist(x,y),0)
def at(p,v,t):return add(p,mul(v,t))
def frame(x):
 same(A(C(x)),x)
 return dict(A=x,B=C(x),back=A(C(x)))
def section(path):
 return sum(dist(x,y) for x,y in zip(path,path[1:]))
r=load(out/'controls.json')
a,b=[r['charts'][k] for k in 'AB']
old=load('docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye/half/controls.json')
s=load('priv/grounding/twentieth/twentieth-c-relationings.json')['seam']['halfSections']
q=s[1]['path'];following=s[2]['path']
P=q[-1];d=unit(sub(P,q[-2]))
same(following[0],P)
same(q[0],s[0]['path'][-1])
eq(section(q),.5)
ac=a['across'];source=ac['passage']
same(source['terminal_tangent'],d)
same(source['succeeding']['origin'],P)
same(source['succeeding']['positive']['point'],add(P,d))
same(a['here']['direction'],mul(d,-1))
same(b['across']['passage']['terminal_tangent'],V(d))
same(A(b['across']['passage']['succeeding']['origin']),P)
assert source['road_receipt'] is source['actual_purchase'] is ac['material_step'] is None
# Preserve the entered frame. Its transverse U is up cross direction.
u=unit(cross([0,1,0],d));n=cross(d,u)
def point(t,w=0):return at(at(P,d,t),u,w)
def addr(x):return [dot(sub(x,P),v) for v in (d,u,n)]
for x in source['succeeding']['boundary']:eq(addr(x)[0],1)
def patch(l,h):return [point(t,w) for t,w in [(l,-.5),(h,-.5),(h,.5),(l,.5)]]
square=patch(-.5,.5)
band=patch(-.02,.02)
same(unit(cross(sub(square[1],square[0]),sub(square[3],square[0]))),n)
for p in square+band:
 t,w,z=addr(p);eq(z,0);same(point(t,w),p)
eq(dist(band[0],band[1]),.04)
for i in [0,1]:same(mul(add(square[i],square[i+2]),.5),P)
marks={str(t):frame(point(t)) for t in [-.5,-.02,0,.02,.5,1]}
for t in [-.5,.5]:eq(dist(P,point(t)),.5)
eq(dist(point(-.5),point(.5)),1)
same(unit(sub(point(.5),point(-.5))),d)
same(unit(sub(C(point(.5)),C(point(-.5)))),V(d))
for t0,t1 in [(-.5,0),(0,.5),(-.02,.02)]:
 eq(dist(C(point(t0)),C(point(t1))),t1-t0)
same(cross(V(d),V(u)),V(n))
for x,y in zip(a['square']['flat'],b['square']['flat']):same(A(y),x)
assert a['square']['material_half_endpoints'] is None
for x,y in zip(a['horse'],b['horse']):same(A(y),x)
assert a['horse']==[[3,0,-3],[3,1,-3]]
# Office changes only. Preserve signed marking identities and ordered corners.
geom=dict(parent=[r['file'],r['head'],r['first'],r['door'],r['turn']],marks=marks,
 square=list(map(frame,square)),seam=list(map(frame,band)),normal=n,transverse=u,direction=d,
 horse=a['horse'],camera=ac['camera'],tip=ac['reference'],actual=ac['actual'])
states=[dict(office=k,geometry=geom) for k in ('UP FOR PRETENDING FROM THERE','FROM DOWN UNDER','UP FOR PRETENDING FROM THERE')]
assert states[0]==states[-1] and states[0]['geometry']==states[1]['geometry']
def check(start,end,face,horse):
 mid=mul(add(start,end),.5)
 return dict(center=dist(mid,P)<1e-9,length=abs(dist(start,end)-1)<1e-9,
  bearing=dot(unit(sub(end,start)),d)>.999999999,
  orientation=dot(unit(cross(sub(face[1],face[0]),sub(face[3],face[0]))),n)>.999999999,
  horse=horse==a['horse'])
eye=ac['camera']['eye'];twin=at(eye,sub(P,eye),.9)
same(unit(sub(twin,eye)),unit(sub(P,eye)))
lo,hi=point(-.5),point(.5)
cases={'positive':check(lo,hi,square,a['horse']),'endpoint':check(P,point(1),square,a['horse']),
 'reversed':check(hi,lo,square,a['horse']),'reflected':check(lo,hi,square[::-1],a['horse']),
 'shifted':check(lo,hi,square,[add(x,[.01,0,0]) for x in a['horse']]),
 'depth':check(at(twin,d,-.5),at(twin,d,.5),square,a['horse'])}
assert [k for k,c in cases.items() if all(c.values())]==['positive']
# Tabulate signed offsets. A segment coincides only when both vertices lie on the line.
def overlaps(path):
 pts=[addr(x) for x in path]
 spans=[]
 for x,y in zip(pts,pts[1:]):
  if max(hypot(*x[1:]),hypot(*y[1:]))<1e-9:
   spans.append(sorted([x[0],y[0]]))
 return dict(local=pts,spans=spans)
incoming=overlaps(q);nextHalf=overlaps(following)
assert len(incoming['spans'])==len(nextHalf['spans'])==1
eq(incoming['spans'][0][0],-dist(q[-2],P))
eq(nextHalf['spans'][0][1],dist(following[1],P))
eq(incoming['spans'][0][1],0)
seatEnd=old['charts']['A']['rows'][0]['halves']['inverse'][0]
# Bounding separation is sufficient to exclude every point in a facet.
def bound(points):
 l=[min(z) for z in zip(*points)];h=[max(z) for z in zip(*points)]
 return dict(bounds=[l,h],minimumDistanceToP=dist(P,[max(i,min(x,j)) for i,j,x in zip(l,h,P)]))
pipe=bound([p for f in old['cells'] if f['boundary'] for p in f['corners']])
coil=bound([p for f in old['charts']['A']['sections'] for p in f['ordered_section']])
for site in [lo,P,hi]:
 assert not any(all(l<=x<=h for x,l,h in zip(site,*box)) for box in stock.values())
assert pipe['minimumDistanceToP']>.5 and coil['minimumDistanceToP']>.5
pins={}
for elevation in [1.17,1.23,1.275,1.32]:
 t=(elevation-P[1])/d[1]
 x=point(t);eq(x[1],elevation)
 pins[str(elevation)]=dict(t=t,point=frame(x),fromEnd=.5-t,inside=abs(t)<=.5)
assert [p['inside'] for p in pins.values()]==[False,True,True,True]
samples=load('docs/architecture/inspectioning/one-working-machine/register.json')['deformationTrial']
eq(samples[1]/2,.01875);eq(.2*.125*.875,.021875)
result=dict(states=states,cases=cases,originalForwardMidpoint=hi,projectionTwin=twin,depthGap=dist(P,twin),
 entering=incoming,following=nextHalf,seated=frame(seatEnd),pipe=pipe,coil=coil,pins=pins,
 eighth=dict(straight=.01875,quadratic=.021875,measurement=None),mounted=None)
(out/'geometry.json').write_text(json.dumps(result,indent=2)+'\n')
print(lo,hi,point(1),n,incoming,nextHalf,pipe,coil,pins,dist(P,twin))
# Local plate. Right panel uses 320 SVG units per EX-TENT.
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1180" height="810" viewBox="0 0 1180 810"><title>Station 30 · THROUGH CENTER</title><rect width="1180" height="810" fill="#faf8f1"/>']
ink='#152d3c'; teal='#006c6b'; rust='#af4729'; gold='#ffd993'
def label(x,y,s,size=17,color=ink,weight=400,align='start'):
 svg.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans,sans-serif" font-size="{size}" font-weight="{weight}" text-anchor="{align}" fill="{color}">{s}</text>')
def line(x,y,X,Y,c=ink,w=1,dash='none'):
 svg.append(f'<line x1="{x}" y1="{y}" x2="{X}" y2="{Y}" stroke="{c}" stroke-width="{w}" stroke-dasharray="{dash}"/>')
def dotmark(x,y,c=teal,r=5):
 svg.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>')
label(45,40,'30    /    CR-293      •      INDEPENDENT INSPECTIONING      /      PRETEND',15,teal,700)
label(45,88,'The same terminal, THROUGH CENTER',36,ink,700)
label(45,121,'THE LAWFUL QUADRANGLING MENTING   ·   Signed comparison in EX-TENTS   ·   TURN ZERO',18)
line(45,145,1135,145)
label(45,183,'01    ON THE SQUARE',18,ink,700)
label(598,183,'02    ALONG THE LINE',18,ink,700)
svg.append('<rect x="55" y="223" width="440" height="440" fill="#fff" stroke="#152d3c" stroke-width="2"/><rect x="266.2" y="223" width="17.6" height="440" fill="#ffd993"/>')
for x in (266.2,283.8):line(x,223,x,663,rust,1.5)
line(55,223,495,663,'#adc1be',1,'5 5');line(55,663,495,223,'#adc1be',1,'5 5')
line(55,443,495,443,teal,5)
for x in (55,275,495):dotmark(x,443,ink,7)
label(245,255,'−.020',15,rust,700,'end');label(300,255,'+.020',15,rust,700)
label(83,426,'HERE',17,teal,700);label(474,426,'OVER ACROSS',17,teal,700,'end')
label(71,478,'−.500');label(296,478,'P');label(477,478,'+.500',17,ink,400,'end')
label(73,636,'+u ↑',16);label(476,636,'+d →',16,ink,400,'end')
label(55,696,'S-E-A-M width .040 inside ONE',18,ink,700)
label(55,722,'Local trial face, viewed from +n',16)
for y,title,l,hue in [(244,'Former origin',0,rust),(318,'UP FOR PRETENDING',-.5,teal),(392,'FROM DOWN UNDER',-.5,teal)]:
 label(598,y-18,title,15,hue,700)
 line(775+l*320,y,1095+l*320,y,hue,4)
 for i in (0,.5,1):dotmark(775+(l+i)*320,y,hue)
line(775,204,775,419,ink,1,'3 5')
label(786,214,'P',16,ink,700)
label(598,458,'03    PINNING ON THE FINITE HALF',18,ink,700)
label(598,487,'Elevation       Address along d           Inside?',16)
for i,(y,o) in enumerate(pins.items()):
 c=teal if o['inside'] else rust
 for x,s1 in [(598,y),(746,f"+{o['t']:.6f}"),(963,'YES' if o['inside'] else 'NO')]:
  label(x,520+31*i,s1,18,c,700)
label(598,670,'Fixed Horse Stanchion in A',18,ink,700)
label(598,702,'(3, 0, −3) → (3, 1, −3) before, after and BACK',16)
line(45,748,1135,748)
label(45,782,'P = (3, 1.546520, −1.495776)     •     Centered endpoint elevation 1.202196     •     Road support NIL',17)
svg.append('</svg>')
(out/'plate.svg').write_text('\n'.join(svg)+'\n')
