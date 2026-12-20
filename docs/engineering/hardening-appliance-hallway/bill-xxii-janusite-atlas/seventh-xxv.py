"""Signed comparison, with no new source points or mounting rule."""
from pathlib import Path
import json
from math import dist, degrees, atan2, sqrt
p = Path(__file__)
d = json.loads(p.with_suffix('.json').read_text())
e = json.loads(p.with_name('engage-xxv.json').read_text())
stock = json.loads((p.parents[4]/'priv/grounding/twentieth/lawful-relationings.json').read_text())
squares = {q['id']:q['boundary'] for q in stock['squares'] if 'boundary' in q}
ground = squares['grounded-HERE']
monitor = squares['monitor-FOUR-projected-HERE']
f,t = d['turns']
q = t['turn']['plane']
u,v,n = q['basis']
h = q['center']
zero = t['turn']['groundwardZero']
def sub(a,b): return [x-y for x,y in zip(a,b)]
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def add(a,b,k=1): return [x+k*y for x,y in zip(a,b)]
def B(a): return [a[0]+3,a[2]+5.02,.4-a[1]]
def A(a): return [a[0]-3,.4-a[2],a[1]-5.02]
def check(a,b): assert dist(a,b)<1e-10,(a,b)
def along(a): return dot(sub(a,h),n)
def local(a): return [dot(sub(a,h),w) for w in (u,v,n)]
def inside(a):
    x,y,z=local(a)
    return abs(z)<1e-10 and max(abs(x),abs(y))<=2+1e-10
assert not f['receiver']['gauge'] and t['receiver']['gauge']
assert f['section']['roadRegistration']==t['section']['roadRegistration']
assert f['section']['revision']!=t['section']['revision']
assert d['join']['physical_join_point'] is None
for r in (f,t):
    assert r['origin']['A']['purchase'] is None and r['origin']['A']['door']=='ROOMING/01'
    assert r['tip']['address'][0]==r['turn']['index']
    check(r['tip']['point'],h)
    check(r['tip']['reciprocal'],B(h))
    for side in 'AB':
        assert d['zero'][side]['zero']['qualified']
        rows=r['wall'][side]
        assert rows[0]['wall']==rows[2]['wall']==f['wall'][side][0]['wall']
        c=r['corners'][side]
        assert len(c['local_registrations'])==4 and c['mounted_registration'] is None
        for x,y in zip(c['circuit'],[0,3,2,1,0]):
            check(A(x) if side=='B' else x,q['corners'][y])
    for k,path in r['collar']['A'].items():
        for a,b in zip(path,r['collar']['B'][k]): check(B(a),b)
    assert r['collar']['A']['ytToXt']==r['collar']['A']['xtTowardYt'][::-1]
    for y in r['back']['receivers']:
        assert y['directed'] and y['seat_forward']['parameter']<0 and y['seat_return']['parameter']>1
        assert not y['seat_forward']['inside']
        check(y['target'],y['target_return'])
assert all(inside(a) for a in q['corners'])
assert not inside(add(h,u,2.01)) and not inside(zero)
assert all(not inside(x) for x in ground+monitor)
assert all(not inside(x) for x in t['back']['wedgings'][0])
check(t['road'][-1],h)
for a,b in zip(t['road'],d['zero']['A']['bar']['points']): check(a,b)
for a,b in zip(t['road'],d['zero']['B']['bar']['points']): check(a,A(b))
for a,b in zip(d['edges'][:5],d['edges'][5:]):
    for x,y in zip(a['points'],b['points']): check(B(x),y)
for g in d['guarded']:
    for x,y in zip(g['corners'],d['edges'][2]['points']): check(x,y)
for phase,other in zip(d['passage']['A']['phases'],d['passage']['B']['phases']):
    for name in ('inside','outside'):
        for x,y in zip(phase[name],other[name]):
            check(x,A(y))
            assert (2.1<=x[0]<=3.9 and 1.65<=x[1]<=3.15)==(name=='inside')
cloth=t['cloth']['receiving']
for x,y,z in zip(cloth['transported'],e['cloth_in_B'],cloth['purchases']):
    check(B(x),y)
    check([dot(sub(x,cloth['collar']),j) for j in (u,v,n)],sub(z,cloth['cup']))
for moving,fixed in d['folds']:
    check(fixed[1],d['folds'][0][1][1])
    for i in [0,2]: assert abs(dist(moving[i],moving[1])-6)<1e-10
def oag(x):
    out=x[2]/d['axes']['out'][2]
    up=x[1]-out*d['axes']['out'][1]
    check(add(add([x[0],0,0],d['axes']['out'],out),d['axes']['up'],up),x)
    return [x[0],out,up]
tail=sub(h,t['road'][-2])
print('Tail angle',degrees(atan2(tail[2]*u[0]-tail[0]*u[2],tail[0]*u[0]+tail[2]*u[2])))
print('signed to FOUR',list(map(along,[zero,*ground[:2],*cloth['transported']])))
print('local ZERO',local(zero),'OAG road/toes',oag(sub(h,t['road'][0])),oag(sub(*reversed(t['toes']))))
print('overhead',oag(sub(h,q['corners'][2])))
print('upper and lower',t['corners']['B']['circuit'])

ink,teal,rust,grey,violet='#18394a','#007a72','#b44116','#73818b','#65449b'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="1130" viewBox="0 0 1200 1130">',
     '<title>Bill XXV • SEVENTH • signed registration studies</title><rect width="1200" height="1130" fill="#fbfaf6"/>']
def label(x,y,s,color=ink,size=17):
    svg.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans" fill="{color}" font-size="{size}">{s}</text>')
def line(pts,color=ink,width=2,dash='none'):
    a=' '.join(f'{x:.3f},{y:.3f}' for x,y in pts)
    svg.append(f'<polyline points="{a}" stroke="{color}" stroke-width="{width}" stroke-dasharray="{dash}" fill="none"/>')
def point(pt,color=ink,name='',dx=10,dy=-8):
    x,y=pt
    svg.append(f'<circle cx="{x}" cy="{y}" r="5" fill="{color}"/>')
    if name: label(x+dx,y+dy,name,color,15)
def closed(ps): return ps+[ps[0]]
label(45,40,'JANUSITE    /    BILL GREEN XXV      •      SEVENTH                                        a4e3de49     /     20 DEC 2026',teal)
label(45,88,'Where the Receiver stands',ink,36)
for y in [112,554,996]:line([(45,y),(1155,y)],grey,1)
for x,y,name in [(45,150,'01    Rear approach   /   X →   Y ↑'),(630,150,'02    Side   /   Z →   Y ↑'),(45,592,'03    A plan   /   X →   Z ↑'),(630,592,'04    B plan   /   X′ →   Y′ ↑')]:
    label(x,y,name,ink,21)
rear=lambda a:(94+70*a[0],497-70*a[1])
side=lambda a:(936+60*a[2],475-60*a[1])
# Equal plan scales for lengths and angles
plan=lambda a:(71+56*a[0],680-56*a[2])
bp=lambda a:(632+56*(a[0]-3),680-56*(a[1]-5.02))
seat=t['back']['wedgings']
bar=d['seam']
road=t['road']
eye=t['eye']['A']['eye']
pickup=t['receiver']['seventh']['a']
door=d['passage']['A']['door_boundary']
pocket=t['back']['receivers'][1]['corners']
for proj in [rear,side,plan]:
    for pts,col,w in [(ground,grey,2),(monitor,grey,2),(door,violet,2),(bar,teal,5),
                      (road,ink,3),(closed(cloth['transported']),rust,3),(closed(q['corners']),teal,3),
                      (closed(pocket),violet,2),(seat[0],ink,2),(seat[1],ink,2)]:
        line(list(map(proj,pts)),col,w)
    for origin in [eye,pickup]:line([proj(origin),proj(h)],rust,2,'5 5')
    for x in [zero,stock['seat'],stock['pivot'],cloth['collar'],pickup,h]: point(proj(x))
for x,name in zip([ground[0],monitor[3],monitor[2],ground[1]],['XT','UL','YT turn','YT']):
    point(rear(x),rust,name,10,15 if x[1]==0 else -10)
line([rear(ground[0]),rear(monitor[2])],rust,2,'6 6')
line([rear(monitor[2]),rear(ground[1]),rear(ground[0])],rust,2,'6 6')
label(50,541,'Dashed circuit comparison  •  lower and upper sources differ',grey,15)
for a,name,dx,dy in [(pickup,'SEVENTH',-95,-14),(zero,'ZERO',12,17),(stock['seat'],'Seat',-77,18),
                     (stock['pivot'],'sacral',-91,-6),(cloth['collar'],'Collar',-75,37),(h,'Tail',10,-10)]:
    point(side(a),ink,name,dx,dy)
label(630,541,'Sightlines dashed  •  ordered Road solid  •  Cloth orange',grey,15)
for proj in [plan,lambda a:bp(B(a))]:
    line([proj(add(h,u,i)) for i in [-2.45,3.35]],teal,1,'5 5')
    point(proj(h),teal,'FOUR',10,-9)
    point(proj(zero),ink,'ZERO',-60,17)
    point(proj(stock['groundward']),ink,'axle',9,20)
    point(proj(cloth['collar']),rust,'Cloth',-54,28)
    line(list(map(proj,bar)),teal,4)
    line(list(map(proj,road)),ink,3)
w=e['variants'][1]
for pts,col in [(w['screen'],rust),(w['section'],violet),(e['cloth_in_B'],rust)]:
    line(list(map(bp,closed(pts))),col,3)
point(bp(w["ninth"]["perch"]),violet,"NINTH",-50,-14)
line([bp(w["ninth"]["rail"][key]) for key in ["from","toward"]],ink,3)
line([bp(w['visit']['rays']['eye']['origin']),bp(w['tail'])],rust,2,'5 5')
point(bp(w['tail']),rust)
label(48,983,'Bar and SEAM at Z −1   /   purple Door and Pocket 02',grey,15)
label(628,983,'Independent B at 30°   /   Screen orange, section purple',grey,15)
label(45,1031,'FOUR    LL → UL → UR → LR → LL      •      signed ground cut at local height −1.63      •      lower edge at Y −0.37')
label(45,1066,'ZERO    2.242134 from receiver plane      /      Cloth    2.891144 from receiver plane',teal,19)
label(45,1101,'PRETEND ONLY     •     No common mount, loaded passage or material receipt established.',grey)
p.with_suffix('.svg').write_text('\n'.join(svg+['</svg>','']))

# Finite receiver and independent Screen diagonals against the actual survey Door.
doors=json.loads((p.parents[4]/'priv/grounding/eighteenth/responsive-registration.json').read_text())['doors']
def cross(a,b):
    return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
def cuts(a,b,door):
    x,y,_,z=door
    i,j=sub(y,x),sub(z,x)
    normal=cross(i,j)
    den=dot(normal,sub(b,a))
    assert abs(den)>1e-10
    k=dot(normal,sub(x,a))/den
    hit=sub(add(a,sub(b,a),k),x)
    return [k]+[dot(hit,s)/dot(s,s) for s in (i,j)]
for name,face in [('FOUR',q['corners']),('Screen',list(map(A,w['screen'])))]:
    for i in (0,1):
        hits=[]
        a,b=face[i],face[i+2]
        for door in doors:
            pts=door['points'][:4]
            k=cuts(a,b,pts)
            other=cuts(B(a),B(b),list(map(B,pts)))
            assert all(0<=x<=1 for x in k)==all(0<=x<=1 for x in other)
            assert dist(k,other)<1e-10*max(1,*map(abs,k))
            if all(0<=x<=1 for x in k): hits.append((door['id'],k))
        assert not hits
        print(name,i,hits)
