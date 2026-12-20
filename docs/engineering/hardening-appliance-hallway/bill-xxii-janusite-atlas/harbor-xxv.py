"""Source-only Harbor sections. Run with Python 3 from any directory."""
from pathlib import Path
from math import dist, sqrt, atan2, degrees
import json

out = Path(__file__).resolve().with_suffix('.svg')
root = out.parents[4]
def read(p): return json.loads((root/p).read_text())
atlas='docs/architecture/inspectioning/machine-atlas/'
ground='priv/grounding/'
stock=read(atlas+'source-world.json')['stock']
body=read(atlas+'third/human/body-witness.json')['landmarks']
port=read(atlas+'third/measurements.json')['reinspection']['localities'][15]
g=read('docs/architecture/inspectioning/one-working-machine/fourteenth-gauge-office.json')['returnSection']
t=read(ground+'twentieth/twentieth-c-relationings.json')
law=read(ground+'twentieth/lawful-relationings.json')
fold=read(ground+'eighteenth/configurationings.json')['folding']
slate=t['slate']
table=stock['cb:table']['bounds']
chart=law['chart']
def sub(a,b): return [x-y for x,y in zip(a,b)]
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def at(a,b,u): return [x+u*(y-x) for x,y in zip(a,b)]
def B(p):
    return [v+dot(sub(p,chart['native']),axis) for v,axis in zip(chart['table'],zip(*chart['basis']))]
def inverse(p):
    return [v+dot(sub(p,chart['table']),axis) for v,axis in zip(chart['native'],chart['basis'])]
def signed(p):
    return dot(sub(p,a),n)
def uv(p):
    return [dot(sub(p,a),axis)/16 for axis in (u,v)]
def nearest(p,bounds):
    return [max(lo,min(x,hi)) for lo,x,hi in zip(bounds[0],p,bounds[1])]

a,b,c,d=fold['folded']
u,v=sub(b,a),sub(d,a)
n=[0,v[2]/4,-v[1]/4]
assert abs(dot(n,n)-1)<1e-12 and abs(dot(n,v))<1e-12
P=law['pivot']
S=t['seam']['halfSections'][0]['path'][0]
assert dist(at(P,S,.5),at(a,c,.5))<1e-12
print('P to SEAM, remainder, half',dist(P,S),4-dist(P,S),(4-dist(P,S))/2)
assert fold['physicalMount'] is None
arms={k:[body[k+x] for x in ['shoulder','elbow','wrist','fingers']] for k in 'LR'}
trace=slate['native'][0]
cuts=[]
for k,(sh,e,w,f) in arms.items():
    for p in [sh,e,w,f]:
        assert dist(inverse(B(p)),p)<1e-12
    print(k,'signed depths',*[signed(p) for p in [sh,e,w,f]])
    assert signed(sh)>0 and max(map(signed,[e,w,f]))<0
    q=signed(sh)/(signed(sh)-signed(e))
    hit=at(sh,e,q)
    assert 0<q<1 and abs(signed(hit))<1e-12 and all(0<x<1 for x in uv(hit))
    cuts.append(hit)
    print('upper arm cut',q,hit,B(hit),uv(hit))
    print('elbow to table',e[1]-table[0][1],dist(e,nearest(e,table)))
    for point in [e,f]:
        print('slate plane / trace',point[2]-slate['center'][2],dist(point,nearest(point,[trace[0],trace[2]])))
    print('slopes',*[degrees(atan2(y[1]-x[1],y[2]-x[2])) for x,y in [(e,w),(w,f),(e,f)]])
    print('tip-inlet',dist(f,port['point']))
assert dist(*cuts)>.34999999
assert g['seatBack']['bounds']==stock['cb:seat-back']['bounds']
start,end=g['fromThere'],g['towardTwo']
def clip(p,q):
    lo,hi=0,1
    for x,y,m,M in zip(p,q,*g['seatBack']['bounds']):
        s,t=sorted([(m-x)/(y-x),(M-x)/(y-x)])
        lo,hi=max(lo,s),min(hi,t)
    assert 0<lo<hi<1
    return at(p,q,lo),at(p,q,hi)
enter,leave=clip(start,end)
for x,y in zip((enter,leave),reversed(clip(end,start))): assert dist(x,y)<1e-12
print('blocked',enter,leave,dist(enter,leave),B(enter),B(leave))
course=port['course']
assert course[-1]==port['point']
print('inlet',list(map(B,course)),sum(dist(x,y) for x,y in zip(course,course[1:])),dist(course[0],course[-1]))
print('seat',law['seat'],'axle',stock['cb:square-axle']['bounds'])
import subprocess
poses=json.loads(subprocess.check_output(['node','--disable-warning=MODULE_TYPELESS_PACKAGE_JSON','--input-type=module','-e',"""
import {architecture as m} from './seventeenth-d-turn.mjs'
import {composeSeventeenthPurchase as f} from './seventeenth-purchase.mjs'
const p=f()
for(const {id} of p.footings) {
  for(const mode of ['steady','xt','yt','steady']) {
    const l=f({footing:id,mode}).lanterning
    if(l.physicalRoll!==0 || l.mount || (mode==='steady' && l.visible.some((x,i)=>x!==l.center[i])))
      throw Error('changed centered reference')
  }
}
console.log(JSON.stringify(m.anatomy.slice(0,3).map(p=>[p.id,p.landmarks])))
"""],cwd=root/'docs/architecture/inspectioning/one-working-machine'))
for name,landmarks in poses:
    for k in arms:
        sh,e,w,f=[landmarks[k+x] for x in ['shoulder','elbow','wrist','fingers']]
        q=signed(sh)/(signed(sh)-signed(e))
        hit=at(sh,e,q)
        assert 0<q<1 and all(0<x<1 for x in uv(hit))
        assert signed(sh)>0>max(map(signed,[e,w,f]))
        print(name,k,q,signed(e),signed(w),signed(f))
limit=len(t['seam']['halfSections'])
assert limit==5
for j in range(-limit,limit+1):
    x=3+2*j/limit
    assert (1.8-1e-12<=x<=4.2+1e-12)==(abs(j)<=3)
    assert abs((x-2*j/limit)-3)<1e-12

ink,muted,cyan,gold,red,blue='#edf5fc','#a2b8ce','#58e1c7','#ffc970','#ff8e8e','#94baff'
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 1450"><rect width="1280" height="1450" fill="#102235"/><g font-family="sans-serif">']
def label(x,y,t,color=ink,size=16):
    svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{t}</text>')
def line(pts,color,width=2,dash='none'):
    points=' '.join(f'{x:.3f},{y:.3f}' for x,y in pts)
    svg.append(f'<polyline points="{points}" fill="none" stroke="{color}" stroke-width="{width}" stroke-dasharray="{dash}"/>')
def mark(p,color,r=4):
    svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{color}"/>')
label(38,44,'XXV    /    Observationing Harbor    •    TWO arms through the folded reference',ink,26)
for j,(t0,col) in enumerate([('Arm chains',cyan),('Folded Apron',gold),('Slate trace',blue),('Table / Seat',muted),('Inlet',ink),('Cuts / block',red)]):
    label(40+201*j,83,t0,col,18)
def box(bounds):
    p,q=bounds
    for k in range(3):
        for i in (0,1):
            for j in (0,1):
                pt=p.copy()
                pt[k-1]=bounds[i][k-1]
                pt[k-2]=bounds[j][k-2]
                endpt=pt.copy()
                endpt[k]=q[k]
                yield [pt,endpt]
for owner in (0,1):
    x0=42+620*owner
    label(x0,131,['A    /    +X right, +Z up','B chart    /    +X′ right, +Y′ up'][owner],ink,20)
    def plan(p):
        x,y,z=B(p) if owner else p
        return (x0+70*(x-(3.7 if owner else .7)),482-70*((y-5.02 if owner else z)+5))
    for k in ('cb:table','cb:seat','cb:square-axle'):
        for edge in box(stock[k]['bounds']): line(list(map(plan,edge)),muted,1)
    line(list(map(plan,[a,b,c,d,a])),gold)
    line(list(map(plan,trace)),blue,3)
    line(list(map(plan,[P,S])),gold,2,'5 4')
    for chain in arms.values(): line(list(map(plan,chain)),cyan,3)
    for point in cuts: mark(plan(point),red)
    line(list(map(plan,course)),ink,3)
    mark(plan(course[-1]),ink)
    label(x0+323,265,'Table',muted)
    label(x0+82,238,'SEAM',gold)
    label(x0+211,247,'Inlet')
    label(x0+112,420,'Seat pan',muted)
    label(x0,501,['Section    +Z right, +Y up','Section    +Y′ right, −Z′ up'][owner],ink,19)
    def section(p):
        x,y,z=B(p) if owner else p
        return (x0+269+535*((y-5.02 if owner else z)+3),852-420*((.4-z if owner else y)-1))
    line([section(at(a,d,t0)) for t0 in (.11,.33)],gold)
    for k in ('cb:seat','cb:seat-back'):
        for edge in box(stock[k]['bounds']): line(list(map(section,edge)),muted,1)
    line(list(map(section,arms['L'])),cyan,3)
    for pt,t0,dx,dy in [(arms['L'][1],'Elbow',8,26),(arms['L'][2],'Wrist',-43,29),(arms['L'][3],'Tip',-5,-14),
                         (body['eye'],'Eye',8,-8),(body['hip'],'Hip',-37,2),(P,'P',-12,23)]:
        mark(section(pt),ink)
        x,y=section(pt)
        label(x+dx,y+dy,t0)
    line(list(map(section,[start,end])),red,1,'5 4')
    line(list(map(section,[enter,leave])),red,6)
    mark(section(cuts[0]),red,6)
    label(x0+104,538,'Gauge',red)
    label(x0+189,656,'Shoulder',cyan)
    label(x0+388,678,'Apron',gold)
    label(x0,893,'Neutral L and R overlap in section. Horizontal ×535, vertical ×420 px/u.',muted,15)
label(40,948,'Folded FOUR    /    ordered longitudinal section (u)',gold,19)
for x,y0 in [(50,258),(258,976),(976,1184)]: line([(x,986),(y0,986)],gold if x==258 else muted,4)
for x,t0 in [(50,'edge'),(258,'P'),(976,'SEAM'),(1184,'hinge')]:
    mark((x,986),ink)
    label(x-8,1014,t0)
for x,t0 in [(104,'0.733052389'),(557,'2.533895223'),(1028,'0.733052389')]:label(x,974,t0)
label(40,1067,'A → B is a chart change. White course ends at the inlet. No independent mounted outlet has been recovered.')
label(40,1104,'XT  −3    /    common axle  0    /    YT  +5     •     appointed offsets only, outside plot scale.    AT REST YELLOW',muted)
for owner in (0,1):
    x0=42+620*owner
    label(x0,1158,['Elevation    +X right, +Y up','Elevation    +X′ right, −Z′ up'][owner],ink,18)
    def elevation(p):
        x,y,z=B(p) if owner else p
        return (x0+69*(x-(3.7 if owner else .7)),1410-67*(.4-z if owner else y))
    for k in ('cb:seat','cb:table','cb:square-axle'):
        for edge in box(stock[k]['bounds']): line(list(map(elevation,edge)),muted,1)
    line(list(map(elevation,trace)),blue)
    for chain in arms.values(): line(list(map(elevation,chain)),cyan,3)
    for pt in cuts: mark(elevation(pt),red)
    mark(elevation(S),gold)
    label(x0+243,1246,'Slate trace    1.80 × 1.50 u',blue)
    label(x0+285,1301,'Table underside    A Y = 2.98',muted)
    label(x0+241,1385,'Axle    X = 3 / X′ = 6',muted)
out.write_text('\n'.join(svg+['</g></svg>'])+'\n')
# Inaugural reference only. Applying opposite vectors here is a detached control.
p1,p2=[p for p in t['pockets'] if p['room']=='rooming:pretend/01']
for p in (p1,p2):
    print(p['key'],p['halfSpans'],p['consequential'],p['receipt'],p['turn'],B(p['center']))
delta=sub(p2['center'],p1['center'])
assert abs(dist(*[p['center'] for p in (p1,p2)])-(p2['distance']-p1['distance']))<1e-12
U,V,N=p1['basis']
tamp=[-x-y for x,y in zip(U,V)]
assert abs(dot(tamp,tamp)-2)<1e-12
print('signed Tamping normal components',dot(tamp,n),-dot(tamp,n))
for row in t['bellows'][:2]:
    x,y,z=row['opening'][:3]
    print(row['angle'],dist(x,y),dist(y,z),[q['id'] for q in row['occlusions']])
