"""Run with Node 24 and Python 3. Reconstruct seated points before projecting."""
from pathlib import Path
from math import cos, sin, radians, dist, sqrt
import json, subprocess

out = Path(__file__).resolve().with_suffix('.svg')
root = out.parents[4]
ins = root/'docs/architecture/inspectioning'
work = ins/'one-working-machine'
def read(path):
    return json.loads(path.read_text())

rest = read(ins/'gobs-bill-fourteen-seat/witness.json')['rest']
datum = read(work/'operating-witness.json')['datum']
body = read(ins/'machine-atlas/third/human/body-witness.json')
world = read(ins/'machine-atlas/source-world.json')['stock']
land = body['landmarks']
base = root/'priv/grounding'
law = read(base/'twentieth/lawful-relationings.json')
reg = read(base/'eighteenth/civic-registration.json')['registration']
chart = law['chart']
def add(a,b): return [x+y for x,y in zip(a,b)]
def sub(a,b): return [x-y for x,y in zip(a,b)]
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def cross(a,b):
    return [a[i-2]*b[i-1]-a[i-1]*b[i-2] for i in range(3)]
def mean(points): return [sum(v)/len(v) for v in zip(*points)]
def check(a,b): assert dist(a,b)<1e-12,(a,b)
def sign(p):
    return add(chart['table'],[dot(sub(p,chart['native']),v) for v in zip(*chart['basis'])])

seat = datum['seat']
check(seat,rest['seat']['A'])
back,front = world['cb:seat']['bounds']
contact = mean(sum(body['contactPatches'].values(),[]))
check(contact,datum['contact'])
pivot = [mean(world['cb:monitor']['bounds'])[0],contact[1],front[2]+.75*(back[2]-front[2])]
for ref in (law['pivot'],rest['sacrum']['A'],reg['sacral']): check(pivot,ref)
hip = land['hip']
check(hip,datum['sacral'])
check(hip,mean([land['Lhip'],land['Rhip']]))
def yaw(p,a):
    x,y,z=sub(p,pivot)
    c,s=cos(radians(a)),sin(radians(a))
    return add(pivot,[c*x+s*z,y,c*z-s*x])
def posed(p,a,h):
    x,y,z=sub(p,land['neck'])
    c,s=cos(radians(-h)),sin(radians(-h))
    return yaw(add(land['neck'],[x,c*y-s*z,c*z+s*y]),a)

native = json.loads(subprocess.check_output(['node','--disable-warning=MODULE_TYPELESS_PACKAGE_JSON',
    '--input-type=module','-e',"""
import {architecture as a} from './seventeenth-d-turn.mjs'
import {composeSeventeenthPurchase as f} from './seventeenth-purchase.mjs'
const p=f()
const rows=p.footings.map(({id})=>['steady','xt','yt','steady'].map(mode=>{
  const l=f({footing:id,mode}).lanterning
  return [id,l.apparentValue,l.visible,l.physicalRoll,l.mount]
}))
console.log(JSON.stringify([a.anatomy.slice(0,3),rows,p.optics,a.common.planes]))
"""],cwd=work))
poses,rows,optics,planes=native
for row in poses:
    a,h = (row['settings'][k] for k in ('hip','head'))
    for k,side in [('Lhip','left'),('Rhip','right')]:
        q=yaw(land[k],a)
        check(q,row['hips'][side])
        check(yaw(q,-a),land[k])
    check(posed(land['head'],a,h),row['landmarks']['head'])
    check(posed(land['eye'],a,h),row['eye'])
eye=land['eye']
check(eye,law['piece']['fittings']['human-bearing'][0][0])
check(eye,optics['eye']['point'])
m_eye=posed(eye,10,15)
check(m_eye,reg['mediumEye'])
left,right=[yaw(land[k],10) for k in ['Lhip','Rhip']]
check(mean([left,right]),yaw(hip,10))
tri=[pivot,left,right]
signed=[rest['sacrum']['B'],rest['hips']['left']['B'],rest['hips']['right']['B']]
for p,q in zip(tri,signed): check(sign(p),q)
def normal(t): return cross(sub(t[1],t[0]),sub(t[2],t[0]))
def edges(t): return [dist(u,v) for u,v in zip(t,t[1:]+t[:1])]
check(edges(tri),edges(signed))
check(edges(tri),edges([pivot,land['Lhip'],land['Rhip']]))
check(normal(signed),sub(sign(add(pivot,normal(tri))),sign(pivot)))
assert dot(normal(signed),normal(signed[::-1]))<0
print('edges, normal',edges(tri),normal(tri))
print('wrong pivot edges',edges([hip,left,right]))
print('Head to Eye',sub(eye,land['head']),'medium Eye minus original',sub(m_eye,eye))
print('midpoint displacement',dist(hip,mean([left,right])))
for start,xt,yt,end in rows:
    assert start==end and all(r[3]==0 and not r[4] for r in [start,xt,yt,end])
    check(start[2],optics['snail']['point'])
    print(start[0],xt[1],yt[1])
print('globe radius',dist(reg['cob']['point'],reg['cob']['paths'][0][0]))
# Chamber section and full-scale references use separate drawing scales.
fold=read(base/'eighteenth/configurationings.json')['folding']
refs={p['id']:p['origin'] for p in planes}
check(refs['monitor'],optics['snail']['point'])
check(refs['here-square'],datum['axleFoot'])
assert fold['physicalMount'] is None and rest['mountedSupport'] is None
white,blue,amber,red,gray='#f5f8ff','#52e4cb','#ffd37d','#ff9987','#9eb4cf'
s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 980"><rect width="1200" height="980" fill="#102337"/><g font-family="sans-serif">']
def label(x,y,t,c=white,n=16):
    s.append(f'<text x="{x}" y="{y}" fill="{c}" font-size="{n}">{t}</text>')
def line(points,c,dash='none'):
    coords=' '.join(f'{x:.3f},{y:.3f}' for x,y in points)
    s.append(f'<polyline fill="none" stroke="{c}" stroke-dasharray="{dash}" stroke-width="2" points="{coords}"/>')
def mark(p,t,c,dx=9,dy=-9):
    x,y=p
    s.append(f'<circle cx="{x}" cy="{y}" r="4.5" fill="{c}"/>')
    label(x+dx,y+dy,t,c)
label(40,46,'XXV    /    Two sacral records, one seated reference',white,28)
label(40,78,'A   •   neutral body',gray)
label(260,78,'+10° hip registration',blue)
label(530,78,'−15° head pitch after yaw',amber)
label(889,78,'P   •   fixed purchase',red)
label(40,126,'01    Plan    +X right / +Z up    ·    1200 px/u')
def plan(p): return (310+1200*(p[0]-3),335-1200*(p[2]+3.09))
line([plan(land['Rhip']),plan(land['Lhip'])],gray,'5 4')
line([plan(p) for p in tri+[pivot]],blue)
for p,t,c,x,y in [(pivot,'P',red,-6,24),(left,'L',blue,9,4),(right,'R',blue,-23,0),
                  (hip,'Hip',gray,-39,20),(mean([left,right]),'M',blue,7,-13)]:
    mark(plan(p),t,c,x,y)
label(50,201,'L → R     0.350000 u',blue)
label(50,230,'P → L and R → P     0.210357 u')
label(50,259,'Hip → M     0.014816 u')
label(630,126,'02    Side    +Z right / +Y up    ·    510 px/u')
def side(p):return (860+510*(p[2]+3.09),470-510*(p[1]-1))
line([side(p) for p in [pivot,hip,land['neck'],land['head'],eye]],gray)
line([side(p) for p in [yaw(land['neck'],10),posed(land['head'],10,15),m_eye]],amber)
line([side(back),side([3,1.1,back[2]]),side(front)],gray)
line([side(p) for p in tri+[pivot]],blue)
mark(side(pivot),'P',red,-23,-8)
mark(side(eye),'Eye',gray,10,0)
mark(side(m_eye),'medium Eye',amber,-118,4)
mark(side(land['head']),'Head',white,38,14)
mark(side(hip),'Hip',blue,33,-6)
mark(side(seat),'Seat',white,10,4)
label(630,499,'rear  −3.35',gray)
label(940,499,'front  −2.65',gray)
line([(40,530),(1160,530)],gray)
label(40,568,'03    Y,Z section    ·    76 px/u    ·    X suppressed')
def section(p):return (142+76*(p[2]+5),862-76*p[1])
for key,col in [('folded',blue),('down',amber)]:
    line([section(fold[key][i]) for i in [0,3]],col)
line([section(eye),section(refs['monitor'])],white,'4 5')
line([section([3,0,-5]),section([3,0,-1])],gray)
mark(section(refs['here-square']),'HERE',gray,-25,23)
mark(section(eye),'Eye',white,-46,-12)
mark(section(optics['pointing']['point']),'Near',white,9,34)
mark(section(refs['monitor']),'SEAM',blue,-64,-9)
mark(section(refs['table']),'Table',gray,-24,-10)
mark(section(pivot),'P',red,-24,6)
label(139,834,'Folded',blue)
label(506,791,'Down',amber)
label(650,568,'04    Apparent angles    ·    degrees')
label(650,608,'Footing',gray)
label(790,608,'XT',gray)
label(966,608,'YT',gray)
for j,(_,xt,yt,_) in enumerate(rows):
    y=650+j*44
    label(650,y,xt[0].split()[-1])
    label(790,y,f'{xt[1]:+.6f}',blue)
    label(966,y,f'{yt[1]:+.6f}',amber)
label(650,847,'STEADY restores the center on each Footing.')
label(650,879,'Physical roll 0°    /    mounting unproved',red)
label(650,925,'Bill XXV    •    hip-xxv.py    •    AT REST YELLOW',gray)
out.write_text('\n'.join(s+['</g></svg>'])+'\n')
# Positive normal points toward +Y and -Z from the folded plane.
a,b,_,d=fold['folded']
u,v=sub(b,a),sub(d,a)
n=cross(v,u)
for name,p in zip(('P','L','R','Hip','Eye'),tri+[hip,eye]):
    delta=sub(p,a)
    coords=[dot(delta,t)/dot(t,t) for t in (u,v)]
    assert all(0<k<1 for k in coords)
    print(name,coords,dot(delta,n)/sqrt(dot(n,n)))
check(mean([pivot,refs['monitor']]),mean(fold['folded']))
assert abs(dot(sub(pivot,a),n))<1e-12
assert all(dot(sub(p,a),n)>0 for p in (left,right,hip))
print('P to seam center',dist(pivot,refs['monitor']))
print('down plane miss',abs(pivot[2]-fold['down'][0][2]))
