"""Detached source comparison. Run from a repository containing the Gobbs cut."""
import json
import subprocess
from math import radians, cos, sin, dist

CUT = '425c4705459f377e317b1b8285a87b3ed5b82508'
EPS = 1e-12


def source(name):
    path = 'priv/grounding/twentieth/' + name + '-relationings.json'
    return json.loads(subprocess.check_output(['git', 'show', CUT + ':' + path]))


def B(p):
    x, y, z = p
    return x+3, z+5.02, .4-y


def A(p):
    x, y, z = p
    return x-3, .4-z, y-5.02


def spin(p, center, axis, angle):
    # Right-handed cyclic plane rotation. Native lower -Y becomes B +Z.
    i, j = axis
    q = list(p)
    x, y = p[i]-center[i], p[j]-center[j]
    c, s = cos(radians(angle)), sin(radians(angle))
    q[i], q[j] = center[i]+c*x-s*y, center[j]+s*x+c*y
    return q


def bounds(name):
    points = [p for line in piece['fixed'][name] for p in line]
    return [(min(v), max(v)) for v in zip(*points)]


def clip(p, q, box):
    lo, hi = 0, 1
    for a, b, (m, n) in zip(p, q, box):
        if abs(a-b) < EPS:
            if not m <= a <= n:
                return None
            continue
        u, v = sorted(((m-a)/(b-a), (n-a)/(b-a)))
        lo, hi = max(lo, u), min(hi, v)
    return (lo*dist(p,q), hi*dist(p,q)) if lo <= hi else None


law = source('lawful')
cont = source('continuing')
piece = law['piece']
eye, tip = piece['fittings']['human-bearing'][0]
pivot = law['pivot']
assert eye == cont['wedging']['eye'] and pivot == cont['pivot']['sacral']
assert dist(B(eye), (6,2.02,-1.23)) < EPS
assert dist(B(pivot), (6,1.845,-.70)) < EPS
assert dist(B(law['seat']), (6,2.02,-.60)) < EPS
fixed = [law['seat'], pivot, cont['wedging']['center'],
         *piece['fittings']['main-projection'][0],
         *(p for line in piece['fixed']['table-camera'] for p in line)]
pan, axle = bounds('pan'), bounds('axle')
errors = [dist(A(B(p)),p) for p in fixed]
for name, ab, aa in [('lower',(0,1),(0,2)), ('upper',(1,2),(1,2))]:
    for mode, center in [('bar',eye), ('pose',pivot)]:
        for degrees in (-90,-45,45,90):
            moved = []
            for p in (eye,tip):
                b = spin(B(p), B(center), ab, degrees)
                a = A(b)
                moved.append(a)
                errors.extend([dist(a,spin(p,center,aa,degrees)),
                               dist(A(spin(b,B(center),ab,-degrees)),p)])
            e,t = moved
            drift = dist(e,eye)
            errors.append(abs(dist(e,t)-1.30))
            assert (drift < EPS) == (mode == 'bar')
            print(name, mode, degrees, round(drift,10), clip(e,t,pan), clip(e,t,axle))
            if name == 'upper' and degrees == 90 and mode == 'bar':
                assert dist(clip(e,t,pan),(.53,.59)) < EPS
                assert dist(clip(e,t,axle),(.69,1.30)) < EPS
assert max(errors) < EPS
print('max error',max(errors))
start, end = (1,0,-1), (5,2,-5)
assert dist(clip(start,end,pan),(3.12,3.30)) < EPS
assert clip(start,end,axle) is None
# Nearest corner at s=2.90. Orthogonal to line and outward normal to box.
p = (1+2*2.9/3,2.9/3,-1-2*2.9/3)
q = (axle[0][0],axle[1][1],axle[2][1])
assert all(lo <= a <= hi and (b-a)*(c-a) <= EPS
           for a,b,(lo,hi) in zip(q,p,axle) for c in (lo,hi))
assert abs(sum((a-b)*d for a,b,d in zip(p,q,(2,1,-2)))) < EPS
print('axle clearance',dist(p,q))
