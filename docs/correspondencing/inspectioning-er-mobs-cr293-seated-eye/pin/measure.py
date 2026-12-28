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
raw=load(out/'controls.json')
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
for key in 'AB':
 rows=raw[key]
 states={x['stage']:x for x in rows if 'raw' in x}
 rays={x['stage']:x for x in rows if 'render' in x}
 assert states['pause']['raw']==states['paused']['raw'] and states['cancel']['raw']==states['entry']['raw']
 assert states['beta']['raw']==states['reverse']['raw']
 assert rays['beta']['render']==rays['reverse']['render'] and rays['wrap']['yaw']==0
 for name in rays:
  r=rays[name]['render'];q=inspect(r['origin'],r['endpoint'])
  assert abs(q['yaw']-rays[name]['yaw'])<1e-10
  trials[key+' '+name]=q
 assert trials[key+' planOnly']['gap']>.63 and trials[key+' aim']['gap']<1e-12
beta=trials['A beta']
assert survey['Eye 02']['yaw']<beta['yaw']<survey['Eye 01']['yaw']
assert abs(heading(sub(states['beta']['raw'],states['beta']['origin']))-beta['yaw'])<1e-10
# Detached state machine. A new direction, never a claimed material pin.
record=[];head=None
for action,phase,owner,revision in [('pause','alpha','A',1),('cancel','alpha','A',1),('begin','beta','B',1),('begin','beta','A',0),('begin','beta','A',1),('begin','pivot','A',1),('partial','pivot','A',1),('redraw','pivot','A',1),('complete','pivot','A',1),('reverse','reverse','A',1),('withhold','beta','A',1)]:
 status='preview'
 if owner!='A' or revision!=1:status='refused source'
 elif action=='begin':
  if head is not None:status='duplicate refused'
  else:head=dict(owner=owner,fixtureRevision=revision,occasion=1,direction=beta['direction'],degrees=beta['yaw'],tangent=None)
 elif action=='complete':status='missing ordered authored toes and mount'
 record.append(dict(action=action,phase=phase,status=status,head=head,view=trials['A '+phase]['direction'],material=None))
assert all(r['head'] is None for r in record[:4]) and all(r['head']==head for r in record[4:])
targets={k:inspect(o,corner) for k,o in [('Eye',E),('Table',T)]}
(x0,_,z0),(x1,h,z1)=stock['cb:seat-back']
axes=[dict(A=[G,[3,6,-3]],B=[C(G),C([3,6,-3])])]
for x,z in [(x0,z0),(x0,z1),(x1,z1),(x1,z0)]:
 pair=[[x,0,z],[x,h,z]]
 axes.append(dict(A=pair,B=list(map(C,pair)),inverse=list(reversed(pair)),mount=None))
for axis in axes:assert all(dist(A(q),a)<1e-12 for a,q in zip(axis['A'],axis['B']))
g=dict(corner=corner,survey=survey,trials=trials,backsolve=targets,rehearsal=record,axes=axes)
(out/'geometry.json').write_text(json.dumps(g,indent=1)+'\n')
for name,r in [('beta',beta),('alpha',trials['A alpha']),('plan',trials['A planOnly']),*targets.items()]:
 print(name,r['yaw'],r['pitch'],r['gap'],r['uv'],r['cell'],r['stock'])
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1210 940" font-family="DejaVu Sans,sans-serif"><rect width="1210" height="940" fill="#faf8f0"/>']
ink='#17344d';teal='#007869';red='#b13d23';grey='#91a1ab';amber='#955900'
def label(x,y,t,size=16,col=ink):
 svg.append(f'<text x="{x}" y="{y}" fill="{col}" font-size="{size}">{t}</text>')
def line(a,b,c=ink,w=1,dash='none'):
 svg.append(f'<path d="M{a[0]} {a[1]} L{b[0]} {b[1]}" stroke="{c}" stroke-width="{w}" stroke-dasharray="{dash}"/>')
def mark(p,c,r=5):
 svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{c}"/>')
label(34,44,'30     /     First pin     •     a direction between Doors',30)
label(34,78,'7a75a51b     /     PRETEND     /     +X right, +Z down     /     Eye Y 1.630     /     no material election')
line([30,98],[1180,98])
plan=lambda p:[330+66*(p[0]-3),405+66*(p[2]+3)]
P=lambda i,j:add(p,add(mul(u,i),mul(v,j)))
for i in range(5):
 for a,b in [(P(0,i),P(4,i)),(P(i,0),P(i,4))]:line(plan(a),plan(b),'#c6cfc9')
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
mark(plan(T),ink);label(542,463,'Table',14)
for k,col in [('planOnly',red),('alpha',amber),('pivot',ink),('beta',teal)]:
 d=trials['A '+k]['direction']
 line(plan(E),plan(add(E,mul(d,3))),col,3,'none' if k=='beta' else '7 5')
mark(plan(E),ink);mark(plan(corner),red);mark(plan(beta['plane']['A']),teal)
label(34,727,'Grey Eye and mauve Table   /   16 rays   /   split ±2, break 12, dashed zero',15)
label(687,145,'β    +26.565051°',29,teal)
label(687,181,'Fixed HEAD trial   /   no snap to 02 or 01',18,teal)
label(687,218,'α   −5.710593°    pause and resume',17,amber)
label(687,251,'↘   45° pivot trial    /    no authored Toe',17)
label(687,284,'Corner aim   −29.453272°   /   +17.290131°',17,red)
label(687,343,'FOUR detail    /    vertex 1,3',20)
flat=lambda i,j:[710+81*i,560-81*(j-2)]
for i in range(4):line(flat(i,2),flat(i,4),grey)
for j in range(2,5):line(flat(0,j),flat(3,j),grey)
for i in range(3):
 for j in range(2,4):
  x,y=flat(i+.5,j+.5);label(x-5,y+6,str(4*(3-j)+i+1),18)
mark(flat(1,3),red,7)
mark(flat(*trials['A planOnly']['uv']),red)
mark(flat(*beta['uv']),teal)
line(flat(0,1.5),flat(3,1.5),grey)
label(980,483,'1, 2, 5, 6',18,red)
label(980,517,'No mounted hole',16)
label(980,555,'Plane cuts',16)
label(980,583,'level aim  /  β',16)
label(687,666,'Corner clearance at β   1.801284 EX-TENTS',18,teal)
label(687,703,'Monitor entry at depth 2.224888',17)
line([30,750],[1180,750])
label(34,791,'Eye section   /   exact plan aim',20)
line([68,883],[588,883],ink,2)
line([68,883],[540,813],red,2)
line([540,813],[540,883],grey,1,'3 3')
mark([540,813],red);mark([68,883],ink)
label(60,912,'Eye');label(558,850,'+.633044',15,red)
label(687,805,'Level sight misses below the vertex.',19)
label(687,845,'Pitch reaches its coordinate before the Monitor.',17)
label(687,881,'A point on a boundary supplies no clear width.',17)
label(687,914,'Horizontal and vertical scales differ.',14)
svg.append('</svg>')
plate='\n'.join(svg)
(out/'section.svg').write_text(plate+'\n')
(out/'toggle.html').write_text('''<!doctype html><meta charset="utf-8"><title>30 · First Pin comparison</title>
<style>body{max-width:1200px;margin:1em auto;background:#faf8f0;color:#17344d;font:16px sans-serif}label{padding:10px}svg{display:block;margin-top:16px}#z:checked~svg .split,#s:checked~svg .zero{display:none}</style>
<input type="radio" name="r" id="b" checked><label for="b">Overlay</label>
<input type="radio" name="r" id="s"><label for="s">Split</label>
<input type="radio" name="r" id="z"><label for="z">Zero gap</label>
'''+plate+'\n')
