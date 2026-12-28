"""Run with Python 3 in 6bfeb02a using the adjacent redacted controls."""
import json
from pathlib import Path
from math import dist,atan2,degrees,sin,cos,pi,sqrt,asin,hypot,remainder
here=Path(__file__).parent
data=json.loads((here/'controls.json').read_text())
out={'samples':[],'views':{}}
add=lambda p,q:[x+y for x,y in zip(p,q)]
sub=lambda p,q:[x-y for x,y in zip(p,q)]
mul=lambda p,k:[x*k for x in p]
dot=lambda p,q:sum(x*y for x,y in zip(p,q))
P=[.0375,-.020];O=[0,0]
flat=lambda p:[406+37*p[0]+14*p[1],120-27*p[1]]
def inverse(x,y):
 b=(120-y)/27
 return [(x-406-14*b)/37,b]
def fold(a,b,s):
 t=s*asin(.01/(sqrt(2)*cos(pi/8)))
 k=(a+b)/2
 x,y,d=2+a+k*(cos(t)-1),2+b+k*(cos(t)-1),sqrt(2)*k*sin(t)
 return [304+37*x+14*y,174-27*y-140*d]
def project(u,p):
 return sub(p,mul(u,dot(p,u)))
Q=lambda t:[.075,-.025+t*(.025-.075*7/23)]
old=flat(Q(0));cached=old;rounded=old
for t in [0,.5,1,.5,0]:
 q=Q(t);screen=flat(q);x,y=screen
 # Deliberately crop x at 408.44. Clip the segment from P to intended Q.
 def limit(p):
  a=flat(P)
  return add(a,mul(sub(p,a),min(1,(408.44-a[0])/(p[0]-a[0]))))
 shown=limit(screen);edge=inverse(*shown)
 step=sub(screen,old)
 cached=limit(add(cached,step))
 rounded=[round(v,2) for v in add(rounded,step)]
 old=screen
 v=sub(q+[.395],P+[.390]);u=mul(v,1/hypot(*v))
 bis=sum(degrees(atan2(-b,a)) for a,b in (P,q))/2
 assert dist(q,inverse(*screen))<1e-13
 assert hypot(*project(u,v))<1e-13
 out['samples'].append(dict(t=t,P=P,Q=q,bisector=bis,native=dist(P,q),flat=dist(flat(P),screen),
  scale2=2*dist(flat(P),screen),folded=[dist(fold(*P,s),fold(*q,s)) for s in [-1,0,1]],
  pointGap3D=hypot(*v),axis=u,projectedGap=hypot(*project(u,v)),crossProduct2=P[0]*q[1]-P[1]*q[0],
  intended=screen,visible=shown,limitingFace='right' if x>408.44 else None,
  remainder=sub(q,edge),bearing=degrees(atan2(q[1]-P[1],q[0]-P[0])),
  drift=dist(inverse(*cached),q),roundedDrift=dist(inverse(*rounded),q)))
assert all(out["samples"][0][k]==out["samples"][-1][k] for k in ["Q","intended","visible","bisector"])
rooms=json.load(open('priv/grounding/eighteenth/responsive-registration.json'))['doors']
rad=lambda v:atan2(v[0],v[2])
def rotate(v,t):return [v[0]*cos(t)+v[2]*sin(t),v[1],-v[0]*sin(t)+v[2]*cos(t)]
pivot=[3,1,-3]
turn=lambda p,t:add(pivot,rotate(sub(p,pivot),t))
def css(m,p,box):
 a,b,c,w=[dot(m[k::4],p+[1]) for k in range(4)]
 assert w>0 and max(abs(a),abs(b),abs(c))<=w
 return [(1+a/w)*box[0]/2,(1-b/w)*box[1]/2]
for name in ['pointer','touch','keyboard']:
 rows=sorted([v for v in data['walk'] if v['input']==name and 'vp' in v],key=lambda v:v['id'])
 assert len(rows)==8
 pairs=[]
 for i,r in enumerate(rows):
  start=r['pockets'][0]
  for j,s in enumerate(rows):
   a,b=s['pockets'];m=s['vp'];box=s['box']
   t=remainder(rad(rooms[j]['bearing'])-rad(rooms[i]['bearing']),2*pi)
   d=sub(b,a);first=turn(start,t);second=add(first,d)
   back=turn(sub(second,d),-t);wrong=sub(turn(second,-t),d)
   assert max(dist(first,a),dist(second,b),dist(back,start))<1e-12
   pixels=[css(m,p,box) for p in (first,second)]
   pairs.append(dict(source=i+1,target=j+1,screenGap=dist(*pixels),centerError=max(dist(p,mul(box,.5)) for p in pixels),inverse=dist(back,start),wrong=dist(wrong,start)))
 out['views'][name]=pairs
 print(name,box,max(p['centerError'] for p in pairs),max(p['screenGap'] for p in pairs),[s['id'] for s in rows if 'ONE clipped' in s['depth']])
for s in out['samples']:print(*(s[k] for k in ['t','bisector','flat','folded','pointGap3D','drift','roundedDrift']))
(here/'geometry.json').write_text(json.dumps(out,indent=1)+'\n')
# Signed detent adverse in canonical SIX. The translation is foot minus seat.
def spin(p,t):
 a,b=sub(p,[3,3])
 return add([3,3],[a*cos(t)-b*sin(t),a*sin(t)+b*cos(t)])
d=[0,-1];a=pi/8
w=add(spin(O,a),d)
assert dist(spin(sub(w,d),-a),O)<1e-12
assert abs(dist(sub(spin(w,-a),d),O)-.3901806440322565)<1e-12
assert all(s['crossProduct2']>0 for s in out['samples'])
assert all(all(dist(r['pockets'][i],[3,1.63,-3])>0 and abs(dist(r['pockets'][i],[3,1.63,-3])-target)<1e-9 for i,target in enumerate([1.5,3.228035085])) for r in data['walk'] if 'vp' in r)
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 760" font-family="sans-serif" fill="#152e42"><rect width="1140" height="760" fill="#f5f5ef"/>']
def label(x,y,msg,size=16):
 svg.append(f'<text x="{x}" y="{y}" font-size="{size}">{msg}</text>')
def line(a,b,c):
 svg.append(f'<path d="M{a[0]} {a[1]} L{b[0]} {b[1]}" stroke="{c}" stroke-width="2.4"/>')
def dotmark(p,c,r=5):
 svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{c}"/>')
tail='#146a73';head='#b24424';ink='#173c5c'
label(35,44,'30    /    PRE-REFERENCING      •      P held, Q prospective      /      6bfeb02a',26)
label(35,79,'PLUS, Ribbon I and JOINED-I require registered supports. These panels test their proposed references only.')
for i,s in enumerate(out['samples'][:3]):
 x=50+i*375;q=s['Q']
 label(x,128,['01    Entry     t = 0','02    Approach     t = ½','03    Limit     t = 1'][i],21)
 label(x,159,'PLAN     Along →    Across ↑',14)
 u=lambda p:[x+p[0]*3750,192-p[1]*3750]
 for p,c in [(P,tail),(q,head)]:
  line(u(O),u(p),c);dotmark(u(p),c)
 dotmark(u(O),ink)
 label(x+9,187,'O');label(x+125,295,'P');label(x+292,284,'Q')
 label(x,327,'Bisector   %.6f°'%s['bisector'])
 label(x,367,'SECTION     Along →    Depth ↓',14)
 for p,z,c in [(P,.390,tail),(q,.395,head)]:
  v=[u(p)[0],395+(z-.39)*8800];dotmark(v,c)
  label(x,v[1]+5,'%.3f'%z)
 label(x,480,'3D point gap   %.9f'%s['pointGap3D'])
 label(x,524,'EYE TEST     View along P → Q',14)
 dotmark([x+12,556],tail,9);dotmark([x+12,556],head,4)
 label(x+36,562,'Coincident image · no join')
 label(x,603,'Reciprocal Q → P    %.4f°'%(s['bearing']+180))
 label(x,637,'Flat separation   %.6f px'%s['flat'])
 label(x,670,'Right edge   '+('clipped' if s['limitingFace'] else 'clear'))
label(35,726,'Teal   P      /      Rust   Q      •      PRETEND depth assignment      •      Reverse 1 → ½ → 0 from originals',17)
svg.append('</svg>')
(here/'section.svg').write_text('\n'.join(svg)+'\n')
