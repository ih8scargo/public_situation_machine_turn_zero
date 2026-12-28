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
import re
source=load('priv/grounding/twentieth/twentieth-c-relationings.json')
doors=load('priv/grounding/eighteenth/responsive-registration.json')['doors']
world=load('docs/architecture/inspectioning/machine-atlas/source-world.json')
stock={k:v['bounds'] for k,v in world['stock'].items()}
things=load('priv/grounding/eighteenth/configurationings.json')['things']
H=things['eye']['point'];T=things['table-camera']['point'];M=mul(add(H,T),.5)
F=[8,3+sqrt(2),-2+sqrt(2)];Y=[0,1,0]
plan=lambda v:[v[0],0,v[2]]
yaw=lambda v:degrees(atan2(v[0],v[2]))
wrap=lambda x:(x+180)%360-180
turn=lambda v:[v[2],v[1],-v[0]]
def parse(s):
 return [[float(n) for n in m.split(', ')] for m in re.findall(r'\(([-0-9., ]+)\)',s) if m.count(',')==2]
def matrix(o,basis):
 return [list(row) for row in zip(*basis,o)]+[[0,0,0,1]]
def frame(o,basis):
 r,u,n=basis
 same(cross(r,u),n)
 def both(origin,axes):
  inverse=[v+[-dot(v,origin)] for v in axes]+[[0,0,0,1]]
  for x in [H,T,F,o]:
   local=[dot(row,x+[1]) for row in inverse]
   same([dot(row,local) for row in matrix(origin,axes)[:3]],x)
  return dict(world=matrix(origin,axes),inverse=inverse)
 return dict(A=both(o,basis),B=both(C(o),list(map(V,basis))))
def cuts(o,p):
 v=sub(p,o);hits=[]
 for name,(low,high) in stock.items():
  start,end=0.,1.
  for i,x in enumerate(v):
   if abs(x)<1e-12:
    if not low[i]<=o[i]<=high[i]:end=-1
   else:
    a,b=sorted([(k[i]-o[i])/x for k in (low,high)])
    start=max(start,a);end=min(end,b)
  if start<=end:hits.append([start,name,end,at(o,v,start)])
 return sorted(hits)
def camera(o,p):
 f=unit(sub(p,o));right=unit(cross(f,Y));up=cross(right,f)
 # Native camera looks down local -Z.
 pose=frame(o,[right,up,mul(f,-1)])
 edge=[sub([x,2.4,-1.01],o) for x in [1.8,4.2]]
 t=tan(radians(22));lo=0;hi=1
 for plane in [f]+[at(mul(f,t),v,k) for v in [right,up] for k in [-1,1]]:
  a,b=[dot(plane,v) for v in edge]
  if a<0 and b<0:hi=-1
  elif a<0:lo=max(lo,-a/(b-a))
  elif b<0:hi=min(hi,-a/(b-a))
 return dict(origin=o,target=p,forward=f,R=right,U=up,yaw=yaw(f),pitch=degrees(asin(f[1])),
             pose=pose,monitorDepth=[dot(f,v) for v in edge],monitorClip=max(hi-lo,0),orderedBoxes=cuts(o,p))
def flat(o,pre,sense):
 r=mul(turn(pre),sense);n=cross(r,Y)
 left=at(o,r,-2);xt=at(left,Y,-2)
 points=[at(at(o,r,i),Y,j) for i,j in [(-2,-2),(2,-2),(2,2),(-2,2)]]
 same(unit(cross(sub(points[1],xt),sub(points[3],xt))),n)
 for i in [0,4]:
  shifted=at(at(o,r,i),r,-2)
  same(shifted,at(o,r,i-2))
  same(at(o,mul(turn(sub(at(shifted,r,2),o)),-sense),1),at(o,pre,i))
 eq(dist(at(left,r,-2),left),2)
 return dict(pivot=o,pre=pre,degrees=90*sense,R=r,normal=n,left=mul(r,-2),L=left,XT=xt,corners=points,
             source=frame(o,[pre,Y,cross(pre,Y)]),receiving=frame(o,[r,Y,n]))
def table(p,h=H):
 aim=camera(T,p);test=dot(turn(aim['R']),sub(h,F))
 return dict(camera=aim,dot=test,flat=flat(F,aim['R'],1 if test>=0 else -1))
def encounter(b):
 faces=[(i,num,(num-H[i])/b[i]) for i,limits in [(0,[.5,8.5]),(2,[-6.5,1.5])] for num in limits if b[i] and (num-H[i])/b[i]>0]
 d=min(x[2] for x in faces)
 return at(H,b,d),[x[:2] for x in faces if abs(x[2]-d)<1e-9]
rows={}
for i,d in enumerate(doors,1):
 b=d['bearing'];q,faces=encounter(b)
 D=mul(add(d['points'][0],d['points'][2]),.5)
 p=at(H,b,source['pockets'][1]['distance'])
 same(d['first'],at(H,b,1.5))
 same(unit(plan(sub(D,H))),b)
 m=yaw(sub(q,M));eq(wrap(m-(90-45*i)),0)
 tab=table(p);k=tab['flat']
 eye=camera(H,p)
 row=[m,yaw(b),yaw(sub(T,D)),yaw(sub(D,T)),yaw(sub(p,T)),tab['dot'],k['degrees'],k['left'][0],k['left'][2]]
 rows[i]=dict(values=row,Q=q,faces=faces,door=D,eye=eye,table=tab,doorToTable=camera(D,T),tableToDoor=camera(T,D),
              eyeFlat=flat(p,unit(plan(sub(H,p))),1),doorFrame=frame(D,[unit(sub(d['points'][1],d['points'][0])),Y,b]),lily=None)
assert [i for i in rows if rows[i]['table']['dot']<0]==[1]
assert [len(rows[i]['faces']) for i in rows]==[2,1,2,1,2,1,2,1]
eq(rows[5]['eye']['monitorDepth'][1],-2.316815440);eq(rows[5]['table']['camera']['monitorClip'],0)
def delta(i,j):
 a,b=[rows[n]['values'] for n in [i,j]]
 return [wrap(b[k]-a[k]) for k in [0,1,3,4]]+[wrap(yaw(rows[j]['table']['flat']['left'])-yaw(rows[i]['table']['flat']['left']))]
paths=[[2,4,6,4,2],[8,1,2,1,8],[2,3,4,5,6,7,8,1,2,1,8,7,6,5,4,3,2]]
legs={f'{i}-{j}':delta(i,j) for seq in paths for i,j in zip(seq,seq[1:])}
for seq in paths:
 for col in range(5):eq(sum(delta(i,j)[col] for i,j in zip(seq,seq[1:])),0)
P=rows[1]['eye']['target'];P8=rows[8]['eye']['target']
v=plan(sub(P,P8));k=dot(plan(sub(T,P8)),v)/dot(v,v)
closest=at(P8,v,k);clearance=hypot(*plan(sub(closest,T)))
eq(clearance,.069097780);eq(dist(H,P)-hypot(*plan(sub(T,H))),.065757425)
# Exact vertical witness through FIVE has zero dot for any horizontal candidate.
test=[]
for p in [at(P,[1,0,0],a) for a in [-.01,0,.01]]:
 t=table(p);test.append([p,t['dot'],t['flat']['degrees']])
t=table(P,add(F,Y));test.append([P,t["dot"],t["flat"]["degrees"]])
assert test[-1][1]==0 and test[-1][2]==90
print(test,legs['8-1'],legs['1-2'])
# Wire values are checks only.
expected=[[45,50.710593,-163.676983,16.323017,-25.661699,-0.010809,-90,-0.866113,1.802733],[0,18.434949,155.326558,-24.673442,-43.820999,1.720168,90,1.384815,-1.443013],[-45,-29.054604,119.994225,-60.005775,-68.255478,3.749834,90,1.85769,-0.740937],[-90,-78.690068,89.253465,-90.746535,-93.405936,5.134596,90,1.996467,0.11882],[-135,-144.462322,50.104588,-129.895412,-126.640358,5.452766,90,1.604795,1.19358],[180,156.801409,12.801912,-167.198088,-156.457502,4.21041,90,0.798858,1.833528],[135,122.471192,-14.244877,165.755123,-174.220383,2.905453,90,0.201405,1.989833],[90,84.805571,-69.742544,110.257456,163.118671,0.858229,90,-0.580781,1.913817],[-90,-97.125016,-66.073093,-49.584937,-49.584937],[-90,-124.508523,-76.451553,-63.051566,-63.051566],[-45,-34.094978,-93.934438,171.21963,-8.78037],[-45,-32.275644,-40.99646,-18.159301,161.840699]]
for a,b in zip([r['values'] for r in rows.values()]+[legs[k] for k in ['2-4','4-6','8-1','1-2']],expected,strict=True):
 assert max(abs(x-y) for x,y in zip(a,b,strict=True))<5.01e-7,(a,b)
x0=T[0]-(P[2]-T[2])*(H[2]-F[2])/(H[0]-F[0])
for dx in [-1e-9,1e-9]:
 p=[x0+dx,*P[1:]]
 t=table(p);test.append([p,t['dot'],t['flat']['degrees']])
assert test[-2][2]==90 and test[-1][2]==-90
for i,r in rows.items():
 t=r['table'];v=V(t['camera']['R'])
 eq(dot(cross(V(Y),v),sub(C(H),C(F))),t['dot'])
 eq(table(r['eye']['target'],sub(mul(F,2),H))['dot'],-t['dot'])
 r['corners']=doors[i-1]['points']
 r['nextComparisons']=[j for j in rows if f'{i}-{j}' in legs]
 r['mountedLanding']=None
for i,j in [(2,4),(4,6)]:
 same(plan(sub(rows[j]['Q'],M)),mul(turn(plan(sub(rows[i]['Q'],M))),-1))
print(rows[6]['Q'],test[-2:],cuts(H,[3,2.4,-1.01]))
edits=[]
for key,run in load(out/'courses.json').items():
 rr=run['readings'];last=rr[-1]
 assert len(rr)==(5 if key=='c' else 17)
 assert last['circuit'] and last['foreignRefused'] and last['firstRetained'] and not last['drift']
 stops=run['stops']
 if key!='c':assert [s['index'] for s in stops]==sum(paths,[])
 for s in stops:
  i=s['index'];r=rows[i]
  assert s==next(z for z in stops if z['index']==i)
  same(s['eye'],H);same(s['points'][1],r['eye']['target'])
  same(s['aim'],at(H,doors[i-1]['bearing'],3))
  same(s['camera'],sum(map(list,zip(*r['eye']['pose']['A']['world'])),[]))
  same(s['table']['target'],s['points'][1]);same(s['table']['origin'],T)
  assert s['revision']==rr[0]['revision']
 for z in rr[:-1]:
  assert z['inverse'] and z['fileRetained'] and z['turn']==0 and z['revision']==rr[0]['revision']
  i=int(z['door'][-2:])
  toA=A if key!='a' else lambda x:x
  one,two=[toA(parse(z[k])[0]) for k in ('first','second')]
  pre,n,post,m,offset,back,*_=parse(z['floor'])
  same(m,V(Y) if key!='a' else Y);same(m,mul(n,-1))
  assert dist(at(pre,offset,1),post)<3e-9
  same(offset,mul(back,-1));eq(dot(m,offset),.07)
  assert dist(toA(pre),[(one[0]+two[0])/2,1.75,(one[2]+two[2])/2])<3e-9
  same(toA(post),[one[0],1.82,one[2]])
  t=table(two)
  edits.append(dict(run=key,room=i,arrangement=z['arrangement'],one=one,two=two,aim=t['camera']['yaw'],signed=t['dot'],left=t['flat']['left'],floorOffset=offset))
  if i==1:print(edits[-1],z['outline'][:165])
E=H
pair=lambda p:dict(A=p,B=C(p))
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
for i,s in enumerate(source['bellows']):
 p=s['reference'];op=s['opening'];held=reading(source['bellows'][0]['reference'],op)
 assert held['inside']==(i<2)
 trial=at(p,Y,.025 if i==3 else 0)
 same(at(trial,Y,-.025 if i==3 else 0),p)
 own=reading(p,op);same(own['uv'],[.5,.5])
 held['margin']=min((op[2][j]-op[0][j])*min(x,1-x) for j,x in enumerate(held['uv']))
 slices.append(dict(source=s,held=held,own=own,finite=cuts(H,p),after=reading(trial,op),returnPoint=p,
   tableCenter=camera(p,T[:1]+[3,-2]),tableEdge=camera(p,[4.5,3,-2]),elected=None))
 print(i,held['margin'],slices[-1]['after']['uv'],slices[-1]['tableEdge']['yaw'],slices[-1]['tableCenter']['yaw'])
def arc(j):
 t=j/144
 return [.85*cos(3*pi*t),-.55-1.5*t,.85*sin(3*pi*t)]
pads=[]
for j in [12,36]:
 a,b=arc(j),arc(j+12)
 v=unit(sub(b,a))
 pads.append(dict(start=j,end=j+12,points=[a,b],incident=v,reciprocal=mul(v,-1),mapping=None))
here=[3,1.75,-2.0875]
ground=[at(here,v,1.75) for v in [[0,-1,0],[0,-1,-1]]]
print('edited negative',sum(e['signed']<0 for e in edits))
(out/'results.json').write_text(json.dumps(dict(rows=rows,legs=legs,controls=test,closest=closest,
 clearance=clearance,edits=edits,bellows=slices,pads=pads,ground=ground,monitor=cuts(H,[3,2.4,-1.01]),
 chordHits=cuts(P8,P),H=H,T=T,Mplan=[M[0],M[2]],F=F),indent=1,allow_nan=False)+'\n')
wedges=load('priv/grounding/eighteenth/civic-registration.json')['wedgings']
def wedge(p):
 hits=[]
 for room in wedges:
  poly=room['floor'];tests=[cross(sub(b,a),sub(p,a))[1] for a,b in zip(poly,poly[1:])]
  if min(tests)>0 or max(tests)<0:hits.append(room['id'])
 return hits
assert list(map(wedge,ground))==[['ROOMING/02'],['ROOMING/04']]
assert all(x[0]>3 for x in things['gallery-floor']['paths'][0])
# Compare the live Door C, L and XT in the chart actually displayed.
for key,run in load(out/'courses.json').items():
 for s in run['stops']:
  r=rows[s['index']]
  c,l,xt=parse(s['address'])[-3:]
  right=[row[0] for row in r['doorFrame']['A' if key=='a' else 'B']['world'][:3]]
  same(c,r['door'] if key=='a' else C(r['door']))
  assert dist(l,at(c,right,-2))<3e-9
  same(xt,at(l,Y if key=='a' else V(Y),-2))
# Plan projection. Each spoke ends at a boundary encounter.
ink='#132f45';blue='#007770';red='#c34825';grey='#536c80'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="740" viewBox="0 0 1120 740"><rect width="1120" height="740" fill="#f8f8f4"/>']
def label(x,y,s,size=18,color=ink,weight=400):
 svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-family="DejaVu Sans,sans-serif" font-weight="{weight}" font-size="{size}">{s}</text>')
def xy(p):return (60+(p[0]-.5)*66,121+(1.5-p[2])*66)
def line(a,b,color,width):
 x,y=xy(a);u,v=xy(b)
 svg.append(f'<line x1="{x}" y1="{y}" x2="{u}" y2="{v}" stroke="{color}" stroke-width="{width}"/>')
def point(p,color,r=5):
 x,y=xy(p)
 svg.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')
label(44,48,'30    /    Two courses through EIGHT',30,ink,700)
label(44,79,'A plan     +Z up     +X right     •     M schedule and seated survey',17,grey)
svg.append('<rect x="60" y="121" width="528" height="528" fill="white" stroke="#8da4ae"/>')
for i,r in rows.items():
 q=r['Q'];x,y=xy(q)
 line(M,q,blue if i in [2,4,6] else '#b9c9ca',3 if i in [2,4,6] else 1)
 line(H,q,'#829aad',1.3)
 point(q,ink)
 label(x-14,y+27 if y>640 else y-12,f'/{i:02}',16,ink,700)
for i in [8,1,2]:
 p=rows[i]['eye']['target']
 line(T,p,red,2.7);point(p,red)
 x,y=xy(p);label(x-13,y-12 if i!=8 else y+23,f'P{i}',15,red,700)
for p,s,color in [(M,'M',blue),(H,'H',ink),(T,'T',red)]:
 point(p,color,7);x,y=xy(p);label(x+9,y+22,s,18,color,700)
label(42,714,'Teal   M → Q      /      Blue-grey   H → Q      /      Rust   T → native TWO',15,ink)
label(640,133,'Discrete changes in degrees',23,ink,700)
for x,s in zip([640,770,883,1010],['Leg','M → Q','Raw aim','LEFT']):label(x,184,s,16,grey,700)
for n,(i,j) in enumerate([(2,4),(4,6),(8,1),(1,2)]):
 a=delta(i,j)
 for x,s in zip([640,770,883,1010],[f'0{i} → 0{j}',f'{a[0]:+.0f}',f'{a[3]:+.3f}',f'{a[4]:+.3f}']):
  label(x,223+n*45,s,18,blue if n<2 else red,700)
label(640,433,'/01   •   Only negative native dot',23,ink,700)
for j,s in enumerate(['At FIVE the signed test gives −0.010808563.','The −90° choice reverses the candidate.','LEFT moves (−0.866113, +1.802733) in X, Z.','','Both routes recover the same /02 pose.','The visible camera stays at H. The rays','from T are separate comparisons.']):
 label(640,478+29*j,s,17,grey)
svg.append('</svg>')
(out/'plan.svg').write_text('\n'.join(svg)+'\n')
