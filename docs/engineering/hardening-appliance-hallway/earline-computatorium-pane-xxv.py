"""From the pinned native root with NumPy. Signed distances use World extents."""
import json
from pathlib import Path
import numpy as np

def read(path):
    return json.loads(Path(path).read_text())

def check(left,right):
    np.testing.assert_allclose(left,right,atol=1e-9,rtol=0)

a = np.array
norm = np.linalg.norm
world = read("docs/architecture/inspectioning/machine-atlas/source-world.json")
law = read("priv/grounding/twentieth/lawful-relationings.json")
f = law["piece"]["fittings"]
P = a(law["pivot"])
cloth = a(f["sail"][0][:4])
check(cloth[[0,3,1,2]],[[2.52,1.81,-3.49],[2.52,2.03,-3.49],
                        [3.48,1.81,-3.49],[3.48,2.03,-3.49]])
center = cloth.mean(0)
direction = center-P
check(norm(direction),.878421880420)
print("P to center incidence",direction[2]/norm(direction))
x,y = a(f["collar"][0])
t = (P-x)@(y-x)/norm(y-x)**2
foot = x+np.clip(t,0,1)*(y-x)
print("Collar parameter and finite gap",t,norm(P-foot))
check(norm(P-foot),1.9119688805)

def distances(points):
    return norm(points[:,None]-points[None,:],axis=2)

def roll(deg):
    c,s = np.cos(np.radians(deg)),np.sin(np.radians(deg))
    return a([[1,0,0],[0,c,-s],[0,s,c]])

R = a([[1,0,0],[0,0,1],[0,-1,0]])
shift = a([3,5.02,.4])
check(np.linalg.det(R),1)
def chart(points):
    return points@R.T+shift

delta = np.degrees(np.arctan(1/np.sqrt(2)))-45
for anchor in cloth[[0,3]]:
    m = roll(delta)
    moved = (cloth-anchor)@m.T+anchor
    check((moved-anchor)@m+anchor,cloth)
    check(distances(moved),distances(cloth))
    check((chart(cloth)-chart(anchor))@(R@m@R.T).T+chart(anchor),chart(moved))
    excursion = norm(moved-cloth,axis=1)
    check(max(excursion),.037337105)
    print("numbered /1 /2 /3 /4",excursion[[0,3,1,2]])
    assert not np.allclose((cloth-anchor)@roll(2*delta).T+anchor,moved)
    check(R@m@R.T,m)  # common X survives the chart change
    assert not np.allclose((chart(cloth)-anchor)@m.T+anchor,chart(moved))
# Reflection preserves distances but loses handedness.
reflected = cloth*[1,1,-1]
check(distances(reflected),distances(cloth))
assert np.linalg.det(np.diag([1,1,-1]))<0

flap = a([3.18,1.19,-3.02])
for base in (a([3,1.28,-3.09]),a([3,1.28,-3.175])):
    v = flap-base
    for angle in (-45,0,45):
        endpoint = base+roll(angle)@v
        check(base+roll(-angle)@(endpoint-base),flap)
        print("shaft, angle and endpoint error",norm(v),angle,norm(endpoint-flap))

# The initial viewing axis follows AtRestScene.read and at-rest-aperture.js.
low,high = a(world["stock"]["cb:seat"]["bounds"])
focus = a(world["eight"]).mean(0)
cob = a(read("priv/grounding/eighteenth/civic-registration.json")["registration"]["cob"]["point"])
x,_,z = cob-focus
yaw = np.arctan2(x,z)
axis = a([np.cos(.48)*np.sin(yaw),np.sin(.48),np.cos(.48)*np.cos(yaw)])
def line_hits_box(origin,vector,lo,hi):
    bounds = (a([lo,hi])-origin)/vector
    return max(bounds.min(0))<=min(bounds.max(0))
assert not line_hits_box(focus,axis,low,high)
print("initial focus",focus,"axis",axis)
eye = a([3,1.63,-3])
opening = a([4.5,6.5,1.5])
assert eye[1]>high[1] and opening[1]>eye[1]
assert not line_hits_box(eye,opening-eye,low,high)
b = chart(a([low,high]))
assert not line_hits_box(chart(eye),R@(opening-eye),b.min(0),b.max(0))
# Intersect the Eye line with infinite original Cloth, then test signed order and bounds.
t = (center[2]-eye[2])/(opening-eye)[2]
hit = eye+t*(opening-eye)
print("Cloth plane parameter and hit",t,hit)
assert t<0 and hit[1]<cloth[:,1].min()

# Solve against the ordered corners instead of assuming the filed axis is normal.
from itertools import product
pan = a(list(product(*zip(low,high))))
gates = read("docs/architecture/inspectioning/one-working-machine/operating-witness.json")["route"]["gates"]
gate = a(next(g["aperture"] for g in gates if g["id"]=="Projectioning Crossing"))
survey = read("priv/grounding/eighteenth/responsive-registration.json")["screens"]
left,_,front = survey["perch"][0]
right,crown,_ = survey["perch"][2]
stock = world["stock"]
x0,x1 = a(stock["cb:square-axle"]["bounds"])[:,0]
w = x1-x0
bottom = stock["cb:monitor"]["bounds"][1][1]+2*w
top = crown-w
faces = [a([[x0,bottom,z],[right-3*w,bottom,z],[right-3*w,top,z],[x0,top,z]])
         for z in (front,front+w)]

def uv(face,start,end):
    o,r,_,s = face
    return np.linalg.solve(np.column_stack((r-o,s-o,start-end)),start-o)

def verify(face,start,end):
    hit = uv(face,start,end)
    check(uv(chart(face),chart(start),chart(end)),hit)
    check(uv(face,end,start),[hit[0],hit[1],1-hit[2]])
    return hit

for name,obj in [("pan",pan),("cloth",cloth)]:
    cuts = a([verify(gate,opening,p) for p in obj])
    assert np.all((cuts[:,2]>0)&(cuts[:,2]<1))
    local = (cuts[:,:2]-.5)*[1,.33]
    print(name,"crossing range",local.min(0),local.max(0))
    assert min(local[:,0]) > .50
    for face in faces:
        hits = a([verify(face,opening,p) for p in obj])
        assert np.all((hits[:,0]>0)&(hits[:,0]<1))
        print(name,"NINTH height range",bottom+np.ptp(face[:,1])*a([min(hits[:,1]),max(hits[:,1])]))
for point in (P,a([3,1.1,-3]),center):
    print("NINTH",point,[verify(face,opening,point).tolist() for face in faces])
# Pull the front sill and rear header back onto the two target surfaces.
zlimit = opening[2]+(front-opening[2])*(high[1]-opening[1])/(bottom-opening[1])
ylimit = opening[1]+(top-opening[1])*(center[2]-opening[2])/(front+w-opening[2])
print("pan top fraction, cloth height fraction", (zlimit-low[2])/(high[2]-low[2]), (ylimit-cloth[0,1])/.22)
for epsilon in [-1e-6,1e-6]:
    for obj in [a([3,high[1],zlimit+epsilon]),a([3,ylimit+epsilon,center[2]])]:
        passed = all(np.all((hit>0)&(hit<1)) for hit in [verify(f,opening,obj) for f in faces])
        assert passed == (epsilon<0)
for station,target in [(2,[6,.52,1.15]),(10,[6,.52,.15]),(16,[7.5,2.02,-.6])]:
    hit = verify(a(survey["apron"]),eye,(a(target)-shift)@R)
    print(station,hit)
    assert (hit[1]<0)==(station==10)

# Rounded published B receipt at 9d08fea2. Its chart is already B.
saved = a([8.498361316,4.064113804,-1.23])
u,v = a([.633237790,-.773957299,0]),a([0,0,-1])
two = a([saved+2*(i*u+j*v) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]])
start,end = a([4,4.02,-2]),a([8,4.02,-2])
hit = uv(two,start,end)
check(uv(two,end,start), [hit[0],hit[1],1-hit[2]])
assert hit[2]>1
print("SEAM parameter and overrun",hit[2],4*(hit[2]-1))
