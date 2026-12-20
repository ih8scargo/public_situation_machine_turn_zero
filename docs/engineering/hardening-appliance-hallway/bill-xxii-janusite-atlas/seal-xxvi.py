"""CR-122 | Run with Python 3 + NumPy in the repository with both source commits."""
from pathlib import Path
from subprocess import check_output
from html import escape
from itertools import permutations
import json
import numpy as np

out = Path(__file__).resolve()
root = Path(check_output(['git','rev-parse','--show-toplevel'], cwd=out.parent, text=True).strip())
native = 'a9d6f7dfdb819356e623acc0d8ada9173b3fbb11'
atlas = '1658f3de3d36a23268c67e0e1ddfe239ae9c590c'
sources = {}
def read(path, rev=native):
    sources[path] = rev
    raw = check_output(['git','show',rev+':'+path],cwd=root).decode()
    return json.loads(raw) if path.endswith('.json') else raw

def old(name):
    return read(str(out.parent.relative_to(root))+'/'+name+'.json',atlas)

lib = 'lib/public_situation_machine_turn_zero/architecture/'
ins = 'docs/architecture/inspectioning/'
priv = 'priv/grounding/'
L = read(priv+'twentieth/lawful-relationings.json')
CT = read(priv+'twentieth/twentieth-c-relationings.json')
survey = read(priv+'eighteenth/responsive-registration.json')
civic = read(priv+'eighteenth/civic-registration.json')
world = read(ins+'machine-atlas/source-world.json')
T = {q['id']:q['paths'] for q in read(ins+'one-working-machine/composition.json')['things']}
passage = read('docs/architecture/geometry/diagrams/double-passage-v10-witness.json')['double_passage']
H = old('house-xxvi')
points = old('ground-xxvi')['points']
rotations = old('roundabout-xxv')['rotation']
A = lambda q: np.asarray(q,dtype=float)
norm = np.linalg.norm
def eq(a,b):
    np.testing.assert_allclose(a,b,rtol=0,atol=2e-10)

x,y,z = np.eye(3)
G,Z,P,F,S,W,C,O,Q,X = map(lambda k:A(points[k]),'GZPF SWCOQX'.replace(' ',''))
U = A(L['chart']['basis'])
across = lambda q:(A(q)-W)@U+L['chart']['table']
def pair(a,b):
    d = A(b)-a
    return dict(start=a,end=b,delta=d,inverse=-d,length=norm(d),
                elevation=np.degrees(np.arctan2(d[1],norm(d[[0,2]]))),
                fromZtowardX=None if norm(d[[0,2]])<1e-12 else np.degrees(np.arctan2(d[0],d[2])))

def rotate(v,a):
    c,s = np.cos(np.radians(a)),np.sin(np.radians(a))
    return A(v)@A([[1,0,0],[0,c,s],[0,-s,c]])

def cut(line,face):
    a,b = A(line)
    p,q,_,r = A(face)[:4]
    u,v = q-p,r-p
    n = np.cross(u,v)
    if abs((b-a)@n)<1e-12:
        return dict(parallel=True,offset=(a-p)@n/norm(n))
    t = ((p-a)@n)/((b-a)@n)
    hit = a+t*(b-a)
    m = [norm(e)/2-abs((hit-p-(u+v)/2)@e/norm(e)) for e in [u,v]]
    return dict(t=t,reverseT=1-t,point=hit,margins=m,ray=bool(t>=0 and min(m)>=-1e-12),
                segment=bool(-1e-12<=t<=1+1e-12 and min(m)>=-1e-12))

R = dict(sources=sources,points=points,holds=['source comparison only','no operating or mounted authority'])
here = A(L['squares'][0]['boundary'])
eq(here[:4],A(H['squares']['reliableHere'])-2.4*y)
eq(Z-G,z)
eq(G-F,.175*z)
hips = civic['registration']['hips']
body = A([hips['left'],P,hips['right']])
supports = A(T['table-supports'])[:,0]
rim = A(survey['table']['paths'][2])
indices = [int(norm(rim-q,axis=1).argmin()) for q in supports]
eq(rim[indices],supports)
poses = []
for pose in H['table']:
    center,angle = pose['center'],pose['tilt']
    placed = center+rotate(supports-survey['table']['point'],angle)
    eq(rotate(placed-center,-angle)+survey['table']['point'],supports)
    diameter = norm(placed[:,None]-placed,axis=2).max()
    eq(diameter,3)
    poses.append(dict(center=center,angle=angle,points=placed,diameter=diameter))
dim = A([[0,0],[8,0],[8,4],[0,4]])
def distances(q):
    return norm(q[:,None]-q,axis=2)
for candidate in [here[:4],supports]:
    for order in permutations(range(4)):
        assert not np.allclose(distances(candidate[list(order)]),distances(dim))
R['purchases'] = dict(ground=here,body=body,upperDimensionChartOnly=dim,worldTransform=None,
                      stock=None,assignment=None,rimIndices=indices,references=poses,
                      rearTrial=T['rear-support-trial'],transverse=T['transverse-support'])
floor = A(json.loads(read(lib+'at_rest_axle_section.ex').split('@floor ')[1].split('def read')[0].strip()))
axle = A(world['stock']['cb:square-axle']['bounds'])
rear = floor[2]
door = A(T['gallery-door'][0])
eq(door,passage['door']['frame_points'])
gallery = A(T['gallery-floor'][0])
lower = A(survey['cylinder']['points'])
roof = H['roof']
N = A(roof['perch'])
def gap(first,second):
    a,b = A(first),A(second)
    start = np.clip(b.min(0),a.min(0),a.max(0))
    return pair(start,np.clip(start,b.min(0),b.max(0)))
def rectangle(box,level):
    (i,_,j),(k,_,l) = box
    return A([[i,level,j],[k,level,j],[k,level,l],[i,level,l],[i,level,j]])
faces = [rectangle(rear,h) for h in rear[::-1,1]]
penetration = [cut([P,F],f) for f in faces]
assert all(q['segment'] for q in penetration)
course = A(passage['points'])
hits = [h for a,b in zip(course,course[1:]) if (h:=cut([a,b],door)).get('segment')]
eq([q['point'] for q in hits],[[2.45,2.65,-1.035],[3.55,1.95,-1.035]])
R['seam'] = dict(floor=floor,axle=axle,door=door,gallery=gallery,cylinder=survey['cylinder'],
    PtoF=penetration,rearToFloor=gap(rear,gallery),allPiecesToFloor=[gap(f,gallery) for f in floor],
    floorToDoor=gap(gallery,door),lowerToFloor=gap(lower,gallery),rearToAxle=gap(rear,axle),
    floorToRPbounds=gap(gallery,np.vstack(T['rp-computer'])),doorHits=hits,course=course,
    NtoF=cut([N,F],door),NtoGallery=cut([N,gallery[:4].mean(0)],door),
    directions=[pair(a,b) for a,b in [(C,P),(P,C),(P,F),(G,F),(W,X),(N,F),(F,lower.mean(0))]])
tube = A(L['piece']['fixed']['tube'][0])
eq(tube,civic['card']['paths'][0])
eq(tube,T['tube'][0])
assert len(tube)==35
eq(tube[9],gallery[:4].mean(0))
crossings = [(i,cut([a,b],here)) for i,(a,b) in enumerate(zip(tube,tube[1:])) if a[1]*b[1]<0]
eq([q['point'] for i,q in crossings],[q['point'] for q in H['tubeFloor']])
bends = old('second-xxv')['bends']
fifth = A(old('fold-xxv')['fifthProjection']['points'])
eq(norm(fifth[-1]-Q),norm(old('fold-xxv')['fifthGap']))
R['continuity'] = dict(tube=tube,crossings=crossings,floorCenterIndex=9,bends=bends,
    fifth=fifth,fifthToQ=pair(fifth[-1],Q),motion=H['motion'],cards=H['cards'],pads=H['pads'],
    cup=CT['tongue']['cup'],roof=roof,prepared=H['squares']['prepared'])
lines = dict(regard=[S,W],main=T['main-projection'][0],illumination=T['illumination-ray'][0])
for owner in old('remembering-xxv')['owners']:
    for turn in owner['turns']:
        charts = turn['receiver']['charts']
        for key in ['xtTowardYt','ytTowardYt','ytToXt']:
            line = charts['A']['lines'][key]
            eq(lines.setdefault(key,line),line)
            eq(across(line),charts['B']['lines'][key])
eq(lines['xtTowardYt'][::-1],lines['ytToXt'])
bells = CT['bellows']
for b in bells:
    eq(b['sight'][0],S)
    if b['nativeOcclusion'] is not None: eq(cut(b['sight'],b['opening'])['point'],b['nativeOcclusion'])
    lines['return'+str(b['angle'])] = b['sight'][::-1]
    if b['angle']: lines['window'+str(b['angle'])] = [cut([S,W],b['opening'])['point'],cut(b['sight'],b['opening'])['point']]
def compare(place):
    result = {}
    for name,ab in lines.items():
        path = place(ab)
        result[name] = dict(course=pair(*path),back=pair(*path[::-1]),cuts=[
            {k:cut(path,place(b[k])) for k in ['section','opening']} for b in bells])
    return result
R['bellows'] = bells
R['tests'] = compare(A)
assert [q['opening']['ray'] for q in R['tests']['regard']['cuts']]==[True,True,False,False]
assert [q['section']['segment'] for q in R['tests']['regard']['cuts']]==[True,False,False,False]
facet = next(q for q in world['facets'] if q['id']==rotations[0]['selection'])
face = A(facet['original']['face'])
mark = face[:3].mean(0)
R['witness'] = dict(facet=facet,firstTriangleWeights=[1/3]*3,point=mark)
R['rooms'] = {}
for name,room in H['apertures'].items():
    scale,B,origin = room['scale'],A(room['basis']),A(room['G'])
    eq(np.linalg.det(B),1)
    def place(q):
        return origin+(A(q)-G)@B*scale
    def home(q):
        return G+(A(q)-origin)@B.T/scale
    eq(place(S),room['eye'])
    for q in [face,here,body,door,gallery,tube,rear,axle,supports]:
        eq(home(place(q)),q)
    sweep = []
    for pose in rotations:
        assert pose['selection']==facet['id']
        cam = pose['camera']
        basis = A([cam[k] for k in 'uvn'])@B
        eye = place(cam['origin'])
        coords = (place(mark)-eye)@basis.T
        eq(home(eye+coords@basis),mark)
        sweep.append(coords)
    eq(sweep,sweep[::-1])
    charts = {}
    for chart,transform in [('A',place),('B',lambda q:place(across(q)))]:
        tests = compare(transform)
        for key,test in tests.items():
            for i,cuts in enumerate(test['cuts']):
                for kind,h in cuts.items():
                    ref = R['tests'][key]['cuts'][i][kind]
                    if 't' in ref:
                        eq(h['t'],ref['t'])
                        eq(h['margins'],A(ref['margins'])*scale)
                    else:
                        eq(h['offset'],ref['offset']*scale)
        charts[chart] = dict(tests=tests,ground=transform(here),PtoF=transform([P,F]),
                             rear=transform(rear),gallery=transform(gallery),door=transform(door))
    R['rooms'][name] = dict(phase=room['phase'],chair=room['chair'],eye=room['eye'],basis=B,
        scale=scale,G=origin,charts=charts,mark=place(mark),cameraUVN=sweep,TERM=None,pocket=None)
    roomResult = R['rooms'][name]
    roomResult['screens'] = {}
    for key,pose in room['poses'].items():
        camera,axes = A(pose['origin']),A(pose['basis'])
        sight = [camera,place(mark)]
        screen = cut(sight,room['corners'])
        uvn = (place(mark)-camera)@axes.T
        pixel = pose['principal']+uvn[:2]/uvn[2]*[pose['cssScale'],-pose['cssScale']]
        w,h = pose['size']
        back = (pixel-pose['principal'])/[pose['cssScale'],-pose['cssScale']]
        eq(home(camera+np.r_[back,1]@axes*uvn[2]),mark)
        roomResult['screens'][key] = dict(pixel=pixel,depth=uvn[2],glass=screen,
            inViewport=bool(uvn[2]>0 and 0<=pixel[0]<w and 0<=pixel[1]<h))
    assert all(not a['inViewport'] for a in roomResult['screens'].values())
    assert not roomResult['screens']['desktop']['glass']['ray']
eq(face,A(facet['face'])[[0,3,2,1]])
from itertools import product
hinge = A([1.8,1.5,-1])
base = A(list(product([1.8,4.2],[1.5,3.3],[-1.025,-1.005])))
swing = A([[0,0,1],[0,1,0],[-1,0,0]])
opened = hinge+(base-hinge)@swing
eq(hinge+(opened-hinge)@swing.T,base)
R['seam']['stage'] = dict(hinge=hinge,closed=base,open90=opened)
R['seam']['reciprocal'] = across([F,*[h['point'] for h in penetration[::-1]],P])
R['seam']['tubeEdges'] = [pair(tube[i],tube[i+1]) for i in (8,9)]
R['tunnelLocal'] = old('roundabout-xxv')['tunnel']
R['bumpOffset'] = pair(lines['xtTowardYt'][0],lines['ytTowardYt'][0])
for i,b in enumerate(bells):
    center = A(b['opening'][:4]).mean(0)
    eq(cut(b['sight'],b['opening'])['point'],center)
    R['tests']['return'+str(b['angle'])]['centerToRegard'] = pair(center,cut([S,W],b['opening'])['point'])
layer = {p['id']:p for p in read(ins+'machine-atlas/third/conjoint/layering-zero.json')['pieces']}
cells = A(layer['gallery-door:1:ground']['faces'])
principal = A(layer['gallery-door:1:principal']['faces'][0])
edge = cells[3,[2,1]]
eq(edge,cells[4,[3,0]])
jamb = principal[[0,3]].mean(0)
J = jamb+[0,edge[0,1]-jamb[1],0]
eq(J-edge[0],.02*x)
eq(edge[1]-J,.16*x)
eq(principal.mean(0),tube[11])
assert cut(tube[9:11],principal)['t']>1
# Convex cell section at the constant z of Tube 8 to 9, retaining boundary order.
def span(poly,level):
    values = []
    for a,b in zip(poly,np.roll(poly,-1,axis=0)):
        if min(a[2],b[2])<=level<max(a[2],b[2]):
            values.append(a[0]+(level-a[2])*(b[0]-a[0])/(b[2]-a[2]))
    return sorted(values)
bands = [(i,span(q,tube[8,2])) for i,q in enumerate(cells) if span(q,tube[8,2])]
assert [i for i,_ in bands]==[6,7]
cell,(lo,hi) = bands[-1]
eq(tube[8,1:],tube[9,1:])
assert tube[9,0]<lo<gallery[:,0].max()<hi<tube[8,0]<bands[0][1][1]
common = A([[a,*tube[8,1:]] for a in [gallery[:,0].max(),lo]])
tc = A(T['rp-computer']).reshape(10,30,3)
boxes = np.stack([tc.min(1),tc.max(1)],axis=1)
crossed = [(i,b) for i,b in enumerate(boxes) if np.all((b[0,[0,2]]<=F[[0,2]]) & (F[[0,2]]<=b[1,[0,2]]))]
print('Cabinet',crossed,'cell',bands,'common',common)
assert [i for i,_ in crossed]==[5,9]
eq(boxes[5],rear)
eq(boxes[3:7],floor)
ts=(common[:,0]-tube[8,0])/(tube[9,0]-tube[8,0])
eq(common,tube[8]+ts[:,None]*(tube[9]-tube[8]))
R['seam']['layering'] = dict(principal=principal,cells=cells,jamb=jamb,edge=edge,J=J,
    FtoJ=pair(F,J),JtoTube11=pair(J,tube[11]),bands=bands,common=common,
    commonLength=norm(common[0]-common[1]),t=ts,reverseT=1-ts[::-1],cabinet=boxes,crossed=crossed[::-1])
for r in R['rooms'].values():
    vect=(J-F)@A(r['basis'])*r['scale']
    r['FtoJmetres']=vect
    eq(J-vect@A(r['basis']).T/r['scale'],F)
R['purchases']['minimumMaxComponent']=(min(8,12/np.sqrt(2))-4)/2
out.with_suffix('.json').write_text(json.dumps(R,default=lambda q:q.tolist(),allow_nan=False,indent=2)+'\n')
print('Signed geometry passed',indices,mark)

# Orthographic drawings share the measured paths. Insets change camera and scale only.
ink,gray,teal,red,gold,blue,purple,paper = '#152d3c','#647885','#00776d','#c44029','#976007','#215fa2','#805395','#fcfbf6'
svg = ['<svg xmlns="http://www.w3.org/2000/svg" width="2100" height="3610" viewBox="0 0 2100 3610">',
       '<title>Snail House • XXVI • Ground, Gallery and the returning point</title>',
       '<rect width="2100" height="3610" fill="'+paper+'"/>']
add = svg.append
def text(i,j,s,c=ink,size=22,bold=False,anchor='start'):
    add(f'<text x="{i}" y="{j}" fill="{c}" font-family="DejaVu Sans" font-size="{size}" font-weight="{700 if bold else 400}" text-anchor="{anchor}">{escape(s)}</text>')
def path(q,c,w=2,dash='',fill='none'):
    pts = ' '.join(f'{i:.2f},{j:.2f}' for i,j in q)
    add(f'<polyline points="{pts}" stroke="{c}" stroke-width="{w}" stroke-linejoin="round" stroke-dasharray="{dash or "none"}" fill="{fill}"/>')
def dot(a,c,r=6):
    add(f'<circle cx="{a[0]}" cy="{a[1]}" fill="{c}" r="{r}" stroke="{paper}" stroke-width="1.5"/>')
def view(i,j,s,ref,u,v):
    return lambda q:A([i,j])+s*(A(q)-ref)@A([u,-v]).T
def call(p,q,i,j,s,c=ink):
    a=p(q)
    dot(a,c,6)
    right=i>a[0]
    path([a,[i+(8 if right else -8),j-7]],c,1.4)
    text(i,j,s,c,20,True,'start' if right else 'end')
def box(p,bounds,c,w=2,dash=''):
    for bit in product([0,1],repeat=3):
        a = A([bounds[k][j] for j,k in enumerate(bit)])
        for j,k in enumerate(bit):
            if not k:
                b = a.copy()
                b[j]=bounds[1][j]
                path(p([a,b]),c,w,dash)
def loop(q):
    return np.vstack([q,q[0]])
def title(i,j,a,b):
    text(i,j,a,ink,27,True)
    text(i,j+33,b,gray,20)
def rule(j):
    path([[52,j],[2048,j]],'#b6c4c6')
def disk(height):
    return [[4.5+3*np.sin(t),height,-2.5+3*np.cos(t)] for t in np.linspace(0,2*np.pi,97)]
arc = np.vstack([bends[k]['points'] for k in ['incoming','outgoing']])
cup = A(CT['tongue']['cup']['center'])
def core(p,detail):
    if detail:
        box(p,world['eight'],'#c8d3d4',2)
        for h in [0,6]:
            path(p(disk(h)),'#9daeb2',2,'8 6')
        for i in [1.5,7.5]:
            path(p([[i,0,-2.5],[i,6,-2.5]]),'#9daeb2',2,'8 6')
        path(p(loop(H['squares']['prepared'])),gray,2,'4 6')
        path(p([N,roof['opening']]),blue,4)
        path(p([N,F]),red,1.8,'4 7')
        for rimPath in survey['table']['paths'][:2]:
            path(p(rimPath),purple,3)
        for a in supports:
            dot(p(a),purple)
        path(p(fifth),gold,4)
        path(p([fifth[-1],Q]),red,3,'5 4')
        for q in [Q,fifth[-1]]:
            dot(p(q),red)
        path(p(course),gold,2.5)
        for q in hits:
            dot(p(q['point']),gold)
        for c in H['cards']:
            path(p(c['fromTo']),purple,1.4)
        for b in bells:
            path(p(b['section']),blue,2)
        for name in ['main','illumination']:
            path(p(lines[name]),gold,3)
        for k in ['upper','lower']:
            for q in L['piece'][k]:
                path(p(q),purple,2)
        for pad in H['pads']:
            path(p(pad['platform']),teal,3)
        path(p(loop(face)),red,2)
        for f in floor:
            box(p,f,gray,1)
        for q in T['rear-support-trial']:
            path(p(q),gray,1,'4 4')
    path(p(here),ink,3)
    for q in here[:4]:
        dot(p(q),ink)
    for k in ['seat','seat-back','monitor','square-axle']:
        box(p,world['stock']['cb:'+k]['bounds'],ink,1.8)
    path(p(roof['trial']),blue,4,'11 6')
    path(p([G,points['H']]),gray,2)
    path(p(door),gold,3)
    path(p(gallery),gold,4)
    for q in cells: path(p(loop(q)),gold,1.5)
    path(p(loop(principal)),gold,2)
    path(p([J,tube[11]]),red,2,'4 3')
    path(p(loop(lower)),gold,2)
    path(p(tube),teal,4)
    if detail:
        for a in tube:
            dot(p(a),teal,3.8)
    path(p(arc),purple,4)
    path(p([S,W]),red,3)
    path(p([P,F]),red,4)
    for key in ['xtTowardYt','ytTowardYt']:
        path(p(lines[key]),purple,3,'10 5')
    for a in body:
        dot(p(a),red,5)
    for a,c in [(G,ink),(Z,ink),(W,red),(F,red),(N,blue),(mark,red),(cup,purple),(tube[9],teal)]:
        dot(p(a),c,7)
text(55,58,'XXXVI     /     BILL GREEN XXVI                                      CR–122      •      AT REST YELLOW',teal,22,True)
text(52,129,'One Snail House   /   from the Chair to the Gallery',ink,51,True)
text(55,174,'A   +Y up    •    +Z toward W    •    EX-TENTS    /    source paths in solid ink    •    dashed trials and references    •    red marks the point or test',gray,23)
rule(204)
title(54,253,'01    Common Diorama   /   oblique','World EIGHT   ·   Cylinder SIX   ·   one Groundward FOUR')
u=(x-.65*z)/norm(x-.65*z)
v=.5*(.65*x+z)/norm(.65*x+z)+np.sqrt(.75)*y
p=view(717,899,86,[4.5,3.3,-2.5],u,v)
core(p,True)
for q,i,j,s,c in [
    (N,992,295,'NINTH   (4.5, 8, 0)',blue),(roof['trial'][1],365,452,'Roof trial   6.75',blue),
    (lines['xtTowardYt'][1],408,357,'Medium   +6Y',purple),
    (lines['ytTowardYt'][1],1030,383,'Little   +6Y',purple),
    (mark,252,548,'M   YT facet',red),(W,226,640,'W   Bellows',blue),
    (H['pads'][0]['A'],235,738,'Lily Pads',teal),(tube[6],230,832,'Macaroni 06',teal),
    (cup,1050,1045,'Sounding Cup',purple),(P,1070,1110,'P   gimbal / Pan',red),
    (supports[3],1120,928,'Table rim',purple),(Q,1120,592,'Q   FIFTH gap',red),
    (course[12],1120,682,'Door return',gold),(tube[9],305,1270,'09   Floor center',teal),
    (F,956,1341,'F   rear piece 2',red)]:
    call(p,q,i,j,s,c)
title(1440,251,'02    Ground plan   /   X, Z','G at (3, 0, −3)    ·    corner order 1–4')
pl=view(1727,512,74,G,x,z)
path(pl(here),ink,4)
path(pl(gallery),gold,4)
path(pl(tube[6:14]),teal,3)
for q in floor:
    path(pl(rectangle(q,.12)),gray,2)
for i,q in enumerate(here[:4]):
    dot(pl(q),ink)
    a=pl(q)
    text(a[0]-8,a[1]+(-14 if i<2 else 34),str(i+1),ink,21,True)
for q,tx,ty,s,c in [(Z,1537,410,'Z',ink),(F,1547,614,'F',red),(G,1960,545,'G',ink),(tube[9],1970,466,'09',teal),(X,1835,729,'X',red)]:
    call(pl,q,tx,ty,s,c)
text(1440,755,'X misses FOUR by 1/65.  Z → G = −1 Z.',ink,21)
text(1440,801,'Upper span   /   dimension chart only',purple,24,True)
path([ [1510,853],[1950,853],[1950,1073],[1510,1073],[1510,853] ],purple,3,'8 6')
text(1730,843,'8',purple,22,True,'middle')
text(1975,970,'4',purple,22,True)
for j,s in enumerate(['FOUR Pillars rise up the Seat back.','Upper origin, height and pairing open.','At least one plan offset ≥ 2. Stock open.','Rim 4 / 12 / 20 / 28 spans only 3.','','Scissoring from ONE Motor point','6–8 over 3–4 with 2–3   •   fit open']):
    text(1440,1120+j*35,s,purple if j>=5 else ink,21,j==5)
rule(1396)
title(55,1444,'03    Elevation   /   Z, Y','Seat → roof   •   Bumps parallel')
p=view(301,1762,54,[3,3.95,-2],z,y)
core(p,False)
title(612,1444,'04    UP FROM DOWN UNDER','X, −Z   •   B reads X, −Y')
p=view(863,1743,102,G,x,-z)
path(p(here),ink,3)
for a in floor:
    path(p(rectangle(a,.12)),gray,2)
path(p(rectangle(axle,0)),ink,3)
path(p(gallery),gold,3)
path(p(tube[6:14]),teal,3)
for i,q in enumerate(here[:4]):
    a=p(q)
    text(a[0]+(-34 if i in [0,3] else 17),a[1]+6,str(i+1),ink,20,True)
dot(p(F),red)
dot(p(tube[9]),teal)
text(614,2005,'F → P crosses .12 then .16 in A.',red,21)
title(1195,1444,'05    SEAM   /   same piece 2','Sagittal X = 3    •    transverse Z = −3.175')
for j,axis in enumerate([z,x]):
    p=view(1420+420*j,1795,475,F,axis,y)
    for a in [floor[2],floor[3],axle] if not j else floor[:3]:
        box(p,np.minimum(a,[10,.47,10]),ink if a is axle else gold,2.5)
    if j:
        # The axle is beyond the transverse cut. Show its projection dashed.
        box(p,np.minimum(axle,[10,.47,10]),gray,1.8,'6 6')
    path(p([F,F+.47*y]),red,4)
    for h in penetration:
        dot(p(h['point']),red,5)
    dot(p(F),red)
    text(1390+420*j,1823,'F',red,20,True)
    text(1260+420*j,1550,'+Z   →' if not j else '+X   →',ink,20,True)
text(1195,1886,'P ↓ F    •    .075 to lip    /    .115 to axle    /    crop Y ≤ .47',ink,21,True)
text(1195,1933,'Rear → Gallery Floor    (+.30, −.44, +.05)    •    open',gold,22)
text(1195,1980,'B inverse    F → P    z = .40 → .28 → .24 → −.70',red,21)
rule(2042)
title(52,2089,'06    Opening   /   X, Y','S → W fixed at red point')
p=view(216,2240,565,[3.065,2.326,-1.01],x,y)
for b,c in zip(bells,[teal,blue,gold,purple]):
    path(p(b['opening']),c,3)
    a=p(A(b['opening'][:4]).mean(0))
    dot(a,c,5)
    text(a[0]+62,a[1]+8,str(b['angle'])+'°',c,18,True)
dot(p([3,2.39615,-1.01]),red,7)
title(498,2089,'07    Computatoria   /   retained M','Triangle 0–1–2   •   depth held   •   9 paired views each')
for i,(name,r) in enumerate(R['rooms'].items()):
    a=500+i*465
    text(a,2173,name.upper()+'    '+str(r['scale'])+' m / unit',teal,22,True)
    for k,key in enumerate(['chair','eye','mark']):
        text(a,2214+k*34,key+'   '+', '.join(f'{f:.4f}' for f in r[key]),ink,19)
    text(a,2336,'5 / 5 outside trial viewport',red,20,True)
title(1440,2089,'08    Caterpillar   /   local','Segmentationing SIX   •   mount open')
p=view(1570,2235,105,[0,-1.15,0],u,v)
rows=R['tunnelLocal'][::3]
for a in rows:
    path(p(a['ring']),teal,2)
    dot(p(a['center']),ink,4)
for j,s in enumerate(['YT TOWARD YT','W chord   −14.018°','tangent   −16.831°','Cup fit open']):
    text(1740,2188+39*j,s,purple,20,j==0)
rule(2380)
title(55,2434,'09    Gallery   /   from above','Tube 08 → 09    •    floor at −.32')
p=view(400,2690,347,[3.99,-.32,-2.92],x,z)
for q in cells:
    path(p(loop(q)),gold,2.5)
path(p(edge),red,4)
path(p(gallery[:2]+[0,0,-.9]),ink,2)
path(p(gallery[1:4]),ink,2)
path(p(tube[8:12]),teal,4)
path(p(common),red,9)
for q in tube[8:12]:
    dot(p(q),teal)
call(p,common.mean(0),310,2528,'Shared   .042859',red)
call(p,tube[9],257,2665,'09',teal)
call(p,J,409,2842,'J below 11',red)
title(770,2434,'10    Same Door   /   X, Y','J to jamb +.64    •    then +.30')
p=view(1020,2690,251,[3.68,.4,-3],x,y)
for q in [boxes[9],boxes[5]]:
    box(p,q,gold)
path(p([P,F]),red,4)
path(p([F,J]),red,2,'5 5')
path(p([J,tube[11]]),gold,4)
path(p(tube[8:13]),teal,3)
for q in [F,P,J,jamb,tube[9],tube[11]]:
    dot(p(q),red if q is F or q is P or q is J else teal)
text(775,2510,'P',red,20,True)
text(775,2780,'F',red,20,True)
text(1230,2612,'11',teal,20,True)
text(1230,2702,'jamb',gold,20,True)
text(1230,2860,'J',red,20,True)
title(1390,2434,'11    What still needs a fit','Projection is a comparison. No passage cut.')
for i,s in enumerate(['08 in cell 6 → cell 7 → Floor → 09','10 rises to 11 at principal Door center.','J is on the 3 / 4 edge, .02 from its start.','','P crosses cabinet roof .85 → .81','before the rear Floor .16 → .12.','The matching under-Seat face is open.','','NINTH   •   see register for both builds.']):
    text(1390,2533+i*40,s,ink if i<7 else red,21,i in (0,4,8))
rule(2940)
for i,(name,r) in enumerate(R['rooms'].items()):
    left=54+1040*i
    title(left,2994,'12   /   '+name.upper()+'    •    '+r['phase']['file']['revision'],'Side view in metres    /    Chair, Eye, phone, Monitor and M')
    room=H['apertures'][name]
    scale=r['scale']
    orient=A(r['basis'])
    east,up,toward=orient
    eye=A(r['eye'])
    p=view(left+172,3340,280,eye,toward,up)
    glass=A(room['corners'])
    screen=A(room['poses']['portrait']['screenCenter'])
    q=lambda a:p(r['G']+(A(a)-G)@orient*scale)
    for a in [arc,body]:
        path(q(a),gray,1.5)
    path(q([G,O]),ink,3)
    path(p([eye,r['mark']]),red,3)
    path(p([eye,room['glassHit']]),teal,3)
    path(p([screen-.07*up,screen+.07*up]),gold,6)
    path(p(glass),blue,6)
    for a,c in [(eye,ink),(r['chair'],purple),(r['mark'],red),(room['glassHit'],teal)]:
        dot(p(a),c,7)
    call(p,r['mark'],left+370,3090,'M',red)
    call(p,r['chair'],left+82,3427,'Chair',purple)
    call(p,screen,left+94,3208,'phone',gold)
    call(p,room['glassHit'],left+431,3270,'W on glass',teal)
    for j,k in enumerate(['desktop','portrait','landscape','inverted','otherLandscape']):
        a,b=r['screens'][k]['pixel']
        text(left+586,3120+j*49,k,gray,18)
        text(left+890,3120+j*49,f'{a:.0f}, {b:.0f}',red,18,True,'end')
    text(left+586,3400,'M   /   trial pixels, unclamped',ink,20,True)
    path([[left+586,3444],[left+866,3444]],ink,3)
    text(left+726,3472,'1 m',ink,18,True,'middle')
add('</svg>')
out.with_suffix('.svg').write_text('\n'.join(svg)+'\n')
