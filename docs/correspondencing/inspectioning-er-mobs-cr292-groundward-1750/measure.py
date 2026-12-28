"""From a checkout of 3d464d8e, run with Python 3. Writes the independent measurement ledger alongside this file."""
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
def ray(o,d,face):
 p,b,_,e=face
 u,v=sub(b,p),sub(e,p)
 n=unit(cross(u,v));signed=dot(d,n)
 if abs(signed)<1e-14:return dict(parallel=True)
 t=dot(sub(p,o),n)/signed;x=add(o,mul(d,t))
 uv=[dot(sub(x,p),a)/dot(a,a) for a in (u,v)]
 return dict(origin=o,direction=d,normal=n,signed=signed,t=t,forward=t>=0,segment=0<=t<=1,hit=x,uv=uv,inside=all(0<=f<=1 for f in uv),jambExcess=max(0,-uv[0],uv[0]-1)*math.hypot(*u),inverseError=math.dist(sub(x,mul(d,t)),o))
d=dict(cut='3d464d8e3239814985663b174ef20276610223fc',sources=sources,units='native EX-TENTS and degrees',scope='read only. B is signed C unless explicitly opposed. No material transfer.')
here,nxt,circle=world['groundward']['references']
ground,inc=law['squares'][:2]
d['ground']=dict(candidate=[here['points'],nxt['points']],shared=here['points'][2:4],midpoint=mean(*here['points'][2:4]),fixed=world['six'],eight=world['eight'],flat=world['fixed']['flat'],grounded=ground,inclined=inc,diagonal=math.dist(*ground['boundary'][0:3:2]),circleRadius=math.dist(circle['points'][0],ground['center']))
assert d['ground']['midpoint']==[3,0,0] and set(map(tuple,here['points'][2:4]))==set(map(tuple,nxt['points'][:2]))
lo,hi=world['stock']['cb:seat-back']['bounds']
x,y,z=lo;X,Y,Z=hi
cap=[[x,Y,Z],[X,Y,Z],[X,Y,z],[x,Y,z]]
d['width']=[]
for name,center in [('H',3),('M',4.5)]:
 ends=[[center+i,Y,(Z+z)/2] for i in [-3,3]]
 d['width'].append(dict(center=name,ends=ends,signedFixedMargins=[ends[0][0]-world['six'][0][0],world['six'][1][0]-ends[1][0]],signedCandidateMargins=[ends[0][0],6-ends[1][0]],stockOverlap=X-x))
d['cap']=dict(order='front left, front right, rear right, rear left in increasing X then decreasing Z. Derived from stock bounds.',rows=[],assignedMate=None,trigger='Designate ordered axis, depth, ground reference and actual paired authorized support for both owners.',inclinedCenterDepthGaps=[inc['center'][2]-Z,inc['center'][2]-z])
for c,F,up in [('A',lambda p:p,[0,1,0]),('B',C,[0,0,-1])]:
 for i,p in enumerate(cap):
  o=F([p[0],0,p[2]]);f=F(p);trial=ray(o,up,list(map(F,cap)))
  assert math.dist(trial['hit'],f)<1e-12 and trial['inside'] and abs(trial['t']-1.75)<1e-12
  d['cap']['rows'].append(dict(id=c+str(i+1),chart=c,owner=None,source='cb:seat-back',fromGround=o,toCap=f,extent=dot(sub(f,o),up),inverse=sub(f,mul(up,1.75)),chartMate=('B' if c=='A' else 'A')+str(i+1),hit=trial,opposed=C(R(p)),opposedGap=math.dist(C(p),C(R(p)))))
d['body']=[]
for key,p in archive['landmarks'].items():
 q=archive['reciprocalLandmarks'][key];assert R(p)==q
 g=[p[0],0,p[2]]
 d['body'].append(dict(id=key,A=p,B=C(p),opposed=q,opposedB=C(q),elevation=p[1],foot=g,footB=C(g),fromSacral=sub(p,law['pivot']),fromLeftHip=sub(p,hips['left']),fromRightHip=sub(p,hips['right']),doubleChartError=math.dist(C(C(p)),C(p)),inverseError=math.dist(A(C(p)),p)))
assert len(d['body'])==29
face,other=doors[0]['points'],doors[4]['points']
one,five=mean(face[0],face[2]),mean(other[0],other[2])
v=mul(doors[4]['bearing'],-1)
az=lambda w:math.degrees(math.atan2(w[0],w[2]))
adjust=az(doors[0]['bearing'])-az(v)
eye=archive['landmarks']['eye']
cam=[6,6,-2]
d['door']=dict(one=one,five=five,turned=M(five),cornerResidual=[math.dist(a,M(b)) for a,b in zip(face,other)],centerGap=math.dist(one,M(five)),seatInstead=math.dist(one,R(five)),shell=M([.5,0,-6.5]),azimuth=[az(doors[i]['bearing']) for i in [0,4]],adjust=adjust,trials={})
for key,o,vec in [('H',eye,v),('MturnedH',M(eye),v),('correct',eye,rot(v,[0,1,0],adjust)),('wrong',eye,rot(v,[0,1,0],-adjust)),('cameraViaTurned5',cam,sub(M(five),cam)),('cameraOwn1',cam,sub(one,cam)),('cameraDown',cam,[0,-1,0]),('direct1',eye,sub(one,eye))]:
 h=ray(o,vec,face);b=ray(C(o),V(vec),list(map(C,face)))
 if 'hit' in h:assert math.dist(C(h['hit']),b['hit'])<1e-12
 d['door']['trials'][key]=dict(A=h,B=b)
d['twist']=[]
for n in range(24,31):
 w=ribbon[n];p=w['point'];axis=w['normal'];assert n==w['station']
 for sense in [1,-1]:
  theta=sense*180*(n-24)/6
  def twist(q,t):return add(p,rot(sub(q,p),axis,t))
  verts=[twist(q,theta) for q in w['vertices']]
  d['twist'].append(dict(id=w['id'],theta=theta,trial='linear in station index',center=p,centerB=C(p),normal=axis,widthAxis=rot(w['width'],axis,theta),thicknessAxis=rot(w['up'],axis,theta),width=math.dist(*verts[:2]),thickness=math.dist(*verts[1:3]),vertices=verts,inverseError=max(math.dist(twist(a,-theta),b) for a,b in zip(verts,w['vertices'])),phaseAuthority=None))
pan=law['frozen']['withheld']['paths']['pan-refusal'][0][0]
plan=lambda p:math.degrees(math.atan2(p[2]+3,p[0]-3))
d['material']=dict(pan=pan,panR=R(pan),panC=C(pan),planDegrees=[plan(ribbon[i]['point']) for i in (24,27,30)],seatTurnGap=math.dist(R(ribbon[24]['point']),ribbon[30]['point']),trigger='Appoint section phase, material lineage and qualified receiving station before transfer')
print(d['material'],d['door']['cornerResidual'])
for k,v in d['door']['trials'].items():print(k,v['A'].get('uv'),v['A'].get('jambExcess'))
print(max(r['inverseError'] for r in d['twist']),d['twist'][0]['width'],d['twist'][0]['thickness'])
d['alternatives']={}
for square in law['squares']:
 corners=square['boundary'][:4]
 d['alternatives'][square['id']]=dict(A=corners,B=list(map(C,corners)),elevations=[p[1] for p in corners],sides=[math.dist(p,q) for p,q in zip(corners,corners[1:]+corners[:1])],center=square['center'],filedNormal=square.get('normal'),orderedNormalB=V(unit(cross(sub(corners[1],corners[0]),sub(corners[3],corners[0])))))
d['inclinedFourTrial']=[[add(c,mul(sub(q,c),k/4)) for k in range(5)] for c,q in zip(inc['boundary'],inc['boundary'][1:])]
d['cap']['edgeLengths']=[math.dist(p,q) for p,q in zip(cap,cap[1:]+cap[:1])]
d['cap']['pairDistancesB']=[[math.dist(C(p),C(q)) for q in cap] for p in cap]
d['cap']['opposedPairDistancesB']=[[math.dist(C(R(p)),C(q)) for q in cap] for p in cap]
d['cap']['glassBottom']=[[x,1.75,z] for x in [2.2,3.8] for z in [-1.034,-1.025]]
d['glass']=[]
for z in [-1.034,-1.025]:
 frame=[[2.2,1.75,z],[3.8,1.75,z],[3.8,3.05,z],[2.2,3.05,z]]
 for label,o,target in [('aim',eye,[3,2.4,-1]),('straight',eye,[3,1.63,-1]),('table',[3,2.4,-1],[6,3.02,-2])]:
  d['glass'].append(dict(z=z,label=label,A=ray(o,sub(target,o),frame),B=ray(C(o),V(sub(target,o)),list(map(C,frame)))))
d['door']['shellCuts']=[]
for center in [one,five]:
 u=unit(sub([center[0],0,center[2]],[3,0,-3]));length=min((world['eight'][int(u[i]>0)][i]-[3,0,-3][i])/u[i] for i in [0,2])
 d['door']['shellCuts'].append(add([3,0,-3],mul(u,length)))
d['door']['shellResidual']=math.dist(M(d['door']['shellCuts'][0]),d['door']['shellCuts'][1])
for r in d['twist']:
 r['orientedWidthCrossThickness']=dot(cross(r['widthAxis'],r['thicknessAxis']),r['normal'])
print(d['door']['shellCuts'],d['door']['shellResidual'])
Path(__file__).with_name('geometry.json').write_text(json.dumps(d,indent=1,ensure_ascii=False)+'\n')
