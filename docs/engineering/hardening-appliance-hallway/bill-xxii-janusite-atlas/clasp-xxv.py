"""Compare retained Road, Collar and finite FOUR. No state transition."""
import json
from math import atan2, degrees, dist
from pathlib import Path
from itertools import product

out = Path(__file__).resolve().with_suffix('.svg')
root = out.parents[4]
def read(path): return json.loads(path.read_text())
data = read(out.parent/'reciprocal-workshop/rooming-collar-caging-witness.json')
lesson = read(out.parents[1]/'bill-xxii-teacher-student-passage/verification.json')
g = root/'priv/grounding'
fit = read(g/'twentieth/lawful-relationings.json')['piece']['fittings']
cam = read(g/'twentieth/twentieth-c-relationings.json')['tongue']['cup']['centers']['camera']
eye = fit['human-bearing'][0][0]
doors = read(g/'eighteenth/responsive-registration.json')['doors']
pan = read(root/'docs/architecture/inspectioning/machine-atlas/source-world.json')['stock']['cb:seat']['bounds']
def B(p): return [p[0]+3,p[2]+5.02,.4-p[1]]
def inv(p): return [p[0]-3,.4-p[2],p[1]-5.02]
def vec(p): return [p[0],p[2],-p[1]]
def dot(p,q): return sum(x*y for x,y in zip(p,q))
def sub(p,q): return [x-y for x,y in zip(p,q)]
def step(p,v,t): return [x+t*y for x,y in zip(p,v)]
def check(p,q): assert dist(p,q)<1e-10,(p,q)
def angle(v,u): return degrees(atan2(v[2]*u[0]-v[0]*u[2],v[0]*u[0]+v[2]*u[2]))
def cut(p,v,f):
    u,w,n = f['basis']
    t = dot(sub(f['center'],p),n)/dot(v,n)
    q = step(p,v,t)
    check(B(q),step(B(p),vec(v),t))
    r = sub(q,f['center'])
    return t,dot(r,u),dot(r,w)
for name in ['teacher','student']:
    s = lesson[name]['signed']
    assert lesson[name]['turn']==0 and lesson[name]['needle_loading']['standing']=='refused'
    for p,q in zip(s['A']['receiver']['corners'],s['B']['receiver']['corners']):
        check(B(p),q)
tests = data['tests']
assert len(tests)==6 and len(doors)==8
sections = []
for t in tests:
    f,c,r = t['receiving_FOUR'],t['local_cup_to_collar'],t['receiving_purchase']
    u,w,n = f['basis']
    road = t['road']['path']
    check(road[-1],f['center'])
    for p,q in zip(f['corners'],t['corners_B']): check(B(p),q)
    for p,(a,b) in zip(f['corners'],[(-2,-2),(2,-2),(2,2),(-2,2)]):
        check(p,step(step(f['center'],u,a),w,b))
    tail = sub(road[-1],road[-2])
    check(cut(road[-2],tail,f),[1,0,0])
    purchase = angle(tail,u)
    check([purchase]*2,[r['signedTailPurchase'][k] for k in 'AB'])
    prev = r['precedingPlanePurchase']['charts']
    check([angle(prev['A']['inherited'],u)]*2,[prev[k]['signedDegrees'] for k in 'AB'])
    for a,b in zip(c['collarBasis'],f['basis']): check(a,b)
    for j,p in enumerate(fit['sail'][0][:4]):
        check(p,c['purchases'][j])
        q = c['collar']
        for axis,x in zip(f['basis'],sub(p,c['cup'])): q = step(q,axis,x)
        check(q,c['transported'][j])
        check(inv(B(q)),q)
        check([dot(sub(q,c['collar']),e) for e in f['basis']],sub(p,c['cup']))
        check(p,c['recovered'][j])
        assert q[2]>max(cam[2],eye[2],pan[1][2])
    gap = [dot(sub(f['center'],p),n) for p in c['transported']]
    assert min(gap)>0 and max(gap)-min(gap)<1e-10
    hits = []
    for j,d in enumerate(doors,1):
        k,x,y = cut(eye,d['bearing'],f)
        if k>0 and max(abs(x),abs(y))<=2: hits.append(j)
    for origin in [eye,cam]:
        vals = [dot(sub(p,f['center']),n) for p in [origin,*product(*zip(*pan))]]
        if origin == eye:
            assert max(vals)<0
            continue
        # Enclose the whole perspective image of the pan on this plane.
        cuts = [cut(origin,sub(p,origin),f) for p in product(*zip(*pan))]
        assert all(0<a<1 for a,_,_ in cuts)
        passes = max(abs(v) for _,x,y in cuts for v in (x,y))<=2
        assert passes == (len(sections) in (0,4,5))
        assert passes or min(y for _,_,y in cuts)>2
        sections.append(cuts)
        print('pan section',origin,[(min(col),max(col)) for col in zip(*cuts)])
    print(t['owner'],t['mode'],*(round(x,7) for x in
          [purchase,prev['A']['signedDegrees'],c['signedDegrees'],gap[0]]),hits)

ink,road_c,cloth_c,face_c,pan_c = '#172d41','#a54325','#00776d','#4657ac','#b37709'
svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 1000" width="1280" height="1000">',
       '<rect width="100%" height="100%" fill="#faf8f1"/>']
def label(x,y,s,color=ink,size=17):
    svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" font-family="DejaVu Sans">{s}</text>')
def line(points,color,width=3):
    xy = ' '.join(f'{x:.3f},{y:.3f}' for x,y in points)
    svg.append(f'<polyline points="{xy}" stroke="{color}" stroke-width="{width}" fill="none" stroke-linejoin="round"/>')
label(40,50,'XXV    /    CLASPING                                     Road to receiving FOUR',ink,30)
for j,(name,color) in enumerate([('Ordered Road',road_c),('Transported Cloth',cloth_c),('Receiving plane',face_c),('Camera → pan',pan_c)]):
    label(40+300*j,92,name,color,20)
for j,title in enumerate(['A   +X right   +Z up','B   +X′ right   +Y′ up','Elevation   +X right   +Y up','Section   +U right   +V up']):
    label(34+310*j,137,title)
for row,i in enumerate([0,4,3]):
    t = tests[i]
    y = 176+258*row
    label(35,y,f"{t['owner']}   /   {t['mode']}       Tail {t['receiving_purchase']['signedTailPurchase']['A']:+.4f}°")
    f = t['receiving_FOUR']
    for j in range(3):
        def plot(p):
            x,h,z = p
            if j==1: x,z,_ = B(p); x-=3; z-=5.02
            return 174+j*310+41*(x-4),y+120-41*((h-1.63) if j==2 else (z+1.8))
        for points,color in [(f['corners'],face_c),(t['local_cup_to_collar']['transported'],cloth_c),(t['road']['path'],road_c)]:
            line(list(map(plot,points if color==road_c else points+points[:1])),color)
        x0,y0 = plot(f['center'])
        svg.append(f'<circle cx="{x0}" cy="{y0}" r="5" fill="{road_c}"/>')
    def section(x,v): return 1088+36*x,y+150-36*v
    line([section(x,v) for x,v in [(-2,-2),(2,-2),(2,2),(-2,2),(-2,-2)]],face_c)
    for k,(_,x,v) in enumerate(sections[i]):
        for bit in [1,2,4]:
            if k & bit:
                line([section(x,v),section(*sections[i][k^bit][1:])],pan_c,2)
    label(1006,y,'FULL' if i!=3 else 'ABOVE',pan_c)
    line([(35,y+240),(1245,y+240)],'#d4d5ca',1)
label(35,966,'41 px/u   •   section 36 px/u   •   B elevation uses −Z′ up   •   dot = Tail    /    retained comparisons only     AT REST YELLOW')
out.write_text('\n'.join(svg+['</svg>','']))

for key in ['lesson_offer','independently_elected_progress_offer']:
    offer = lesson[key]
    assert offer['order']==['light','eye'] and not offer['includesSection'] and offer['receipt'] is None
for owner in ['teacher','student']:
    saved = lesson[owner]['signed']['A']['receiver']
    f = dict(center=saved['origin'],basis=saved['basis'])
    for origin in [cam,eye]:
        cuts = [cut(origin,sub(p,origin),f) for p in product(*zip(*pan))]
        assert max(dot(sub(p,f["center"]),f["basis"][2]) for p in [origin,*product(*zip(*pan))])<0
        print(owner,origin,[(min(col),max(col)) for col in zip(*cuts)])
