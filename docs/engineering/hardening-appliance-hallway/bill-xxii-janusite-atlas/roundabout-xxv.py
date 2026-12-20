"""Offline two-owner Atlas. Requires NumPy, Node, sibling readings and held git objects."""
from pathlib import Path
import json,subprocess
from math import sin,cos,radians,degrees,atan2,hypot,sqrt,pi
import numpy as np
p=Path(__file__)
rev='8f9fae89b8d6cf77ff727096053ca89dc350b9b1'
def git(path):return subprocess.check_output(['git','show',rev+':'+path],text=True)
def data(name):return json.loads(git('priv/grounding/'+name+'.json'))
def prior(name):return json.loads(p.with_name(name+'-xxv.json').read_text())
def dump(q):return json.dumps(q,default=lambda v:v.tolist(),ensure_ascii=False,indent=1)
def eq(a,b):np.testing.assert_allclose(a,b,rtol=0,atol=1e-9)
A=np.array
X,Y,Z=np.eye(3)
norm=np.linalg.norm
def unit(q):
    if norm(q)<1e-10:raise ValueError
    return q/norm(q)
def B(q):return A([q[0]+3,q[2]+5.02,.4-q[1]])
def back(q):return A([q[0]-3,.4-q[2],q[1]-5.02])
def rx(q,d):
    c,s=cos(radians(d)),sin(radians(d))
    x,y,z=q
    return A([x,c*y-s*z,s*y+c*z])
def oag(q):
    x,y,z=q
    return A([x,sqrt(2)*z,y-z])
def ray(o,q):
    v=q-o
    u=unit(v)
    h=hypot(v[0],v[2]);az=atan2(v[0],v[2]) if h>1e-10 else 0
    el=atan2(v[1],h)
    w=A([cos(el)*sin(az),sin(el),cos(el)*cos(az)])
    eq(q,o+norm(v)*w);eq(q,back(B(q)))
    x,z,y=oag(v);eq(v,[x,y+z/sqrt(2),z/sqrt(2)])
    return dict(target=q,direction=u,yaw=degrees(az) if h>1e-10 else None,elevation=degrees(el),length=norm(v),oag=oag(v))
chair=prior('chair');mobile=prior('mobile');ann=prior('annex')
pts=chair['points'];faces=chair['faces']
E=A(pts['Eye']);J=A(pts['Seam']);W=A(faces['projected']).mean(0)
C=A(faces['reliable']).mean(0);T=A(pts['Table'])
civic=data('eighteenth/civic-registration')['registration']['cob']
K=A(civic['point']);radius=norm(K-civic['paths'][0][0])
eq(radius,.19)
light=ann['monitor']['light'];L=A(light['origin'])
turns=prior('remembering')['owners']
result=dict(held=rev,owners={},centers={},cards=[],bearings=[],rotation=[],tunnel=[],facetBinding=None)
for label,o in [('projected',W),('reliable',C),('slate',A(faces['c-slate']).mean(0))]:
    u=unit(o-E)
    result['centers'][label]=dict(point=o,eye=ray(E,o),lightOffset=norm(np.cross(L-o,u)),
        lightSine=norm(np.cross(light['direction'],u)),cob=ray(o,K),table=ray(o,T))
    idealLight=o+u
    eq(np.cross(idealLight-o,u),[0,0,0])
    result['centers'][label]['comparisonLightOrigin']=idealLight
    print(label,result['centers'][label]['lightOffset'],ray(o,K)['elevation'])
cfg=data('eighteenth/configurationings')['configuration']
for side,field in [('here','paths'),('across','across')]:
    prev=None
    for row in sorted((q for q in cfg if q['course']==side),key=lambda c:c['ordinal']):
        i=row['ordinal'];path=row[field][0]
        if prev is not None:eq(prev,path[0])
        prev=path[-1]
        assert cfg[(10 if side=='here' else 0)+i]['id']==row['returnTo']
        endpoint=A(prev) if side=='here' else back(prev)
        result['cards'].append(dict(id=row['id'],title=row['title'],subject=row['object'],path=[path[0],prev],
          reciprocal=row['returnTo'],next=i+1 if i<9 else None,back=i-1 if i else None,
          turnIndex=row['anchoredTurnIndex'],trialFromW=ray(W,endpoint),facet=None))
assert len(result['cards'])==20
for d in data('eighteenth/responsive-registration')['doors']:
    x,y,z=d['bearing'];yaw=degrees(atan2(x,z))
    result['bearings'].append(dict(id=d['id'],yaw=yaw,sourceVector=d['bearing'],card=9,
          trialFromW=ray(W,A(d['points'][:4]).mean(0)),facet=None))
poses=json.loads(git('priv/floatationing/commissioning-90544.json'))['roundabout']
for i,r in enumerate(poses):
    j=i%9;angle=45*(j if i<9 else 8-j)
    assert r['angle_about_plus_Y']==angle
    eq(r['eye'],poses[17-i]['eye']);eq(r['camera']['n'],poses[17-i]['camera']['n'])
    eq(r['eye'],A([3,2.75,-3])-4.25*A([sin(radians(angle)),0,cos(radians(angle))]))
    result['rotation'].append(dict(**r,withinOrderNext=i-j+(j+1)%9,reversePose=17-i,facet=None))
print('order restart',norm(A(poses[3]['eye'])-poses[9]['eye']))
# Isolate the source transition and navigation branches. Stub rendering and DOM only.
diorama=git('assets/js/workshop/floatationing/diorama.js').splitlines()
client=git('assets/js/appliance-encompassing-cards.js').splitlines()
def lines(rows,lo,hi):return '\n'.join(rows[lo-1:hi])
controls=lines(diorama,24,76)+"""
import assert from 'node:assert/strict'
function rotate(v,cmd){
 const rotation=(order,index)=>({order,index})
 switch(cmd){
"""+lines(diorama,1344,1351)+"""
 }}
const cardHarness={
"""+lines(client,316,346)+"""
 return signed
}}
const data=JSON.parse(process.argv[1])
for(const owner of ['alpha','beta']){
 const view={owner,turn:2,selected:owner}
 for(const order of ['rotation-next','rotation-back']){
  let s={view,previous:null}
  for(let j=0;j<=9;j++){
    const rotation=rotate(s.view,order)
    assert.equal(rotation.index,j%9)
    s=transition(s,{type:'rotation',patch:{rotation}})
    assert.equal(s.view.turn,2)
    assert.equal(s.view.selected,owner)
    assert.equal(rotate(s.view,order==='rotation-next'?'rotation-back':'rotation-next').index,0)
  }
  assert.equal(transition(s,{type:'return'}).view,view)
 }
 const items={}
 const h={...cardHarness,state:{ordinal:0,chart:'A'},entry:true,token:0,cards:data,
   comparisons:new Map(),item:k=>items[k]??={setAttribute(){}},clearReading(){},
   resetConjoint(){this.door=null},root:{closest:()=>({dataset:{encompassingContext:JSON.stringify(view)}})}}
 for(const chart of ['A','B']){
   for(let i=0;i<10;i++){
    const packet=h.elect({ordinal:i,chart})
    assert.equal(packet.source,data[i].charts[chart])
    assert.equal(packet.turn,2)
    assert.equal(items.next.disabled,i===9)
    assert.equal(items.back.disabled,i===0)
   }
   items.conjoint.open=true;h.door='ROOMING/01'
   h.elect({ordinal:8});h.elect({ordinal:9});assert.equal(h.door,null)
 }
}
"""
subprocess.run(['node','--input-type=module','-e',controls,dump([dict(title=cfg[i]['title'],charts=dict(A=cfg[i]['id'],B=cfg[i+10]['id'])) for i in range(10)])],check=True)

# Re-evaluate the held incidence function on every named face and both charts.
js=git('assets/js/at-rest-wall.js')
driver="""
import {readFileSync} from 'node:fs'
const {faces,origins,owners}=JSON.parse(readFileSync(0,'utf8'))
const B=([x,y,z])=>[x+3,z+5.02,.4-y]
const out={}
for(const [name,o] of Object.entries(origins)){
  const ledger=out[name]={}
  for(const [id,f] of Object.entries(faces)){
    const tally=ledger[id]={}
    const check=d=>{
      const a=incidence(f,o,d), b=incidence(f.map(B),B(o),[d[0],d[2],-d[1]])
      if(a.state!==b.state || a.uv?.some((v,i)=>Math.abs(v-b.uv[i])>1e-8))throw Error(id)
      tally[a.state]=(tally[a.state]??0)+1
    }
    for(const sign of [-1,1])for(let j=0;j<=360;j++){
      const r=sign*j*Math.PI/180
      check([Math.sin(r),0,Math.cos(r)])
    }
    for(let u=0;u<=4;u++)for(let v=0;v<=4;v++)check(sub(at(f,u/4,v/4),o))
  }
}
console.log(JSON.stringify(out))
"""
def sweep(r):
    fs={**faces,'Glass':r['native']}
    origins=dict(Eye=E,Camera=pts['Camera'],W=W,reliable=C)
    return json.loads(subprocess.check_output(['node','--input-type=module','-e',js+driver],input=dump(dict(faces=fs,origins=origins)),text=True))
# Quilling local frame, dimensionless. Reconstruct both mouths and 32 wall quads.
for k in range(6):
    t=k/6;theta=3*pi*t
    radial=A([cos(theta),0,sin(theta)]);tangent=A([-sin(theta),0,cos(theta)])
    center=.85*radial-(.55+1.5*t)*Y
    for a in (0,45,90):
        c,s=cos(radians(a)),sin(radians(a))
        across=c*Y+s*tangent;normal=c*tangent-s*Y
        frame=A([radial,across,normal]);eq(frame@frame.T,np.eye(3))
        near=center-.18*radial;far=near+.35*normal
        ring=A([near+.22*(cos(j*pi/16)*radial+sin(j*pi/16)*across) for j in range(33)])
        eq((ring-center)@frame.T@frame+center,ring)
        eq((ring+.35*normal-far)@normal,np.zeros(33))
        result['tunnel'].append(dict(k=k,angle=a,center=center,frame=frame,near=near,far=far,ring=ring))
plane=data('nineteenth-registration')['planes'][1]
start=A(plane['center']);delta=A(plane['v']);eq(norm(delta),1)
result['tamp']=dict(square=start,tamp=start+delta,axis=delta,chartB=B(start+delta)-B(start),oag=oag(delta))
limit=len(data('twentieth/twentieth-c-relationings')['seam']['halfSections'])
assert limit==5
def pair(face,l,r):
    common=(l+r)/2;diff=(r-l)/2
    eq([common-diff,common+diff],[l,r])
    moved=[]
    for q,i in zip(face,[l,r,r,l]):
        assert abs(i)<=limit
        grip=J+X*2*i/limit
        m=grip+rx(q-J,45*i/limit)
        eq(q,J+rx(m-grip,-45*i/limit))
        moved.append(m)
    return dict(left=l,right=r,common=common,differential=diff,points=moved,centerOAG=oag(A(moved).mean(0)-face.mean(0)))
def eligible(record,current,target,net):
    if record!=current or not all(current[k] for k in ('consent','visible','registered','depth')):return False
    return bool(norm(net-K)<1e-9 and norm(target-K)<1e-9)
for a in turns:
    name=a['owner'];t=a['turns'][1];phase=t['ticks'][0]['source'];room=chair['rooms'][name]
    record=dict(owner=name,phase=phase,layout=prior('remembering')['layout'],source=rev,face='projected',
                receiver=t['plane'],registered=True,visible=True,depth=float(norm(K-W)),consent=True)
    assert eligible(record,record,K,K) and not eligible(record,record,W,W)
    assert not eligible(record,record,K,W)
    for key in record:assert not eligible(record,{**record,key:None},K,K)
    assert not eligible(record,{**record,'owner':'alpha' if name=='beta' else 'beta'},K,K)
    H=A(t['plane']['center']);U,V,N=A(t['plane']['basis'])
    def net(center):
        d=K-W
        param=((center-W)@N)/(d@N)
        hit=W+param*d
        uv=[.5+(hit-center)@U/.30,.5+(hit-center)@V/.20]
        eq(hit,center+(uv[0]-.5)*.30*U+(uv[1]-.5)*.20*V)
        return dict(center=center,parameter=param,uv=uv,offset=N@(K-center),basis=[U,V,N])
    candidate=net(K);real=net(H)
    eq(candidate['uv'],[.5,.5]);eq(candidate['parameter'],1)
    assert real['parameter']<0 or min(real['uv'])<0 or max(real['uv'])>1
    print('Net',real['parameter'],real['uv'],real['offset'])
    # A change of source, owner, visibility, phase, receiver, depth or permission invalidates the read.
    for k in ['visible','registered','consent']:
        off={**record,k:False}
        assert not eligible(off,off,K,K)
    # Link the existing manual phone marker to a synthetic centered rendering only.
    m=mobile['rooms'][name];eye=A(room['points']['Eye']);marker=A(m['manual'][0]['glass'])
    phone=m['camera'][-1];probe=A(phone['C']);netDepth=norm(K-W)
    eq(eye+phone['eyeScreenT']*(marker-eye),A(phone['N'])-.059*Y)
    eq(W+netDepth*unit(K-W),K)
    face=A(t['plane']['corners'])
    assert t['index']==2 and t['opening']==1 and all(tick['station_arrival'] is None for tick in t['ticks'])
    glass=A(room['native'])
    kHit=E+(K-E)*((glass[0,2]-E[2])/(K[2]-E[2]))
    kUV=[(kHit-glass[0])@edge/(edge@edge) for edge in (glass[1]-glass[0],glass[3]-glass[0])]
    print('civic glass',name,kUV)
    assert kUV[1]>1
    # Signed direction through both horizontal seam limits, translated about W.
    for angle in [0,360,-360,359.999,-.001]:
        rad=radians(angle)
        d=sin(rad)*X+cos(rad)*Z
        eq(unit((W+3*d)-W),d)
    result['owners'][name]=dict(civicGlass=kUV,phase=phase,face=face,roomScale=room['scale'],sweep=sweep(room),
        previews=[pair(face,l,r) for l,r in [(0,0),(1,1),(-1,-1),(1,-1),(-1,1),(0,1)]],
        netReference=K,proposed=candidate,receiverComparison=real,absent=W,actualCatch=None,registeredRadius=radius)
    # Directed contacts from the actual Bar, subject and receiver kept constant.
    def attempt(token,own,contacts):
        if token!='trial' or own!=name or len(contacts)!=2:return None
        (i,a0,l),(j,a1,r0)=contacts
        if i==j or not 1.8<=a0<3<a1<=4.2 or max(abs(l),abs(r0))>limit:return None
        return pair(face,l,r0)
    good=[(7,2.4,1),(8,3.6,-1)]
    assert attempt('trial',name,good)['differential']==-1
    for bad in [[],good[:1],good[::-1],[good[0],(7,3.6,1)],[good[0],(8,3.6,6)]]:
        assert attempt('trial',name,bad) is None
    assert attempt('expired',name,good) is None and attempt('trial','foreign',good) is None
    eq(face,t['plane']['corners'])
    assert mobile['rooms'][name]['manual'][0]['glass']==mobile['rooms'][name]['manual'][1]['glass']
    for sign in [-1,1]:
        for j in range(361):
            d=radians(sign*j)
            for el in [0,radians(25)]:
                q=W+2*(cos(el)*(sin(d)*X+cos(d)*Z)+sin(el)*Y)
                ray(W,q)
try:ray(W,W)
except ValueError:pass
else:raise AssertionError
print('bearings',[(round(d['yaw'],3),round(d['trialFromW']['yaw'],3)) for d in result['bearings']])
print('card ends',[(round(d['trialFromW']['yaw'],2),round(d['trialFromW']['elevation'],2)) for d in result['cards'][:10]])
print('pair',[(d['left'],d['right'],d['centerOAG'].round(4)) for d in result['owners']['alpha']['previews']])
# Join all three standing registers by file and line, without overwriting historical standing.
import csv,re
from collections import Counter
result['index']={}
for fn in ['atlas-register.csv','assembly/assembly-register.csv','needle/crosswalk.csv']:
    with p.parent.joinpath(fn).open() as stream:
        reader=csv.DictReader(stream)
        rows=[]
        for row in reader:
            rows.append(dict(line=reader.line_num,office=row['office'],group=row.get('assembly group'),
                path=row.get('source_address') or row.get('address') or row.get('current native producer or consumer'),
                status=row.get('current disposition') or row.get('guard_or_open_binding') or row.get('bound_or_missing_operand'),
                link=row.get('same occurrence read and next binding')))
        result['index'][fn]=rows
assert [len(v) for v in result['index'].values()]==[18,26,158]
geo='docs/architecture/geometry/'
concepts=re.findall(r'^\d+\. \[.*?\]\(([^)]+\.md)\)',git(geo+'README.md'),re.M)
result['geometry']={}
for fn in dict.fromkeys(concepts+['impact-ledger.md']):
    lines0=git(geo+fn).splitlines()
    result['geometry'][fn]=[[j,line[:130]] for j,line in enumerate(lines0,1) if re.search(r'\bR\d\d\b',line)]
print('geometry sources',len(result['geometry']))
for course in mobile['courses']:
    owner=course['teacher']['holding']
    o=result['owners'][owner]
    assert o['phase']==course['teacher'] and result['owners'][course['student']['holding']]['phase']==course['student']
    o['assembly']=dict(road=course['road'],fromTable=course['fromTable'],toward=course['student'],
        cloth=course['cloth'],receiver=course['studentFrame'],ground=course['studentGround'],P=course['studentP'],
        aperture=ann['perch']['origin'],actualTransfer=course['pairedTransfer'],miss=course['clothTests']['P'])
    eq(course['road'][-1],course['studentFrame']['center'])
    assert course['pairedTransfer'] is None

# Mounted successor code, isolated from the older Card/room evidence.
patch='95c7776a4ccda2c14dafbd1f0d8c8e242ff6f5c0'
newjs=subprocess.check_output(['git','show',patch+':assets/js/at-rest-wall.js'],text=True)
trial="""
import assert from 'node:assert/strict'
const {w,input}=JSON.parse(process.argv[1])
let count=0
for(const sign of [-1,1])for(const tilt of [-25,0,25])for(let i=0;i<=360;i++){
 const theta=sign*i*Math.PI/180, el=tilt*Math.PI/180
 const r=roundabout(w,{aim:"polar",angle:String(i*sign),elevation:String(tilt),depth:"2"})
 const v=[2*Math.cos(el)*Math.sin(theta),2*Math.sin(el),-2*Math.cos(el)*Math.cos(theta)]
 assert.ok(norm(sub(r.back,add(w.screen,v)))<1e-9)
 assert.ok(Math.abs(r.out-Math.SQRT2*v[2])<1e-9 && Math.abs(r.up-v[1]+v[2])<1e-9)
 count++
}
for(const q of [{aim:"point",point:w.screen.join(" ")},{aim:"polar",angle:"1",depth:"0",elevation:"0"},
 {aim:"polar",angle:"1",depth:"2",elevation:"91"}])assert.throws(()=>roundabout(w,q))
const p=roundabout(w,input)
const m=mobile(w,input,p.target)
const danger={...w,cob:null}
const controls=[mobile(danger,input,p.target),mobile(w,input,add(p.target,[0,.01,0])),
 mobile(w,{...input,net:"99 99 99"},p.target),mobile(w,{...input,phone:"99 99 99"},p.target)]
assert.ok(controls.every(c=>c.verdict.startsWith("Refused")))
assert.ok(m.verdict.startsWith("Registered COB pin reference only"))
assert.throws(()=>roundabout(danger,input))
assert.throws(()=>roundabout({...w,screen:[3,2.4,-1]},input))
console.log(JSON.stringify({count,p,m,controls:controls.map(c=>c.verdict)}))
"""
result['successor']=patch
toe=prior('toes');pin=A(toe['local']['A']['pin'])
eq(B(pin),toe['local']['B']['pin']);eq(pin,toe['roads'][1]['arrows']['pinning'])
for name,row in result['owners'].items():
    r=chair['rooms'][name];s=r['scale'];base=A(r['points']['Seat'])
    basis=A([X,Y,Z] if name=='alpha' else [-Z,Y,X])
    def pos(q):return base+s*(q-pts['Seat'])@basis
    def xyz(q):return ' '.join(map(str,q))
    def spot(v):return xyz(pos(pin+v))
    eq(pin,row['assembly']['road'][-1])
    direction=data('twentieth/twentieth-c-relationings')['direction']
    ref=prior('seventh')['reliable']
    w=dict(faces={**faces,'reliable_four':faces['reliable']},screen=C,body=dict(seat=pts['Seat']),
        reciprocal=dict(origin=B(np.zeros(3)),axes=[B(v)-B(np.zeros(3)) for v in [X,Y,Z]]),
        crossing=dict(corners=faces['historical']),here=ref['here']['corners'],staging=ref['staging']['corners'],
        tamping=dict(square=plane['boundary'][:4],tamp=A(plane['boundary'][:4])+delta),
        poses=[dict(degrees=i*45,lower=faces['lower'+str(i)][::-1],upper=faces['upper'+str(i)]) for i in (-1,0,1)],
        rays=ann['monitor'],axes=dict(across=X,up=direction['up']['bearing'],out=direction['out']['bearing']),
        cob=dict(pin=pin,reference=row['face']))
    right=xyz(basis[0]);up=xyz(Y)
    trialroom=dict(aim='pin',mobile='catch',chair=xyz(r['chair']),normal=xyz(basis[2]),offset=xyz(base-r['chair']),
      x=right,y=up,right=right,up=up,six=str(s*6),unit='m',glass=spot(-.45*Z),width='.54',height='.32',
      phone=spot(-1.01*Z),phoneW='.07',phoneH='.14',phoneX=right,phoneY=up,optical=spot(-Z+.012*X),
      net=spot(-.10*Z),netW=str(.30*s),netH=str(.20*s),netX=right,netY=up,viewer=spot(-1.2*Z))
    comparison=json.loads(subprocess.check_output(
        ['node','--input-type=module','-e',newjs+trial,dump(dict(w=w,input=trialroom))],text=True))
    row['successorTrial']=dict(room=trialroom,archivalGeometryOnly=toe['roads'][1]['binding'],reading=comparison)
    print(name,comparison['count'],comparison['p']['offsets'],[(x['state'],x['t']) for x in comparison['m']['hits']])

p.with_suffix('.json').write_text(dump(result)+'\n')

# Three orthographic views and a separate, unitless oblique cut.
ink='#18334b';teal='#00786b';rust='#b34426';blue='#275cb2';gold='#9d6919';grey='#748292'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1660" height="2280"><rect width="1660" height="2280" fill="#faf9f4"/>']
def label(x,y,s,col=ink,size=16):
    svg.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans" font-size="{size}" fill="{col}">{s}</text>')
def line(qs,col=ink,w=2,dash='none'):
    path=' '.join('%.2f,%.2f'%xy(q) for q in qs)
    svg.append(f'<polyline points="{path}" stroke="{col}" stroke-width="{w}" stroke-dasharray="{dash}" fill="none"/>')
def pin(q,s,col=ink,x=7,y=-6):
    u,v=xy(q);svg.append(f'<circle cx="{u}" cy="{v}" r="4" fill="{col}"/>')
    if s:label(u+x,v+y,s,col,14)
def loop(qs,*args):line([*qs,qs[0]],*args)
label(34,47,'XXV   /   Centered Ray, ROUNDABOUT and the finite Net',ink,32)
label(35,80,'W   issuing Screen     C   reliable FOUR     E   neutral Eye     L   independent Light     K   civic COB reference     H   receiving FOUR     T   Table',ink,18)
for i,name in enumerate(['alpha','beta']):
    r=chair['rooms'][name];u=mobile['rooms'][name]
    y=102+413*i
    svg.append(f'<rect x="26" y="{y}" width="1608" height="40" fill="{ink}"/>')
    label(42,y+27,f'{name.upper()}    /    {r["scale"]} m per u    •    room yaw {r["yaw"]}°    •    own retained TURN 2    /    charts A and B invert    •    synthetic room', 'white',18)
    for j,title in enumerate(['Plan    +X →   +Z ↑','Elevation    +Z →   +Y ↑','Transverse    +X →   +Y ↑','Oblique    /    Quilling study']):
        label(43+403*j,y+74,title)
    xy=lambda q:(210+(q[0]-3)*38,y+230-(q[2]+1)*38)
    line([W+3*(sin(radians(j))*X+cos(radians(j))*Z) for j in range(361)],grey,1)
    for d in result['bearings']:
        ang=radians(d['yaw']);q=W+3*(sin(ang)*X+cos(ang)*Z)
        line([W,q],blue,1);pin(q,d['id'][-2:],blue,4,-4)
    H=A(result['owners'][name]['face']).mean(0)
    line([E,W,K],teal,3);line([W,T],rust,2)
    line([H-1.1*U,H+1.1*U],gold,4)
    for q,s,col,dx,dy in [(W,'W',ink,-23,15),(E,'E',ink,-17,13),(K,'K',teal,9,0),(T,'T',rust,6,7),(H,'H',gold,8,4)]:pin(q,s,col,dx,dy)
    label(42,y+383,'Eight source directions translated to W',blue,15)
    xy=lambda q:(653+(q[2]+1)*41,y+337-q[1]*36)
    line([[0,0,-5],[0,0,2]],grey)
    line([C,W],ink,4)
    line([E,W,K],teal,3)
    line([L,L+A(light['direction'])*2.4],rust)
    line([L,W],rust,1,'4 3')
    line([E,T],grey,1,'4 4')
    line([H-.10*Y,H+.10*Y],gold,5)
    line([K-.10*Y,K+.10*Y],teal,6)
    for q,s,col,dx,dy in [(W,'W',ink,9,14),(E,'E',ink,-18,16),(K,'K',teal,8,2),(L,'L',rust,-16,-7),(C,'C',ink,10,2),(T,'T',ink,-19,-5),(H,'H',gold,11,3)]:pin(q,s,col,dx,dy)
    label(445,y+383,'W → K   +56.17°     /     Light stays distinct',teal,15)
    xy=lambda q:(1011+(q[0]-3)*52,y+344-q[1]*52)
    loop(faces['projected'],teal,2)
    loop(faces['-1.01'],grey,2)
    loop(r['native'],rust,2)
    line([J-2*X,J+2*X],gold,2,'5 3')
    line([J-1.2*X,J+1.2*X],ink,4)
    for q,s,col,dx,dy in [(W,'W',teal,9,-9),(C,'C',ink,12,14),(J,'Bar',gold,70,-5),(J-.6*X,'L',ink,-5,17),(J+.6*X,'R',ink,-5,17)]:pin(q,s,col,dx,dy)
    pin(A(r['native']).mean(0),'Glass',rust,-56,16)
    label(846,y+383,'FOUR   /   stock grey   /   trial Glass rust',rust,15)
    xy=lambda q:(1421+181*(q[0]-.52*q[2]),y+216-181*(q[1]+.36*q[2]))
    for j,col in [(0,grey),(1,gold),(2,teal)]:
        t=result['tunnel'][j];o=t['center']
        ring=t['ring']-o;far=ring+.35*t['frame'][2]
        line(ring,col,2)
        if j==2:
            line(far,col,2)
            for h in range(0,32,4):line([ring[h],far[h]],col,1)
            line([t['near']-o,t['far']-o],rust,3)
    line([-.54*X,.54*X],ink,2)
    pin(.54*X,'radial',ink)
    label(1248,y+383,'0° grey    45° gold    90° teal    /    k = 0',teal,15)
label(38,954,'Mobile section    /    independent physical poses',ink,19)
for i,name in enumerate(['alpha','beta']):
    r=chair['rooms'][name];m=mobile['rooms'][name]
    cam=m['camera'][-1];base=A(r['points']['Seat']);n=Z if i==0 else X
    xy=lambda q:(65+i*420+340*((q-base)@n),1112-102*(q[1]-base[1]))
    N=A(cam['N']);mark=A(m['manual'][0]['glass'])
    line([r['glass'][0],r['glass'][3]],rust,4)
    line([N-.07*Y,N+.07*Y],teal,5)
    line([cam['C'],mark],blue,1,'4 3')
    line([r['points']['Eye'],mark],ink)
    pin(cam['C'],'NEAR',teal,-16,-14);pin(mark,'WIDER',rust)
    label(60+420*i,1131,name+'   •   prior aligned phone example',ink,14)
label(864,954,'One orbit    /    two orders',ink,19)
for i in range(9):
    x=889+i*83
    label(x,1002,str(i),grey,15);label(x,1037,str(i*45)+'°',teal,17);label(x,1071,str(360-i*45)+'°',blue,17)
label(863,1120,'The Post endpoints repeat. No Screen facet assigned by index.',ink,17)
label(36,1193,'Whole Atlas    /    native A plan and elevation from each origin',ink,28)
label(36,1224,'Same machine law in separate owner frames    •    gray EIGHT and SIX    /    blue Road    /    rust Cloth    /    teal Screen and receiver    /    gold Table',ink)
for i,name in enumerate(['alpha','beta']):
    d=result['owners'][name]['assembly']
    x0=44+817*i
    label(x0,1270,name.upper()+'    →    '+d['toward']['holding'].upper()+'      /      '+result['owners'][name]['phase']['authored_revision'][:8]+'   →   '+d['toward']['authored_revision'][:8],ink,21)
    for j in range(2):
        label(x0+395*j,1311,['Plan   +X, +Z','Elevation   +X, +Y'][j])
        xy=lambda q:(x0+395*j+41+(q[0]-.5)*38,1650-38*(q[1] if j else q[2]+6.5))
        def box(lo,hi):
            a,b=lo[0],hi[0];c,d0=(lo[1],hi[1]) if j else (lo[2],hi[2])
            loop([[a,c,c],[b,c,c],[b,d0,d0],[a,d0,d0]],grey,1)
        box(*ann['theatre'])
        box(*json.loads(git('docs/architecture/inspectioning/machine-atlas/source-world.json'))['six'])
        box([5.3,2.65,-1.15],[5.55,2.9,-.9])
        line([[3,0,-3],[3,6,-3]],ink,2,'4 3')
        line([J-2*X,J+2*X],grey)
        loop(faces['projected'],teal,1)
        loop(d['receiver']['corners'],teal,2,'6 3')
        loop(d['cloth'],rust,4)
        line(d['road'],blue,3)
        line([H,d['P']],rust,1,'3 4')
        line([d['ground'],d['P']],ink)
        line([E,W,K],teal,1)
        line([T,A(pts['Camera'])],gold)
        line([T-1.5*X,T+1.5*X],gold,3)
        for q,s,col,dx,dy in [(K,'K',teal,7,16),(d['aperture'],'9',ink,-15,-6),(T,'T',gold,7,17),(H,'H',teal,12,16),(d['P'],'P',ink,8,16),(pts['Camera'],'M' if j else '',gold,7,-7),(pts['Zero'],'0',grey,-14,-6),(W,'W',teal,4,-8),(d['cloth'][0],'F',rust,-16,13),(pts['Cup'],'U',rust,-21,0),([6,4.1,-1],'7',ink,7,-7)]:
            pin(q,s,col,dx,dy)
    label(x0,1698,'H → P     t +1.438766     /     reverse −.438766     /     Cloth outside',rust)
    label(x0,1730,'Origin Table → local Gallery and Road → H     •     receiving frame independently elected',ink,15)
label(40,1786,'P   sacrum     0   ZERO     U   reference Cup     F   folded Cloth     7   SEVENTH     9   NINTH     M   Camera above T     K   measured civic COB',ink,17)
label(40,1832,'Assembly keys     /     see the joint map for source, receiving office and witness',ink,20)
for i,s in enumerate(['01    Groundward → Seat → P → Eye','02    W → Glass → NEAR → Net','03    Axle → Bar → Wall → Table','04    Tunnel → CUBICAL → Archway','05    File → Needle → Cage → Collar','06    Cloth → H → independent P','07    Treadmill → Road → A04','08    K → NINTH → facet / Card']):
    label(40+403*(i%4),1871+34*(i//4),s,ink,16)
label(40,1952,'Both views are AT REST. The dotted H–P chord is a failed direct comparison. The short Table stroke marks its axis extent in projection only.',rust,16)
label(40,2010,'95c7776a    /    reliable center C → pin H    /    separate synthetic reference trial',ink,24)
for i,name in enumerate(['alpha','beta']):
    x0=48+i*810
    label(x0,2048,name+'    •    camera parameter along the optical line    /    screen behind',ink)
    def axis(t):return [x0+130+555*t,2130]
    xy=lambda q:tuple(q)
    line([axis(-.2),axis(1.02)],ink)
    for t,tag,dy,col in [(-.01,'phone −.01',-31,rust),(0,'optical 0',43,ink),(.55,'Glass +.55',-31,blue),(.90,'Net +.90',43,teal),(1,'H +1',-31,ink)]:
        u,v=axis(t)
        line([[u,v-20],[u,v+20]],col,3)
        label(u-32,v+dy,tag,col,15)
    label(x0,2212,'Viewer → phone   t .15833    •    UV (.5, .5)    /    registered point only',ink,15)
label(40,2256,'C = (3, .4, −1)    •    native 0° faces −Z     /     W = (3, 2.4, −1) remains the issuing comparison above.    No occupied catch or optical clearance.',teal,17)
p.with_suffix('.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
