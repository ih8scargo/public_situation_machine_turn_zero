"""Python 3 from the 7a75a51b checkout. No database or owner records needed."""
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
def stations(o,d):
 a={}
 for key,p in [('Sacral',H),('Seat',S),('Groundward',G)]:
  hit=shoot(o,d,p,[0,1,0]);hit['miss']=sub(hit['A'],p)
  hit['perpendicular']=hypot(*cross(sub(p,o),d))
  a[key]=hit
 return a
def optical(mark):
 d=unit(sub(mark,E));r=sub(d,mul(N,2*dot(d,N)))
 faces=[]
 for name,z in [('cb:glass',-1.034),('cb:glass',-1.0295),('cb:glass',-1.025),('cb:monitor',-1.01),('cb:monitor',-1),('cb:monitor',-.99)]:
  l,h=stock[name];hit=shoot(E,d,[3,2,z],N);p=hit['A']
  margins=[p[0]-l[0],h[0]-p[0],p[1]-l[1],h[1]-p[1]]
  hit.update(face=name,z=z,margins=margins,inside=min(margins)>=0,normal=N,incidence=dot(d,N))
  if hit['inside']:
   u=unit(sub(H,p))
   hit.update(mirror=r,appointed=u,mirrorDelta=angle(r,u),mirrorStations=stations(p,r),
    directedStations=stations(p,u),mirrorStock=solids(p,r),directedStock=solids(p,u),
    Bmirror=V(r),Bappointed=V(u),needTurnAtH=angle(u,sub(S,H)))
   assert dist(sub(r,mul(N,2*dot(r,N))),d)<1e-12
  faces.append(hit)
 def wedge(o):
  a,b=sub(M,o),sub(mark,o);n=cross(a,b)
  return dict(origin=o,arms=[a,b],depths=[hypot(*a),hypot(*b)],normal=unit(n) if hypot(*n)>1e-12 else None,
   degrees=angle(a,b),Borigin=C(o),Barms=[V(a),V(b)])
 return dict(mark=mark,eye=wedge(E),seat=wedge(S),incident=d,Bincident=V(d),faces=faces,stock=solids(E,d))
g=dict(points={k:[p,C(p)] for k,p in dict(Eye=E,Seat=S,Sacral=H,Groundward=G,Monitor=M).items()},
 optics={k:optical(add(M,[x,0,0])) for k,x in [('center',0),('offset',.5),('miss',1.3)]},
 fixedBar=solids(E,[0,0,1]),sacralSeat=dist(H,S),secondTurn=angle(sub(S,H),sub(G,S)),
 hipWedge=angle(*[sub(p,H) for p in D['hips'].values()]),hips=D['hips'])
for hit in g['optics']['center']['faces'][:5:3]:
 print(hit['z'],hit['A'],hit['t'],hit['mirrorDelta'],hit['needTurnAtH'],hit['mirrorStock'],hit['directedStock'])
 for key in ('mirrorStations','directedStations'):print(key,[t['miss'][2] for t in hit[key].values()])
print('wedges',g['optics']['offset']['eye']['degrees'],g['optics']['offset']['seat']['degrees'],g['hipWedge'],g['secondTurn'],g['fixedBar'])
# Test forward rays at the receivers' Z stations as well as their Y planes.
g['optics']['aimHereFace']=optical(B)
for trial in g['optics'].values():
 for face in trial['faces']:
  if not face['inside']:continue
  for k in ['mirror','appointed']:
   for name,p in [('Sacral',H),('Seat',S),('Groundward',G)]:
    cut=shoot(face['A'],face[k],p,N)
    face[k+'Stations' if k=='mirror' else 'directedStations'][name]['atZ']=[cut['t'],sub(cut['A'],p)]
p0=grid['boundary'][0];u,v,n=[grid[k] for k in ['u','v','normal']]
def point(i,j):return add(p0,add(mul(u,i),mul(v,j)))
def uv(p):return [dot(sub(p,p0),x) for x in [u,v]]
g['cells']=[dict(id=f'square/{i}/{j}',upperLeft=4*(3-j)+i+1,lowerLeft=4*j+i+1,
 corners=[point(i+a,j+b) for a,b in [(0,0),(1,0),(1,1),(0,1)]]) for j in range(4) for i in range(4)]
g['horse']=shoot(G,[0,1,0],p0,n)
g['horse']['uv']=uv(g['horse']['A'])
g['directCrossing']=point(1,3)
g['five']=point(.5,2.5)
(x0,_,z0),(x1,top,z1)=stock['cb:seat-back']
g['cap1750']=[dict(A=[[x,0,z],[x,top,z]],B=[C([x,0,z]),C([x,top,z])],support=None) for x,z in [(x0,z0),(x0,z1),(x1,z1),(x1,z0)]]
g['throughFive']=[point(.5,2.5),point(1,3),point(1.5,3.5)]
g['preparedHalf']=[S,[3,1,-3.5],[3.5,1,-3.5]]
g['incidenceDegrees']=degrees(atan2(M[1]-E[1],M[2]-E[2]))
g['doors']=[]
for r in doors:
 d=r['bearing'];target=r['threshold']
 assert dist(add(E,mul(d,3)),target)<1e-12
 side=[-d[2],0,d[0]]
 # Signs use the filed positive u,v basis and left in +X/right, -Z/up plan.
 hit=shoot(E,d,p0,n);a,b=uv(hit['A'])
 Bcut=shoot(C(E),V(d),C(p0),V(n))
 assert dist(Bcut['A'],hit['B'])<1e-12
 corners=[]
 for i in range(5):
  for j in range(5):
   q=point(i,j);delta=sub(q,E);along=dot(delta,d);t=max(0,min(3,along))
   corners.append(dict(id=f'vertex/{i}/{j}',A=q,B=C(q),along=along,lateral=dot(delta,side),rise=delta[1],
    gap=dist(add(E,mul(d,t)),q),owners=[c['id'] for c in g['cells'] if q in c['corners']]))
 near=min(corners,key=lambda a:a['gap'])
 solid=solids(E,d,3)
 inside=0<hit['t']<=3 and 0<a<4 and 0<b<4
 start=add(E,mul(d,3))
 assert dist(sub(start,mul(d,3)),E)<1e-12
 signed=degrees(atan2(d[0],d[2]))
 row=dict(id=r['id'],origin=E,direction=d,threshold=target,originB=C(E),directionB=V(d),thresholdB=C(target),
  degrees=signed,plane=hit,uv=[a,b],finite=inside,nearest=near,corners=corners,stock=solid,
  displayOffsets=[-3,0,3],splitPhysicalChange=0,backError=dist(A(C(start)),target))
 g['doors'].append(row)
 print(r['id'],*(round(x,5) for x in [signed,hit['t'],a,b]),inside,near['id'],*[round(near[k],6) for k in ['lateral','rise','gap']],solid)
print('horse',g['horse'],'cross',point(1,3))
print('mirror at Z', [t['atZ'] for t in g['optics']['center']['faces'][0]['mirrorStations'].values()])
(out/'geometry.json').write_text(json.dumps(g,indent=1)+'\n')
for row in g['doors']:
 row['nearestForward']=min((k for k in row['corners'] if 0<k['along']<=3),key=lambda x:x['gap'])
 row['reverseStock']=solids(row['threshold'],mul(row['direction'],-1),3)
 for enter,leave,item in row['stock']:
  assert any(k==item and abs(a+leave-3)<1e-12 and abs(b+enter-3)<1e-12 for a,b,k in row['reverseStock'])
 # Display-only offset and inverse in SVG pixels. Neither changes the 3D bearing.
 x,y,z=row['direction']; perp=[-z,x]
 plan=[320+270*x,450+270*z]
 row['overlay']= [add(plan,mul(perp,k)) for k in row['displayOffsets']]
 assert dist(mul(add(row['overlay'][0],row['overlay'][2]),.5),plan)<1e-12
g['redirects']=[]
for x,y in [(H,S),(S,G),(G,S),(S,H)]:
 g['redirects'].append(dict(start=x,end=y,stock=solids(x,unit(sub(y,x)),dist(x,y))))
(out/'geometry.json').write_text(json.dumps(g,indent=1)+'\n')
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1320 1100" font-family="DejaVu Sans,sans-serif"><rect width="1320" height="1100" fill="#f7f6ef"/>']
ink='#173046';teal='#00756c';red='#ae3c20';gold='#af6907';grey='#849297'
def label(x,y,t,size=16,col=ink,anchor='start',weight=400):
 svg.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{col}" text-anchor="{anchor}" font-weight="{weight}">{t}</text>')
def line(a,b,color=ink,w=1.5,dash='none'):
 svg.append(f'<path d="M{a[0]} {a[1]} L{b[0]} {b[1]}" stroke="{color}" stroke-width="{w}" stroke-dasharray="{dash}"/>')
def mark(p,color,r=4):
 svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{color}"/>')
label(36,48,'30    /    Through the corner?',32,ink,weight=700)
label(1280,44,'CR-293     •     7a75a51b     /     AT REST',17,teal,'end')
line([36,72],[1284,72])
label(36,108,'01    Eight surveyed bearings',22,weight=700)
label(36,136,'+X right, +Z down   /   Eye at Y 1.630   /   threshold depth 3')
label(36,160,'Teal ±3 px   •   break 18 px   •   dark centerline at zero gap',15,teal)
plan=lambda p:[320+90*(p[0]-3),450+90*(p[2]+3)]
for i in range(5):
 for a,b in [(point(0,i),point(4,i)),(point(i,0),point(i,4))]:line(plan(a),plan(b),'#c4cdca')
for row in g['doors']:
 x,_,z=row['direction'];off=[-z,x]
 def ray(t,k=0):return add([320+t*x,450+t*z],mul(off,k))
 t=90*row['plane']['t'] if row['finite'] else 144
 for k in [-3,3]:
  line(ray(13,k),ray(t-9,k),teal,2)
  line(ray(t+9,k),ray(270,k),teal,2)
 line(ray(0),ray(270),ink,1)
 if row['finite']:mark(ray(t),gold,4)
 if row['stock']:mark(ray(row['stock'][0][0]*90),red,5)
 label(*add(ray(298),[0,6]),row['id'][-3:],17,ink,'middle',700)
for i,col in enumerate(g['cap1750']):
 x,y=plan(col['A'][1]);mark([x,y],red,2.2)
mark(plan(E),ink,7)
label(36,760,'Gold   finite FOUR cut     Rust   stock entry     Center   Eye / Horse plan',14)
label(36,782,'Four rust dots above center   /   Seat-back cap at Y 1.750',14)
label(664,108,'02    Constitutional HERE  /  unfolded',22,weight=700)
label(664,136,'Upper-left numbering. Small labels give column and row.')
f=lambda i,j:[676+84*i,510-84*j]
for i in range(5):
 line(f(i,0),f(i,4),grey);line(f(0,i),f(4,i),grey)
for cell in g['cells']:
 _,i,j=cell['id'].split('/');x,y=f(int(i)+.5,int(j)+.5)
 label(x,y,str(cell['upperLeft']),20,ink,'middle',700)
 label(x,y+20,i+'/'+j,13,grey,'middle')
line(f(.5,2.5),f(1.5,3.5),gold,2)
mark(f(1,3),gold,6);mark(f(3,2),teal,6)
mark(f(*g['horse']['uv']),red,6)
for row in g['doors'][:3]:mark(f(*row['uv']),ink,4)
for y,c,t in [(193,gold,'1/3   FIVE → TWO'),(225,teal,'3/2   nearest to /01'),(257,red,'Horse extended'),(289,ink,'/01–03 plane cuts')]:
 mark([1043,y-5],c);label(1056,y,t,16)
label(1036,333,'/01 detail   •   3/2',17,ink,weight=700)
for text,y in [('Owners 07, 08, 11, 12',365),('Rise    +.120000',395),('Side    +.072998',425),('Gap      .140459',455),('No corner hit',490)]:label(1036,y,text,16)
label(665,561,'03    Paired depths  /  Eye and corner',21,weight=700)
for i,r in enumerate([g['doors'][0],g['doors'][4]]):
 y=625+i*99;c=r['nearest'];t=818+min(3,max(0,c['along']))*132
 label(670,y+4,r['id'][-3:]+'   Y 1.63',15)
 line([818,y],[1214,y],teal,2);mark([818,y],ink)
 if r['finite']:mark([818+132*r['plane']['t'],y],gold)
 else:mark([818+132*r['stock'][0][0],y],red)
 v0=[818+132*c['along'],y-110*c['rise']]
 line([t,y],v0,grey,1,'3 2');mark(v0,teal)
 label(v0[0]+12,v0[1]-6 if not i else v0[1]+5,c['id']+'   Y %.3f'%c['A'][1],14)
 label(1226,y+4,'3.0',14)
line([36,797],[1284,797])
label(36,834,'04    Glass  /  center aim and return',22,weight=700)
def section(p):return [100+202*(p[2]+3.4),1060-69*p[1]]
for key in ['cb:seat','cb:seat-back','cb:square-axle','cb:monitor','cb:glass']:
 a,b=stock[key];x,y=section(a);X,Y=section(b)
 svg.append(f'<rect x="{x}" y="{Y}" width="{X-x}" height="{y-Y}" fill="#bdcac9"/>')
h=g['optics']['center']['faces'][0]
for a,b,c in [(E,h['A'],ink),(h['A'],H,teal),(H,S,red),(S,G,red),(h['A'],add(h['A'],mul(h['mirror'],1.35)),gold)]:
 line(section(a),section(b),c,2.7);mark(section(a),c)
for p,name,dx,dy in [(E,'Eye',-43,-4),(H,'Sacral',-72,3),(S,'Seat',12,19),(G,'Groundward',-51,24),(h['A'],'Glass',10,0)]:
 x,y=section(p);label(x+dx,y+dy,name,14)
label(666,853,'Mirror rises away from the three centers.',19,gold,weight=700)
label(666,897,'52.065895° separates reflection from the Sacral direction.',17)
label(666,935,'The directed extension misses Seat by −.341368 along Z.',17)
label(666,973,'Redirection at Sacral and again at Seat needs support.',17)
label(666,1011,'Axes in section   +Z right, +Y up   /   section scales differ.',14)
label(666,1056,'Display separation furnishes no physical aperture.',18,teal,weight=700)
svg.append('</svg>')
(out/'section.svg').write_text('\n'.join(svg)+'\n')

for run in load(out/'controls.json').values():
 for row in run:
  if 'pose' not in row:continue
  door=next(d for d in g['doors'] if d['id']==row['id'])
  assert row['own']==(row['id']=='ROOMING/01')
  assert row['firstShown']==(row['first'] and row['own'])
  assert max(dist(row['pose'][a],door[b]) for a,b in [('eye','origin'),('target','threshold'),('direction','direction')])<1e-12
