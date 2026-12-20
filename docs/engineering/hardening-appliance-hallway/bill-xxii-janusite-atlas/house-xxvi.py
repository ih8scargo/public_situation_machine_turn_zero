"""Replay CR-121 from the Bill repository with both pinned Git objects and NumPy."""
import json,subprocess,math,itertools,html
from pathlib import Path
import numpy as np
root=Path(subprocess.check_output(['git','rev-parse','--show-toplevel'],text=True).strip())
out=Path(__file__).resolve().parent
atlas=out.relative_to(root).as_posix()+'/'
native='161fc1ba5b164e5d2e5464a97fbd65eea2c830d5'
bill='31801b00e2541320d36f0da3fda59480fb7d1d6a'
def git(*args):return subprocess.check_output(['git',*args],cwd=root,text=True)
def read(path,rev=native):return git('show',rev+':'+path)
def data(path,rev=native):return json.loads(read(path+'.json',rev))
def prior(k):return data(atlas+k+'-xxv',bill)
def save(ext,s):(out/('house-xxvi'+ext)).write_text(s+'\n')
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-8,rtol=0)
A=np.asarray
N=np.linalg.norm
x,y,z=np.eye(3)
def unit(d):return d/N(d)
def box(q):return A([np.min(q,0),np.max(q,0)])
def rot(v,axis,deg):
 a=math.radians(deg)
 return v*math.cos(a)+np.cross(axis,v)*math.sin(a)+np.outer(v@axis,axis)*(1-math.cos(a))
def rect(c,u,v):return c+A([-u-v,u-v,u+v,-u+v])
def loop(q):return np.vstack((q,q[0]))
def hit(a,b,q):
 o,r,_,s=A(q)[:4];u,v=r-o,s-o;n=np.cross(u,v)
 t=(o-a)@n/((b-a)@n);h=a+t*(b-a)
 uv=A([(h-o)@d/(d@d) for d in (u,v)])
 return dict(t=t,point=h,uv=uv,inside=bool(np.all((uv>0)&(uv<1))),segment=bool(-1e-10<=t<=1+1e-10))
def plain(q):return q.tolist()
def dump():save('.json',json.dumps(R,default=plain,ensure_ascii=False,allow_nan=False,indent=1))
md='docs/architecture/inspectioning/machine-atlas/'
lib='lib/public_situation_machine_turn_zero/architecture/'
world=data(md+'source-world')
cfg=data(md+'third/ninth-plates/measurements')['configurationTrial']
ninth=data(md+'third/perch-plates/measurements')['perchTrial']['ray']
gd='priv/grounding/'
law,ct,cont=[data(gd+'twentieth/'+k+'-relationings') for k in ('lawful','twentieth-c','continuing')]
civic,survey=[data(gd+'eighteenth/'+k+'-registration') for k in ('civic','responsive')]
chair,second,mob,whole,tun,fold=[prior(k) for k in ['chair','second','mobile','roundabout','tunnel','fold']]
ground=data(atlas+'ground-xxvi',bill)
Z,G,O,P,F,S,W,C,Q,X,Y=[A(ground['points'][k]) for k in 'ZGOPFSWCQXY']
eq(P,law['pivot']);eq(G,law['groundward']);eq(O,law['seat']);eq(W,civic['cross']['point'])
R=dict(native=native,bill=bill,units='EX-TENTS, owner rooms in metres, views in CSS pixels')
# ProjectioningManifold.reliable, UpstandingRegarding.prepared, SeventhReference.four
here=A(law['squares'][0]['boundary'][:4]);eq(here.mean(0),G)
reliable=rect(W-2*z,2*x,-2*z)
eq(reliable-2.4*y,here)
monitor=rect(C,2*x,-2*y)
D=A(ct['direction']['out']['bearing']);normal=np.cross(x,D)
stage=rect(W+2*D,2*x,2*D)
pocket=ct['pockets'][0];u,v,n=A(pocket['basis'])
source=rect(A(pocket['center']),2*u,2*v)
depth=(source-stage.mean(0))@normal
lift=max(0,1-min(depth))*normal
placed=source+lift;eq(placed-lift,source);eq(min((placed-stage.mean(0))@normal),1)
delta=placed.mean(0)-G
assert abs(delta[0])>1 and np.ptp(placed[:,1])>3.9
ch=law['chart'];B=A(ch['basis'])
def across(q):return (A(q)-ch['native'])@B+ch['table']
def home(q):return (A(q)-ch['table'])@B.T+ch['native']
for q in (here,source,placed,stage,monitor):eq(home(across(q)),q)
rad=3; low,high=A(world['six']); base=(low+high)/2-3*y
cylinderMargin=lambda q:rad-N((q-base)[[0,2]])
R['squares']=dict(groundedHere=here,reliableHere=reliable,monitor=monitor,stage=stage,key=pocket['key'],original=source,normal=normal,depth=depth,lift=lift,prepared=placed,deltaFromG=delta,preparedB=across(placed),groundedCylinderMargins=[cylinderMargin(q) for q in here],rearMount=None)
pieces=A(json.loads(read(lib+'at_rest_axle_section.ex').split('@floor ')[1].split('def read')[0].strip()))
bounds={'Closure':A(ground['floor']),'World':A(world['six']),'HERE':here,'EIGHT':A(world['eight'])}
def clip(a,b,bb):
 lo,hi=0.,1.
 for j,d in enumerate(b-a):
  if abs(d)<1e-12:
   if not bb[0,j]<=a[j]<=bb[1,j]:return
  else:
   t=sorted((bb[:,j]-a[j])/d);lo=max(lo,t[0]);hi=min(hi,t[1])
 if lo<=hi:return [lo,hi]
def margin(q,b):
 l,h=box(b);return min(np.minimum(q-l,h-q)[[0,2]])
R['feet']={}
for key,a,b in [('WP',W,P),('CP',C,P),('PC',P,C),('PF',P,F)]:
 t=-a[1]/(b-a)[1];q=a+t*(b-a);eq(q,second['ground'][key]['point'])
 R['feet'][key]=dict(t=t,q=q,margins={k:margin(q,bound) for k,bound in bounds.items()},cylinder=cylinderMargin(q),
                     coupons=[clip(a,q,r) for r in pieces] if t>=0 else None)
eq(margin(X,bounds['Closure']),-1/65);eq(margin(X,world['six']),63/130)
eq(N(G-Z),1);eq(N(G-F),.175)
assert R['feet']['PF']['coupons'][2]
roof=A(cfg['enclosure']);bar=A(cfg['barAlternate'])
raised=bar+rot(roof[:3]-roof[0],x,cfg['pitchDegrees'])
perch=A(ninth['from']);mouth=A(ninth['toward'])
eq(mouth-perch,ninth['delta'])
R['roof']=dict(trial=roof,alternate=raised,stationarySeam=roof[-1],perch=perch,opening=mouth,perchToOpening=mouth-perch,returning=perch-mouth,arcMount=None)
print('THERE',delta,'lift',lift,'Y',box(placed)[:,1], 'WP',R['feet']['WP'],'PF',R['feet']['PF'],'circle',R['squares']['groundedCylinderMargins'])
# Finite path and pose comparisons, without advancing a Card or a TURN.
piece=law['piece'];fix=piece['fixed'];fit=piece['fittings']
tube=A(fix['tube'][0]);assert len(tube)==35
eq(tube,civic['card']['paths'][0])
collar=A(fit['collar'][0][0])
cup=A(fit['cup'][0][0]);eq(cup,ct['tongue']['cup']['center'])
sail=A(fit['sail'][0]);light=A(fit['main-projection'][0])
stock={k[3:]:A(v['bounds']) for k,v in world['stock'].items()}
def cuts(paths,solids):
 return [(i,j,k,s) for i,path in enumerate(paths) for j,(a,b) in enumerate(zip(path,path[1:])) for k,bb in solids.items() if (s:=clip(a,b,bb))]
def body(k,axis,deg):
 paths=[P+rot(A(q)-P,axis,deg) for q in piece[k]]
 for a,b in zip(paths,piece[k]):eq(P+rot(a-P,axis,-deg),b)
 return paths
bodies={};R['motion']={}
for name,axis,step in [('lower',-y,90),('upper',x,45)]:
 eq(axis,cont['pivot'][name]['axis'])
 bodies[name]={i:body(name,axis,i) for i in range(-180,180,step)}
 R['motion'][name]=[dict(angle=i,bounds=box(np.vstack(q)),contacts=cuts(q,stock),minY=np.vstack(q)[:,1].min()) for i,q in bodies[name].items()]
R['motion']['pairs']=[dict(waist=a,cross=b,bounds=box(np.vstack(low+up))) for a,low in bodies['lower'].items() for b,up in bodies['upper'].items()]
assert len(R['motion']['pairs'])==32
# Registered Card addresses vs the independent embodied pose and preview controls.
cards={c['id']:c for c in whole['cards']};R['cards']=[]
for c in law['cards']:
 a=cards[c['id']];other=cards[c['reciprocal']]
 ab=A(a['path']);nativePath=ab if '/here/' in c['id'] else home(ab)
 eq(nativePath[-1],c['toward']);eq(c['from'],P)
 if a['back'] is not None:eq(ab[0],cards[c['previous']]['path'][-1])
 assert other['reciprocal']==c['id'] and a['turnIndex'] is None
 R['cards'].append(dict(id=c['id'],other=c['reciprocal'],fromTo=nativePath,anchor=c['from'],anchorLength=N(nativePath[-1]-P),poses=c['poses'],heading=unit(nativePath[-1]-nativePath[0]),bounds=box(nativePath),contacts=cuts([nativePath],stock),next=a['next'],previous=a['back'],turn=None))
rims=A(survey['table']['paths']);table=A(survey['table']['point']);eq(rims,tun['rims'])
R['table']=[];tables=[]
for name,pivot,angles in [('original',table,[0,45,90]),('seatCenter',O,[90,45,0])]:
 for angle in angles:
  rings=[pivot+rot(path-table,x,angle) for path in rims]
  eq(rings[0],next(t['outer'] for t in tun['poses'][name]['steps'] if t['tilt']==angle))
  for path,ref in zip(rings,rims):eq(table+rot(path-pivot,x,-angle),ref)
  tables.append(rings)
  R['table'].append(dict(center=pivot,tilt=angle,bounds=box(np.vstack(rings)),sample24=rings[0][24],contacts=cuts(rings,stock)))
seam=A([W[0],P[1],W[2]]);walls={}
for step in [-1,0,1]:
 walls[step]=[]
 for side,i in [('upper',1),('lower',-1)]:
  q=rect(seam+i*2*y,2*x,2*y)
  b=seam+rot(q-seam,x,45*step)
  if step:eq(b,fold['flaps'][side+str(step)]['points'])
  eq(seam+rot(b-seam,x,-45*step),q)
  walls[step].append(b)
R['walls']=[dict(step=i,vertices=q,contacts=cuts([loop(a) for a in q],stock)) for i,q in walls.items()]
R['bells']=[]
for b in ct['bellows']:
 q=A(b['section']);eq(N(q[1]-q[0]),.62)
 row={'angle':b['angle'],'center':b['reference'],'basis':b['basis']}
 for k in ['section','opening']:
  go,back=[hit(a,d,b[k]) for a,d in [(S,W),(W,S)]]
  eq(go['t']+back['t'],1);eq(go['point'],back['point'])
  row[k]=dict(out=go,inverse=back)
 R['bells'].append(row)
eq(N(Q-S),6.456073441);eq(N(fold['fifthGap']),.546442094)
R['wedges']=[]
for w in civic['wedgings']:
 q=A(w['opening']);point=(q[0]+q[2])/2
 R['wedges'].append(dict(id=w['id'],center=point,S=N(point-S),W=N(point-W),out=unit(point-S),inverse=unit(S-point)))
assert [i+1 for i,q in enumerate(R['wedges']) if q['W']>6]==[5,6,7] and max(q['S'] for q in R['wedges'])<6
def turn(a,b):return math.degrees(math.atan2(x@np.cross(a,b),a@b))
bends=second['bends'];inc,ret=[bends[k] for k in ('incoming','outgoing')]
arc1,arc2=[A(q['points']) for q in (inc,ret)]
eq(arc1[-1],W);eq(arc2[0],W)
secant=turn(W-arc1[-2],arc2[1]-W);tangent=turn(A(inc['tangent1']),A(ret['tangent0']))
eq([secant,tangent],[bends['secantChange'],bends['tangentChange']])
R['roundabout']=dict(tube=tube,tubeLength=N(np.diff(tube,axis=0),axis=1).sum(),tubeBox=box(tube),tubeStock=cuts([tube],stock),cup=cup,placedCup=None,sail=sail,secant=secant,tangent=tangent,reverse=[-secant,-tangent])
# BoundedStageOne.alongside and SnailBody.arc_frame, in their own local chart.
length=math.hypot(3*math.pi*.85,1.5)
def snail(t):
 a=3*math.pi*t;radial=math.cos(a)*x+math.sin(a)*z
 point=.85*radial-(.55+1.5*t)*y
 tangent=unit(3*math.pi*.85*np.cross(radial,y)-1.5*y)
 return point,tangent,radial,np.cross(tangent,radial)
curve=A([snail(i/144)[0] for i in range(145)])
R['alongside']=[]
for i in [96,108,120]:
 q,f,r,b=snail(i/144);wheels=[]
 for ax,side in itertools.product([-1,1],repeat=2):
  a,_,v,h=snail(i/144+.22*ax/length)
  pt=a+.22*side*v-.30*h;wheels.append([pt,pt+.10*h])
 R['alongside'].append(dict(i=i,point=q,contacts=wheels,shoulder=q-1.35*f+.65*b,aim=unit(f-.14*b),installed=None))
assembly=data('docs/architecture/inspectioning/one-working-machine/operating-witness')['assembly']
R['pads']=[]
for i,pad in enumerate(assembly['footings']):
 prev=assembly['footings'][i-1]['contact'] if i%2 else assembly['frames'][i//2]['origin']
 pt=A(pad['contact']);eq(N(A(pad['platform'][1])-pad['platform'][0]),.25)
 R['pads'].append(dict(station=pad['station'],A=pt,B=across(pt),jump=N(pt-prev),platform=pad['platform']))
a=unit(A([-1.,1,0]));long=unit(A([1.,1,1]));tri=A([a,np.cross(long,a),long])
rolled=rot(tri,long,180);eq(rolled,[-tri[0],-tri[1],tri[2]]);eq(rot(rolled,long,-180),tri)
R['bearing']=dict(zeroeth=[W,W+x],zeroethB=across([W,W+x]),deg135=a,roll180=rolled,start=tri,chartB=rolled@B)
print('encounters',[(k,[(v['angle'],round(v['minY'],3),sorted(set(t[2] for t in v['contacts']))) for v in R['motion'][k]]) for k in bodies])
print('tube',R['roundabout']['tubeLength'],box(tube),'bells',[(q['section']['out']['t'],q['opening']['out']['inside']) for q in R['bells']])
# Compare reader addresses and native incidence. Never borrow a receiver or a TURN.
tongue=A(ct['tongue']['footing']);axle=A(ct['tongue']['axle'])
eq(rot(tongue-tongue[0],x,-45)+axle[0],axle)
eq(rot(axle-axle[0],x,45)+tongue[0],tongue)
heavy=A([O+[.23,.12,0],A([6.,3.,-2.])+[-.34,-.12,0]])
R['pointing']=dict(footing=tongue,axle=axle,heavy=heavy,reverse=heavy[::-1],direct=N(S-Q),indirect=[N(W-S),N(Q-W)],fifthGap=fold['fifthGap'],cupOffset=W-cup)
R['pockets']=[]
for q in ct['pockets']:
 c=A(q['center']);axes=A(q['basis'])
 eq((c-q['sourceEye'])@axes.T@axes+q['sourceEye'],c)
 h=hit(S,c,q['footprint']);eq(h['uv'],[.5,.5])
 R['pockets'].append(dict(key=q['key'],road=q['road'],sample=q['sourceSample'],turn=q['turn'],center=c,eyeToPocket=h,eyeToMonitor=hit(S,c,monitor),direction=unit(c-S),returning=unit(S-c),end=S+6*unit(c-S),remaining=6-N(c-S),chartB=across(c),receipt=q['receipt']))
R['apertures']={}
views={}
def test_swipe(a,b):
 dx,dy=A(b)-a
 return bool(min(*a,*b)>=0 and max(*a,*b)<=600 and a[1]<=108 and dy>=32 and dy>abs(dx))
R['monitorGeometry']={k:test_swipe(a,b) for k,a,b in [
 ('accessible',[300,0],[300,54]),('minimum',[300,108],[300,140]),('reversed',[300,54],[300,0]),('short',[300,0],[300,31]),('diagonal',[300,0],[354,54]),('late',[300,109],[300,163]),('outside',[300,0],[300,601])]}
assert sum(R['monitorGeometry'].values())==2
for owner,peer in [('alpha','beta'),('beta','alpha')]:
 room=chair['rooms'][owner];scale=room['scale'];origin=A(room['origin'])
 axes=A(prior('seated')['owners'][owner]['basis']);eq(np.linalg.det(axes),1)
 def place(q):return origin+((A(q)-G)@axes)*scale
 def inverse(q):return G+(A(q)-origin)@axes.T/scale
 eye=place(S);glass=A(room['glass']);center=glass.mean(0)
 eq(eye,room['points']['Eye']);eq(place(W),room['points']['Eye']+(W-S)@axes*scale)
 target=A(mob['rooms'][owner]['js']['glass']['point'])
 eq(hit(eye,place(W),glass)['point'],target)
 east,up,forward=axes
 snap=mob['rooms'][owner]['camera'][-1]
 lens,screen=A(snap['C']),A(snap['N'])
 eq((lens-screen)@axes.T,[.012,.026,.008])
 def phone_at(angle):
  u,v,_=rot(axes,forward,angle);return rect(screen,.035*u,.07*v)
 full=np.vstack([here,placed,monitor,roof,perch,light,tube,arc1,arc2,sail,*tables[0],curve[:0],*walls[0],*bodies['lower'][0],*bodies['upper'][0]])
 eq(inverse(place(full)),full)
 views[owner]=(axes,origin,scale,glass,eye,screen,lens,A(room['chair']),phone_at(0))
 phase=whole['owners'][owner]['phase']
 rec=whole['owners'][peer]['phase'];assert phase['holding']==owner and rec['holding']==peer and phase['file']!=rec['file']
 local=dict(phase=phase,receiver=rec,scale=scale,basis=axes,G=origin,eye=eye,chair=room['chair'],corners=glass,
   displayOffset=place(W)-target,glassHit=target,physicalPairing=None,selected=dict(source='S → W',native=W,comparisonOnly=True,TERM=None,acquiredPocket=None),
   nativeChairOffset=inverse(room['chair'])-O,poses={},orderedSweep=[],turnEmitted=False)
 for row in whole['rotation']:
  camera=row['camera'];q=A(camera['origin']);basis=A([camera[k] for k in 'uvn'])
  eq((full-q)@basis.T@basis+q,full)
  local['orderedSweep'].append(dict(angle=row['angle_about_plus_Y'],roomEye=place(q),axes=basis@axes,anchor=place(row['anchor']),selection=row['selection']))
 eq(local['orderedSweep'][0]['roomEye'],local['orderedSweep'][-1]['roomEye'])
 for name,w,h,roll in [('desktop',1280,920,0),('portrait',390,844,0),('landscape',844,390,90),('inverted',390,844,180),('otherLandscape',844,390,-90)]:
  # Synthetic CSS contain fit. Screen axes are (right, up). Positive pixel y points down.
  phone=name!='desktop'
  basis=rot(axes,forward,roll);eq(np.linalg.det(basis),1)
  camera=screen+A([.012,.026,.008])@basis if phone else eye
  localGlass=(glass-camera)@basis.T;assert min(localGlass[:,2])>0
  xy=localGlass[:,:2]/localGlass[:,2:]
  factor=min((w-48)/np.ptp(xy[:,0]),(h-48)/np.ptp(xy[:,1]))
  mid=(xy.min(0)+xy.max(0))/2
  def project(q):
   r=(q-camera)@basis.T
   return [w/2,h/2]+(r[...,:2]/r[...,2:]-mid)*[factor,-factor]
  def unproject(pixel):
   ray=np.r_[(pixel-[w/2,h/2])/[factor,-factor]+mid,1]@basis
   return camera+ray*((center-camera)@forward)/(ray@forward)
  pix=project(target);eq(unproject(pix),target)
  delta=unproject(pix+[0,54])-target
  eq(unproject(pix-[0,54])-target,-delta)
  direction=unit(delta)@axes.T;eq(direction,[-math.sin(math.radians(-roll)),-math.cos(math.radians(roll)),0])
  assert np.min(pix)>=22 and np.min([w,h]-pix)>=22
  local['poses'][name]=dict(size=[w,h],basis=basis,origin=camera,screenCenter=screen if phone else center,
      glassPixels=project(glass),marker=pix,cssScale=factor,principal=[w/2,h/2]-mid*[factor,-factor],
      inverse=unproject(pix),down54Metres=delta,downUnit=direction,upUnit=-direction,
      eyeToScreen=hit(eye,target,phone_at(roll)) if phone else None,consequence=None)
 R['apertures'][owner]=local
for order in [('alpha','beta'),('beta','alpha')]:
 a,b=[R['apertures'][k] for k in order];assert a['receiver']==b['phase'] and a['phase']!=b['phase']
print('apertures',[(k,v['displayOffset'],[q['eyeToScreen']['inside'] for q in list(v['poses'].values())[1:]]) for k,v in R['apertures'].items()])
print('pockets',len(R['pockets']))
# Support extrema of every line under the optional one-axis interpolant. No clock.
def envelope(paths,pivot,axis,start,end):
 rel=np.vstack(paths)-pivot; axial=np.outer(rel@axis,axis);cos=rel-axial;sin=np.cross(axis,rel)
 lo,hi=np.radians(sorted((start,end)))
 samples=[pivot+rot(rel,axis,i) for i in (start,end)]
 limits=box(np.vstack(samples))
 for j in range(3):
  extremum=np.arctan2(sin[:,j],cos[:,j])
  for shift in range(-3,4):
   t=extremum+shift*np.pi
   mask=(t>=lo)&(t<=hi)
   coords=(pivot[j]+axial[:,j]+cos[:,j]*np.cos(t)+sin[:,j]*np.sin(t))[mask]
   if len(coords):limits[:,j]=min(limits[0,j],min(coords)),max(limits[1,j],max(coords))
 return limits
R['sweeps']={name:[dict(start=i,delta=step*d,bounds=envelope(piece[name],P,axis,i,i+d*step))
 for i in bodies[name] for d in [-1,1]] for name,axis,step in [('upper',x,45),('lower',-y,90)]}
R['sweeps']['table']=[envelope(rims,table,x,0,90)+offset for offset in (0,O-table)]
R['sweeps']['wall']=envelope(walls[0],seam,x,-45,45)
eq(R['sweeps']['table'][1][0,1],-.500533238552215)
# The same contact object must survive the inverse. Hypothetical binding checks only.
for k,v in R['apertures'].items():
 r=whole['owners'][k]['assembly'];cloth=A(r['cloth'])
 edge=unit(cloth[1]-cloth[0]);vertical=unit(cloth[3]-cloth[0]);basis=A([edge,vertical,np.cross(edge,vertical)])
 local=(sail[:4]-sail[0])[:,:2]
 eq(cloth[:4],cloth[0]+local@basis[:2]);eq((cloth[:4]-cloth[0])@basis.T,A([*local.T,np.zeros(4)]).T)
 v['cloth']=dict(source=sail[:4],comparison=cloth[:4],normal=basis[-1],receiver=r['receiver'],actual=r['actualTransfer'])
 v['road']=r['road']
 for pose in v['poses'].values():
  eq(pose['basis']@pose['basis'].T,np.eye(3))
  if pose['eyeToScreen'] is not None:eq((pose['origin']-pose['screenCenter'])@pose['basis'].T,[.012,.026,.008])
def hypothetical(snapshot,event,used):
 return (not used and event==snapshot and snapshot['confirmed'] and not snapshot['scroll'])
sample=dict(owner='alpha',session='trial',revision='r1',turn=2,confirmed=True,scroll=False)
R['prospectiveOnly']={field:hypothetical(sample,{**sample,field:value},False) for field,value in dict(owner='beta',session='other',revision='r0',turn=3,confirmed=False,scroll=True).items()}
R['prospectiveOnly']['repeat']=hypothetical(sample,sample,True)
assert not any(R['prospectiveOnly'].values()) and hypothetical(sample,sample,False)
R['monitorGeometry']['reverse'] = test_swipe([300,54],[300,0])
print('table envelope',R['sweeps']['table'][1])
# Current plate set. Every 3-D path below uses either native coordinates or a labelled local frame.
ink='#17374A';soft='#526C7C';teal='#007C76';gold='#AE6210';red='#B63742';blue='#335BA4';pale='#B8CDD1';paper='#FCFAF5'
def text(a,b,s,size=17,col=ink,bold=False,anchor='start'):
 svg.append(f'<text x="{a:.1f}" y="{b:.1f}" font-size="{size}" fill="{col}" font-weight="{700 if bold else 400}" text-anchor="{anchor}">{html.escape(str(s))}</text>')
def line(q,col=ink,width=2,dash='',fill='none'):
 pts=' '.join('%.2f,%.2f'%tuple(v) for v in q)
 svg.append(f'<polyline points="{pts}" stroke="{col}" stroke-width="{width}" stroke-dasharray="{dash or "none"}" fill="{fill}" stroke-linejoin="round" stroke-linecap="round"/>')
def block(a,b,w,h,fill='white',stroke=pale):
 svg.append(f'<rect x="{a}" y="{b}" width="{w}" height="{h}" rx="6" fill="{fill}" stroke="{stroke}"/>')
def dot(q,col,tag='',off=(7,-8),size=4):
 i,j=q;svg.append(f'<circle cx="{i:.2f}" cy="{j:.2f}" r="{size}" fill="{col}" stroke="white" stroke-width="1"/>')
 if tag:text(i+off[0],j+off[1],tag,15,col,True)
def start(i,title,desc):
 global svg
 svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 1080" width="1440" height="1080"><title>'+html.escape(title)+'</title><rect width="1440" height="1080" fill="'+paper+'"/><g font-family="DejaVu Sans,sans-serif">']
 text(40,39,f'SNAIL HOUSE    /    XXVI     +     CR-121                                      {i:02}    /    07',15,teal,True)
 text(1400,39,'20 DEC 2026     •     161fc1ba   /   31801b00',15,soft,True,'end')
 text(38,89,title,37,ink,True);text(40,124,desc,19,soft)
def finish(name,note):
 if name=='views':
  svg[0]=svg[0].replace('1080','1820')
  frame(38,1012,666,359,'Four Sail Cloth purchases    /    +X →    +Z ↑','Source Cup to Collar    •    basis transport only')
  p=proj([370,1197],90,[2.85,1.81,-2.29],[x,z])
  q=R['apertures']['alpha']['cloth']['comparison']
  for a1,b1 in zip(sail,q):rail(p,[a1,b1],pale,1.4,'3 4')
  rail(p,sail,teal,3);rail(p,loop(q),gold,3)
  dot(p(cup),ink,'Cup',(12,4));dot(p(collar),ink,'Collar',(-73,3))
  frame(724,1012,677,359,'Lily Pads    /    source +X →    +Z ↑','Two independent starts    •    .25 square    •    no /24 → /36 joint')
  pads=R['pads'];coords=A([q['A'] for q in pads]+[q['origin'] for q in assembly['frames'][:2]])
  bb=box(coords);p=proj([1061,1191],min(515/(np.ptp(coords[:,0])+.6),229/(np.ptp(coords[:,2])+.6)),bb.mean(0),[x,z])
  for idx,col in enumerate([teal,blue]):
   s0=assembly['frames'][idx]['origin'];pair=pads[idx*2:idx*2+2]
   rail(p,[s0]+[q['A'] for q in pair],col,1.5,'3 3')
   dot(p(s0),col)
   for q in pair:
    rail(p,loop(q['platform']),col,2)
    dot(p(q['A']),col,'/'+str(q['station']),(9,-10))
  # Finite pinhole drawings. The framing is declared here, not a native camera preset.
  for i,(eye0,target0,title) in enumerate([(S,W,'Seated S → W'),(perch,G,'Upper NINTH → G')]):
   left=38+i*689
   frame(left,1388,671,330,title+'    /    test aperture 100° horizontal','Same fixed source   •   centered aim in red   •   no acquisition')
   forward0=unit(target0-eye0);right0=unit(np.cross(y,forward0));up0=np.cross(forward0,right0)
   center0=A([left+335,1556]);focal=300/math.tan(math.radians(50))
   mat=A([right0,up0,forward0])
   def draw3(q,col,w=1.5):
    q=(A(q)-eye0)@mat.T
    for aa,bb in zip(q,q[1:]):
     if max(aa[2],bb[2])<.01:continue
     if aa[2]<.01:aa=aa+(bb-aa)*(.01-aa[2])/(bb[2]-aa[2])
     if bb[2]<.01:bb=bb+(aa-bb)*(.01-bb[2])/(aa[2]-bb[2])
     pp=A([center0+q0[:2]/q0[2]*[focal,-focal] for q0 in [aa,bb]])
     interval=clip(*pp,A([center0-[300,115],center0+[300,115]]))
     if interval:line([pp[0]+t*(pp[1]-pp[0]) for t in interval],col,w)
   block(left+35,1441,600,230,paper)
   for q0 in (loop(here),loop(monitor),loop(reliable),loop(placed)):draw3(q0,soft)
   for q0 in fix['world']+fix['table']+fix['seat']+piece['upper']+piece['lower']:draw3(q0,pale)
   draw3(tube,blue,2);draw3(roof,gold,2)
   for b0 in ct['bellows']:draw3(b0['section'],teal,1.5)
   for q0 in civic['wedgings']:draw3(q0['opening'],ink,1.4)
   dot(center0,red)
  svg.append('<g transform="translate(0,740)">')
 line([[40,1017],[1400,1017]],pale,1);text(40,1051,note,16,ink)
 text(1400,1051,'AT REST YELLOW',15,gold,True,'end')
 if name=='views':svg.append('</g>')
 save('-'+name+'.svg',''.join(svg)+'</g></svg>')
def frame(i,j,w,h,title,desc=''):
 block(i,j,w,h);text(i+17,j+29,title,18,ink,True)
 if desc:text(i+17,j+h-16,desc,15,soft)
def proj(center,scale,focus,axes):
 return lambda q: A(center)+((A(q)-focus)@A(axes).T)*[scale,-scale]
def ring(c,r,u=x,v=z):
 return A([c+r*(u*math.cos(i)+v*math.sin(i)) for i in np.linspace(0,2*math.pi,97)])
def wire(p,bb,col,width=1.2,dash=''):
 lo,hi=bb
 for i in range(3):
  for j,k in itertools.product([0,1],repeat=2):
   a=lo.copy();a[(i+1)%3]=bb[j][(i+1)%3];a[(i+2)%3]=bb[k][(i+2)%3]
   b=a.copy();b[i]=hi[i];line(p([a,b]),col,width,dash)
def rail(p,q,col,t=2,dash=''):line(p(A(q)),col,t,dash)
def note(i,j,items):
 for m,(col,s) in enumerate(items):
  line([[i,j+m*26],[i+23,j+m*26]],col,3);text(i+33,j+m*26+5,s,16,col)
def whole_view(p):
 wire(p,A(world['eight']),pale,1.3);wire(p,A(world['six']),'#9DB1C7',1.2,'5 5')
 for level in (0,6):rail(p,ring(base+level*y,3),'#A7C6C1',1.4)
 rail(p,loop(here),teal,2);rail(p,loop(monitor),blue,1.5,'5 4')
 rail(p,roof,gold,1.8,'6 4')
 for path in [*piece['upper'],*piece['lower']]:rail(p,path,ink,2.4)
 for k in ('seat','seat-back','square-axle','monitor'):wire(p,stock[k],ink,1.2)
 for rim in rims[:2]:rail(p,rim,teal,2)
 rail(p,tube,blue,2);rail(p,heavy,ink,2.5)
 rail(p,world['fixed']['post'],soft,1.5)
 rail(p,[perch,mouth],red,2.5);rail(p,[S,W],red,2)
 rail(p,fix['table-camera'][0],soft,1.6,'4 4')
 for q in ct['bellows']:rail(p,q['section'],gold,1)
 for q in [S,G,W,perch,light[0],P]:dot(p(q),red)
start(1,'Two local rooms, one Snail House','Plan and elevation share each owner’s scale. The Monitor, held phone and movable Chair are synthetic room references.')
for j,(owner,(axes,origin,scale,glass,eye,screen,lens,seat,phone)) in enumerate(views.items()):
 top=151+429*j
 for i,(title,basis) in enumerate([('PLAN   +X →   +Z ↑',[x,z]),('ELEVATION   +X →   +Y ↑',[x,y])]):
  left=38+689*i
  frame(left,top,670,409,owner.upper()+'    /    '+title,'G = ('+', '.join('%g'%q for q in origin)+f') m     •     1 EX-TENT = {scale} m     •     '+('Eye → W' if not i else 'NINTH → EIGHT'))
  focus=(A(world['eight']).mean(0)-G)@axes*scale+origin
  pr=proj([left+225,top+218],30/scale,focus-(.82*y*scale if i else 0),basis)
  p=lambda q:pr(origin+(A(q)-G)@axes*scale)
  whole_view(p)
  line(pr(loop(glass)),teal,5);line(pr(loop(phone)),red,4)
  dot(pr(seat),gold,'Chair',(-65,24));dot(p(perch),red,'N')
  dot(p(G),ink,'G',(11,19));dot(p(table),teal,'Table',(9,-14))
  note(left+423,top+76,[(ink,'Seat and bearing'),(teal,'Room Monitor'),(red,'Phone and rays'),(blue,'Tube and FOUR'),(gold,'Roof trial')])
  text(left+425,top+235,'RECEIVER',14,soft,True)
  text(left+425,top+264,R['apertures'][owner]['receiver']['holding']+'   /   separate File',16)
  text(left+425,top+302,'Chair offset from ONE',15,soft)
  text(left+425,top+325,', '.join('%.3f'%q for q in seat-(origin+(O-G)@axes*scale))+' m',15,ink)
  line([[left+425,top+350],[left+425+30/scale,top+350]],ink,3);text(left+425,top+371,'1 m',14)
finish('rooms','The EIGHT outline encloses World SIX. Same source G, different room origins. Neither room registers an actual user.')
start(2,'Which FOUR can receive the return?','Native EX-TENTS. G is grounded-HERE. The Stage preparation changes depth and height while keeping the Pocketing basis.')
frame(38,154,665,516,'01    Plan    /    +X →    +Z ↑','Closure dashed   •   World SIX grey   •   disk radius 3   •   HERE teal')
p=proj([344,411],46,[3.6,0,-1.7],[x,z])
wire(p,A(world['six']),pale);rail(p,ring(base,3),soft,1.6)
rail(p,loop(ground['floor']),blue,1.6,'6 5');rail(p,loop(here),teal,3)
rail(p,loop(source),gold,3);rail(p,loop(placed),red,3)
rail(p,[source.mean(0),placed.mean(0)],red,1.4,'4 4');rail(p,[W,X],ink,2)
for k,q,off in [('G',G,(-24,6)),('Z',Z,(8,4)),('X',X,(8,16)),('THERE',placed.mean(0),(13,-4)),('01',source.mean(0),(12,0))]:dot(p(q),ink,k,off)
frame(719,154,683,516,'02    Transverse    /    +Z →    +Y ↑','Gold source   •   red prepared THERE   •   dashed blue Stage normal')
p=proj([1054,403],44,[3,.95,-1.45],[z,y])
for q,col in [(source,gold),(placed,red),(here,teal),(reliable,teal),(stage,blue),(monitor,blue)]:rail(p,loop(q),col,3)
rail(p,[source.mean(0),placed.mean(0)],blue,2,'4 5')
rail(p,[W,P,X],red,2);rail(p,[P,C,Y],teal,2);rail(p,[P,F],ink)
for k,q,off in [('P',P,(-22,-7)),('F',F,(-15,20)),('X',X,(-22,21)),('W',W,(9,-9)),('C',C,(8,1)),('Y',Y,(9,0)),('01',source.mean(0),(9,0))]:dot(p(q),ink,k,off)
frame(38,688,665,310,'03    Axle section at Y .14    /    +X →    +Z ↑','The .12 axle leaves .04 on each side of the .20 opening.')
p=proj([224,851],280,[3,0,-3.06],[x,z])
for q in pieces:
 a,b=q;rail(p,loop(rect((a+b)/2,x*(b-a)[0]/2,z*(b-a)[2]/2)),soft,1.5)
wire(p,stock['square-axle'],teal,2.5)
dot(p(F),red,'F');dot(p(G),ink,'G')
note(399,783,[(teal,'G     /     Z −3.000'),(red,'F     /     Z −3.175'),(soft,'v13 rear coupon    #2')])
text(399,895,'P → F crosses .16 to .12',16);text(399,921,'Encounter class open',16,red)
frame(719,688,683,310,'04    W → P → X    /    signed edge margin','Same X = (3, 0, −5.015385). Positive means inside the named receiver.')
for j,(k,val) in enumerate([('Grounded HERE',-1/65),('Closure SIX',-1/65),('World disk',cylinderMargin(X)),('World SIX',63/130)]):
 yy=767+47*j;col=red if val<0 else teal
 text(743,yy+5,k);line([[965,yy],[965+val*560,yy]],col,9);text(1374,yy+5,'%+.6f'%val,17,col,True,'end')
line([[965,748],[965,928]],ink,1)
finish('frame','Pocketing ONE   /   rooming:pretend/01/pocketing/01   •   No fitted rear Ground receiver assigned.')
start(3,'The roof, the Perch and the curved return','Keep the enclosing trial, the seated Regarding and the local wheel reference in their own frames. All lengths in EX-TENTS.')
frame(38,152,754,842,'01    From DOWN UNDER    /    +Z →    +Y ↑','Solid marks are registered. Dashed roof traces remain comparison poses.')
p=proj([399,569],64,[3,3.85,-2.3],[z,y])
wire(p,A(world['eight']),pale);wire(p,A(world['six']),soft,1,'5 4')
rail(p,roof,gold,3,'8 5');rail(p,raised,red,2,'4 5');rail(p,[raised[-1],roof[-1]],red,1,'2 6')
rail(p,[perch,mouth],blue,3);rail(p,world['fixed']['post'],ink,2)
rail(p,[S,W],teal,2);rail(p,arc1,blue,3);rail(p,arc2,blue,3)
for k in ('seat','seat-back','monitor','square-axle'):wire(p,stock[k],soft)
for w in piece['upper']+piece['lower']:rail(p,w,ink,2)
for label,q,off in [('G',G,(-20,16)),('S',S,(9,-10)),('W',W,(14,-8)),('P',P,(-33,6)),('NINTH upper',perch,(-124,-9)),('EIGHT',mouth,(-5,-14)),('Roof 6.75',roof[1],(-103,-5)),('Post 6',G+6*y,(-73,6)),('Z',Z,(8,16)),('Cup',cup,(-45,6))]:dot(p(q),ink,label,off)
note(78,211,[(gold,'Seat-back → Slate'),(red,'Trial +.35 Y, then +12°'),(blue,'From (4.5, 8, 0)')])
frame(812,152,589,385,'02    ALONGSIDE    /    local X →    Y ↑','Stations 96, 108, 120   •   4 wheel contacts at each station')
p=proj([1107,301],102,[0,-1.4,0],[x,y])
rail(p,curve,soft,2)
for row in R['alongside']:
 for w in row['contacts']:rail(p,w,gold,2);dot(p(w[0]),gold)
 dot(p(row['point']),ink,str(row['i']),(9,-8))
text(839,474,'Radius .85    •    drop 1.50    •    1½ turns',17,teal)
frame(812,554,589,440,'03    Two arcs meet at W    /    +Z →    +Y ↑','The chord and the tangent have different bearings at the joint.')
both=np.vstack([arc1,arc2]);bb=box(both);p=proj([1113,752],min(440/np.ptp(both[:,2]),235/np.ptp(both[:,1])),bb.mean(0),[z,y])
rail(p,arc1,teal,3);rail(p,arc2,blue,3)
for pts1 in (arc1,arc2):
 for point in pts1[::4]:dot(p(point),ink,size=3)
dot(p(W),red,'W');dot(p(P),ink,'P');text(841,921,'Chord %.6f°     /     tangent %.6f°'%(secant,tangent),17,red)
finish('roof','No fixed arc-to-roof transform. The upper Perch ray is (0, −1.5, +1.5). The readable NINTH Flat is a separate receiver.')
start(4,'Independent pivots through the sacrum','P = (3, 1.1, −3.175)   •   lower body about −Y   /   upper body about +X   •   fixed Square Axle in red')
frame(38,150,659,436,'01    Waist    /    +X →    +Z ↑','4 × 90°    •    knee and foot paths around the same P')
frame(714,150,687,436,'02    Cross    /    +Z →    +Y ↑','8 × 45°    •    +90° and +135° enter the axle bounds')
for j,(name,axes2) in enumerate([('lower',[x,z]),('upper',[z,y])]):
 p=proj([365+686*j,359],169 if not j else 150,P,axes2)
 for k in ('seat','seat-back','square-axle'):wire(p,stock[k],red if k=='square-axle' else pale,1.8)
 for i,paths in bodies[name].items():
  for path in paths:rail(p,path,ink if i==0 else (gold if j and i in [90,135] else teal),3 if not i else 1.6)
  dot(p(paths[0][1] if j else paths[2][-1]),ink if not i else teal)
 dot(p(P),red,'P')
frame(38,605,659,389,'03    Flapping Wall    /    +Z →    +Y ↑','Bar at Y 1.10   •   steps −1, 0, +1   •   Ground Y 0')
p=proj([366,796],35,seam,[z,y])
rail(p,[G-2*z,G+6*z],soft,1,'6 4')
for i,col in [(-1,gold),(0,ink),(1,blue)]:
 for q in walls[i]:rail(p,loop(q),col,2.6)
 dot(p(walls[i][0][2]),col,str(i),(8,3))
dot(p(seam),red,'Bar',(18,-6))
frame(714,605,687,389,'04    ONE Table    /    +Z →    +Y ↑','Original teal   •   translated gold   •   intermediate poses dashed')
p=proj([1050,821],40,[3,1.9,-2.5],[z,y])
rail(p,[G-3*z,G+4*z],soft,1.5)
for i,rings in enumerate(tables):
 rail(p,rings[0],teal if i<3 else gold,2,'5 3' if i in (1,4) else '')
for q in [O,table]:dot(p(q),ink,'ONE' if q is O else 'Rim datum',(8,-10))
wire(p,stock['square-axle'],red,2)
finish('motion','The 32 independent combinations are PRETEND controls. The 20 Card addresses do not authorize a coupled sequence.')
start(5,'ROUNDABOUT from both rooms','Oblique axes follow the local owner. The return cameras follow the archived orbit without moving G, the selected facet or the peer.')
for j,(owner,(axes,origin,scale,*_)) in enumerate(views.items()):
 left=38+689*j
 frame(left,150,671,532,owner.upper()+'    /    local X − Z →    inclined Y ↑','EIGHT enclosure    •    ring marks show the cylinder datum')
 p=proj([left+321,414],31,A(world['eight']).mean(0),[unit(x-z)@axes.T,unit(2*y-x-z)@axes.T])
 whole_view(p)
 for q,k,off in [(perch,'N',(7,-6)),(G,'G',(-21,15)),(table,'Table',(7,13)),(roof[1],'Trial',(-44,-9))]:dot(p(q),ink,k,off)
 frame(left,698,671,296,'Roundabout    /    local X →    Z ↑','0° → 360° → 0°     •     45° comparisons     •     height 2.75')
 p=proj([left+178,844],21,G,[axes[:,0],axes[:,2]])
 orbit=A([q['eye'] for q in whole['rotation']])
 rail(p,orbit,teal,2);rail(p,loop(here),soft,1.5);dot(p(G),ink,'G')
 for i,q in enumerate(orbit[:8]):
  dot(p(q),red if i in (0,4) else teal,str(45*i)+'°',(6,-3))
 note(left+343,786,[(teal,'Radius 4.25 from G in plan'),(red,'0° and 180° opposed'),(ink,'Holding '+owner+'   /   trial TURN 2')])
 text(left+343,905,'cb:yt-pipe/outer/28-29/2-3',16,blue)
 text(left+343,933,'Same facet through the inverse',15,soft)
finish('views','Orange roof remains provisional. The orbit half-turn and the terminal 180° roll use different axes.')
# Direct test against the tube, including signed spans below the floor.
R['tubeFloor']=[]
for i,(a,b) in enumerate(zip(tube,tube[1:])):
 if a[1]*b[1]<0:
  t=-a[1]/(b[1]-a[1]);q=a+t*(b-a)
  R['tubeFloor'].append(dict(edge=i,t=t,point=q,here=margin(q,here),closure=margin(q,bounds['Closure'])))
print('tube floor',R['tubeFloor'])
assert len(R['tubeFloor'])==2
# Mobile negative control. Preserve the optical center / screen displacement during rotation.
for owner,v in R['apertures'].items():
 for name,pose in v['poses'].items():
  if name=='desktop':continue
  side=max(0,-min(pose['eyeToScreen']['uv'][0],1-pose['eyeToScreen']['uv'][0]))
  pose['horizontalMissM']=side*.07
  eq(side*.07,.024 if 'landscape' in name.lower() else 0)
 for item in v['orderedSweep']:assert item['selection']=='cb:yt-pipe/outer/28-29/2-3'
R['offsetRays']=[]
for src in (S,W,light[0]):
 for q in R['wedges']:
  w=q['center']
  R['offsetRays'].append(dict(start=src,target=q['id'],displacement=w-src,inverse=src-w,length=N(w-src)))
# A transported Cup origin is the Collar in this comparison, not a mounted second Cup.
collar=A(fit['collar'][0][0])
for name,local in R['apertures'].items():
 assembly0=whole['owners'][name]['assembly']
 assert assembly0['toward']==local['receiver']
 frame0=A(assembly0['receiver']['basis'])
 eq((sail[:4]-cup)@frame0+collar,local['cloth']['comparison'])
 eq((local['cloth']['comparison']-collar)@frame0.T+cup,sail[:4])
 eq(local['road'][-1],assembly0['receiver']['center'])
 local['cloth'].update(cupOrigin=cup,comparisonOrigin=collar,rotation=frame0)
 local['roadReverse']=local['road'][::-1]
 local['roadChartB']=across(local['road']);eq(home(local['roadChartB']),local['road'])
# Clip the body segments to actual box intervals and report occupied centerline lengths.
for angle in R['motion']['upper']:
 paths=bodies['upper'][angle['angle']]
 angle['axleLengths']=[N(paths[i][j+1]-paths[i][j])*(s[1]-s[0]) for i,j,k,s in angle['contacts'] if k=='square-axle']
assert [r['angle'] for r in R['motion']['upper'] if r['axleLengths']]==[90,135]
assert all(v['turn'] is None for v in R['cards'])
assert [i for i,b in enumerate(R['bells']) if b['opening']['out']['inside']]==[0,1]
eq(R['tubeFloor'][0]['here'],-.12)
def verify_pointing():
 for k,v in R['apertures'].items():
  for pose in v['poses'].values():
   eq(pose['inverse'],v['glassHit'])
   assert pose['consequence'] is None
  assert not v['turnEmitted'] and v['physicalPairing'] is None
verify_pointing()

start(6,'A single sight line through four Bellows sections','The .62 sections and their smaller windows answer different questions. The S → W segment ends at W. Its ray continues.')
frame(38,150,664,454,'01    Tube and Gallery    /    +X →    +Z ↑','35 ordered Tube points   •   openings 05–07 exceed SIX from W')
p=proj([350,374],39,[3,0,-3],[x,z])
rail(p,loop(here),soft,1,'5 5')
rail(p,tube,blue,2.4)
for q in tube:dot(p(q),blue,size=2.6)
for q in R['wedges']:
 c=q['center'];rail(p,[S,c],pale,1)
 dot(p(c),red if q['W']>6 else teal,q['id'][-2:],(6,4))
dot(p(S),ink,'S');dot(p(W),ink,'W');dot(p(cup),gold,'Cup',(-52,4))
frame(720,150,681,454,'02    Bellows plan    /    +X →    +Z ↑','Opening incidence at Z −1.01   •   reference span 0° to 36°')
p=proj([1040,395],387,[3.1,2.4,-.795],[x,z])
rail(p,[W-.16*z,W],ink,2);rail(p,[W,W+.57*z],ink,1,'4 4')
for b in ct['bellows']:
 rail(p,b['section'],teal,2.4);rail(p,b['opening'],gold,2)
 dot(p(b['reference']),teal,str(b['angle'])+'°',(10,-10))
dot(p(W),red,'W',(-22,32))
for j,q in enumerate(R['bells']):
 xx=38+344*j
 frame(xx,628,331,361,str(q['angle'])+'°    /    section '+str(j),f"t = {q['section']['out']['t']:.6f}    •    "+('on segment' if j==0 else 'beyond W'))
 for i,key in enumerate(['section','opening']):
  hit0=q[key]['out'];u0,v0=hit0['uv']
  a0=xx+26+148*i;h=111 if not i else 86
  block(a0,785-h/2,111,h,'#EFF6F4',teal if not i else gold)
  dot([a0+111*u0,785+h*(.5-v0)],ink if hit0['inside'] else red,size=5)
  text(a0+55,866,key,15,ink,True,'middle')
  text(a0+55,890,'inside' if hit0['inside'] else 'MISS',16,teal if hit0['inside'] else red,True,'middle')
  text(a0+55,923,'%.2f, %.2f'%(u0,v0),14,soft,False,'middle')
finish('sweep','Each inset uses its own U,V frame. The gold windows are enlarged. Dots test boundary incidence only.')
start(7,'One retained marker across three views','Synthetic apertures    /    red = S → W at the finite room glass    /    teal = glass boundary    /    grey = viewport')
for j,(owner,v) in enumerate(R['apertures'].items()):
 yy=151+j*392
 frame(38,yy,1364,373,owner.upper()+'     /     '+v['phase']['file']['revision']+'    •    trial TURN 2    /    no live TERM or paired receipt',
  'G = '+str(tuple(v['G'].tolist()))+' m     •     inverse marker = ('+', '.join('%.6f'%a for a in v['glassHit'])+') m')
 for i,(name,mid) in enumerate([('desktop',282),('portrait',660),('landscape',1074)]):
  row=v['poses'][name];w,h=row['size']
  sc=min(372/w,202/h)
  origin=A([mid-w*sc/2,yy+171-h*sc/2])
  block(*origin,w*sc,h*sc,'#E9EFF0',soft)
  if not i:
   line([[mid,yy+272],[mid,yy+287]],soft,5);line([[mid-33,yy+287],[mid+33,yy+287]],soft,3)
  poly=origin+sc*A(row['glassPixels']);line(loop(poly),teal,2,'','#FFFFFF')
  line([poly[0],poly[2]],pale,1);line([poly[1],poly[3]],pale,1)
  dot(origin+sc*row['marker'],red,size=5)
  text(mid,yy+57,name+'    '+str(w)+' × '+str(h),15,ink,True,'middle')
  text(mid,yy+314,'marker  (%.2f, %.2f) px'%tuple(row['marker']),16,blue,False,'middle')
text(45,954,'Down in pixels maps to local −Y at 0°, +X at +90°, +Y at 180° and −X at −90°. Up reverses each sign.',19,ink,True)
text(45,989,'At the fixed screen center the Eye line clears the portrait edge by 11 mm and misses the landscape edge by 24 mm.',17,red)
finish('devices','Contain fit with 24 px inset. Lens offset (+12, +26, +8) mm. These are geometric comparisons, not application captures.')
# Inventory the prior commit instead of the live directory so replay never archives itself.
url='https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/'+bill+'/'+atlas
priorImages=[v[len(atlas):] for v in git('ls-tree','-r','--name-only',bill,'--',atlas).splitlines() if Path(v).suffix.lower() in ('.png','.svg','.jpeg','.jpg','.gif','.webp')]
assert len(priorImages)==66
plates=[
 ('rooms','Independent rooms','Synthetic plan and elevation, Chair offset and fixed peer'),
 ('frame','Two FOUR receivers','Prepared THERE fails the rear Ground test'),
 ('roof','NINTH and enclosure','Historical trial only, wheel mounting open'),
 ('motion','Pivots and Wall','Discrete intervals, axle encounters held'),
 ('views','Reciprocal obliques','Roundabout inverse, Cloth, Lily Pads and two test views'),
 ('sweep','Observationary Netting','35-point tube, four sections, two window misses'),
 ('devices','Monitor and mobile','Synthetic glass inverse, landscape misses the Eye line')]
ledger=['# Current plate register · 20 December 2026','',
 'The [Atlas](README.md) opens on seven signed comparisons. The [old entrance]('+url+'README.md) and all 66 prior pictures retain their original bytes. Replaced means a new plate now answers the named question. Retired means omitted from the current sequence. Retained controls remain available for the narrower question shown. None supplies mounted acceptance.','',
 '|Current plate|Source and control|','|---|---|']
for i,(slug,title,why) in enumerate(plates):
 ledger.append(f'|[{i+1:02} · {title}](house-xxvi-{slug}.svg)|[Replay](house-xxvi.py) · [signed data](house-xxvi.json) · {why}|')
ledger+=['','[Native 161fc1ba](https://github.com/ih8scargo/public_situation_machine_turn_zero/tree/'+native+') and [Bill 31801b00]('+url+'second-xxv.md) supply the immutable inputs. The [joint register](house-xxvi-joints.md) identifies the paths and limits.','',
 '|Prior picture at 31801b00|Disposition|Control or reason|','|---|---|---|']
for name in priorImages:
 key=Path(name).stem
 replace={'01-prepared-infrastructure':0,'02-signed-regard-and-coiling':4,'03-hinging-and-sounding':3,'chair-xxv':0,'mobile-xxv':6,'ground-xxvi':1,'roundabout-xxv':4,'tunnel-xxv':5,'wall-xxv':3,'seated-xxv':1,'paired-ordinary-computering':6,'shared-seat-motor-cards':3,'annex-xxv':2}
 if key in replace:
  i=replace[key];slug,title,why=plates[i]
  label=f'Replaced by [{i+1:02}](house-xxvi-{slug}.svg)'
 elif key in ['second-xxv','fold-xxv','reciprocal-bearinging-archways','seventh-xxv','toes-xxv','engage-xxv','sixth-to-seventh-toward','hip-xxv']:
  label='Retained control'
  why={'second-xxv':'Independent two-floor comparison','fold-xxv':'S → Q refusal and HALF order','reciprocal-bearinging-archways':'Terminal roll and inbound control','seventh-xxv':'Finite Screen miss','toes-xxv':'Unqualified signed Toe','engage-xxv':'Ordered Lily Pad jumps','sixth-to-seventh-toward':'Distinct directed legs','hip-xxv':'Bodily THREE retained'}[key]
 else:
  label='Retired from opening'
  why={'assembly':'Assembly detail predates independent room comparison','needle':'Needle trial has no current mounted receiver','fitted':'Reference fit does not settle current loading','two-footings':'Earlier landing comparison lacks both floor margins','weighting-ear':'Earlier Sounding apparatus remains an independent control','reciprocal-workshop':'Individual Workshop study outside the whole-room comparison'}.get(str(Path(name).parent),'Earlier single-joint study lacks the joint owner and finite receiver comparison')
 ledger.append(f'|[{name}]({url+name})|{label}|{why}|')
save('-register.md','\n'.join(ledger))
# Later CR-121 comparison only. The original geometry snapshot above stays fixed.
later='a9d6f7dfdb819356e623acc0d8ada9173b3fbb11'
assert not git('diff','--name-only',native,later,'--','priv',md)
assert 'dir.length,color.active' in read('assets/js/at-rest-recursive.js')
assert 'dir.length(),color.active' in read('assets/js/at-rest-recursive.js',later)
inputs=[];expected=[]
for key in ['alpha','beta','beta','alpha']:
 v=R['apertures'][key]
 for name in ['portrait','landscape','inverted','otherLandscape']:
  pose=v['poses'][name];u,vv,normal0=pose['basis']
  phone=rect(pose['screenCenter'],.035*u,.07*vv)
  inputs.append([v['eye'],v['glassHit'],v['corners'],phone])
  # Independent finite difference of Monitor DOWN on the phone's normalized coordinates.
  step=v['corners'][0]-v['corners'][3]
  def uv(t):return hit(v['eye'],v['glassHit']+t*step,phone)['uv']
  expected.append((key,name,(uv(.00001)-uv(-.00001))/.00002))
module=read('assets/js/at-rest-wall.js',later)
driver='\nconsole.log(JSON.stringify('+json.dumps(inputs,default=plain)+'.map(a=>gestureBearing(...a))))'
actual=json.loads(subprocess.check_output(['node','--input-type=module'],input=module+driver,text=True))
assert len(actual)==16
for (key,name,der),got in zip(expected,actual):
 if 'landscape' in name.lower():assert 'reason' in got and 'down' not in got
 else:
  eq(der,got['down']);eq(-der,got['up'])
  assert got['direction']==('phone UP' if name=='inverted' else 'phone DOWN')
R['laterComparison']=dict(revision=later,order=[(k,n) for k,n,_ in expected],gestureResults=actual)
print('Later native gesture comparisons',[(k,n,v.get('down')) for (k,n,_),v in zip(expected[:8],actual)])
for i,q in enumerate(R['wedges']):
 eq(N(across(q['center'])-across(W)),q['W'])
 if i in (4,5,6):assert round(q['W']-6,6)==[.482540,.630452,.076935][i-4]
dump()
