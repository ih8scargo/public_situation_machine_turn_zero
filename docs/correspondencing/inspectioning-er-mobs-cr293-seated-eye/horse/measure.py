"""From a checkout of 81cf3271, run with Python 3. Writes the independent measurement ledger alongside this file."""
import json,math,hashlib
from pathlib import Path
root=Path('docs/architecture/inspectioning')
atlas=root/'machine-atlas'
sources={}
def read(path):
 data=Path(path).read_bytes()
 sources[str(path)]=hashlib.sha256(data).hexdigest()
 return json.loads(data)
world=read(atlas/'source-world.json')
archive=read(atlas/'third/human/body-witness.json')
law=read('priv/grounding/twentieth/lawful-relationings.json')
doors=read('priv/grounding/eighteenth/responsive-registration.json')['doors']
ribbon=read(root/'one-working-machine/operating-witness.json')['assembly']['ribbon']
hips=read('priv/grounding/eighteenth/civic-registration.json')['registration']['hips']
C=lambda p:[p[0]+3,p[2]+5.02,.4-p[1]]
A=lambda p:[p[0]-3,.4-p[2],p[1]-5.02]
V=lambda p:[p[0],p[2],-p[1]]
R=lambda p:[6-p[0],p[1],-6-p[2]]
M=lambda p:[9-p[0],p[1],-5-p[2]]
add=lambda p,q:[x+y for x,y in zip(p,q)]
sub=lambda p,q:[x-y for x,y in zip(p,q)]
mul=lambda p,t:[x*t for x in p]
dot=lambda p,q:sum(x*y for x,y in zip(p,q))
cross=lambda p,q:[p[i-2]*q[i-1]-p[i-1]*q[i-2] for i in range(3)]
unit=lambda p:mul(p,1/math.hypot(*p))
mean=lambda a,b:mul(add(a,b),.5)
def rot(v,n,degrees):
 t=math.radians(degrees)
 return add(add(mul(v,math.cos(t)),mul(cross(n,v),math.sin(t))),mul(n,dot(n,v)*(1-math.cos(t))))
out=Path(__file__).parent
letters=read('priv/grounding/eighteenth/civic-registration.json')['registration']['inscription']['letters']
e,p=letters[2:4]
assert e['letter']=='E' and p['letter']=='P'
c=[0,0,1.6]; n=[0,-1,0]
a,b=e['samples'][0],e['samples'][-1]
turn=lambda x,t:add(c,rot(sub(x,c),n,t))
sweep=[]
for s in e['samples']:
 x=s['point'];t=math.degrees(math.atan2(x[0],1.6-x[2]))
 sweep.append(dict(point=x,degrees=t,radiusError=abs(math.dist(x,c)-1.6),planeError=abs(x[1]),rotationError=math.dist(turn(a['point'],t-20),x)))
assert max(max(s[k] for k in ['radiusError','planeError','rotationError']) for s in sweep)<1e-12
q=b['point'];r=a['point'];j=p['samples'][0]
D=dict(sources=sources,frame='native Civic inscription',center=c,normal=n,radius=1.6,samples=sweep,
       axialDisplacement=math.dist(c,turn(c,10)),eccentricChord=math.dist(q,r),
       direction=[a['tangent'],b['tangent']],directionError=math.dist(rot(a['tangent'],n,10),b['tangent']),
       inverse=math.dist(turn(q,-10),r),wrongInverse=math.dist(rot(q,n,-10),r),
       EPgap=math.dist(q,j['point']),EPtangentGap=math.dist(b['tangent'],j['tangent']),YT=None,
       squares=law['squares'])
assert max(D[k] for k in ['directionError','inverse','EPgap','EPtangentGap'])<1e-12
f=next(s for s in law['squares'] if s['id']=='constitutional:HERE')
o=f['boundary'][0]
def world(x):
 return add(o,add(mul(f['u'],x[0]),add(mul(f['v'],x[1]),mul(f['normal'],x[2]))))
z=[2,2,0]; h=[0,0,1];axis=unit([1,-1,0])
bend=math.degrees(math.asin(.01/(math.sqrt(2)*math.cos(math.pi/8))))
def pivot(x,k,t):return add(z,rot(sub(x,z),k,t))
def fold(x,t):return pivot(x,axis,t) if x[0]+x[1]>4 else x
corners=[[0,0,0],[4,0,0],[4,4,0],[0,4,0]]
D['trial']=[]
for x in corners+[z,[3,3,0]]:
 y=pivot(x,h,22.5);w=fold(y,bend)
 inv=pivot(fold(w,-bend),h,-22.5)
 D['trial'].append(dict(local=x,turned=y,original=world(x),detached=world(y),folded=world(w),
   B=C(world(w)),inverse=math.dist(inv,x),wrongOrder=math.dist(fold(pivot(w,h,-22.5),-bend),x)))
assert max(s['inverse'] for s in D['trial'])<1e-12
assert abs(D['trial'][-1]['folded'][1]-world(y)[1])<.02
D['bendDegrees']=bend
D['overlap']=max(0,min(5,7.5)-max(1,1.5))*max(0,min(-1,.5)-max(-5,-5.5))
assert D['overlap']==14
(out/'geometry.json').write_text(json.dumps(D,indent=2)+'\n')
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 825" font-family="sans-serif" fill="#162f42"><rect width="1000" height="825" fill="#f5f5ed"/>']
def label(x,y,t,size=16):
 svg.append(f'<text x="{x}" y="{y}" font-size="{size}">{t}</text>')
label(36,42,'30   /   PRETEND     •     Constitutional HERE     /     81cf3271',24)
label(36,75,'Grey   original FOUR       Teal   +22.5° comparison       Gold   Diagonal A       Dot   same lower-left')
for i,(name,proj) in enumerate([('Plan  X / −Z',lambda x,y,z:(x,-z)),('Elevation  X / Y',lambda x,y,z:(x,y)),('Longitudinal  Z / Y',lambda x,y,z:(z,y)),('Oblique',lambda x,y,z:(.8*x-.6*z,.8*y+.36*x+.48*z))]):
 X=250+500*(i%2);Y=260+330*(i//2)
 label(X-202,Y-132,name,18)
 for key,color in [('original','#83949b'),('detached','#007568')]:
  pts=[]
  for row in D['trial'][:5]:
   u,v=proj(*sub(row[key],f['center']));pts.append((X+43*u,Y-43*v))
  for order,col,style in [([0,1,2,3,0],color,'none'),([3,1],color,'4 4'),([0,2],'#bd6813','none')]:
   path=' '.join(f'{pts[k][0]:.2f},{pts[k][1]:.2f}' for k in order)
   svg.append(f'<polyline points="{path}" fill="none" stroke="{col}" stroke-width="2" stroke-dasharray="{style}"/>')
  for k in (0,4):
   svg.append(f'<circle cx="{pts[k][0]}" cy="{pts[k][1]}" r="{6 if k==0 else 3}" fill="{color}"/>')
label(36,780,'Dashed B   /   center held   /   inverse returns each corner   /   no installed XT or YT asserted')
svg.append('</svg>')
(out/'section.svg').write_text('\n'.join(svg)+'\n')
print({k:v for k,v in D.items() if isinstance(v,float)},D['trial'][0],D['trial'][2])
