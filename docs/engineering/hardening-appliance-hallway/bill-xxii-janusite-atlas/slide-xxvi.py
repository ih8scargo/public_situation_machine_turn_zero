"""Run from the repository root with Python and NumPy. Rebuild signed data and plate."""
from pathlib import Path
from subprocess import check_output
import json
import numpy as np

path=Path(__file__).resolve().relative_to(Path.cwd()).with_suffix('')
native='308797dcc710d8fc67f826a3ec72331436018f93'
baseline='4574b6660dfe6e27c1b7964e8e7426dade90f5f4'
bill='3303d50aab0f3bd8636a28562ddf6b92edf4d912'
A=lambda a: np.asarray(a,float)
norm=np.linalg.norm
def eq(a,b):
    np.testing.assert_allclose(a,b,rtol=0,atol=1e-9)
def show(rev,file):
    return check_output(['git','show',rev+':'+str(file)])
def old(k):
    return json.loads(show(bill,path.parent/(k+'-xxvi.json')))
files={}
def source(file):
    data=show(native,file)
    assert data==show(baseline,file)
    files[file]=check_output(['git','rev-parse',native+':'+file],text=True).strip()
    return json.loads(data)

ins='docs/architecture/inspectioning/one-working-machine/'
e='priv/grounding/eighteenth/'
t='priv/grounding/twentieth/'
civic=source(e+'civic-registration.json')
survey=source(e+'responsive-registration.json')
ct=source(t+'twentieth-c-relationings.json')
law=source(t+'lawful-relationings.json')
config=source(e+'configurationings.json')
stock=source('docs/architecture/inspectioning/machine-atlas/source-world.json')['stock']
parts={p['id']:p['paths'] for p in source(ins+'composition.json')['things']}
gauge=source(ins+'fourteenth-gauge-office.json')['returnSection']
ring,seal=old('ring'),old('seal')
S,W,P,G,F=[A(ring[k]) for k in 'SWPGF']
eq(S,civic['registration']['eye'])
x,y,z=np.eye(3)
B=A(law['chart']['basis'])
def across(q):
    return (A(q)-W)@B+law['chart']['table']
faces={'square':A(parts['square'][0][:4])}
def hit(a,b,f):
    p,q,_,r=A(f)
    u,v=q-p,r-p
    n=np.cross(u,v)
    n/=norm(n)
    d=b-a
    signed=n@d
    if abs(signed)<=1e-9:
        return dict(parallel=True,offset=n@(a-p))
    t=n@(p-a)/signed
    point=a+t*d
    uv=A([(point-p)@axis/(axis@axis) for axis in (u,v)])
    eq(point,p+uv[0]*u+uv[1]*v)
    margin=(.5-abs(uv-.5))*[norm(u),norm(v)]
    inside=bool(np.all((uv>1e-9)&(uv<1-1e-9)))
    return dict(t=t,point=point,signed=signed,uv=uv,margin=margin,inside=inside,
                segment=bool(inside and 0<=t<=1))
def both(a,b,f):
    h,k=hit(a,b,f),hit(b,a,f)
    if 't' in h:
        eq(h['point'],k['point'])
        eq(h['t']+k['t'],1)
        eq(h['signed'],-k['signed'])
    return dict(out=h,back=k)

ci='docs/architecture/constitutional-invariants/'
inventory={r['id']:r for r in source(ci+'complete-inventory.json')['records']}
ref=source(ci+'expectations.json')
op=source(ins+'operating-witness.json')
world=source('docs/architecture/inspectioning/machine-atlas/source-world.json')
near=old('near')
eq(W,ct['seam']['halfSections'][0]['path'][0])
eq(P,ct['here']['sacral'])
eq(G,ref['circle']['groundwardComparison'])
eq(G,op['datum']['axleFoot'])
eq(W,law['chart']['native'])
def square(o,u,v,h=2):
    return A([o+h*(i*u+j*v) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]])
ground=A(law['squares'][0]['boundary'][:4])
eq(ground,square(G,x,-z))
here=square(W-2*z,x,-z)
monitor=square(W-2*y,x,-y)
for key,f in [('HERE',here),('FOUR',monitor)]:eq(f,ring['faces'][key])
normal=A(civic['registration']['monitor']['normal'])
K=P+normal*((W-P)@normal)
eq(K,ring['seam'])
radius=norm(here[1]-here[0])/2
drop=K-W
up=K-monitor.mean(0)
eq(drop,-1.3*y)
eq(up,.7*y)
lower=square(K-radius*y,x,y)
eq(lower,ring['faces']['lower'])
R=A([x,z,-y])
fold=(lower-K)@R+K
eq((fold-K)@R.T+K,lower)
eq(fold[[3,2,1,0]],here+drop)
# The center shift differs from the seam translation by one half-span.
eq(up-drop,2*y)
eq((monitor+up).mean(0),K)
eq((monitor+drop).mean(0),lower.mean(0))
eq(fold.mean(0)-G,1.1*y)
M=A(world['six']).mean(0)-3*y
centers={}
for name,r,o in [('landing',ref['circle']['radius'],G),('specimen',ref['circle']['nativeRadius'],G),('worldSix',3,M)]:
    centers[name]=dict(center=o,radius=r,planDelta=o-G,
        margins=[r-norm(q-o) for q in ground],centeredMargin=r-norm(ground[0]-G))
H,N=[inventory['constitutional:'+k] for k in ['HERE','NEXT']]
h,n=A(H['anchor']),A(N['anchor'])
u,v,w=A(H['basis'])
eq(n-h,y+z)
eq(N['basis'],[u,w,-v])
eq(h,(W+P)/2)
# Common X line. Intersection does not close or mate the two boundaries.
joint=h+v*((n-h)@v)
eq(joint,n+w*((h-n)@w))
eq(joint,W+v*((joint-W)@v))
passage={'origin':square(h,u,v),'next':square(n,u,w)}
edge=square(joint,x,v)[:2]+2*v
for q in edge:
    for f in passage.values():
        assert min(hit(q-np.cross(f[1]-f[0],f[3]-f[0]),q,f)['margin'])>=-1e-9
X=W+(P-W)*(-W[1]/(P-W)[1])
eq(X,seal['points']['X'])
opening=A(ring['roof']['opening'])
faces.update(passage,ground=ground,here=here,fold=fold,monitor=monitor,
             seamDrop=monitor+drop,centerTrial=monitor+up,glass=A(ct['paths']['c-pane-near'][0][:4]))
for b in ct['bellows']:faces['bell'+str(b['angle'])]=A(b['opening'][:4])
rays={'pitton':[W,P],'fromBelow':[X,W],'eye':[S,opening],'regard':[S,W],
      'normal':[S,A(ring['foot'])],'zeroeth':[h,n],'probe':[S,A(near['probe'])]}
for row in near['rows'][1:3]:rays[row['id']]=[S,A(row['center'])]
for k in ['c-slate','c-pane-far','Cross','monitor','monitorExit','c-monitor']:
    faces['fixed-'+k]=A(near['faces'][k])
cuts={k:{s:both(a,b,f) for s,f in faces.items()} for k,(a,b) in rays.items()}
eq(cuts['pitton']['ground']['out']['margin'][1],-1/65)
eq(cuts['fromBelow']['fold']['out']['point'],P)
for tag in ['seamDrop','centerTrial','monitor']:
    assert not cuts['eye'][tag]['out']['inside']
assert [cuts['regard']['bell'+str(i)]['out']['segment'] for i in (0,12,24,36)]==[True,True,False,False]
assert not any(cuts['ROOMING/0'+i]['glass']['out']['segment'] for i in '23')
assert cuts['probe']['glass']['out']['segment']
# Each view uses its own owner-local rigid frame with a single positive unit scale.
owners={}
for name,room in ring['rooms'].items():
    m,s=A(room['basis']),room['scale']
    for side in 'AB':
        def place(q):
            return room['G']+((q if side=='A' else across(q))-G)@m*s
        def restore(q):
            p=G+(q-room['G'])@m.T/s
            return p if side=='A' else (p-law['chart']['table'])@B.T+W
        record={}
        for k,f in faces.items():
            local=place(f)
            eq(restore(local),f)
            for key,(a,b) in rays.items():
                test=both(place(a),place(b),local)['out']
                orig=cuts[key][k]['out']
                if 't' in orig:
                    eq(test['t'],orig['t'])
                    eq(test['margin'],s*orig['margin'])
                else:assert test['parallel']
        for tag,d in [('drop',drop),('centerTrial',up),('groundToHere',here.mean(0)-G),('zeroeth',n-h)]:
            delta=place(W+d)-place(W)
            eq(restore(place(W+d)-delta),W)
            record[tag]=dict(out=delta,back=-delta)
        owners[name+side]=dict(vectors=record,eye=place(S),fromBelow=place(X),fold=place(fold),circle=place(K))
coil=A(op['assembly']['coil'])
pitch=coil[0]-coil[96]
eq(pitch,y)
stations=[]
for i in range(17):
    j=96-12*(i%8)
    q=coil[j]+(i//8)*pitch
    eq(q,G+1.5*(x*np.cos(i*np.pi/4)-z*np.sin(i*np.pi/4))+(i/8-1)*y)
    stations.append(q)
pads=op['assembly']['footings']
assembly=op['assembly']
eq(coil[:49]-coil[96:],np.tile(y,(49,1)))
eq(np.linalg.norm((coil-G)[:,[0,2]],axis=1),np.full(145,1.5))
frames=assembly['frames']
eq(A(frames[0]['origin'])-op['datum']['contact'],1.5*x+z)
eq(A(op['datum']['contact'])-P,.085*z)
steps=[]
for i,t in enumerate(assembly['transitions']):
    start,end=frames[i:i+2]
    a,b=A(start['origin']),A(end['origin'])
    d=b-a
    eq(d,y+A(start['out']))
    eq(d,t['displacement'])
    eq(-d,t['inverse']['translation'])
    rot=A(start['basis']).T@A(end['basis'])
    eq(rot,[z,y,-x])
    for k in ['face','groundFace']:
        f,g=A(start[k]),A(end[k])
        eq((f-a)@rot+b,g)
        eq((g-b)@rot.T+a,f)
        assert not np.allclose(f+d,g)
    lo,hi=t['interval']
    eq(assembly['ribbon'][lo]['point'],a)
    eq(assembly['ribbon'][hi]['point'],b)
    gaps=[]
    for j in t['footingStations']:
        pad=next(p for p in pads if p['station']==j)
        sample=assembly['ribbon'][j]
        gap=A(sample['point'])-pad['contact']
        eq(gap,y*gap[1])
        eq(pad['contact'][1],min(p[1] for p in sample['vertices']))
        gaps.append(gap[1])
    steps.append(dict(start=a,end=b,displacement=d,inverse=-d,rotation=rot,
                      inverseRotation=rot.T,padDrops=gaps,interval=[lo,hi]))
eq(steps[0]['displacement'],n-h)
assert not np.allclose(steps[1]['displacement'],n-h)
pairs=[]
for a,b in [pads[:2],pads[2:]]:
    p,q=A(a['contact']),A(b['contact'])
    for pad in (a,b):
        f=A(pad['platform'][:4])
        eq(f.mean(0),pad['contact'])
        eq(norm(f[1]-f[0]),.25)
    pairs.append(dict(stations=[a['station'],b['station']],delta=q-p,inverse=p-q,
                      forward=both(p,q,b['platform'][:4]),returning=both(q,p,a['platform'][:4])))
perch=source('docs/architecture/inspectioning/machine-atlas/third/perch-plates/measurements.json')['perchTrial']
hi=A(world['eight'][1])
eq(opening,[(world['eight'][0][0]+hi[0])/2,hi[1]-abs(perch['ray']['delta'][2]),hi[2]])
eq(cuts['fromBelow']['next']['out']['point'],joint)
eq(cuts['fromBelow']['fold']['out']['t'],11/24)
eq(cuts['fromBelow']['origin']['out']['offset'],0)
eq(cuts['fromBelow']['here']['out']['margin'][1],0)
eq(cuts['pitton']['ground']['out']['t'],24/13)
eq((joint-h)@v,norm(n-h)*((y+z)/np.sqrt(2)@v))
eq(ground+(M-G),square(M,x,-z))
def stock_interval(a,b,key):
    lo,hi=A(stock[key]['bounds'])
    t0,t1=0.,1.
    for l,r,o,d in zip(lo,hi,a,b-a):
        if abs(d)<1e-12:
            if not l<=o<=r:return None
        else:
            i,j=sorted([(l-o)/d,(r-o)/d])
            t0,t1=max(i,t0),min(j,t1)
    return [t0,t1] if t0<t1 else None
material={}
for name in ['fromBelow','eye','regard']:
    a,b=rays[name]
    material[name]={}
    for key in ['cb:seat','cb:seat-back','cb:square-axle','cb:monitor','cb:glass']:
        span=stock_interval(a,b,key)
        back=stock_interval(b,a,key)
        if span is None:assert back is None
        else:eq(back,1-A(span[::-1]))
        material[name][key]=dict(out=span,back=back)
eq(material['fromBelow']['cb:seat']['out'],[1.04/2.4,11/24])
print('stock',[(k,s,j['out']) for k,t in material.items() for s,j in t.items() if j['out']])
# AnchoredProjectioning.tongue/2, reliable SIX in the current seated comparison.
nativePath=[]
for section in ct['seam']['halfSections']:
    for q in section['path']:
        if not nativePath or q!=nativePath[-1]:nativePath.append(q)
nativePath=A(nativePath)
seat=A(ct['here']['seat'])
def basis(d):
    return A([x,np.cross(d,x)/norm(d),d/norm(d)])
a=nativePath[-1]-W
b=seat-W
ratio=norm(b)/norm(a)
mapped=W+(nativePath-W)@basis(a).T@basis(b)*ratio
eq(mapped[-1],seat)
eq((mapped-W)@basis(b).T@basis(a)/ratio+W,nativePath)
print('SIX',ratio,norm(np.diff(mapped,axis=0),axis=1).sum())
result=dict(reliableSix=mapped,ratio=ratio,steps=steps,stockIntervals=material,native=native,bill=bill,files=files,groundCircles=centers,monitorCircle=dict(center=K,radius=radius),
    faces=faces,rays=rays,cuts=cuts,owners=owners,intersection=edge,fold=R,pitch=pitch,
    stations=stations,padPairs=pairs,physicalSlide=None,cubicalMount=None)
path.with_suffix('.json').write_text(json.dumps(result,default=lambda q:q.tolist(),indent=2,allow_nan=False)+'\n')
print('joint',joint,'offsets',(joint-h)@v,(joint-n)@w,'from W',joint-W)
print('owners',[(k,d['vectors']['centerTrial']['out']) for k,d in owners.items()])
for k in ['monitor','seamDrop','centerTrial']:print(k,cuts['eye'][k]['out']['margin'])
print(centers)
from html import escape
ink,teal,red,ochre,blue,gray,white='#112e41','#007261','#bf3627','#905419','#3655a4','#6a7b82','#fcfbf4'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="840" height="5420" viewBox="0 0 420 2710">',
     '<title>Square OVER Circle • Signed sections • Bill XXVI</title>',
     '<rect width="420" height="2710" fill="'+white+'"/>']
def text(i,j,s,c=ink,size=15,bold=False):
    svg.append(f'<text x="{i}" y="{j}" fill="{c}" font-family="DejaVu Sans" font-size="{size}" font-weight="{700 if bold else 400}">{escape(s)}</text>')
def line(pts,c,w=1.4,dash='',fill='none'):
    points=' '.join(f'{i:.3f},{j:.3f}' for i,j in pts)
    svg.append(f'<polyline points="{points}" fill="{fill}" stroke="{c}" stroke-linejoin="round" stroke-width="{w}" stroke-dasharray="{dash or "none"}"/>')
def dot(q,c,r=3):
    svg.append(f'<circle cx="{q[0]}" cy="{q[1]}" r="{r}" fill="{c}" stroke="{white}" stroke-width=".8"/>')
def view(i,j,k,ref,u,v):
    return lambda q:A([i,j])+k*(A(q)-ref)@A([u,-v]).T
def loop(q):
    return np.vstack([q,q[0]])
def title(j,s):
    line([[16,j-27],[404,j-27]],'#b2c4c5')
    text(16,j,s,ink,18,True)
def label(p,q,i,j,s,c):
    a=p(q)
    dot(a,c)
    line([a,[i if i>a[0] else i+len(s)*7,j-4]],c,.9)
    text(i,j,s,c,13,True)
def circle(o,r,u,v):
    return A([o+r*(u*np.cos(t)+v*np.sin(t)) for t in np.linspace(0,2*np.pi,129)])
def stockbox(p,key):
    a,b=A(stock[key]['bounds'])
    for i in range(3):
        for j in [0,1]:
            for k in [0,1]:
                q=a.copy()
                q[(i+1)%3]=[a,b][j][(i+1)%3]
                q[(i+2)%3]=[a,b][k][(i+2)%3]
                t=q.copy()
                t[i]=b[i]
                line(p([q,t]),ink,.8)
def machine(p):
    for face,c in [(ground,ink),(here,gray),(fold,ochre),(monitor,gray)]:
        line(p(loop(face)),c,1.3)
    for key in ['cb:seat','cb:seat-back','cb:square-axle']:
        stockbox(p,key)
    for q in ring['cells']:line(p(loop(q)),ochre,.8)
    line(p(seal['seam']['layering']['common']),red,4)
    line(p(ring['tube']),teal,2)
    for key in ['xtTowardYt','ytTowardYt']:
        course=seal['tests'][key]['course']
        line(p([course['start'],course['end']]),blue,1.5,'5 4')
    for bell in ct['bellows']:line(p(bell['section']),blue,1)
    line(p(coil),blue,1)
    line(p(mapped),ochre,2,'2 2')
    line(p([S,opening]),blue,1.5)
    line(p([X,W]),red,2)
    for point in [P,W,X]:dot(p(point),red)
    dot(p(ct['tongue']['cup']['centers']['rear']),teal,4)
text(16,32,'BILL XXVI    /    XXXVI    /    CR–125',teal,15,True)
text(16,70,'Square OVER Circle',ink,28,True)
text(16,98,'The return reaches W. NEXT lies beyond.',ink,16)
U=(x-.58*z)/norm(x-.58*z)
V=.44*(.58*x+z)/norm(.58*x+z)+np.sqrt(1-.44**2)*y
p=view(210,344,36,[3.6,3,-2],U,V)
machine(p)
label(p,X,29,517,'X',red)
label(p,opening,250,137,'NINTH opening',blue)
label(p,W,21,307,'W',red)
label(p,ct['tongue']['cup']['centers']['rear'],311,461,'Cup',teal)
text(16,570,'Red   UP from X     /     blue   seated Eye',ink)
text(16,594,'Teal   Macaroni Tube     /     gold   Gallery')
title(651,'01   Plan and UP FROM DOWN UNDER')
for i,axis in [(109,z),(311,-z)]:
    p=view(i,779,22,G,x,axis)
    for o,r,c in [(G,4,teal),(M,3,gray),(G,1.5,blue)]:
        line(p(circle(o,r,x,z)),c,1.3,'4 3' if c==gray else '')
    line(p(loop(ground)),ink,2)
    line(p([X,W]),red,2)
    for q in [G,M]:dot(p(q),ink)
    dot(p(X),red)
    text(i-40,678,'+X   +Z' if i==109 else '+X   −Z',ink,14,True)
text(16,899,'FOUR and landing share G. Radius 4 in teal.')
text(16,923,'Blue specimen 1.5    /    gray World SIX disk')
text(16,947,'No plan shift between Ground and landing.')
title(1009,'02   Section through P    /    +Z, +Y')
p=view(198,1217,61,[3,1.47,-3],z,y)
for f,c in [(ground,ink),(here,gray),(fold,ochre),*[(f,blue) for f in passage.values()]]:
    line(p(loop(f)),c,1.7)
for key in ['cb:seat','cb:seat-back','cb:square-axle','cb:monitor']:
    stockbox(p,key)
line(p([X,W]),red,2)
line(p([W,joint]),red,1,'2 2')
for q,i,j,s in [(X,46,1346,'X'),(P,215,1291,'P'),(W,361,1190,'W'),(joint,249,1101,'Joint')]:
    label(p,q,i,j,s,red)
text(75,1142,'Reliable HERE',gray,13)
text(68,1228,'Folded THERE',ochre,13)
text(16,1380,'X misses Groundward FOUR by 1/65.')
text(16,1404,'Seat stock  .433333 → .458333   /   exit P')
text(16,1428,'W to joint  +.053592 Y   +.089663 Z',red)
title(1492,'03   Monitor    /    same Eye, same Ray')
for i,(tag,cap) in enumerate([('monitor','Fixed'),('seamDrop','Seam'),('centerTrial','Center')]):
    p=view(76+i*134,1628,26,[3,.6,-1],x,y)
    line(p(circle(K,2,x,y)),teal,2)
    line(p(loop(faces[tag])),ink,1.7)
    dot(p(K),teal)
    dot(p(cuts['eye'][tag]['out']['point']),red,4)
    text(44+i*134,1524,cap,ink,14,True)
    text(43+i*134,1751,['0','−1.3 Y','+.7 Y'][i],ink,14,True)
    text(33+i*134,1777,'−%.6f'%abs(cuts['eye'][tag]['out']['margin'][1]),red,14)
text(16,1819,'Red   vertical margins at the NINTH Ray cut')
text(16,1844,'Teal   Head–Tail Circle held at K, radius 2')
title(1908,'04   Elevation    /    +Z, +Y')
p=view(192,2096,33,[3,3.25,-2],z,y)
machine(p)
text(16,2311,'Dashed   Medium and Little Bump courses')
text(16,2335,'Bellows misses remain at 24° and 36°.')
title(2399,'05   Prepared coil    /    +X, +Y')
p=view(205,2500,80,G,x,y)
line(p(stations),blue,1)
for i,q in enumerate(stations):
    dot(p(q),teal if i%8==0 else blue,4)
    if i%8==0:text(338,p(q)[1]+5,str(i),ink,14,True)
text(16,2620,'Eight steps per turn    /    rise 1 per turn')
text(16,2644,'THREE + SIX gives NINE by office.')
text(16,2668,'Cubical mounting and physical slide open.')
text(16,2696,'AT REST YELLOW     /     PRETEND',teal,15,True)
svg.append('</svg>')
path.with_suffix('.svg').write_text('\n'.join(svg)+'\n')
