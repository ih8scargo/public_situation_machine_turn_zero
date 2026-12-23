"""XXV detached B-first replay, Python 3. Run without -O."""
from pathlib import Path
from math import atan2, atan, degrees, radians, hypot, sqrt, sin, cos, tan, dist
from bisect import bisect_right
import json, subprocess, sys

here = Path(__file__).resolve().parent
atlas = here.parents[4]/'architecture/inspectioning/one-working-machine/round-one'
def read(path):
    return json.loads(path.read_text())

def A(b):
    x,y,z = b
    return x-3,.4-z,y-5.02

def B(a):
    x,y,z = a
    return x+3,z+5.02,.4-y

def clock(x,y):
    return degrees(atan2(x,y)) % 360

rows = read(atlas/'cr169-evidence.json')['gallery']['rows']
posts = [r['post_chart']['B'][0] for r in rows]
yaw = [clock(x-6,y-2.02) for x,y,z in posts]
survey = [(yaw[0]-x)%360 for x in yaw]+[360]
regular = list(range(0,361,45))
for r,b in zip(rows,posts):
    assert dist(A(b),r['post'][0])<1e-12 and dist(B(A(b)),b)<1e-12

def map_angle(x,start,end):
    i = min(7,bisect_right(start,x)-1)
    return end[i]+(x-start[i])*(end[i+1]-end[i])/(start[i+1]-start[i])

for k in range(101):
    frame = [a+(b-a)*k/100 for a,b in zip(regular,survey)]
    assert all(x<y for x,y in zip(frame,frame[1:]))
    for j in range(721):
        x = j/2
        assert abs(map_angle(map_angle(x,regular,frame),frame,regular)-x)<1e-10
routes = [[(rows[i-1]['id'],regular[i-1],survey[i-1]) for i in order]
          for order in ((1,2,3,2,1),(6,7,6))]
assert survey[5]>247.5 and survey[6]>survey[5]
def table(t):
    return (6-3*sin(radians(t)),4.02+3*cos(radians(t)),-2.62)
old = read(here.parent/'two-purchases/evidence.json')['finite']['table']['bore_B']
tables = [table(t) for t in regular[:-1]]
assert abs(dist(tables[6],old)-1)<1e-12
seat,monitor = (6,2.02),(6,4.02)
def bearing(origin):
    return clock(origin[0]-old[0],old[1]-origin[1])
plan = bearing(seat)-survey[6]
elev = 45-degrees(atan(1/sqrt(2)))-degrees(atan(1/3))/2
a,b = (tan(radians(v)) for v in (plan,elev))
def reach(x):
    return .04/hypot(x,b)
# Same observations, deliberately substitute a regular /07 comparison, then undo.
alternative = tan(radians(bearing(seat)-regular[6]))
assert abs(reach(a)-4.1382093)<1e-6
assert abs((regular[6]+(survey[6]-regular[6]))-survey[6])<1e-12

def faces(direction):
    # Half cube centered on C in local coordinates. Return plane cuts, including misses.
    return {axis:dict(point=[.02*v/direction[i] for v in direction],
                      margin=.02-max(abs(.02*v/direction[i]) for j,v in enumerate(direction) if j!=i))
            for i,axis in enumerate('UVW') if direction[i]}

s,c = sin(radians(yaw[0])),cos(radians(yaw[0]))
basis = [(c,-s,0),(0,0,-1),(s,c,0)]
native = [-2/sqrt(14),-1/sqrt(14),-3/sqrt(14)]
local = [sum(x*y for x,y in zip(native,axis)) for axis in basis]
cuts = faces(local)
assert cuts['V']['margin']>0 and cuts['W']['margin']<0
trials = []
for i in (-1,1):
    for j in (-1,1):
        v = (i*a,j*b,1)
        p = faces(v)['W']['point']
        assert faces(v)['W']['margin']>0
        trials.append(dict(Wplus=p,Wminus=[-x for x in p],edge3=3*(i*a+j*b),
                           perpendicular3=3*hypot(a,b)))
# Negative control on survey identity, with an independent expected frame.
def qualify(frame):
    if frame is None: return 'missing'
    if frame!=('B','Collar',tuple(yaw)): return 'stale or different'
    return 'comparison only'
frames = [qualify(x) for x in (None,('B','Collar',tuple(regular)),('B','Collar',tuple(yaw)))]
assert len(set(frames))==3

hand = read(here.parent/'loaded-rest/evidence.json')['hand']
for group in hand['three_hold_comparisons']:
    assert len(group['states'])==9
    for state in group['states']:
        assert state['pose'][group['held']]==0
        assert all(v+state['inverse'][key]==0 for key,v in state['pose'].items())
courses = {}
for key,course in hand['bar_courses'].items():
    path = course['path_B']
    assert dist(path[0],course['held_B'])<1e-12
    lengths = [dist(x,y) for x,y in zip(path,path[1:])]
    issue = sum(lengths)/5
    k = int(issue>lengths[0])
    t = (issue-sum(lengths[:k]))/lengths[k]
    point = [u+t*(v-u) for u,v in zip(path[k],path[k+1])]
    assert abs(dist(point,path[k])+sum(lengths[:k])-issue)<1e-12
    assert abs(dist(point,path[k+1])+sum(lengths[k+1:])-4*issue)<1e-12
    courses[key] = dict(held=path[0],first_chord=lengths[0],issued=issue,cut_B=point,remaining=4*issue,
                        inverse=list(reversed(path)))
    assert dist(path[0],course['return_order_B'][-1])<1e-12
assert hand['actual_wrist_fit'] is None
# Oblique resolution in signed B. Unit ACROSS chosen along Bx.
def resolve(x,y,z):
    return (-z-y,sqrt(2)*y,x)
head = hand['bar_courses']['push']['held_B']
toe = B(read(atlas/'cr169-evidence.json')['gallery']['fifth'])
delta = [v-u for u,v in zip(head,toe)]
up,out,across = resolve(*delta)
assert dist((across,out/sqrt(2),-up-out/sqrt(2)),delta)<1e-12
assert resolve(*[-x for x in delta])==(-up,-out,-across)
prior = here.parent/'six'
assert json.loads(subprocess.check_output([sys.executable,prior/'check.py']))==read(prior/'results.json')
f22 = subprocess.check_output([sys.executable,prior/'f22.py'],text=True)
print(json.dumps(dict(azimuth=yaw,clockwise=survey,routes=routes,crossing=.5*45/(survey[5]-225),
    tables_B=tables,old_B=old,bearings=[bearing(seat),bearing(monitor)],angles=[plan,elev],
    slopes=[a,b],widths=[3*a,3*b,sqrt(10)*a],reach=reach(a),regular07=reach(alternative),
    slant=hypot(reach(a),.04),signs=trials,native=cuts,frame_checks=frames,
    courses=courses,OAG=[up,out,across],F22=f22.splitlines()),indent=2))
