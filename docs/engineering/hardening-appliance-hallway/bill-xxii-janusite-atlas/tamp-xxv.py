"""Python 3, NumPy, Node 24. Run this checkout's script from an empty output directory."""
from pathlib import Path
import json, re, tempfile, subprocess, posixpath, math
import numpy as np

native='08ccc453a4dcad892a05aa6bb2bcbe835fcdc76a'
bill='a08474caa70d76cadc2999e783ec50f64de38d82'
folder='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
ins='docs/architecture/inspectioning/one-working-machine/'
def raw(path,rev=native):
    return subprocess.check_output(['git','show',rev+':'+path],cwd=Path(__file__).resolve().parent)
def read(path):
    return json.loads(raw(path))
def old(name):
    return json.loads(raw(folder+name+'.json',bill))
def eq(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
A=np.array
norm=np.linalg.norm
X,Y,Z=np.eye(3)
reg=read('priv/grounding/nineteenth-registration.json')
arrival=read('priv/grounding/eighteenth/direct-arrival.json')
chart=read('priv/grounding/twentieth/lawful-relationings.json')['chart']
pockets=read('priv/grounding/twentieth/twentieth-c-relationings.json')['pockets']
wall=old('wall-xxv')
rooms=old('house-xxvi')['apertures']
S=A(arrival['eye'])
K=A(wall['seam']).mean(0)
ref=A(wall['edges'][0]['points'])
H=ref.mean(0)
eq(H,pockets[1]['center'])
eq(H,wall['turns'][0]['tail'])
eq(H,wall['turns'][1]['pin'])
eq(H,old('lock-xxv')['H'])
D=wall['turns'][0]['anchored']['seven']['four']
out=dict(native=native,atlas=bill,H=H,S=S,K=K,q=D['developed']-D['return'],faces={},planes={},gauge=[])
# Registered address direction, Guide sign and signed optical bearing.
dx=H-S
unit=dx/norm(dx)
eq(unit,A([11.,0,9])/math.sqrt(202))
eq(unit,pockets[1]['signedRay'])
theta=math.atan2(dx[0],dx[2])
def pitch(k):
    t=math.radians(9*k)
    c,s=math.cos(t),math.sin(t)
    return A([[1,0,0],[0,c,s],[0,-s,c]])
def yaw(t):
    c,s=math.cos(t),math.sin(t)
    return A([[c,0,-s],[0,1,0],[s,0,c]])
u=-A(pockets[1]['basis'][0])
U=u@yaw(theta)
eq(U,(ref[1]-ref[0])/4)
eq(U,[-20/101,0,-99/101])
eq(U[0],math.cos(2*theta))
alpha=math.degrees(2*theta)-90
eq(alpha,arrival['viewing']['distances'][1]['horizontalAngle'])
out['bearing']=dict(theta=math.degrees(theta),excess=alpha,U=U,example=arrival['viewing'],
                    neighbor= u@yaw(theta+math.radians(1)),wrongSign=u@yaw(-theta))
def move(p,k):
    return K+.4*k*X+(p-K)@pitch(k)
def pair(p,l,r):
    q=p.copy()
    for ids,k in [([0,3],l),([1,2],r)]:
        q[ids]=move(p[ids],k)
    return q
def stats(p):
    a,b,c,d=p
    u,v=b-a,d-a
    n=np.cross(u,v)
    return dict(widths=[norm(u),norm(c-d)],offPlane=abs((c-a)@n/norm(n)) if norm(n)>1e-10 else None,
                endError=norm(c-(b+v)),dot=u@v,edgeLengths=[norm(v),norm(c-b)])
B=A(chart['basis'])
def across(p):
    return (p-chart['native'])@B+chart['table']
def localtest(points):
    for key,r in rooms.items():
        for q in (points,across(points)):
            axes=A(r['basis'])
            p=r['G']+r['scale']*(q-[3,0,-3])@axes
            eq((p-r['G'])@axes.T/r['scale']+[3,0,-3],q)
    eq((across(points)-chart['table'])@B.T+chart['native'],points)
lower=K+A([[-2,-4,0],[2,-4,0],[2,0,0],[-2,0,0]])
localtest(A([S,H,K]))
oldcuts={r["L"]:r["ray"] for r in old("lock-xxv")["poses"] if r["ray"]}
for label,face in [('receiver',ref),('lower',lower)]:
    rows=[]
    for l in range(-5,6):
        for r in range(-5,6):
            q=pair(face,l,r)
            eq(pair(q,-l,-r),face)
            localtest(q)
            rec=stats(q)
            if label=="lower":
                rec["seamFirstPlane"]=stats(q[[3,2,1,0]])["offPlane"]
                if l-r!=10:
                    eq(rec["seamFirstPlane"],4*abs(math.sin(math.radians(9*(r-l)))))
            rec.update(L=l,R=r)
            eq(rec['endError'],8*abs(math.sin(math.radians(4.5*(r-l)))))
            if label=='lower':
                eq(rec['widths'][1],4+.4*(r-l))
            if l==r:
                eq(q.mean(0),move(face.mean(0),l))
                rec['shift']=norm(q.mean(0)-face.mean(0))
                if label=='receiver':
                    a,b,c,d=q
                    n=np.cross(b-a,d-a)
                    t=(a-S)@n/(dx@n)
                    eq(t,oldcuts[l]['t'])
                    rec['cut']=dict(t=t,reverse=1-t,missCenter=norm(S+t*dx-q.mean(0)))
            rows.append(rec)
    out['faces'][label]=rows
# Translate the entire square and a separate 2 x 2 x 2 comparison cage.
# The cage is an explicitly synthetic control on translation, never an installed Slate.
for p in reg['planes']:
    v=A(p['v'])
    basis=A([p['u'],v,p['normal']])
    eq(basis@basis.T,np.eye(3))
    face=A(p['boundary'][:4],float)
    center=A(p['center'])
    eq(face.mean(0),center)
    eq(norm(v),1)
    cage=center+A([[i,j,k] for i in (-1,1) for j in (-1,1) for k in (-1,1)])@basis
    signed={}
    for name,r in rooms.items():
        signed[name]=dict(A=v@r['basis']*r['scale'],B=v@B@r['basis']*r['scale'])
    rows=[]
    for sign in [1,-1]:
        step=sign*v
        for l,r in [(0,0),(-1,-1),(1,1),(-1,1),(0,1),(3,3),(-5,5)]:
            moved=pair(face+step,l,r)
            alternate=pair(face,l,r)+step
            eq(pair(moved,-l,-r)-step,face)
            eq(pair(alternate-step,-l,-r),face)
            wrong=pair(moved-step,-l,-r)
            error=norm(wrong-face,axis=1)
            eq(error,[2*abs(math.sin(math.radians(k*4.5))) for k in [l,r,r,l]])
            localtest(moved)
            eq(move(move(cage+step,l),-l)-step,cage)
            rows.append(dict(sign=sign,L=l,R=r,orderError=error,
                displaced=stats(moved),wrongReversal=stats(wrong),
                wrongOrigin=norm((K-H)@(np.eye(3)-pitch(l)))))
    out['planes'][p['id']]=dict(v=v,chartB=v@B,ownerMetres=signed,cases=rows)
a,b=map(lambda p:A(p['v']),reg['planes'])
out['wrongPlane']=norm(a-b)
bow=reg['bow']
out['bowRise']=norm(A(bow['points'][len(bow['points'])//2])-(A(bow['from'])+bow['toward'])/2)

# Run the native JS gauge itself, with only its pinned import tree.
with tempfile.TemporaryDirectory() as tmp:
    def copy(name):
        path=Path(tmp)/name
        if path.exists(): return
        assert not name.startswith(('/','..'))
        body=raw(name)
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_bytes(body)
        if name.endswith('.json'): return
        for imp in re.findall(r"""(?:from\s+|import\s*)["'](\.[^"']+)["']""",body.decode()):
            copy(posixpath.normpath(posixpath.join(posixpath.dirname(name),imp)))
    src=ins+'fountain-geometry.mjs'
    copy(src)
    driver="""import {fountainGaugeGeometry as f} from './%s'
    console.log(JSON.stringify([0,45,90].map(p=>Array.from({length:25},(_,j)=>{
      const g=f(p,j)
      return [g.center,g.station.reference,g.station.readings.map(r=>r.toward),g.mount]
    }))))"""%src
    data=json.loads(subprocess.check_output(['node','--input-type=module'],input=driver,cwd=tmp,text=True))
coil=A(read(ins+'operating-witness.json')['assembly']['coil'])
G=A([3,0,-3])
for angle,series in zip([0,45,90],data):
    for j,(origin,x,readings,mount) in enumerate(series):
        assert mount is None
        a=A(x)-origin
        delta=coil[96-j]-G
        undo=a@pitch(-angle/9)
        eq(undo[[0,2]],delta[[0,2]])
        eq(undo[1],0)
        eq(delta[1],-1+j/96)
        eq(a@pitch(-angle/9)@pitch(angle/9),a)
        eq(coil[96-j]-coil[96]-(undo-1.5*X),j/96*Y)
        localtest(A([x,coil[96-j]]))
        out['gauge'].append(dict(pivot=angle,j=j,placed=96-j,center=origin,point=x,
            unpivoted=undo,coilLocal=delta,rawDelta=coil[96-j]-x,
            residualAfterStart=delta-(a-Y),wrongOrderPlan=norm((undo-coil[j]+G)[[0,2]]),
            radii=norm(A(readings)-origin,axis=1)))
out['chords']=[norm(coil[72]-coil[96]),norm(A(data[0][-1][1])-data[0][0][1])]
later='52e350d7b2f3f688ab7e854099f8d72dfdf6d610'
records=json.loads(raw(folder+'lock-xxvi-sources.json',later))
out['xxvi']=later
out['files']={}
for key in rooms:
    r=records[key]
    eq(r['walls'][1]['lower'],lower)
    eq(r['receiver'],ref)
    eq(r['pin']['point_of_purchasing'],H)
    eq(r['pin']['acquired_pinning'],H)
    assert r['pin']['qualified_same_occasion_meeting'] is None
    path=A(r['road']['path'])
    lengths=np.r_[0,np.cumsum(norm(np.diff(path,axis=0),axis=1))]
    chord=norm(path[-1]-path[0])
    eq(lengths[-1]-chord,out['q'])
    for row in r['gaugeCases']:
        tip=[np.interp(chord+row['q'],lengths,c) for c in path.T]
        eq(tip,row['tip'])
        assert bool(norm(tip-H)<1e-9)==(row['index']==5)
    for row in r['curves']:
        origin=path[0] if row['lock']=='from' else H
        eq(row['held'],origin if row['side']=='A' else across(origin))
        q=origin+(path-origin)@pitch(row['i'])
        eq(row['points'],q if row['side']=='A' else across(q))
    for row in r['pairs']:
        q=pair(ref,row['l'],row['r'])
        eq(row['corners'],q if row['side']=='A' else across(q))
    out['files'][key]=dict(file=r['file'],identity=r['identity'],purchase=r['pin']['signed_purchase'],
                           partialShortfalls=[norm(H-row['tip']) for row in r['gaugeCases'][:6]])
assert records['alpha']['identity']['revision']!=records['beta']['identity']['revision']
assert records['alpha']['identity']['road']==records['beta']['identity']['road']
out['rays']={}
plane=reg['planes'][1]
for source in ('eye','light'):
    ray=records['alpha'][source]
    origin,way=A(ray['origin']),A(ray['direction'])
    n=A(plane['normal'])
    rows=[]
    for travel in [0,1,0]:
        p,q,_,s=A(plane['boundary'][:4])+travel*b
        t=(p-origin)@n/(way@n)
        cut=origin+t*way
        eq(cut,ray['hit']['point'])
        uv=A([(cut-p)@w/(w@w) for w in (q-p,s-p)])
        eq(uv,A(ray['hit']['uv'])-[0,travel/4])
        localtest(A([cut,p,q,s]))
        rows.append(dict(travel=travel,t=t,point=cut,uv=uv,inside=bool(np.all((uv>0)&(uv<1)))))
    out['rays'][source]=rows
out['edgeTravel']=4*(out['rays']['light'][0]['uv'][1]-1)
out['cutDistance']=norm(out['rays']['light'][0]['point']-out['rays']['eye'][0]['point'])
assert 0<out['edgeTravel']<1 and out['cutDistance']>0
Path('tamp-xxv.json').write_text(json.dumps(out,default=lambda x:x.tolist(),indent=2,ensure_ascii=False)+'\n')

ink,teal,red,muted='#173348','#006d64','#ad4124','#4b6171'
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 790" width="960" height="790"><title>One square moves past two fixed ray cuts</title><rect width="960" height="790" fill="#fbfaf6"/><g font-family="DejaVu Sans,sans-serif">']
def label(x,y,s,size=17,c=ink,weight=400):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" fill="{c}">{s}</text>')
def line(x,y,x2,y2,c,w=2):
    svg.append(f'<path d="M{x} {y} L{x2} {y2}" stroke="{c}" stroke-width="{w}"/>')
def dot(x,y,c):
    svg.append(f'<circle cx="{x}" cy="{y}" r="6" fill="{c}"/>')
label(45,39,'XXV    /    CLOSURE TOWARD HERE      •      CR-128      •      20 DEC 2026',16,teal,700)
label(45,88,'One square moves past two fixed ray cuts',33,ink,700)
label(45,125,'Constitutional HERE   /   U right, V up   /   one EX-TENT per grid interval',18,muted)
for i in range(6):
    line(74,168+i*70,354,168+i*70,'#d3dcda',1)
for i in range(5):
    line(74+i*70,168,74+i*70,518,'#d3dcda',1)
for y,c,pattern in [(238,ink,'none'),(168,teal,'9 6')]:
    svg.append(f'<rect x="74" y="{y}" width="280" height="280" stroke="{c}" stroke-width="3" stroke-dasharray="{pattern}" fill="none"/>')
for key,c in [('eye',ink),('light',red)]:
    u,v=out['rays'][key][0]['uv']
    x,y=74+280*u,518-280*v
    dot(x,y,c)
    label(x+15,y+6,key.title(),16,c,700)
line(45,238,45,168,teal,3)
line(38,178,45,168,teal,3)
line(52,178,45,168,teal,3)
label(416,188,'Solid    /    original FOUR',20,ink,700)
label(416,224,'Dashed    /    one V from Square',20,teal,700)
label(416,281,'Vertical fraction',18,ink,700)
label(416,319,'Eye            .441525   →   .191525',19)
label(416,356,'Light       1.217425   →   .967425',19,red)
label(416,409,'The Light cut enters the outline.',18)
label(416,440,'Its distance from the Eye cut stays',18)
label(416,478,f'{out["cutDistance"]:.6f} EX-TENTS.',23,ink,700)
line(45,555,915,555,'#acbdbf')
label(45,599,'A04 SIX   /   height left after aligning the start',23,ink,700)
for j in range(25):
    x=65+j*19
    y=733-340*out['gauge'][j]['residualAfterStart'][1]
    line(x,734,x,y,teal,3)
    if j%12==0:
        dot(x,y,teal)
        label(x-6,764,str(j),16)
label(566,651,'Address 0 → 24',18)
label(566,685,'Placed coil 96 → 72',18)
label(566,724,'Residual 0 → +.25 Y',20,teal,700)
label(566,756,'Zero pivot   •   plan agrees',16,muted)
Path('tamp-xxv.svg').write_text(''.join(svg)+'</g></svg>\n')
