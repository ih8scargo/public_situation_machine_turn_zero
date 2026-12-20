"""Bill XXV Atlas. Python 3 + Node 24. No saved state or actual input devices."""
from pathlib import Path
from math import dist, sqrt, hypot
import json, subprocess, re

out=Path(__file__).resolve().with_suffix('.svg')
root=out.parents[4]
def read(p): return json.loads((root/p).read_text())
g='priv/grounding/'
i='docs/architecture/inspectioning/'
d=read(g+'eighteenth/responsive-registration.json')
law=read(g+'twentieth/lawful-relationings.json')
chart=law['chart']
t=read(g+'twentieth/twentieth-c-relationings.json')
world=read(i+'machine-atlas/source-world.json')['stock']
route=read(i+'one-working-machine/operating-witness.json')['route']
body=read(i+'machine-atlas/third/human/body-witness.json')['landmarks']
eye=body['eye']
P=law['pivot']
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def sub(a,b):return [x-y for x,y in zip(a,b)]
def add(a,b):return [x+y for x,y in zip(a,b)]
def mul(a,k):return [x*k for x in a]
def check(p,q):assert dist(p,q)<1e-11,(p,q)
def B(p):return add(chart['table'],[dot(sub(p,chart['native']),e) for e in zip(*chart['basis'])])
def inverse(p):return add(chart['native'],[dot(sub(p,chart['table']),e) for e in chart['basis']])
def vec(v):return sub(B(v),B([0]*3))
def fmt(p):return ', '.join(f'{x:.6f}' for x in p)
origin=d['origin']
floor=d['floor']
check(floor[0],floor[-1])
table=d['table']['point']
placements=[]
for j,door in enumerate(d['doors']):
    p,q=floor[j:j+2]
    C=add(mul(add(add(p,q),origin),1/3),[0,1.025,0])
    placements.append(C)
    shift=sub(C,table)
    for rim in d['table']['paths']:
        for x in rim:
            check(sub(inverse(B(add(x,shift))),shift),x)
    print(door['id'],fmt(C),'|',fmt(B(C)))
assert len(placements)==8
assert all(dist(placements[0],c)>0 for c in placements[1:])
pockets=[p for p in t['pockets'] if p['room']=='rooming:pretend/01']
assert len(pockets)==2
for p in pockets:
    assert p['turn']==0 and p['receipt'] is None and not p['consequential']
    check(p['center'],add(eye,mul(d['doors'][0]['bearing'],p['distance'])))
    print('offset to Table from pocket',fmt(sub(placements[0],p['center'])))
# Independent upper Monitor comparison. Convex clip the projected finite gate.
gate=route['gates'][0]
assert gate['id']=='Projectioning Crossing'
lo,hi=world['cb:monitor']['bounds']
mid=mul(add(lo,hi),.5)
def project(p,z):
    k=(z-eye[2])/(p[2]-eye[2])
    q=add(eye,mul(sub(p,eye),k))
    check(B(q),add(B(eye),mul(sub(B(p),B(eye)),k)))
    return q
def clip(poly,axis,bound,sgn):
    r=[]
    for a,b in zip(poly[-1:]+poly[:-1],poly):
        x,y=sgn*(a[axis]-bound),sgn*(b[axis]-bound)
        if (x<0)!=(y<0):r.append(add(a,mul(sub(b,a),x/(x-y))))
        if y>=0:r.append(b)
    return r
def area(poly):
    return abs(sum(a[0]*b[1]-b[0]*a[1] for a,b in zip(poly,poly[1:]+poly[:1])))/2
def footprint(z):
    poly=[project(p,z) for p in gate['aperture'][:4]]
    visible=poly
    for ax,bound,sign in [(0,lo[0],1),(0,hi[0],-1),(1,mid[1],1),(1,hi[1],-1)]:
        visible=clip(visible,ax,bound,sign)
    assert len(visible)>=3 and min(p[1] for p in visible)>mid[1]
    assert max(p[1] for p in poly)>hi[1]
    for p in visible:
        k=dot(sub(gate['origin'],eye),gate['axis'])/dot(sub(p,eye),gate['axis'])
        assert k>1
        q=sub(add(eye,mul(sub(p,eye),k)),gate['origin'])
        assert abs(dot(q,gate['width']))<=.5+1e-10 and abs(dot(q,gate['up']))<=.165+1e-10
    print('cut',z,area(visible),area(visible)/area(poly),[fmt(p) for p in visible])
    return poly,visible
cuts=[footprint(z) for z in (lo[2],mid[2],hi[2])]
# Pure comparison vectors. No device gain or calibration.
fold=read(g+'eighteenth/configurationings.json')['folding']['folded']
axis=mul(sub(fold[3],fold[0]),.25)
check(vec(axis),[0,axis[2],-axis[1]])
for l,r in [(1,1),(-1,-1),(1,-1),(-1,1),(1,0),(0,1)]:
    c,h=(l+r)/2,(r-l)/2
    assert (c-h,c+h)==(l,r)
    tips=[body[k+'fingers'] for k in 'LR']
    moved=[add(p,mul(axis,x)) for p,x in zip(tips,[l,r])]
    check(sub(mul(add(*moved),.5),mul(add(*tips),.5)),mul(axis,c))
    assert abs(dist(*moved)-hypot(.35,2*h))<1e-12
    print(l,r,c,h,dist(*moved))
for glass in world['cb:glass']['bounds']:
    y=min(project(q,glass[2])[1] for q in gate['aperture'][:4])
    print('Glass',glass[2],y,y-world['cb:glass']['bounds'][1][1])
    assert y>world['cb:glass']['bounds'][1][1]
print('Slate',min(project(q,t['slate']['center'][2])[1] for q in gate['aperture'][:4]))
# Isolated handler trace. Event delivery is intercepted. No live card or socket.
subprocess.run(['node','--input-type=module','-e',"""
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const src=readFileSync('assets/js/workshop/seventh-bar.js')
const {SeventhBar}=await import('data:text/javascript;base64,'+src.toString('base64'))
const handlers={}, calls=[]
const el={dataset:{stageToken:'initial'}, addEventListener:(k,f)=>handlers[k]=f,setPointerCapture:()=>{}}
const ctx={el,pushEvent:(name,msg)=>calls.push(msg)}
SeventhBar.mounted.call(ctx)
function send(type,id,y=0,target='seventh-bar-draw'){
  handlers[type]({pointerId:id,button:0,clientX:20,clientY:y,target:{id:target}})
}
send('pointerdown',1,0,'off-bar')
assert.ok(!ctx.draw)
send('pointerdown',1)
send('pointerup',2,20)
assert.equal(ctx.draw.pointer,1)
send('pointerdown',2)
assert.equal(ctx.draw.pointer,2)
send('pointerup',1,20)
assert.equal(calls.length,0)
send('pointercancel',1)
assert.equal(ctx.draw,null)
send('pointerup',2,20)
assert.equal(calls.length,0)
for(const id of [1,2]){send('pointerdown',id);send('pointerup',id,20)}
assert.equal(calls.length,2)
send('pointerdown',1)
el.dataset.stageToken='new'
send('pointerup',1,20)
assert.equal(calls[2].token,'initial')
ctx.listeners.abort()
"""],cwd=root,check=True)
# Historical plan remains unitless. The indexed ordinary triangles are independent.
wk=root/'lib/public_situation_machine_turn_zero/workshop'
octagon=[(int(x),int(y)) for x,y in re.findall(r'\{(-?\d+), (-?\d+)\}',(wk/'wedging_geometry.ex').read_text().split('@octagon ')[1].splitlines()[0])]
assert len(octagon)==8
ink,muted,gold,teal,rose,blue='#edf6ff','#9fb8cb','#ffce77','#5be5cc','#ff998d','#a8bfff'
s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 1850"><rect width="1280" height="1850" fill="#102337"/><g font-family="sans-serif">']
def label(x,y,msg,c=ink,n=16):
    s.append(f'<text x="{x}" y="{y}" fill="{c}" font-size="{n}">{msg}</text>')
def line(pts,c=muted,w=2,dash='none',fill='none'):
    ps=' '.join(f'{x:.3f},{y:.3f}' for x,y in pts)
    s.append(f'<polyline points="{ps}" stroke="{c}" stroke-width="{w}" stroke-dasharray="{dash}" fill="{fill}"/>')
def dotmark(p,c,r=4):
    s.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{c}"/>')
def box(x,y,w,h,c):
    line([(x,y),(x+w,y),(x+w,y+h),(x,y+h),(x,y)],c)
label(38,50,'XXV    /    Drafting through Pocketing     •     seated references and limits',ink,28)
label(38,88,'01    Workshop     ·     unitless',teal,19)
label(384,88,'02    A floor     ·     +X right, +Z up',teal,19)
label(864,88,'03    B chart     ·     +X′, +Y′',teal,19)
for j,p in enumerate(octagon):
    q=octagon[(j+1)%8]
    old=lambda v:(180+60*v[0],282+60*v[1])
    line([old((0,0)),old(p),old(q)],muted)
    label(174+23*(p[0]+q[0]),288+23*(p[1]+q[1]),str(j),gold)
for owner in [0,1]:
    def plan(p):
        v=B(p) if owner else p
        return (590+450*owner+33*(v[0]-(6 if owner else 3)),290-33*((v[1]-2.02) if owner else v[2]+3))
    for j,C in enumerate(placements):
        line(list(map(plan,[origin,floor[j],floor[j+1]])),muted,1.4)
        line(list(map(plan,d['doors'][j]['points'][:2])),teal,4)
        x,y=plan(C)
        dotmark((x,y),gold)
        label(x+7,y-8,str(j+1),gold,14)
    dotmark(plan(origin),ink)
    line([plan(p['center']) for p in pockets],rose,3)
    for p in pockets:dotmark(plan(p['center']),rose)
label(45,494,'Door 0–7     /     sector edges',muted)
label(385,494,'ROOMING 1–8    •    Table placement',gold)
label(752,494,'Door',teal)
label(862,494,'/01 pocket pair',rose)
line([(38,518),(1242,518)])
label(38,554,'04    Elevation    +Z right, +Y up    ·    X suppressed',ink,19)
def side(p):return (72+141*(p[2]+3.7),890-88*p[1])
for k,col in [('cb:seat',muted),('cb:table',muted),('cb:monitor',gold)]:
    a,b=world[k]['bounds']
    x,y=side(a)
    u,v=side(b)
    box(x,v,u-x,y-v,col)
for pt in (body['Lfingers'],body['Lelbow'],eye,P):dotmark(side(pt),teal)
line([side(body['L'+k]) for k in ('shoulder','elbow','wrist','fingers')],teal)
line(list(map(side,[P,body['hip'],body['head'],eye])),muted)
line(list(map(side,[eye]+[p['center'] for p in pockets])),rose,2,'5 4')
for p in pockets: dotmark(side(p['center']),rose)
for p in [min(gate['aperture'],key=lambda p:project(p,mid[2])[1]), gate['origin']]:
    line([side(eye),side(p)],blue,1.6)
line(list(map(side,law['piece']['fittings']['collar'][0])),gold,4)
line(list(map(side,[[4.5,-.32,-3],[4.34,.62,-3]])),rose,3)
dotmark(side(placements[0]),gold)
label(116,728,'Eye',teal)
label(119,790,'P',teal)
label(215,600,'Structural Table')
label(314,793,'Collar',gold)
label(478,784,'/01 Table',gold)
label(201,905,'Floor rim → Door',rose)
label(670,554,'05    Monitor    /    signed Eye projection',ink,19)
def mon(p):return (699+194*(p[0]-lo[0]),920-194*(p[1]-lo[1]))
for bounds,col in [([lo,hi],gold),(world['cb:glass']['bounds'],blue),([t['slate']['native'][0][j] for j in [0,2]],muted)]:
    (x,y),(u,v)=map(mon,bounds)
    box(x,v,u-x,y-v,col)
line([mon([lo[0],mid[1]]),mon([hi[0],mid[1]])],muted,1,'5 5')
poly,visible=cuts[0]
line(list(map(mon,visible+[visible[0]])),rose,2,fill=rose)
label(812,710,'Glass outline',blue)
label(815,795,'Slate trace',muted)
label(960,594,'Crossing cut',rose)
label(733,887,'No shared clear patch through Glass',ink)
line([(38,960),(1242,960)])
label(38,997,'06    Proposed OUT readings    ·    one shared signed basis',ink,19)
for j,(l,r) in enumerate([(1,1),(-1,-1),(1,-1),(1,0)]):
    x=59+300*j
    label(x,1042,f'L {l:+d}     R {r:+d}',teal)
    line([(x,1104),(x+198,1104)],muted,1,'4 4')
    for xx,k in [(x+45,l),(x+146,r)]:
        line([(xx,1104),(xx,1104-40*k)],teal,3)
        dotmark((xx,1104-40*k),gold)
    label(x,1174,f'Common {(l+r)/2:+g}    Diff {(r-l)/2:+g}')
label(38,1228,'07    FOUR CUBICAL    /    depth in feet only    ·    no conversion to native u',ink,19)
for j,(near,far) in enumerate([(4,8),(2,6)]):
    x=60+615*j
    line([(x,1260),(x,1375)],gold,4)
    box(x+near*54,1285,216,68,teal)
    for z in (near,far): label(x+54*z-5,1376,str(z))
    label(x+near*54+32,1326,'4 × 4 × 4 = 64 ft³')
    label(x,1424,['Near face 4 ft from Monitor','Center 4 ft from Monitor'][j],muted)
line([(38,1460),(1242,1460)])
label(38,1501,'08    NINTH    /    Eye projections onto the two cut planes',ink,19)
low,high=world['cb:square-axle']['bounds']
stile=high[0]-low[0]
sill=hi[1]+2*stile
top=d['screens']['perch'][2][1]-stile
for j,z in enumerate([mid[2],mid[2]+stile]):
    X=45+320*j
    def view(p):return (X+(p[0]-2.62)*119,1790-(p[1]-3)*119)
    a,b=view([low[0],top]),view([d['screens']['perch'][2][0]-3*stile,sill])
    box(*a,b[0]-a[0],b[1]-a[1],gold)
    projected=[project(p,z) for p in gate['aperture'][:4]]
    line(list(map(view,projected+[projected[0]])),blue)
    patch=[project(p,z) for p in cuts[0][1]]
    assert max(p[1] for p in patch)<sill
    line(list(map(view,patch+[patch[0]])),rose,3)
    label(X,1541,f'Z = {z:.2f}    /    B Y′ = {B([0,0,z])[1]:.2f}',muted)
    label(X,1813,'Monitor patch below sill',rose)
label(703,1501,'09    Table sections    /    distinct frames',ink,19)
for j,(radius,caption) in enumerate([(.24*1.5/1.4,'Workshop'),(.32,'Structural')]):
    x=830+255*j
    for r,col in [(1.5,muted),(radius,teal)]+([(.38,gold)] if j==0 else []):
        s.append(f'<circle cx="{x}" cy="1661" r="{72*r}" stroke="{col}" fill="none" stroke-width="2"/>')
    label(x-85,1797,caption+'  r = '+f'{radius:.5f}',teal)
label(725,1831,'Gold ring    •    provisional marker r = .38',gold)
out.write_text('\n'.join(s+['</g></svg>'])+'\n')
# Test whether nearest displayed Table recovers the retained Door identity.
for p in pockets:
    order=sorted((dist(p['center'],c),j+1) for j,c in enumerate(placements))
    print(p['key'],order[:2])
    assert order[0][1]!=1
for z in (mid[2],mid[2]+stile):
    print('NINTH max Y',max(project(p,z)[1] for p in cuts[0][1]))
check(P,[3,1.1,-3.175])
