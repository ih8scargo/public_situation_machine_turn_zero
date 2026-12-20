"""Two hypothetical rooms. No sensor, storage of personal choices or operative command."""
from pathlib import Path
from math import pi, sin, cos, radians, dist, hypot, sqrt, isfinite
from statistics import median
import json,sys
def trace(*args):
    if '--stick' not in sys.argv: print(*args)

path=Path(__file__)
d=json.loads(path.with_suffix('.json').read_text())
atlas=json.loads(path.with_name('annex-xxv.json').read_text())
def add(a,b,f=1):return [x+f*y for x,y in zip(a,b)]
def sub(a,b):return add(a,b,-1)
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def cross(a,b):return [a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
def unit(v):
    m=hypot(*v)
    if not isfinite(m) or m<1e-10: raise ValueError('singular direction')
    return [x/m for x in v]
def check(a,b):assert len(a)==len(b) and dist(a,b)<1e-9,(a,b)
def B(q):return [q[0]+3,q[2]+5.02,.4-q[1]]
def A(q):return [q[0]-3,.4-q[2],q[1]-5.02]
def signed_v(v):return [v[0],v[2],-v[1]]
def oag(v):
    x,y,z=v
    return [x,sqrt(2)*z,y-z]
def inverse(v):
    x,out,up=v
    return [x,up+out/sqrt(2),out/sqrt(2)]
def expand(basis,x):
    return [dot(row,x) for row in zip(*basis)]
def coords(basis,v):return [dot(k,v) for k in basis]
def refuse(fn):
    try: fn()
    except ValueError: return
    raise AssertionError('unexpected acceptance')
def registered(origin,forward,up,scale):
    if not isfinite(scale) or scale<=0:raise ValueError('elect positive scale')
    f=unit(forward)
    x=unit(cross(up,f))
    axes=[x,cross(f,x),f]
    def place(q):return add(origin,expand(axes,sub(q,seat)),scale)
    def recover(q):return [a+b/scale for a,b in zip(seat,coords(axes,sub(q,origin)))]
    return place,recover
def incidence(eye,ray,center,u,v,half):
    n=unit(cross(u,v));den=dot(n,ray)
    if abs(den)<1e-10:raise ValueError('no unique crossing')
    k=dot(sub(center,eye),n)/den
    if k<=0:raise ValueError('behind or at Eye')
    hit=add(eye,ray,k)
    uv=coords([u,v],sub(hit,center))
    if any(abs(x)>h+1e-10 for x,h in zip(uv,half)):raise ValueError('outside')
    return hit,uv
def depth(eye,ray,r):
    if r is None or not isfinite(r) or r<=0:raise ValueError('choose a range or plane')
    return add(eye,unit(ray),r)
def restore(saved,identity):
    if saved['identity']!=identity:raise ValueError('re-elect changed registration')
    return saved['pose']
def gauge_pose(x):
    return [x[k] for k in ('side','up','tangent')]
def gauge_check(row):
    r,g=row['road_pose'],row['gauge_pose']
    o=r['origin'];p=row['road_point']['a']
    check(p,A(row['road_point']['b']))
    for frame in [g,r]:
        x,y,z=gauge_pose(frame)
        check(cross(x,y),z)
        check([hypot(*a) for a in [x,y,z]],[1]*3)
    # Passive coordinate conversion, keeping the world separation.
    def convert(local):
        return coords(gauge_pose(g),sub(add(o,expand(gauge_pose(r),local)),g['origin']))
    for world in [o,p,*row['road_segment'],*g['section']]:
        local=coords(gauge_pose(r),sub(world,o))
        at=convert(local)
        check(add(g['origin'],expand(gauge_pose(g),at)),world)
        check(coords(list(map(signed_v,gauge_pose(g))),sub(B(world),B(g['origin']))),at)
    delta=sub(p,o)
    check(inverse(oag(delta)),delta)
    w=row['displacement_components']['ordered']
    check(oag(delta),[w['across'],w['out_by'],w['up_by']])
    assert row['station_arrival'] is None and row['filed_section_comparison']['distinctContacts']==0
    return convert([0,0,0]),oag(delta)
def frame_record(owner,turn,scale,yaw):
    tick=turn['ticks'][0]['source']
    return dict(owner=owner['owner'],layout=d['layout'],source=d['source'],scale=scale,yaw=yaw,
        origin=seat,eye=eye,pocket=owner['selection']['pocket'],address=owner['selection']['address'],
        file=tick['file'],term=tick['authored_revision'],road=tick['road_revision'],turn=turn['index'],
        opening=turn['opening'],receiver=turn['source'],phase=turn['phase'],authority='synthetic comparison')
owners=sorted(d['owners'],key=lambda x:x['owner'])
seat=atlas['tenth']['A']['human']['seat']
up=[0,1,0]
eye=atlas['monitor']['eye']['origin']
zero=atlas['tenth']['A']['zero']
foot=atlas['tenth']['A']['human']['groundward']
sacral=atlas['tenth']['A']['human']['sacral']
table=atlas['table']['table']['center']
near=atlas['threshold'][0]
center=near['center']
direction=unit(sub(center,eye))
monitor=d['flats']['toward']
origin=monitor['center']
assert d['half']['extent']==-.5
for q in d['flats']['points']:check(q['returned'],q['original'])
for scale in [0,-1,float('nan')]:refuse(lambda:registered(seat,direction,up,scale))
refuse(lambda:registered(seat,up,up,1))
samples=[]
for actor,scale,yaw,range_m in zip(owners,[.3048,.5],[0,90],[.4,.6]):
    theta=radians(yaw)
    pose=dict(origin=[0,0,0],forward=[sin(theta),0,cos(theta)],up=up,scale=scale)
    place,recover=registered(**pose)
    target=actor['selection']['charts']['A']['origin']
    check(B(target),actor['selection']['charts']['B']['origin'])
    check(target,incidence(eye,sub(target,eye),center,*near['basis'][:2],near['halfSpans'])[0])
    refuse(lambda:incidence(eye,sub(target,eye),origin,*monitor['basis'][:2],[2,2]))
    w=actor['turns'][0]['wharf']
    cup=w['cup']
    check(sub(cup,seat),w['from_seat'])
    check(add(seat,inverse(oag(w['from_seat']))),cup)
    # Parallel PRETEND on Monitor. An Eye ray to Cup goes backward.
    image=incidence(cup,[0,0,1],origin,*monitor['basis'][:2],[2,2])[0]
    refuse(lambda:incidence(eye,sub(cup,eye),origin,*monitor['basis'][:2],[2,2]))
    # A separately specified test display is normal to the Pocket center bearing.
    e=place(eye);normal=unit(sub(place(center),e))
    right=unit(cross(up,normal));c=add(e,normal,range_m)
    hit,uv=incidence(e,sub(place(target),e),c,right,up,[.26,.15])
    check(recover(depth(e,sub(hit,e),dist(e,place(target)))),target)
    refuse(lambda:depth(e,sub(hit,e),None))
    for ray in [right,sub(e,c),sub(add(c,right,.27),e)]:
        refuse(lambda:incidence(e,ray,c,right,up,[.26,.15]))
    # THREE + THREE and FOUR + FOUR. Native near direction about Seat for this trial.
    marks=[add(seat,direction,i) for i in [-4,-3,0,3,4]]
    check([dist(place(a),place(b))/scale for a,b in zip(marks,marks[1:])],[1,3,3,1])
    for t in actor['turns']:
        identity=frame_record(actor,t,scale,yaw)
        saved=json.loads(json.dumps(dict(identity=identity,pose=pose)))
        assert restore(saved,identity)==pose
        for k in identity:refuse(lambda:restore(saved,{**identity,k:None}))
        r=t['receiver']
        assert t['opening']==1 and r['cup_placement'] is None and r['elected_receiver'] is None
        assert bool(t['centered'])==(t['index']==2)
        assert t['section']['revision']==t['ticks'][0]['source']['authored_revision']
        for tick in t['ticks']:
            result=gauge_check(tick)
            if t['index']==2 and actor is owners[0]:trace('Gauge origin, tick OAG',result)
        for q in [*marks,eye,cup,image,target,table,zero,sacral,foot,*t['road'],*t['plane']['corners'],*t['cloth']['transported']]:
            check(recover(place(q)),q);check(B(recover(place(A(B(q))))),B(q))
    trace(actor['owner'],'room',place(target),'range',dist(place(target),e),'display',uv,'Cup',place(cup),'image',place(image))
    samples.append((actor,scale,yaw,place,target,marks,uv))
trace('cup OAG',oag(sub(cup,seat)),dist(cup,seat),'image',image,'station',dist(cup,image))
trace('EIGHT center',[(x+y)/2 for x,y in zip(*atlas['theatre'])])
# Compare a ruler laid through the Seat with the actual axis-aligned EIGHT.
lower,upper=atlas['theatre']
edges=[(bound[i]-seat[i])/direction[i] for bound in [lower,upper] for i in (0,2)]
trace('Seat-line interval',max(x for x in edges if x<0),min(x for x in edges if x>0))
assert marks[0][0]<lower[0]<marks[1][0]
assert all(all(a<=x<=b for a,x,b in zip(lower,q,upper)) for q in marks[1:])
stock=json.loads((path.parents[4]/'docs/architecture/inspectioning/machine-atlas/source-world.json').read_text())['stock']['cb:monitor']['bounds']
assert all(a<=x<=b for a,x,b in zip(stock[0],image,stock[1]))
trace('monitor box',stock)

# The two descriptions differ by a rigid change of origin and a unit conversion.
patch=d.get('5dd2cd54c30616da41a5d4913e6c3ff107a1c407')
if patch:
    for sample,item in zip(samples,patch):
        actor,scale,yaw,place,target,marks,uv=sample
        assert actor['owner']==item['owner']
        for field,ratio in [('full',1),('half',.5)]:
            value=item[field]
            m={'ft':.3048,'m':1}[value['unit']]
            check([value['six']*m],[6*scale])
            x=add(eye,sub(target,eye),ratio)
            for side,read in value['charts'].items():
                check(read['inverse'],x)
                check(read['native'],B(x) if side=='B' else x)
                u,v,w=read['room']
                local=[u,-w,v] if side=='B' else [u,v,w]
                a=radians(yaw)
                rotated=expand([[cos(a),0,-sin(a)],up,[sin(a),0,cos(a)]],local)
                check(add(place(eye),rotated,m),place(x))
                hit=item['cups'][side]['hit']
                assert hit['inside'] and hit['parameter']<0
                check(hit['point'],(B if side=='B' else list)(add(seat,sub(cup,seat),hit['parameter'])))
                assert item['cups'][side]['placement'] is None

# A04's angular address is independent of the Road station.
source=path.parents[4]/'docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json'
g=json.loads(source.read_text())['gauge']
finished=atlas['annex']['optics']['finished_table']
assert g['particular']['mountTransform'] is None
for i in g['reading']['addresses']:
    a=i*pi/48
    radial=[cos(a),0,-sin(a)]
    at=[row['overlay'][i] for row in g['references']]
    check([dot(sub(q,at[1]),radial) for q in at],[-.5,0,.5])
    for row,q in zip(g['references'],at):
        _,y,z=row['points'][i]
        check(add(finished,[z,0,-y]),q)
        check(A(B(q)),q)
        for actor in owners:
            for turn in actor['turns']:
                for tick in turn['ticks']:
                    frame=tick['road_pose']
                    v=coords(gauge_pose(frame),sub(q,frame['origin']))
                    check(add(frame['origin'],expand(gauge_pose(frame),v)),q)
                    check(coords(list(map(signed_v,gauge_pose(frame))),sub(B(q),B(frame['origin']))),v)
    if i==12:trace('station 12',at)

# Optional desk calculation. No writes, no remembered user input.
import sys
if '--stick' in sys.argv:
    print('PRETEND • Desk calculation only. Leave a prompt empty to decline.')
    def ask(prompt):
        s=input(prompt+' ').strip()
        if not s:
            print('Declined. No selection saved.');sys.exit(0)
        return s
    try:
        name=ask('Example native course (alpha or beta)')
        actor=next(a for a in owners if a['owner']==name)
        unit_name=ask('Physical unit (m, ft, yd)')
        if unit_name not in ('m','ft','yd'): raise ValueError('Unknown unit')
        length=float(ask('Length of the full SIX in that unit'))
        angle=float(ask('Heading in degrees from room +Z toward +X for the directed stick'))
        if not isfinite(angle):raise ValueError('Invalid heading')
        from math import atan2
        yaw=radians(angle)-atan2(direction[0],direction[2])
        forward=[sin(yaw),0,cos(yaw)]
        place,recover=registered([0,0,0],forward,up,length/6)
        print('Seat-relative XYZ in',unit_name,'• level stick • unit per extent',length/6)
        for label,q in [('HERE end',marks[1]),('Seat',seat),('OVER ACROSS end',marks[3]),('Sample Pocket',actor['selection']['charts']['A']['origin']),('Table',table),('Sample filed FOUR center',actor['turns'][1]['plane']['center'])]:
            check(recover(place(q)),q)
            print(label,*(round(z,6) for z in place(q)))
        print('Comparison only. No selection saved.');sys.exit(0)
    except (ValueError,StopIteration,OverflowError):
        sys.exit('Check example, unit, positive finite length and heading. No selection saved.')

ink,green,red,grey,purple='#173649','#007567','#b1411a','#657783','#6843a2'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1300" height="1420" viewBox="0 0 1300 1420">',
     '<title>Both Tuple Ships in one Snail House • signed desk trial</title><rect width="1300" height="1420" fill="#faf9f4"/>']
def txt(x,y,s,col=ink,n=17):
    svg.append(f'<text x="{x}" y="{y}" font-family="DejaVu Sans" fill="{col}" font-size="{n}">{s}</text>')
def line(pts,col=ink,w=2,dash='none'):
    a=' '.join(f'{x:.2f},{y:.2f}' for x,y in pts)
    svg.append(f'<polyline points="{a}" stroke="{col}" stroke-width="{w}" stroke-dasharray="{dash}" fill="none"/>')
def mark(pt,col=ink,name='',dx=8,dy=-9):
    x,y=pt
    svg.append(f'<circle cx="{x}" cy="{y}" r="4.6" fill="{col}"/>')
    if name:txt(x+dx,y+dy,name,col,15)
def closed(ps):return ps+[ps[0]]
def ring(center,r):
    return [add(center,[cos(i*pi/40),0,sin(i*pi/40)],r) for i in range(81)]
txt(46,43,'JANUSITE     /     BILL GREEN XXV                                      70888449     /     AT REST     /     HYPOTHETICAL UNITS',green)
txt(46,96,'One Snail House   /   two local Returns',ink,39)
for y in [118,711,1130,1362]:line([(44,y),(1256,y)],grey,1)
line([(650,143),(650,1109)],grey,1)
txt(46,146,'PLAN    +X →    +Z ↑      •      common native extent, independent headings and scales',grey,16)
box=[[.5,0,-6.5],[8.5,0,-6.5],[8.5,0,1.5],[.5,0,1.5]]
n=atlas['perch']
for i,(o,scale,yaw,place,target,marks,uv) in enumerate(samples):
    cx=330+i*640
    txt(cx-274,187,['A    /    alpha      1 ft per extent','B    /    beta      0.50 m per extent'][i],ink,23)
    txt(cx-274,218,'Room frame yaw %d°     •     SIX = %.4g m     •     EIGHT = %.4g m'%(yaw,6*scale,8*scale),grey)
    roomcenter=place([4.5,0,-2.5])
    def plan(q):
        x,y,z=sub(place(q),roomcenter)
        return cx+x*47/scale,455-z*47/scale
    def side(q):return cx+69+46*q[2],1066-36*q[1]
    last=o['turns'][1]
    road=last['road']
    gauge=last['ticks'][0]['gauge_pose']['section']
    for proj in (plan,side):
        for pts,col,w,dash in [
            (closed(box) if proj==plan else closed([[0,0,-6.5],[0,0,1.5],[0,8,1.5],[0,8,-6.5]]),grey,1,'6 4'),
            (ring(table,1.5),green,2,'none'),([table,atlas['bodily']['cob']],ink,3,'none'),
            (road,ink,3,'none'),(closed(last['plane']['corners']),purple,3,'none'),
            (closed(last['cloth']['transported']),red,3,'none'),(gauge,red,2,'none'),
            (d['flats']['common_edge'],grey,2,'none'),([eye,target],green,3,'none'),
            ([foot,seat,sacral,cup],ink,2,'none'),([cup,image],red,2,'4 4'),
            ([eye,n['eighth_reference']],green,1,'4 4')]:
            line(list(map(proj,pts)),col,w,dash)
    for door in atlas['doors']:mark(plan(door['threshold']),grey)
    line(list(map(plan,marks)),red,2,'4 4')
    line(list(map(plan,marks[1:4])),red,4)
    for q,name in zip(marks,['−4','−3','','+3','+4']):mark(plan(q),red,name,10 if i else -25,16 if name.startswith('−') else -11)
    mark(plan(table),green,'Table',12,19)
    mark(plan(target),green,'/01',-37,-9)
    mark(plan(seat),ink,'Seat',-60,9)
    txt(cx-273,685,'/01    room XYZ   (%+.4f, %+.4f, %+.4f) m'%tuple(place(target)),green,18)
    txt(cx-274,751,'SIDE    +Z →    +Y ↑     /     native u     •     TURN 2',ink,18)
    svg.append(f'<defs><clipPath id="s{i}"><rect x="{cx-260}" y="771" width="515" height="330"/></clipPath></defs><g clip-path="url(#s{i})">')
    for sq in atlas['squares']:
        line([side(sq['pivot_lower'][0]),side(sq['pivot_upper'][3])],grey,1,'3 4')
    line([side(z) for z in monitor['corners']],grey,2)
    svg.append('</g>')
    for q,name,col,x,y in [(cup,'Cup',red,-45,-9),(image,'I',red,10,20),(zero,'ZERO',ink,-26,23),
       (n['origin'],'Flat',ink,12,-12),(n['eighth_reference'],'EIGHTH',green,9,-10),
       (atlas['monitor']['camera'],'Camera',ink,-75,-8),(atlas['bodily']['cob'],'TENTH mid',ink,-108,-7),
       (atlas['annex']['ninth_join']['perch'],'trial Perch',ink,10,4),(foot,'axle',ink,-49,17)]:
        mark(side(q),col,name,x,y)
txt(47,1172,'SIX through the Seat    /    signed extents along the first Pocket bearing',ink,23)
for a,b,col in [(-4,-3,grey),(-3,0,green),(0,3,red),(3,4,grey)]:
    line([(650+138*a,1226),(650+138*b,1226)],col,6)
for j in [-4,-3,0,3,4]:
    mark((650+138*j,1226),ink)
    txt(640+138*j,1210,str(j))
for pos,label in [(135,'ONE*'),(380,'THREE HERE'),(762,'THREE OVER ACROSS'),(1103,'ONE*')]:txt(pos,1265,label,ink)
txt(47,1304,'* Conditional lengths. The −4 mark lies outside the actual EIGHT. No shared center or NINTH mount inferred.',red)
txt(47,1336,'Black Road    /    violet FOUR    /    orange Cloth and Cup projection I    /    teal Eye path    /    grey Square poses',grey)
txt(47,1397,'PRETEND ONLY    •    Independent rooms share the source law. Their drawings do not establish a physical bridge.',green)
path.with_suffix('.svg').write_text('\n'.join(svg+['</svg>','']))
