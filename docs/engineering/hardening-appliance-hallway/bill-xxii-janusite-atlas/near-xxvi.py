"""Run from the repository root with Python and NumPy. Rebuild signed data and plate."""
from pathlib import Path
from subprocess import check_output
import json
import numpy as np

path=Path(__file__).resolve().relative_to(Path.cwd()).with_suffix('')
native='4574b6660dfe6e27c1b7964e8e7426dade90f5f4'
baseline='f9f1c9147e1bd4757aa29c34755435c13409bbd2'
bill='0fc288dda03597fa5620a8a2cf914ffbfad9b264'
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
for key in ['c-slate','c-pane-near','c-pane-far','c-monitor']:
    faces[key]=A(ct['paths'][key][0][:4])
for key in ['FOUR','Cross','monitor','monitorExit']:
    faces[key]=A(ring['faces'][key])
for key,alias in [('square','Near'),('c-pane-near','glass'),('c-pane-far','glassExit')]:
    eq(faces[key],ring['faces'][alias])
for k,first,last in [('cb:glass','c-pane-near','c-pane-far'),('cb:monitor','monitor','monitorExit')]:
    eq(stock[k]['bounds'],[faces[first][0],faces[last][2]])
def hit(a,b,f):
    p,q,_,r=A(f)
    u,v=q-p,r-p
    n=np.cross(u,v)
    n/=norm(n)
    d=b-a
    signed=n@d
    if abs(signed)<1e-12:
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

# Clip on the Opening itself. Require forward depth past each receiver before angular clipping.
def clip(poly,f):
    def half(vertices,n,p):
        out=[]
        for a,b in zip(vertices,vertices[1:]+vertices[:1]):
            u,v=(a-p)@n,(b-p)@n
            if u>=0:
                out.append(a)
            if (u>=0)!=(v>=0):
                out.append(a+(b-a)*u/(u-v))
        return out
    assert np.ptp(f[:,2])<1e-12 and f[0,2]>S[2]
    poly=half(list(poly),z,f[0])
    for a,b in zip(f,np.roll(f,-1,axis=0)):
        n=np.cross(a-S,b-S)
        poly=half(poly,n*np.sign((f.mean(0)-S)@n),S)
    return poly
def area(poly):
    return sum(norm(np.cross(b-poly[0],c-poly[0]))/2 for b,c in zip(poly[1:],poly[2:]))
rows=[]
for i,(w,d) in enumerate(zip(civic['wedgings'],survey['doors'])):
    assert w['id']==d['id']==ring['rows'][i]['id']
    op=A(w['opening'][:4])
    eq(op,d['points'])
    q=op.mean(0)
    eq(q,ring['rows'][i]['center'])
    axis=A(d['bearing'])
    eq(S+axis*1.5,d['first'])
    eq(S+axis*3,d['threshold'])
    eq(S+axis*4.6,q+.605*y)
    local=(A(survey['floor'][i])+survey['floor'][i+1]+survey['origin'])/3+1.025*y
    cuts={k:both(S,q,f) for k,f in faces.items()}
    for k,alias in [('square','Near'),('c-pane-near','glass')]:
        eq(cuts[k]['out']['margin'],ring['rows'][i]['tests'][alias]['margins'])
    poly=list(op)
    stages={}
    for k,f in faces.items():
        poly=clip(poly,f)
        stages[k]=area(poly)
    rows.append(dict(id=d['id'],opening=op,center=q,installed=d['installed'],fromS=cuts,
        fromW=both(W,q,faces['c-pane-near']),onDoor=both(S,q,op),stations=[S,d['first'],d['threshold'],q+.605*y],
        thresholdToPlacedTable=local-d['threshold'],placedTable=local,tableReturn=A(survey['table']['point'])-local,
        stages=stages,common=poly,paneArea=area(clip(op,faces['c-pane-near']))))
assert len(rows)==8
assert [r['id'] for r in rows if r['common']]==['ROOMING/02']
poly=rows[1]['common']
probe=A(ring['probe']['point'])
eq(rows[1]['paneArea'],.10947412280152623)
assert not rows[2]['paneArea']
probeCuts={k:both(S,probe,f) for k,f in faces.items()}
assert all(h['out']['segment'] for h in probeCuts.values())
assert not hit(S,faces['c-pane-near'][0],faces['c-pane-near'])['inside']
eq(hit(S,ring['foot'],faces['c-pane-near'])['margin'][1],-.12)
print('areas',rows[1]['stages'],'common vertices',A(poly))
for row in rows[:3]:
    print(row['id'],row['fromS']['square']['out']['margin'],row['fromW']['out']['t'],
          row['placedTable'],norm(row['thresholdToPlacedTable']))
assert {q['atlas'] for q in ct['pockets']}=={'ROOMING/01'}

nativeBar=A(config['things']['bar']['paths'][0])
eq(nativeBar,ct['paths']['c-seam'][0])
bar=nativeBar+(P[1]-W[1])*y
eq(bar.mean(0),ring['seam'])
g=A([gauge['fromThere'],gauge['towardTwo']])
eq(g[1],S)
box=A(gauge['seatBack']['bounds'])
eq(box,stock['cb:seat-back']['bounds'])
delta=g[1]-g[0]
lo,hi=np.sort((box-g[0])/delta,axis=0)
interval=A([lo.max(),hi.min()])
assert 0<interval[0]<interval[1]<1
def station(q):
    edge=bar[1]-bar[0]
    u=(q-bar[0])@edge/(edge@edge)
    return dict(point=q,t=u,reverse=1-u,margin=min(u,1-u)*norm(edge),
                contact=bool(-1e-12<=u<=1+1e-12 and norm(q-bar[0]-u*edge)<=1e-6))
stations=[station(A(f['grip'])) for f in ring['fold']]
eq([s['margin'] for s in stations],1.2-.4*abs(np.arange(-5,6)))
assert [i-5 for i,s in enumerate(stations) if s['contact']]==list(range(-3,4))
collar=A([seal['tests']['ytToXt']['course'][k] for k in ('start','end')])
eq(norm(collar[1]-collar[0]),6)
rooms={}
for name,r in ring['rooms'].items():
    m,scale=A(r['basis']),r['scale']
    def place(q):
        return r['G']+(A(q)-G)@m*scale
    glass=A(r['glass'])
    nativeGlass=G+(glass-r['G'])@m.T/scale
    assert not clip(poly,nativeGlass)
    eq(place(S),r['eye'])
    charts={}
    for tag,T in [('A',place),('B',lambda q:place(across(q)))]:
        tests=[]
        for q in [s['center'] for s in rows]+[probe]:
            local={k:both(T(S),T(q),T(f)) for k,f in faces.items()}
            for k,h in local.items():
                ref=hit(S,q,faces[k])
                eq(h['out']['t'],ref['t'])
                eq(h['out']['margin'],ref['margin']*scale)
                assert h['out']['segment']==ref['segment']
            tests.append(local)
        bars={}
        for key,line in [('bar',bar),('gauge',g),('collar',collar)]:
            p,q=T(line)
            eq(norm(q-p),scale*norm(line[1]-line[0]))
            bars[key]=dict(start=p,end=q,out=q-p,back=p-q,length=norm(q-p))
        charts[tag]=dict(bars=bars,tests=tests)
    rooms[name]=dict(phase=r['phase'],receiver=r['receiver'],charts=charts,
                     probe=both(place(S),place(probe),glass),commonOnGlass=[])
eq([r['probe']['out']['margin'][1] for r in rooms.values()],[-.023942742021001107,-.0705855511964184])
print('OAG',interval,norm(delta),norm(delta)*np.diff(interval))
result=dict(native=native,baseline=baseline,bill=bill,unchanged=files,faces=faces,rows=rows,
    probe=probe,probeCuts=probeCuts,rooms=rooms,bar=nativeBar,prepared=bar,stations=stations,
    gauge=g,seatBack=box,interval=interval,reverseInterval=1-interval[::-1],
    gaugeCuts=g[0]+interval[:,None]*delta,collar=collar,junction=None,independentPartialSources=None)
# Two owner-local readings. End-on directions use each room's axes, with no common mount.
for name,room in rooms.items():
    r=ring['rooms'][name]
    scale=r['scale']
    m=A(r['basis'])
    def end_views(line):
        a,b=A(line)
        return [dict(eye=p,target=q,look=(q-p)/norm(q-p)) for p,q in [(a,b),(b,a)]]
    line=r['G']+(bar-G)@m*scale
    room['endViews']=end_views(line)
    eq(room['endViews'][0]['look'],-room['endViews'][1]['look'])
    eq(G+(line-r['G'])@m.T/scale,bar)
    room['probePatchInMetres']=r['G']+(A(poly)-G)@m*scale
    room['sameOccurrence']=None
# Exact contact controls on either side of the midpoint, independently of the grip.
def pair_ok(left,right):
    a,b=station(left),station(right)
    return a['contact'] and b['contact'] and a['t']<.5<b['t']
left,right=bar.mean(0)-.6*x,bar.mean(0)+.6*x
assert pair_ok(left,right) and not pair_ok(right,left)
assert not pair_ok(left,left) and not pair_ok(left,right+.00001*y)
assert not pair_ok(left,bar[1]+.001*x)
eq(interval,[9/49,15/49])
centers=ct['tongue']['cup']['centers']
fashion=A([centers['table'],centers['tableSurface']])
eq(fashion[1]-fashion[0],.02*y)
result.update(pairGeometry=[station(left),station(right)],fashion=fashion,
              inscription=ct['paths']['c-voice'],partialSource=None)
path.with_suffix('.json').write_text(json.dumps(result,default=lambda q:q.tolist(),indent=2,allow_nan=False)+'\n')

# One common model. Each view changes only the orthographic basis, scale and center.
from html import escape
ink,teal,red,ochre,blue,gray,white='#112e41','#007261','#bf3627','#905419','#3655a4','#6a7b82','#fcfbf4'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="840" height="5420" viewBox="0 0 420 2710">',
     '<title>Two finite receivers • Gallery and Sounding • Bill XXVI</title>',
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
def rim(h):
    return A([[4.5+3*np.cos(t),h,-2.5+3*np.sin(t)] for t in np.linspace(0,2*np.pi,73)])
def core(p,full=False):
    for h in [0,6]:
        line(p(rim(h)),gray,1,'4 4')
    for i in [1.5,7.5]:
        line(p([[i,0,-2.5],[i,6,-2.5]]),gray,.9,'4 4')
    for k in ['Ground','THERE']:
        line(p(loop(ring['faces'][k])),ink,1.4,'' if k=='Ground' else '3 4')
    for k in ['seat','axle','monitor']:
        for q in parts[k]:
            line(p(q),ink,.75)
    line(p(ring['roof']['trial']),blue,2,'5 3')
    line(p([ring['N'],ring['roof']['perch']]),blue,1,'2 3')
    line(p(ring['tube']),teal,2)
    for cell in ring['cells']:
        line(p(loop(cell)),ochre,1)
    line(p(seal['seam']['layering']['common']),red,4)
    for k in ['xtTowardYt','ytTowardYt']:
        q=seal['tests'][k]['course']
        line(p([q['start'],q['end']]),blue,1.8,'4 3')
    for q in ct['bellows']:
        line(p(q['section']),blue,1)
    for k in ['square','c-pane-near']:
        line(p(loop(faces[k])),ochre,1.5)
    for q in rows[1:3]:
        line(p(loop(q['opening'])),teal)
        line(p([S,q['center']]),gray,1.4)
    line(p([S,probe]),red,2)
    line(p([P,F]),red,2)
    line(p(g),ochre,2)
    line(p(bar),ink,2)
    for q,c in [(S,red),(probe,red),(P,ink),(G,ink),(ring['J'],ochre),(centers['rear'],blue)]:
        dot(p(q),c)
    if full:
        for q in seal['continuity']['cards']:
            line(p(q['fromTo']),gray,.65)
        line(p(seal['continuity']['fifth']),ochre,2)
        line(p(survey['table']['paths'][0]),blue)
text(16,30,'BILL XXVI     /     XXXVI     /     CR–124',teal,15,True)
text(15,66,'What reaches the Near pane?',ink,23,True)
text(16,94,'One Eye S   •   two centers   •   one upper probe')
text(16,117,'Coordinates in EX-TENTS. Red traces the test.')
u=(x-.55*z)/norm(x-.55*z)
v=.48*(.55*x+z)/norm(.55*x+z)+np.sqrt(1-.48**2)*y
p=view(204,344,39,[3.95,3.5,-2.55],u,v)
core(p,True)
for q,i,j,s,c in [(collar[0],32,159,'Medium',blue),(seal['tests']['ytTowardYt']['course']['end'],296,151,'Little',blue),
    (probe,12,297,'02 high',red),(ring['roof']['perch'],300,189,'NINTH',blue),
    (centers['rear'],288,439,'Cup',blue),(F,287,512,'P → F',red),
    (ring['J'],36,522,'SEAM J',ochre)]:
    label(p,q,i,j,s,c)
text(16,568,'Cylinder SIX   /   Pan, Axle and Macaroni Tube')
text(16,590,'Dashed roof and Bump lines remain references.')
title(646,'01    Above and UP FROM DOWN UNDER')
for i,axis in [(110,z),(310,-z)]:
    p=view(i,774,26,[3,0,-2],x,axis)
    line(p(loop(ring['faces']['Ground'])),ink,2)
    for q in ring['cells']:
        line(p(loop(q)),ochre)
    line(p(A(ring['tube'])[6:13]),teal,2)
    for row in rows[1:3]:
        line(p(row['opening'][:2]),teal,4)
        line(p([S,row['center']]),gray)
    for k,c in [('square',ochre),('c-pane-near',blue)]:
        line(p(faces[k][:2]),c,3)
    line(p([S,probe]),red,2)
    dot(p(F),ink)
    dot(p(G),red)
    text(i-67,679,'+X, +Z' if i==110 else '+X, −Z',ink,14,True)
text(16,894,'Groundward FOUR   •   P above F, .175 behind G')
text(16,918,'FOUR widening Pillars → 8 × 4 upper span.')
text(16,941,'Height, pairing and stock open. No extra FOUR.')
title(995,'02    Elevation    /    Z, Y')
p=view(201,1164,27,[3,3.55,-1.7],z,y)
core(p)
text(17,1364,'Blue  Bumps and Bellows    •    green  Tube',teal)
text(17,1387,'Scissoring 6–8 over 3–4 with 2–3 remains open.')
title(1440,'03    Eye section    /    Z, Y')
p=view(185,1575,143,[3,1.65,-1.95],z,y)
for k,c in [('square',ochre),('c-pane-near',blue)]:
    line(p(np.minimum(faces[k][1:3],[10,2.5,10])),c,4)
for row in rows[1:3]:
    line(p([S,row['fromS']['c-pane-near']['out']['point']]),gray,2)
line(p([S,probeCuts['c-pane-near']['out']['point']]),red,2)
dot(p(S),red)
text(20,1559,'S',red,15,True)
text(117,1477,'square   −2.5',ochre)
text(215,1530,'Near   −1.034',blue)
text(203,1666,'02 / 03 below pane',gray)
text(16,1734,'Square margins Y    +.830682    +.824772')
text(16,1759,'Near margins Y       −.392559    −.415795',red)
title(1810,'04    Looking along the /02 Opening')
op=rows[1]['opening']
u=(op[1]-op[0])/.84
p=view(98,1980,139,op.mean(0),u,y)
line(p(loop(op)),ink,2)
line(p(loop(poly)),teal,1,'','#94d9c7')
dot(p(probe),red,4)
dot(p(op.mean(0)),gray,4)
text(183,1860,'Green   common patch',teal,15,True)
text(183,1890,'Area on source face')
for i,(k,s) in enumerate([('c-slate','Slate'),('c-pane-near','Near'),('c-pane-far','Far'),('Cross','Cross')]):
    text(183,1920+i*26,s,gray)
    text(260,1920+i*26,f"{rows[1]['stages'][k]:.9f}")
text(183,2037,'Red   retained probe',red)
text(183,2063,'Gray   center miss',gray)
text(183,2099,'03 has no Near patch.')
text(16,2154,'No common area reaches either trial room glass.')
title(2210,'05    Prepared Bar and FOUR grip')
for s in stations:
    i=210+(s['point'][0]-3)*85
    dot([i,2270],teal if s['contact'] else red,5)
line([[108,2255],[312,2255]],ink,4)
for i,k in enumerate(['−5','−3','0','+3','+5']):
    text([30,97,205,299,368][i],2298,k)
text(16,2333,'Bar ends at i = ±3. Overruns are .4 and .8.')
text(16,2358,'The held station and finger contact are separate.')
title(2412,'06    OAG return   /   Seat back section')
p=view(204,2495,480,[3,1.69,-3.24],z,y)
line(p([[3,1.75,-3.4],[3,1.75,-3.34],[3,1.51,-3.34],[3,1.51,-3.4],[3,1.75,-3.4]]),gray,1,'','#e1e4dd')
line(p(g),ochre,3)
line(p(result['gaugeCuts']),red,5)
for q in g: dot(p(q),ink)
text(18,2453,'THERE',ink,14,True)
text(334,2530,'TWO',ink,14,True)
text(16,2611,'Red   9/49 → 15/49 inside Seat-back stock.',red)
text(16,2637,'One Earline   •   two sides   •   one Rod')
text(16,2663,'No mounted junction or Road arrival inferred.')
text(16,2692,'AT REST YELLOW     /     PRETEND',teal,15,True)
svg.append('</svg>')
path.with_suffix('.svg').write_text('\n'.join(svg)+'\n')
