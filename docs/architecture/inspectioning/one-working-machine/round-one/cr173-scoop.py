"""Run with the source JSON from cr173-scoop.exs. No fitted trajectory assumed."""
import json,sys
from pathlib import Path
from math import acos,asin,atan2,cos,degrees,dist,hypot,isclose,pi,sin

D=json.loads(Path(sys.argv[1]).read_text())
def B(p):
    x,y,z=p
    q=[x+3,z+5.02,.4-y]
    assert dist(p,[q[0]-3,.4-q[2],q[1]-5.02])<1e-12
    return q
def signed(p):
    return dict(A=p,B=B(p))
def sub(a,b):
    return [x-y for x,y in zip(a,b)]
def dot(a,b):
    return sum(x*y for x,y in zip(a,b))
def mix(a,b,t):
    return [x+t*(y-x) for x,y in zip(a,b)]
def box(points):
    return [[fn(x) for x in zip(*points)] for fn in (min,max)]
def gap(a,b):
    return hypot(*(max(0,x-v,u-y) for x,y,u,v in zip(*a,*b)))
def point(y):
    return [3,y,-3]
def segment(p,a,b):
    e=sub(b,a)
    return mix(a,b,min(1,max(0,dot(sub(p,a),e)/dot(e,e))))
def triangle(p,a,b,c):
    u,v,w=sub(b,a),sub(c,a),sub(p,a)
    uu,uv,vv=dot(u,u),dot(u,v),dot(v,v)
    det=uu*vv-uv**2
    s=(dot(w,u)*vv-dot(w,v)*uv)/det
    t=(dot(w,v)*uu-dot(w,u)*uv)/det
    if s>=0 and t>=0 and s+t<=1:
        return [x+s*y+t*z for x,y,z in zip(a,u,v)]
    return min((segment(p,x,y) for x,y in ((a,b),(b,c),(c,a))),key=lambda q:dist(p,q))

assert D['midpoint']==point(3) and D['seat']==point(1)
globe=D['globe']
R=dist(globe['paths'][0][0],globe['point'])
assert len(globe['paths'])==3 and all(abs(dist(p,globe['point'])-.19)<1e-12
                                       for path in globe['paths'] for p in path)
cells=D['cells']
assert len(cells)==30
cuts=[loop[:-1] for loop in D['cuts']]
assert all(set(map(tuple,cut))==set(map(tuple,face))
           for cut,face in zip(cuts,[cells[0][0],cells[-1][1]]))
boxes=[box(sum(cell,[])) for cell in cells]
world=D['bounds']
pan=world['cb:seat']
world['historic upright']=box(sum(D['upright'],[]))
# Vertical translation. AABB lower bounds reject a cell only if its entire
# box clears. Each remaining triangle is convex, so squared distance along
# the line is convex. Bisect the derivative and then both contact roots.
axis=[point(1.49),point(4)]
contacts=[]
for i,cell in enumerate(cells,1):
    if gap(axis,boxes[i-1])>R:
        continue
    for j,quad in enumerate(cell):
        for k in (1,2):
            tri=[quad[0],quad[k],quad[k+1]]
            def sample(y):
                p=point(y)
                q=triangle(p,*tri)
                return dist(p,q)-R,q
            lo,hi=1.49,4.
            for _ in range(60):
                y=(lo+hi)/2
                if y<sample(y)[1][1]:lo=y
                else:hi=y
            minimum,q=sample(hi)
            if minimum>0:continue
            roots=[]
            for clear in (1.49,4.):
                assert sample(clear)[0]>0
                inside=hi
                for _ in range(60):
                    mid=(clear+inside)/2
                    if sample(mid)[0]>0:clear=mid
                    else:inside=mid
                roots.append(inside)
            contacts.append(dict(cell=i,face=j,triangle=k,entry=roots[0],exit=roots[1],
                                 strike=signed(sample(roots[0])[1]),worst_h=hi,
                                 nearest=signed(q),margin=minimum))
contacts.sort(key=lambda c:c['entry'])
end=contacts[0]['entry']
for c in contacts:
    assert c['entry']<=end+1e-10
    end=max(end,c['exit'])
assert {c['cell'] for c in contacts}=={1,30}
worst=min(contacts,key=lambda c:c['margin'])
assert abs(worst['margin']+.049098144)<1e-9
# Pan, back, axle and other boxes. Subarc boxes contain the whole path
# because sin increases and cos decreases in this quadrant.
def arc(t,r=.65):
    return [3,.84+r*sin(t),-3+r*cos(t)]
start=[3,.24,-2.35]
stem=box([start,arc(0)])
arc_boxes=[box([arc(i*pi/512),arc((i+1)*pi/512)]) for i in range(256)]
def lower(stock):
    return dict(stem=gap(stem,stock)-R,bank=min(gap(q,stock) for q in arc_boxes)-R,
                extension=gap(axis,stock)-R)
bounds={k:lower(b) for k,b in world.items()}
assert all(min(row.values())>0 for row in bounds.values())
footing={stage:min(lower(b)[stage] for b in boxes) for stage in ('stem','bank')}
assert min(footing.values())>0
theta=atan2(pan[1][1]-.84,pan[1][2]+3)
p=arc(theta)
margin=gap([p,p],pan)-R
assert isclose(margin,.65-hypot(.35,.26)-R,abs_tol=1e-12)
# Continuous line clipping against all 3 slabs, including parallel axes.
def clip(a,b,bounds):
    lo,hi=0.,1.
    for x,v,m,M in zip(a,sub(b,a),*bounds):
        if v==0:
            if x<m or x>M:return None
        else:
            s,t=sorted(((m-x)/v,(M-x)/v))
            lo,hi=max(lo,s),min(hi,t)
    return [lo,hi] if lo<=hi else None
tube=D['tube']
assert len(tube)==35
hits={i:clip(a,b,pan) for i,(a,b) in enumerate(zip(tube,tube[1:])) if clip(a,b,pan)}
assert dist(hits[13],[4/9,2/3])<1e-12
i=next(i for i,q in enumerate(tube) if q[1]<0)-1
t=tube[i][1]/(tube[i][1]-tube[i+1][1])
assert i==6
original=D['course']['cob:approach']
assert original[0]==D['seat']
# Cushion is a separate trial from the world Pan. Angles measured from +f.
assert D['air']['seatPan']==pan
cush=D['air']['cushionTrial']
f,h=cush[1][2]+3,cush[1][1]-.84
critical=atan2(h,f)
angles=[acos((f+R)/.65),critical,asin((h+R)/.65)]
def clearance(t,r):
    p=arc(t,r)
    return gap([p,p],cush)-R
assert arc(angles[0])[1]<1.28 and arc(angles[2])[2]<-2.66
assert abs(clearance(angles[0],.65))+abs(clearance(angles[2],.65))<1e-12
assert isclose(clearance(critical,.65),.65-hypot(f,h)-R)
# Distance to a closed solid changes at most as far as the center moves.
# Endpoint bounds on 256 equal subarcs certify separation from the independent bar.
def surface(p,faces):
    return min(dist(p,triangle(p,q[0],q[k],q[k+1])) for q in faces for k in (1,2))-R
def bar_events(path,speed):
    # Bound the signed separation for every parameter in an interval.
    # Report every unresolved zero enclosure, including any tangency.
    roots=[]
    def visit(a,b):
        t=(a+b)/2
        m=surface(path(t),D['bar'])
        if abs(m)>speed*(b-a)/2+1e-14:
            return
        if b-a<1e-10:
            if roots and roots[-1][1]==a:
                roots[-1][1]=b
            else:
                roots.append([a,b])
            return
        visit(a,t)
        visit(t,b)
    visit(0.,1.)
    return dict(start=surface(path(0),D['bar']),end=surface(path(1),D['bar']),
                roots=roots,poses=[signed(path((a+b)/2)) for a,b in roots])
trials=[]
for radius in (.65,.75):
    knots=[arc(i*pi/512,radius) for i in range(257)]
    stems=[[3,.24+.60*i/128,-3+radius] for i in range(129)]
    bar=min(min(surface(p,D['bar']) for p in knots)-radius*pi/1024,
            min(surface(p,D['bar']) for p in stems)-.60/256)
    span=[box([stems[0],stems[-1]])]+[box([p,q]) for p,q in zip(knots,knots[1:])]
    all_bounds={k:min(gap(part,v) for part in span)-R for k,v in world.items()}
    all_bounds['coil']=min(gap(part,v) for part in span for v in boxes)-R
    all_bounds['bar']=bar
    stem_bar=bar_events(lambda t:mix(stems[0],stems[-1],t),.60)
    arc_bar=bar_events(lambda t:arc(t*pi/2,radius),radius*pi/2)
    print(radius,stem_bar,arc_bar)
    trials.append(dict(radius=radius,stem_bar=stem_bar,arc_bar=arc_bar,terminal=signed(knots[-1]),lower=all_bounds,
                       cushion=clearance(critical,radius),closest=signed(arc(critical,radius))))
assert trials[0]['cushion']<0<trials[1]['cushion']
print('Cushion', list(map(degrees,angles)),hypot(f,h)+R,trials)
# A separate right-hand start. Rotate the trial path only, keeping all
# comparison stock fixed. Terminal height changes with radius.
radius=.78
def side(t):
    return [3-radius*cos(t),.84+radius*sin(t),-3]
stem0=[3-radius,.24,-3]
knots=[side(i*pi/512) for i in range(257)]
span=[box([stem0,knots[0]])]+[box([p,q]) for p,q in zip(knots,knots[1:])]
side_bounds={k:min(gap(part,v) for part in span)-R
             for k,v in dict(world,cushion=cush).items()}
side_bounds['coil']=min(gap(part,v) for part in span for v in boxes)-R
side_bounds['bar']=min(min(surface(p,D['bar']) for p in knots)-radius*pi/1024,
                       min(surface(mix(stem0,knots[0],i/128),D['bar']) for i in range(129))-.60/256)
side_bounds['Ground']=stem0[1]-R
assert min(side_bounds.values())>0
print('side',side_bounds)
side_trial=dict(start=signed(stem0),bend=signed(knots[0]),end=signed(knots[-1]),
                lower=side_bounds,cushion_margin=radius-hypot(f,h)-R)
out=dict(reference=D['reference'],side=side_trial,cushion=D['air'],critical_degrees=list(map(degrees,angles)),trials=trials,build='e17d7153bb0215859971074b728389fa3e398f6c',layer=D['version'],body=D['body'],
         globe=signed(globe['point']),R=R,seat=signed(D['seat']),center=signed(D['midpoint']),
         cuts=[[signed(p) for p in cut] for cut in cuts],start=signed(start),bend=signed(arc(0)),
         terminal=signed(arc(pi/2)),bank_angle=degrees(theta),closest=signed(p),pan_margin=margin,
         stock_lower_bounds=bounds,footing_lower_bounds=footing,
         extension_contact=[contacts[0]['entry'],end],contacts=contacts,
         native_start_margin=gap([original[0]]*2,pan)-R,native_axis_pan=clip(*original[:2],pan),
         civic_pan=hits,ground=dict(segment=i,t=t,point=signed(mix(tube[i],tube[i+1],t))))
Path(__file__).with_suffix('.json').write_text(json.dumps(out,indent=2)+'\n')
print(out['extension_contact'],contacts[0],worst)
print(bounds,footing,hits)

# The plate projects the very same corners and center paths as the checks.
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1320" height="840" viewBox="0 0 1320 840" font-family="DejaVu Sans" font-size="17" fill="#1c3546">',
     '<title>A28 · Where the scoop meets stock</title>',
     '<desc>Plan from NINTH, forward elevation and enlarged transverse cut. The side comparison ends above the Seat. The historical gap is a separate refusal.</desc>',
     '<rect width="1320" height="840" fill="#faf7ef"/>']
ink,blue,teal,rust='#1c3546','#426d95','#00756a','#b34627'
def label(x,y,s,color=ink,size=17):
    svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{s}</text>')
def path(points,color,width=2,fill='none',extra=''):
    data=' '.join(f'{x:.3f},{y:.3f}' for x,y in points)
    svg.append(f'<polyline points="{data}" stroke="{color}" stroke-width="{width}" fill="{fill}" {extra}/>')
def ball(q,r,color):
    x,y=q
    svg.append(f'<circle cx="{x:.4f}" cy="{y:.4f}" r="{r:.4f}" fill="{color}" fill-opacity=".13" stroke="{color}" stroke-width="2"/>')
def plan(p):
    x,y,z=p
    return 204+175*(3-x),320-175*(z+3)
def elev(p):
    x,y,z=p
    return 583+176*(z+3),476-176*y
def section(p):
    x,y,z=p
    return 1086+920*(3-x),326-920*(y-worst['worst_h'])
def rect(bounds,view,fill):
    (x,y),(u,v)=map(view,bounds)
    path([(x,y),(u,y),(u,v),(x,v),(x,y)],ink,1,fill)
label(34,48,'A28    /    SCOOPING UP OVER the Traversaling Seat',ink,30)
label(34,83,'Passive radius .19   ·   EX-TENTS   ·   red  /  frontal .65      green  /  side .78      blue  /  historical stock')
for x in (430,856):
    path([(x,112),(x,786)],'#c6ccca',1)
label(34,139,'01   Plan   /   seated right →',ink,21)
label(454,139,'02   Elevation   /   forward →',ink,21)
label(878,139,'03   Transverse   /   right →',ink,21)
for view,left in [(plan,25),(elev,450)]:
    svg.append(f'<clipPath id="stock{left}"><rect x="{left}" y="158" width="385" height="322"/></clipPath>')
    svg.append(f'<g clip-path="url(#stock{left})">')
    for name in ['cb:seat-back','cb:square-axle','cb:seat']:
        rect(world[name],view,'#d5dcdb')
    rect(cush,view,'#f5d499')
    for face in D['bar']:
        path([view(p) for p in face+[face[0]]],blue,1,'#426d95','fill-opacity=".09"')
    svg.append("</g>")
    path([view(start)]+[view(arc(i*pi/200)) for i in range(101)],rust,3)
    path([view(stem0)]+[view(side(i*pi/200)) for i in range(101)],teal,3)
    scale=175 if view==plan else 176
    ball(view(stem0),R*scale,teal)
    ball(view(arc(critical)),R*scale,rust)
    ball(view(knots[-1]),R*scale,teal)
label(43,190,'Forward ↑')
label(299,371,'Side',teal)
label(41,443,'Bar control',blue)
label(631,189,'Cushion hit',rust)
label(671,319,'Pan')
path([(642,287),(666,310)],ink,1)
label(459,437,'Axle')
path([(460,476),(829,476)],ink,1)
for cut in cuts:
    path([section(q) for q in cut+[cut[0]]],blue,2,'#bdcedb')
ball(section(point(worst['worst_h'])),920*R,rust)
for x in (-1,1):
    ball(section([3+x*.140901856,worst['worst_h'],-3]),4,ink)
path([(956.37,326),(1215.63,326)],ink)
label(1025,316,'.281803713')
label(1034,377,'Ø .38',rust,24)
label(893,228,'01',blue)
label(1256,228,'31',blue)
for x,rows in [(34,['The same stock stays in place.','Front stem hits the solid bar','at h = .365712580.','Side stem starts at r = .78.','At h = 1.62 the center is over','the Seat. Support is unfiled.']),
               (454,['Frontal .65 bank','Bare Pan       +.023995413','Cushion         −.096057551','Side .78 bank','Cushion         +.033942449','Upright          +.010000000']),
               (878,['Separate vertical test at z = −3','Contact up     2.791181389','Worst height   2.943950428','Margin            −.049098144','Contact down 3.154695804','No mounted OAG identity.'])]:
    for i,row in enumerate(rows):
        label(x,559+34*i,row,ink if i else blue,17 if i else 19)
label(34,809,'XXVI    /    CR-173     •     Historical cut and separate Cushion trial     •     Loaded COB, entry and receiver held',ink,18)
svg.append('</svg>')
Path(__file__).with_suffix('.svg').write_text('\n'.join(svg)+'\n')
