"""Reciprocal finite source checks. Run with Python 3 and the pinned Git objects."""
import json
from math import cos, sin, pi, sqrt, hypot, atan2, degrees, dist
from subprocess import check_output

REV = 'e17d7153bb0215859971074b728389fa3e398f6c'
RADIUS = .19

def read(path):
    return json.loads(check_output(['git', 'show', f'{REV}:{path}']))

def A(b):
    x,y,z = b
    return (x-3,.4-z,y-5.02)

def B(a):
    x,y,z = a
    return (x+3,z+5.02,.4-y)

def plus(p, v, t):
    return tuple(x+t*y for x,y in zip(p,v))

def minus(a,b):
    return plus(a,b,-1)

def dot(a,b):
    return sum(x*y for x,y in zip(a,b))

def unit(p):
    return plus((0,0,0),p,1/sqrt(dot(p,p)))

def cross(a,b):
    x,y,z = a
    u,v,w = b
    return (y*w-z*v,z*u-x*w,x*v-y*u)

def clamp(value, low, high):
    return min(max(value,low),high)

def section(i):
    theta = 2*pi*i/32
    c,s = cos(theta),sin(theta)
    # Coil vectors and translated origin directly in the B chart.
    center = (6+.75*s,2.02+.75*(1-c),-2.6+.75*(1-c))
    across = unit((0,1,-1))
    normal = unit(cross((c,s,s),across))
    corners = [plus(plus(center,across,w),normal,t)
               for w,t in [(-.08,-.02),(.08,-.02),(.08,.02),(-.08,.02)]]
    assert max(dist(B(A(p)),p) for p in corners)<1e-12

    def closest(p):
        delta = minus(p,center)
        return plus(plus(center,across,clamp(dot(delta,across),-.08,.08)),
                    normal,clamp(dot(delta,normal),-.02,.02))

    inner = min(corners,key=lambda p:abs(p[0]-6))
    # Along the inner edge, find the point in the central B_y plane.
    t = (2.02-inner[1])/across[1]
    assert abs(dot(minus(inner,center),across)+t)<.08
    witness = plus(inner,across,t)
    probe = (6,2.02,witness[2])
    margin = dist(probe,closest(probe))-RADIUS
    assert abs(margin+.04909814365)<1e-9

    def touch(clear, blocked):
        for _ in range(55):
            h = (clear+blocked)/2
            p = (6,2.02,.4-h)
            if dist(p,closest(p))>RADIUS:
                clear = h
            else:
                blocked = h
        p = (6,2.02,.4-blocked)
        assert abs(dist(p,closest(p))-RADIUS)<1e-12
        return dict(center_B=p, center_A=A(p), contact_B=closest(p))

    return dict(index=i,corners_B=corners,corner_inverse_A=list(map(A,corners)),
                inner_crossing_B=witness,center_margin=margin,
                rise=touch(1.49,A(probe)[1]),descent=touch(3.5,A(probe)[1]))

def slab(a,b,lo,hi):
    entry,exit = 0.,1.
    for x,y,l,h in zip(a,b,lo,hi):
        if x==y:
            if not l<=x<=h:
                return None
        else:
            t,s = sorted(((l-x)/(y-x),(h-x)/(y-x)))
            entry,exit = max(entry,t),min(exit,s)
    return (entry,exit) if entry<=exit else None

stock = read('docs/architecture/inspectioning/machine-atlas/source-world.json')['stock']
boxes = {}
for name,record in stock.items():
    p,q = map(B,record['bounds'])
    boxes[name] = (tuple(map(min,p,q)),tuple(map(max,p,q)))

points = list(map(B,read('priv/grounding/eighteenth/civic-registration.json')['card']['paths'][0]))
enter,leave = slab(*points[13:15],*boxes['cb:seat'])
back = slab(*points[13:15][::-1],*boxes['cb:seat'])
assert dist(back,(1-leave,1-enter))<1e-12
assert dist((enter,leave),(4/9,2/3))<1e-12
t_ground = -A(points[6])[1]/(A(points[7])[1]-A(points[6])[1])
ground = plus(points[6],minus(points[7],points[6]),t_ground)

# Centerline B=(6,2.02+f,.4-h). Parameter order is kept on Return.
pan_low,pan_high = boxes['cb:seat']
front = pan_high[1]-2.02
top = .4-pan_low[2]
angle = atan2(top-.84,front)
critical = (6,2.02+.65*cos(angle),.4-.84-.65*sin(angle))
pan_min = .65-hypot(front,top-.84)
assert abs(pan_min-RADIUS-.023995413)<1e-9
# A fixed stock tolerance test increases the entire passive sphere radius.
assert pan_min-.214 < 0
def clearance(p, box):
    lo,hi = box
    return dist(p,tuple(clamp(x,l,h) for x,l,h in zip(p,lo,hi)))-RADIUS

# Distance to a closed box is 1-Lipschitz. Deduct the maximum travel from
# each sample to its closest neighbor on the path to bound the full interval.
samples = 2048
entry = [(6,2.67,.16-.60*i/samples) for i in range(samples+1)]
arc = [(6,2.02+.65*cos(pi*i/(2*samples)),.4-.84-.65*sin(pi*i/(2*samples)))
       for i in range(samples+1)]
bounds = {}
for name,box in boxes.items():
    bounds[name] = min(min(clearance(p,box) for p in entry)-.60/(2*samples),
                       min(clearance(p,box) for p in arc)-.65*pi/(4*samples))
assert min(bounds.values())>0
print(json.dumps(dict(stock_clearance_lower_bounds=bounds,cuts=[section(i) for i in (1,31)],
    civic=dict(pan_forward=[enter,leave],pan_reverse=back,ground_B=ground,ground_t=t_ground),
    scoop=dict(entry_B=[(6,2.67,.16),(6,2.67,-.44)],end_B=(6,2.02,-1.09),
               closest_B=critical,critical_angle_deg=degrees(angle),
               reciprocal_critical_angle_deg=90-degrees(angle),
               pan_margin=pan_min-RADIUS,radial_budget=pan_min-RADIUS,margin_at_214=pan_min-.214)),indent=2))
