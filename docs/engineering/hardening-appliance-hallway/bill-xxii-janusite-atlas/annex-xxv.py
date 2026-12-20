"""Reproduce signed comparisons and the Annex plate with the Python standard library."""
from pathlib import Path
from itertools import product
from math import dist, sqrt, sin, cos, pi, tan, hypot
from statistics import median
import json
p=Path(__file__)
d=json.loads(p.with_suffix('.json').read_text())
prior=json.loads(p.with_name('seventh-xxv.json').read_text())
ribbon=json.loads((p.parents[4]/'docs/architecture/inspectioning/one-working-machine/operating-witness.json').read_text())['route']['ribbon']
def add(a,b,k=1):return [x+k*y for x,y in zip(a,b)]
def sub(a,b):return add(a,b,-1)
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def unit(a):return [x/hypot(*a) for x in a]
def cross(a,b):return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
def check(a,b):assert dist(a,b)<1e-9,(a,b)
def sign(a):return [a[0]+3,a[2]+5.02,.4-a[1]]
def inv(a):return [a[0]-3,.4-a[2],a[1]-5.02]
def vec(a):return [a[0],a[2],-a[1]]
def oag(a):
    x,y,z=a
    return [x,sqrt(2)*z,y-z]
def plane(origin,target,face):
    a,b,_,c=face[:4]
    u,v=sub(b,a),sub(c,a)
    n=cross(u,v)
    delta=sub(target,origin)
    k=dot(n,sub(a,origin))/dot(n,delta)
    q=add(origin,delta,k)
    uv=[dot(sub(q,a),i)/dot(i,i) for i in (u,v)]
    return q,k,uv
def finite(uv):return all(0<=z<=1 for z in uv)
def signed_cut(origin,target,face):
    pt,k,uv=plane(origin,target,face)
    q,f,g=plane(sign(origin),sign(target),list(map(sign,face)))
    check(pt,inv(q));check([k]+uv,[f]+g)
    return pt,k,uv

n=d['perch']
eye=n['optics']['eye']['from']
opening=n['eighth_reference']
for ray in ['eye','aimed_light','reciprocal_eye','upper_inherited','five_control']:
    assert n['optics'][ray]['through']==(ray in ['eye','aimed_light','reciprocal_eye'])
for face in n['aperture']:
    hit,k,uv=signed_cut(eye,opening,face)
    assert finite(uv) and 0<k<1
assert not finite(signed_cut(eye,opening,n['readable']['corners'])[2])
t=d['table']
table=t['table']['center']
zero=t['zero']
check(sub(t['point'],t['offset']),table)
x,y,z=t['offset']
w=t['angle']
check(add(table,unit([x,y*cos(w)+z*sin(w),-y*sin(w)+z*cos(w)]),-dist(zero,table)),zero)
here=d['wedging']['wedging']['here']
center=n['groundward']['here']['center']
circle=[add(table,[cos(i*pi/48),0,sin(i*pi/48)],t['table']['radius']) for i in range(97)]
print('HERE → Table, ZERO → Table, FIFTH',*[oag(v) for v in [sub(table,center),sub(table,zero),t['offset']]])
assert d['tenth']['B']['through']==list(map(sign,d['tenth']['A']['through']))
check(d['tenth']['A']['through'][1],d['bodily']['cob'])
for x in d['doors']:
    u=unit(x['bearing'])
    v=cross([0,1,0],u)
    for a in [*here,*circle]:
        delta=sub(a,table)
        check(a,add(add(add(table,u,dot(delta,u)),v,dot(delta,v)),[0,1,0],delta[1]))
        check(a,inv(sign(a)))
pocket=d['threshold'][0]
aperture=d['near'][0]
monitor=d['wedging']['wedging']['monitor']
for owner in d['owners']:
    lock=owner['prospect']
    r=lock['reference']
    u,v=lock['address']
    check(r['point'],add(add(pocket['center'],pocket['basis'][0],.3*u),pocket['basis'][1],.2*v))
    check(sign(r['point']),r['reciprocal'])
    check(r['point'],r['reciprocalReturn'])
    check(owner['lane']['anchor'],[3+u,2.4+v,-1])
    assert not owner['lane']['receipt']
    pt,k,uv=signed_cut(eye,r['point'],monitor)
    assert k>1 and not finite(uv)
    check(pt,lock['optical']['eye']['aperture']['point'])
    assert not finite(signed_cut(eye,r['point'],aperture)[2])
    q,k,uv=signed_cut(eye,r['point'],pocket['footprint'])
    check(q,r['point']);assert finite(uv)
    print('election',r['point'],r['reciprocal'],dist(eye,q),uv)
    assert not owner['camera']['available']
# Projection onto the actual NEAR Pane plane. Test finite glass separately.
for target in [d['bodily']['cob'],t['table']['cob'],d['cob_line']['original']]:
    q,k,uv=signed_cut(eye,target,aperture)
    print('NEAR',q,k,uv,finite(uv))
    assert not finite(uv)
# Shell Card 0, before fit and presentation shift. Coordinates in principal widths.
def camera(side):
    eye0=[14.5,12.5,-19]
    focus=[4.25,3.25,-2.5]
    up=[0,1,0]
    if side=='B':
        eye0=sign([2*focus[0]-eye0[0],eye0[1],2*focus[2]-eye0[2]])
        focus=sign(focus);up=vec(up)
    f=unit(sub(focus,eye0));right=unit(cross(f,up));vertical=cross(right,f)
    focal=.5/tan(43*pi/360)
    def project(q):
        a=sub(q,eye0)
        z=dot(a,f)
        assert .05<z<120
        return [focal*dot(a,right)/z,-focal*dot(a,vertical)/z,z]
    def recover(x,y,z):
        return add(add(add(eye0,f,z),right,x*z/focal),vertical,-y*z/focal)
    return project,recover
for side in 'AB':
    project,recover=camera(side)
    chart=sign if side=='B' else list
    for q in [*here,*circle,*[r['prospect']['reference']['point'] for r in d['owners']]]:
        check(recover(*project(chart(q))),chart(q))
    origin=chart(d['cob_line']['original'])
    x,y,z=project(origin)
    check(project(recover(x,y,z/2))[:2],[x,y])
    assert dist(origin,recover(x,y,z/2))>1
    print(side,'shell COB',x,y,z,'centers',project(chart(center)),project(chart(table)))
assert d['successors'][0][1]['receiver'] is None
for s in d['successors'][1]:
    assert s['opened']==1 and all(s['receiver'][k] is None for k in ['cup_placement','elected_receiver','material_acceptance','rear_frame','resounding','unbuttoning'])
quad=d['squares']
for q in quad:
    a,b=q['pivot_lower'],q['pivot_upper']
    check(a[3],b[0]);check(a[2],b[1])
    for x,y in zip(a[:2],reversed(a[2:])):
        point=add(x,sub(y,x),-x[1]/(y[1]-x[1]))
        check(point,[x[0],0,-1-1.1*tan(q['pivot']*pi/180)])
        check(point,inv(sign(point)))
    assert all(x[1]>0 for x in b)
cloth=d['owners'][0]['before']['receiving']
for x,y in zip(cloth['purchases'],cloth['transported']):
    check([dot(sub(y,cloth['collar']),basis) for basis in cloth['collarBasis']],sub(x,cloth['cup']))
    check(y,inv(sign(y)))
route=[x['point'] for x in ribbon[8:18]]
for i in [8,11]:
    section=[]
    for a,b in zip(ribbon[i]['vertices'],ribbon[i+1]['vertices']):
        k=-a[1]/(b[1]-a[1])
        assert 0<k<1
        x=add(a,sub(b,a),k)
        check(x,inv(sign(x))); section.append(x)
    print('ground section XZ',[(min(q[j] for q in section),max(q[j] for q in section)) for j in (0,2)])
sacral=quad[1]['wall'][1]
print('Valve to sacral',sub(sacral,d['valve']['flap']['site']),dist(sacral,d['valve']['flap']['site']))
print('shell',list(map(median,zip(*d['shell']))),'guarded',[median(x['reductions']) for x in d['preview']])

# PRETEND only. Carry HERE offsets to Table, then undo them point by point.
delta=sub(table,center)
trial=[add(x,delta) for x in here]
for x,y in zip(trial,here):check(sub(x,delta),y)
print('trial half span minus circle radius',dist(trial[0],trial[1])/2-t['table']['radius'])
ink,teal,rust,grey,violet='#173444','#00746b','#bd461c','#687987','#6545a4'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="1370" viewBox="0 0 1280 1370">',
     '<title>Observationing Annex • three orthographic sections, two camera views and a finite Pocket selection</title><rect width="1280" height="1370" fill="#fcfaf5"/>']
def label(x,y,s,color=ink,size=17):
    svg.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans" fill="{color}" font-size="{size}">{s}</text>')
def line(pts,color=ink,width=2,dash='none'):
    a=' '.join(f'{x:.3f},{y:.3f}' for x,y in pts)
    svg.append(f'<polyline points="{a}" stroke="{color}" stroke-width="{width}" stroke-dasharray="{dash}" fill="none"/>')
def point(pt,color=ink,name='',dx=9,dy=-8):
    x,y=pt
    svg.append(f'<circle cx="{x}" cy="{y}" r="4.5" fill="{color}"/>')
    if name:label(x+dx,y+dy,name,color,15)
def closed(ps):return ps+[ps[0]]
label(48,40,'JANUSITE    /    BILL GREEN XXV       •       OBSERVATIONING ANNEX                                          246db583    /    AT REST',teal)
label(48,92,'One Computatorium   /   two independent elections',ink,35)
for y in (116,600,1065,1320):line([(46,y),(1232,y)],grey,1)
rear=lambda q:(98+47*q[0],552-47*q[1])
side=lambda q:(1016+47*q[2],552-47*q[1])
plan=lambda q:(94+45*q[0],721-45*q[2])
for x,y,name in [(48,151,'01    Rear   /   X →   Y ↑'),(678,151,'02    Side   /   Z →   Y ↑'),(48,635,'03    Plan   /   X →   Z ↑'),(678,635,'04    Sail Cloth and Groundward   /   side')]:
    label(x,y,name,ink,21)
low,high=d['theatre']
receiver=prior['turns'][1]['turn']['plane']['corners']
for proj in [rear,side,plan]:
    ext=list(map(proj,product(*zip(low,high))))
    xs,ys=zip(*ext)
    line(closed([(min(xs),min(ys)),(min(xs),max(ys)),(max(xs),max(ys)),(max(xs),min(ys))]),grey,1,'5 5')
    for path,col,k in [(closed(n['readable']['corners']),ink,3),(closed(n['aperture'][0]),teal,3),
                       (circle,teal,3),(closed(here),grey,2),(route,rust,2),(closed(receiver),violet,2),
                       ([eye,opening],teal,2),(quad[1]['wall'],ink,2),([table,d['bodily']['cob']],ink,3)]:
        line(list(map(proj,path)),col,k)
    for foot in n['groundward']['contacts']:
        line(list(map(proj,closed(foot))),ink)
    for q in [eye,opening,table,sacral,zero,d['bodily']['cob'],n['origin']]:point(proj(q))
    for loc in d['owners']:
        x=loc['prospect']['reference']['point']
        line([proj(eye),proj(x)],rust,1,'3 3')
        point(proj(x),rust)
point(rear(n['origin']),ink,'Flat',-19,-31)
point(rear(opening),teal,'EIGHTH')
point(rear(eye),ink,'Eye',-41,-6)
point(rear(d['bodily']['cob']),ink,'COB',12,-7)
point(rear(table),teal,'Table',16,22)
point(side(sacral),ink,'sacral',-66,0)
point(side(eye),ink,'Eye',-46,-8)
point(side(zero),ink,'ZERO',-60,-10)
point(side(d['monitor']['camera']),ink,'Camera',-76,-6)
point(side(n['origin']),ink,'Flat',18,-20)
point(side(opening),teal,'EIGHTH')
point(plan(table),teal,'Table',15,-13)
point(plan(zero),ink,'ZERO',-56,-10)
point(plan(sacral),ink,'sacral',-63,21)
for door in d['doors']:
    x=door['threshold']
    line([plan(eye),plan(x)],grey,1,'2 5')
    point(plan(x),grey,door['id'][-2:],6,-5)
point(plan(d['cylinder']['threshold']),rust,'lower',-63,0)
label(50,586,'Dashed extent 8 × 8 × 8    •    purple filed FOUR',grey)
label(678,586,'Teal Eye → EIGHTH    •    orange historical Ribbon',grey)
label(50,1040,'Eight surveyed thresholds   /   HERE in grey, Table in teal',grey)
detail=lambda q:(1080+93*q[2],932-74*q[1])
line([(676,932),(1218,932)],ink)
svg.append('<defs><clipPath id="cloth"><rect x="674" y="702" width="547" height="312"/></clipPath></defs><g clip-path="url(#cloth)">')
for q in quad:
    line([detail(q['pivot_lower'][0]),detail(q['pivot_upper'][3])],grey,1,'5 4')
for path,col in [(route,rust),(quad[1]['wall'],ink),(cloth['transported'],teal)]:
    line(list(map(detail,path)),col,4)
svg.append("</g>")
point(detail(sacral),ink,'sacral',-65,-10)
point(detail(quad[1]['wall'][-1]),ink,'seam',20,24)
point(detail(route[3]),rust,'Gallery',-75,7)
point(detail(cloth['transported'][1]),teal,'Cloth',-30,-20)
point(detail(d['valve']['flap']['site']),rust,'Valve',-9,-37)
label(683,693,'Dashed lines show the three Square poses',grey,15)
label(683,1040,'+45°, 0°, −45°   /   no inferred connection across the gap',grey)
for i,sideid in enumerate('AB'):
    cx=212+380*i
    project,_=camera(sideid)
    chart=sign if i else list
    def display(q):
        x,y,_=project(chart(q))
        return cx+620*x,1190+620*y
    label(cx-154,1103,'0'+str(5+i)+'    Shell '+sideid+'   /   Card 0',ink,20)
    for shape,col,dash in [(closed(here),grey,'none'),(circle,teal,'none'),(closed(trial),rust,'4 4')]:
        line(list(map(display,shape)),col,2,dash)
label(808,1103,'07    Pocket 01   /   local u,v',ink,20)
uv=lambda a:(1000+177*a[0],1201-177*a[1])
line(list(map(uv,closed([[-.5,-.5],[.5,-.5],[.5,.5],[-.5,.5]]))))
line(list(map(uv,closed([[-.47,-.47],[.47,-.47],[.47,.47],[-.47,.47]]))),grey,1,'3 3')
for i,r in enumerate(d['owners']):
    point(uv(r['prospect']['address']),[rust,teal][i],['A','B'][i])
label(50,1300,'HERE  /  grey       Table  /  teal       PRETEND translation only  /  dashed orange',grey,16)
label(48,1352,'Signed geometry in source units    •    No placed Cup, fitted hinge, material receipt or visiting NINTH acceptance.',ink)
p.with_suffix('.svg').write_text('\n'.join(svg+['</svg>','']))
patch=d.get('5958813dfbba6fbad869a488fb4335eec77bd071')
if patch:
    assert len(patch)==len(d['owners'])==2
    for actor,ref in zip(d['owners'],patch):
        target=actor['prospect']['reference']['point']
        check(oag(sub(target,center)),[ref['across'],ref['out_by'],ref['up_by']])
        assert not ref['mounted'] and not ref['acquired'] and ref['monitor_depth'] is None
        for side,c in ref['charts'].items():
            check(c['inverse'],target)
            check(c['origin'],sign(target) if side=='B' else target)
            check(add(c['eye']['origin'],c['eye']['direction'],c['eye_range']),c['origin'])
            assert c['eye']['receiving']['inside']
for a,b in zip(d['preview'][::2],d['preview'][1::2]):
    assert a['name']==b['name'] and a['points']==b['points'] and a['prior']==b['prior']
for turn in prior['turns']:
    assert turn['turn']['plane']['corners']==receiver
