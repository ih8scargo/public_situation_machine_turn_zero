"""Independent comparison from the native root. Requires NumPy and Bill's archived Road commit."""
from pathlib import Path
import json
import subprocess
import numpy as np

root = Path("docs/architecture/inspectioning")
third = root / "machine-atlas/third"
a = np.array
norm = np.linalg.norm


def read(path):
    return json.loads(Path(path).read_text())


def check(x, y):
    np.testing.assert_allclose(x, y, atol=1e-9, rtol=0)


rotation = a([[1,0,0],[0,0,1],[0,-1,0]])
offset = a([3,5.02,.4])
check(np.linalg.det(rotation), 1)
assert np.linalg.det(rotation @ np.diag([-1,1,1])) < 0


def chart(p):
    p = a(p)
    b = p @ rotation.T + offset
    check((b-offset) @ rotation, p)
    return b


def closest(trace, point):
    start, delta = trace[:-1], np.diff(trace, axis=0)
    t = np.clip(((point-start)*delta).sum(1)/(delta**2).sum(1),0,1)
    foot = start + t[:,None]*delta
    dist = norm(foot-point,axis=1)
    i = dist.argmin()
    return i, t[i], foot[i], dist[i]


survey = read(third/"measurements.json")
course = a(survey["reinspection"]["localities"][15]["course"])
inlet = course[-1]
check(inlet,[3.42,1.55,-2.18])
direction = course[-1]-course[-2]
print("inward B course, A final tangent", chart(course), direction/norm(direction))
roadref = ("44281b1af0d7cde70a4165ae08ffe1325bb626d1:docs/engineering/hardening-appliance-hallway/"
           "bill-xxii-fashion-eligible-line/upper-monitor/verification.json")
archive = json.loads(subprocess.check_output(["git","show",roadref]))
road = a(archive["geometry"][0]["charts"]["A"]["rays"]["road"]["points"])
for trace, point in [(road,inlet),(chart(road),chart(inlet))]:
    i,t,foot,gap = closest(trace,point)
    j,u,back,other = closest(trace[::-1],point)
    assert i+j == len(trace)-2
    check(t+u,1)
    check(foot,back)
    check([gap,other],1.0992473904287086)
    print("Road",i,t,foot,gap)

body = read(third/"human/body-witness.json")
slate = read("priv/grounding/twentieth/twentieth-c-relationings.json")["slate"]
edges = a(slate["native"][0])
check(edges[:4].mean(0),slate["center"])
check(np.ptp(edges,axis=0),[1.8,1.5,0])
rest = read(root/"gobs-bill-fourteen-seat/witness.json")["rest"]
p = a(rest["sacrum"]["A"])
seam = a([3,2.4,-1])
check(p[2], -2.65-.75*.70)
apron = a(read("priv/grounding/eighteenth/responsive-registration.json")["screens"]["apron"])
check(apron.mean(0),(p+seam)/2)
axis = (seam-p)/norm(seam-p)
normal = np.cross([1,0,0],axis)
half = (4-norm(seam-p))/2
check(p-axis*half,apron[:2].mean(0))
check(seam+axis*half,apron[2:].mean(0))
print("face span, remainder, half",norm(seam-p),2*half,half)
for side,key in zip("LR",["left","right"]):
    hip = a(rest["hips"][key]["A"])
    dist = (hip-p)@normal
    print("signed hip",side,dist)
    assert dist < 0
    arm = a([body["landmarks"][side+k] for k in ["elbow","wrist","fingers"]])
    assert not np.allclose(chart(arm)[0],body["reciprocalLandmarks"][side+"elbow"])
    check((chart(arm)-chart(p))@(rotation@normal),(arm-p)@normal)
    print(side,arm,chart(arm),"Apron offsets",(arm-p)@normal)
    print("finite Slate edge gaps",[float(closest(edges,x)[3]) for x in arm])
    assert np.all(arm[:,2]<edges[0,2]) and np.all(arm[:,1]<edges[:,1].min())

rail = read(third/"rail-source.json")
assert rail["revision"] == survey["railRevision"]
samples = a([r["point"] for r in rail["samples"]])
assert len(samples)==169
length = norm(np.diff(samples[40:],axis=0),axis=1).sum()
check(length,11.809816601557175)
print("Rail",samples[[40,-1]],length,length-8*np.sqrt(2),(length-8*np.sqrt(2))/2)
print("inlet to archived Rail",closest(samples,inlet))
# Human comparison only, along a trial scalar line through the fixed origin.
assert (-3 + 5)/2 == 1 and 5 - (-3) == 8
assert not np.allclose([-3,5],[-4,4])

# Intersect each arm and finite Apron by solving all three coefficients at once.
poses = json.loads(subprocess.check_output(["node","--input-type=module","-e",
    """import {architecture} from './seventeenth-d-turn.mjs'
    console.log(JSON.stringify(architecture.anatomy.slice(0,3).map(({id,landmarks})=>[id,landmarks])))"""
    ], cwd=root/"one-working-machine"))
for name,landmarks in poses:
    for side in "LR":
        arm = a([landmarks[side+k] for k in ["shoulder","elbow"]])
        def intersect(face, endpoints):
            o,x,_,y = face
            start,end = endpoints
            u,v,t = np.linalg.solve(np.column_stack((x-o,y-o,start-end)),start-o)
            assert all(0 < k < 1 for k in [u,v,t])
            return a([u,v,t])
        hit = intersect(apron,arm)
        check(intersect(chart(apron),chart(arm)),hit)
        check(intersect(apron,arm[::-1]), [hit[0],hit[1],1-hit[2]])
        print(name,side,hit)

# Clip the return to all six faces of the archived Seat back.
g = read(root/"one-working-machine/fourteenth-gauge-office.json")["returnSection"]
bounds = a(g["seatBack"]["bounds"])
def clip(start,end):
    times = (bounds-start)/(end-start)
    lo = max(0,times.min(0).max())
    hi = min(1,times.max(0).min())
    assert hi > lo
    return start + a([[lo],[hi]])*(end-start)
start,end = a(g["fromThere"]),a(g["towardTwo"])
block = clip(start,end)
check(block,clip(end,start)[::-1])
check(norm(block[1]-block[0]),.066900188)
print("blocked A, B",block,chart(block))

table = a(read(root/"machine-atlas/source-world.json")["stock"]["cb:table"]["bounds"])
for side in "LR":
    elbow = a(body["landmarks"][side+"elbow"])
    assert elbow[0] < table[0,0]
    check(table[0,1]-elbow[1],1.750439287918)
    check(chart(elbow)[2]-chart(table[0])[2],table[0,1]-elbow[1])
