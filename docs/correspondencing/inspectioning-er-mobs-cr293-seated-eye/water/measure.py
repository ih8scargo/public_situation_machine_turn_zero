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
p=grid['boundary'][0];u,v,n=[grid[k] for k in ['u','v','normal']]
corner=add(add(p,u),mul(v,3))
T=[6,6,-2]
def heading(d):return degrees(atan2(d[0],d[2]))
def pitch(d):return degrees(atan2(d[1],hypot(d[0],d[2])))
def inspect(o,end):
 delta=sub(end,o);d=unit(delta);r=hypot(*delta)
 y=shoot(o,d,p,n);uv=[dot(sub(y['A'],p),axis) for axis in [u,v]]
 t=dot(sub(corner,o),d);nearest=add(o,mul(d,min(r,max(0,t))))
 gap=dist(corner,nearest)
 inside=0<y['t']<=r and all(0<=i<=4 for i in uv)
 boundary=inside and any(abs(i-round(i))<1e-10 for i in uv)
 cell=None if not inside or boundary else 'square/%d/%d'%tuple(map(floor,uv))
 reverse=solids(end,mul(d,-1),r)
 cuts=solids(o,d,r)
 for a,b,k in cuts:assert any(name==k and abs(r-b-x)<1e-10 and abs(r-a-z)<1e-10 for x,z,name in reverse)
 assert dist(A(C(o)),o)<1e-12 and dist(C(A(C(end))),C(end))<1e-12
 assert dist(sub(C(end),mul(V(d),r)),C(o))<1e-12
 return dict(origin=o,target=end,B=[C(o),C(end)],direction=d,yaw=heading(d),pitch=pitch(d),depth=r,plane=y,uv=uv,inside=inside,cell=cell,boundary=boundary,nearest=nearest,miss=sub(nearest,corner),gap=gap,forwardDepth=t,stock=cuts,reverse=reverse)
survey={}
for i,door in enumerate(doors,1):
 survey['Eye %02d'%i]=inspect(E,door['threshold'])
 survey['Table %02d'%i]=inspect(T,mul(add(door['points'][0],door['points'][2]),.5))
assert [k for k,row in survey.items() if row['inside']]==['Eye 01','Eye 02','Eye 03']
assert min(survey,key=lambda k:survey[k]['gap'])=='Eye 03'
assert abs(survey['Eye 03']['gap']-.633202237)<1e-9
trials={}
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
raw=load(out/'controls.json')
a=raw['STOCK'];w=a['table'];F=w['finished'];L=a['light']['from']
assert raw['ROW'][3]['head']==raw['ROW'][4]['head']==raw['PREPARED']
paths=load('priv/grounding/eighteenth/responsive-registration.json')['table']['paths']
assert paths==[w[i][j] for i in ['upper','lower'] for j in ['rim','bore']]
bore=min(dist(F,mul(add(x,y),.5)) for x,y in zip(paths[1],paths[1][1:]))
assert abs(bore-.32*cos(pi/32))<1e-10
def polar(yaw,el):
 t,e=map(radians,[yaw,el]);return [sin(t)*cos(e),sin(e),cos(t)*cos(e)]
P=lambda i,j:add(p,add(mul(u,i),mul(v,j)))
five,two=P(.5,2.5),P(1.5,3.5)
perch=add(w['structural'],mul(unit(sub(w['structural'],E)),1.5))
def prepare(target):
 d=polar(heading(sub(target,E)),45)
 h=shoot(E,d,target,[0,1,0])
 return dict(point=target,actualPitch=pitch(sub(target,E)),heading=heading(d),heightCut=h,
  miss=sub(h['A'],target),stock=solids(E,d),plane=shoot(E,d,p,n),tipProxy=sub(h['A'],F),
  glass=shoot(E,d,[3,2,-1.034],N))
prep={k:prepare(t) for k,t in [('cell',five),('perchControl',perch),('finished',F)]}
for k,q in prep.items():print(k,q['actualPitch'],q['heading'],q['miss'],q['stock'][:1],q['glass']['A'])
def ray(yaw,el=0):return inspect(E,add(E,mul(polar(yaw,el),3)))
test=dict(beta26=ray(-5.309827638),scene=ray(-155.556045,-27.501974),beta30=ray(26.56505117707799),alpha30=ray(-5.71059313749964))
for k,q in test.items():print(k,q['cell'],q['gap'],q['stock'][:1])
assert abs(test['beta26']['gap']-1.045317)<1e-6
def face(pts):
 a,b,c,d=pts[:4];i,j=sub(b,a),sub(d,a);m=unit(cross(i,j))
 h=shoot(E,unit(sub(B,E)),a,m)
 h.update(normal=m,sides=[hypot(*i),hypot(*j)],uv=[dot(sub(h['A'],a),k)/dot(k,k) for k in [i,j]],corners=pts[:4],inverse=[A(C(k)) for k in pts[:4]])
 return h
faces={k:face(r[0]) for k,r in a['faces'].items()}
for k,r in faces.items():print(k,r['sides'],r['uv'],r['t'])
side=min(faces['c-cage']['sides']);radius=side/sqrt(2)
diamond=[add(corner,mul(i,radius*j)) for i,j in [(u,1),(v,1),(u,-1),(v,-1)]]
assert abs(angle(sub(two,five),u)-45)<1e-8
for k in diamond:assert abs(dot(sub(k,p),n))<1e-12
print('diamond',radius,corner,'bore',bore)
opt={key:optical(mark) for key,mark in [('center',M),('front',B),('mark',add(B,[.25,0,0]))]}
mirror=[];light=[]
for z in [-1.034,-1.025]:
 point=[3,2,z]
 q=shoot(E,unit(sub([H[0],H[1],2*z-H[2]],E)),point,N)
 mirror.append(q);assert q['A'][1]<1.75
 light.append(shoot(L,unit(sub(a['light']['toward'],L)),point,N))
print('mirror',mirror,'light',light[0]['t'])
print(opt['front']['faces'][3]['mirrorDelta'],opt['front']['faces'][3]['directedStations']['Seat']['miss'])
native=[q for path in D['cob']['paths'] for q in path]
lo=min(q[1] for q in native);print('cob',lo,D['cob']['point'],len(native))
def clear(bottom,complete):
 return 'refuse' if bottom<=0 else 'hold' if not complete else 'separate'
assert [clear(x,b) for x,b in [(0,True),(-.01,True),(lo,False)]]==['refuse','refuse','hold']
AB={}
for k,sign in [('ABA',1),('BAB',-1)]:
 order=[0,.02,.04,.02,0]
 seq=[add([3,2.4,-1.034 if sign==1 else -1.025],[0,0,sign*t]) for t in order]
 assert seq[0]==seq[-1] and abs(sum(dist(x,y) for x,y in zip(seq,seq[1:]))-.08)<1e-10
 AB[k]=dict(A=seq,B=list(map(C,seq)),receiver=None)
choices=[]
for choice in [None,'HERE','OVER ACROSS']:
 for owner in ['A','B']:
  for action in ['idle','regard','hold','squeeze','release','BACK']:
   selected=choice if action=='squeeze' and owner=='A' else None
   choices.append(dict(owner=owner,choice=choice,action=action,request=selected,load=None,turn=0))
assert [r['request'] for r in choices if r['request']]==['HERE','OVER ACROSS']
# Transverse face depth and empty clearance are independent of display pixels.
depth=[]
for j in [1,-1]:
 for q in [corner]+diamond:
  d=mul(n,j)
  depth.append(dict(origin=q,direction=d,stock=solids(q,d),seam=dot(sub(q,p),n)))
for k,q in prep.items():
 d=polar(q['heading'],45)
 q['toFinished']=sub(add(E,mul(d,dot(d,sub(F,E)))),F)
 q['rayGap']=hypot(*q['toFinished'])
 print(k,q['rayGap'])
print('through',depth[0]['stock'][:1],depth[5]['stock'][:1])
g=dict(depth=depth,survey=survey,corner=corner,normal=n,diamond=diamond,prepared=prep,controls=test,glass=opt,
 mirror=mirror,light=light,faces=faces,tableB=[[C(q) for q in path] for path in paths],bore=bore,
 sampleMin=lo,sweep=None,choices=choices,developed=AB,bar=solids(E,[0,0,1]),seat=solids(S,unit(sub(M,S))))
(out/'geometry.json').write_text(json.dumps(g,indent=1)+'\n')
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1240 1070" font-family="DejaVu Sans,sans-serif"><rect width="1240" height="1070" fill="#faf8f0"/>']
ink='#17344d';teal='#007869';red='#b13d23';grey='#91a1ab';amber='#955900'
def label(x,y,t,size=16,col=ink):
 svg.append(f'<text x="{x}" y="{y}" fill="{col}" font-size="{size}">{t}</text>')
def line(a,b,c=ink,w=1,dash='none'):
 svg.append(f'<path d="M{a[0]} {a[1]} L{b[0]} {b[1]}" stroke="{c}" stroke-width="{w}" stroke-dasharray="{dash}"/>')
def mark(p,c,r=5):
 svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{c}"/>')
label(32,44,'30   /   Water Table     •     What actually receives?',31)
label(33,78,'6d966a38    /    EX-TENT    /    16 surveyed lines per chart    /    split ±2 px, break 12 px    /    dashed = zero gap',17)
for i in range(2):
 xc=320+600*i
 label(xc-260,124,['A     X →    Z ↓','B     X →    Y ↓'][i],20)
 def plan(q):
  a,b=(C(q)[:2] if i else (q[0],q[2]))
  return [xc+49*(a-3-3*i),345+49*(b+3-5.02*i)]
 for j in range(5):
  for s,t in [(P(0,j),P(4,j)),(P(j,0),P(j,4))]:line(plan(s),plan(t),'#c6cfc9')
 for mode in ['split','zero']:
  svg.append(f'<g class="{mode}">')
  for name,r in survey.items():
   a,b=map(plan,[r['origin'],r['target']]);d=unit(sub(b,a));q=[-d[1],d[0]]
   m=dist(a,b)*.57
   for k in ([-2,2] if mode=='split' else [0]):
    def at(t):return add(a,add(mul(d,t),mul(q,k)))
    col=grey if name.startswith('Eye') else '#b9adb6'
    if k:line(at(0),at(m-6),col);line(at(m+6),at(dist(a,b)),col)
    else:line(a,b,ink,.8,'4 4')
  svg.append('</g>')
 for name,r in survey.items():
  a,b=map(plan,[r['origin'],r['target']])
  if name.startswith('Eye'):
   x,y=add(b,mul(unit(sub(b,a)),17));label(x-10,y+5,name[-2:],16)
  else:mark(b,'#79657a',3)
 for k,c in [('beta26',teal),('scene',red)]:
  q=test[k];line(plan(E),plan(q['target']),c,2)
 for q,c in [(E,ink),(T,ink),(corner,red)]:mark(plan(q),c)
label(35,600,'26 β   −5.309828°    /    corner miss 1.045317',18,teal)
label(660,600,'Scene at Eye   /   Seat-back first at .421058',18,red)
line([30,624],[1210,624])
label(32,662,'01    Glass    /    Z, Y',21)
sec=lambda q:[123+132*(q[2]+3),936-100*q[1]]
for k in ['cb:seat','cb:seat-back','cb:monitor','cb:glass']:
 a0,b0=map(sec,stock[k]);line(a0,[a0[0],b0[1]],grey,3);line(a0,[b0[0],a0[1]],grey,2)
for q,t,c in [(E,B,teal),(B,H,red),(E,mirror[0]['A'],amber),(mirror[0]['A'],H,amber),(E,[3,1.63,-1.7],ink)]:line(sec(q),sec(t),c,2)
for q in [E,S,H,B]:mark(sec(q),ink,4)
label(37,960,'Mirror Y 1.376292   /   below edge',16,amber)
label(37,990,'Aimed turn Δ 52.136394°',17,red)
label(37,1020,'Bar 1.300    /    low by .120',16)
label(441,662,'02    Table    /    X, Y enlarged',21)
for h in [2.98,3.02]:
 for j in [-1,1]:
  line([615+j*33,800-(h-3)*1800],[615+j*155,800-(h-3)*1800],ink,4)
line([615,701],[615,884],red,2,'6 5');mark([615,764],red)
label(463,744,'3.020    finish',15)
label(463,862,'2.980    lower',15)
label(638,799,'Y 3.000',15)
label(450,924,'Bore apothem .318459',17)
label(450,958,'Dashed axis is a trial',17,red)
label(450,991,'Tip, support, sweep   /   NIL',17,red)
label(840,662,'03    vertex/1/3    /    u, v',21)
def zoom(q):
 d=sub(q,corner);return [1022+320*dot(d,u),815-320*dot(d,v)]
line([891,815],[1153,815]);line([1022,684],[1022,946])
for j,k in enumerate(diamond):line(zoom(k),zoom(diamond[j-1]),teal,3)
line([935,902],[1109,728],amber,2)
for k,x,y in [('1',920,722),('2',1130,722),('5',920,922),('6',1130,922)]:label(x,y,k,18)
mark(zoom(corner),red)
label(848,970,'Cage trial .300   /   45° diagonal',16,teal)
label(848,999,'±.212132   /   no cut in the seam',16)
label(848,1028,'.20 arms and gap stay separate',16)
(out/'section.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
