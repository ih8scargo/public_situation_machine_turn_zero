"""Run from the repository root. Detached controls, no application session."""
from math import atan2, cos, degrees, dist, hypot, radians, sin
import json
from subprocess import check_output

CUT = "c50997c2b1a85ae01987be48cf4ab9492c639ca0"
def read(path):
    return json.loads(check_output(["git", "show", CUT+":"+path]))

world = read("docs/architecture/inspectioning/machine-atlas/source-world.json")
doors = read("priv/grounding/eighteenth/responsive-registration.json")["doors"]
source = read("priv/grounding/twentieth/twentieth-c-relationings.json")
law = read("priv/grounding/twentieth/lawful-relationings.json")
p = source["pockets"][0]
seat = world["fixed"]["zero_one"][2]
eye = p["sourceEye"]
origin = p["center"]
assert p["key"]=="rooming:pretend/01/pocketing/01" and p["turn"]==0
assert seat==[3,1,-3] and world["fixed"]["post"]==[[3,0,-3],[3,6,-3]]
assert world["stock"]["cb:square-axle"]["bounds"]==[[2.94,0,-3.06],[3.06,.94,-2.94]]
assert len(doors)==8 and doors[0]["id"]==p["atlas"]=="ROOMING/01"
def close(a,b):
    assert dist(a,b)<1e-10,(a,b)
def rot(point,t):
    x,y,z=point
    x-=seat[0]
    z-=seat[2]
    return [3+x*cos(t)+z*sin(t),y,-3-x*sin(t)+z*cos(t)]
def angle(v):
    return atan2(v[0],v[2])
def chart(point):
    x,y,z=point
    return [x+3,z+5.02,.4-y]
def back(point):
    x,y,z=point
    return [x-3,.4-z,y-5.02]
base=angle(p["signedRay"])
for door in doors:
    a=angle(door["bearing"])
    turn=atan2(sin(a-base),cos(a-base))
    close(rot(origin,turn),door["first"])
    close(rot(door["first"],-turn),origin)
    for q in p["footprint"]:
        close(rot(back(chart(rot(q,turn))),-turn),q)
    print(door["id"],degrees(a),degrees(turn))
assert p["halfSpans"]==[.15,.1] and source["address"]["addressHalf"]==.5
u,v,n=p["basis"]
for q in p["footprint"]:
    delta=[x-y for x,y in zip(q,origin)]
    close([abs(sum(x*y for x,y in zip(delta,b))) for b in [u,v,n]],[.15,.1,0])
for yaw in (0,24,90,180,360,-24):
    local=rot(origin,-radians(yaw))
    close(rot(local,radians(yaw)),origin)
    print("yaw",yaw,"relative depth",local[2]+3)
print("Bar B",chart(origin))
here,nxt=[tuple(sum(c)/4 for c in zip(*r["points"][:4])) for r in world["groundward"]["references"][:2]]
close(here,[3,0,-3])
close(nxt,[3,0,3])
join=[(x+y)/2 for x,y in zip(here,nxt)]
w=source["seam"]["halfSections"][0]["path"][0].copy()
w[1]=law["pivot"][1]
for f,expected in [(lambda x:x,[0,1.1,-1]),(chart,[0,-1,-1.1])]:
    close([b-a for a,b in zip(f(join),f(w))],expected)
cloth=law["piece"]["fittings"]["sail"][0][:4]
assert len(cloth)==4
gap=min(hypot(y-w[1],z-w[2]) for x,y,z in cloth)-hypot(1.75-w[1],-3.12-w[2])
assert gap>.3718385
print("rigid gap",gap)
# Active Door rotation and passive Regarding must not be interchanged.
assert rot(origin,-radians(180))[2]+3 < 0
assert dist(rot(origin,radians(24)),origin)>.6
close([eye[i]+1.5*p["signedRay"][i] for i in range(3)],origin)
assert dist([x+.1*y for x,y in zip(origin,u)],origin)>.0999
# Endpoint equality alone does not establish packet continuity. Detached model
# of AtRestGalleryNav.observe for a non-nil preceding packet.
def epoch(old,new,same_cards=True):
    view={"frame","geometry_revision","generation"}
    stable=lambda packet:{k:v for k,v in packet.items() if k not in view}
    changed=any(old[k]!=new[k] for k in ("frame","geometry_revision"))
    consecutive=new["generation"]==old["generation"]+1
    keep=old==new or (consecutive and changed and stable(old)==stable(new))
    return 1 if same_cards and keep else 2
before=dict(frame="here",geometry_revision=0,generation=4,scope="local",door="ROOMING/01")
away=dict(before,frame="away",generation=5)
returned=dict(before,generation=6)
assert epoch(before,away)==epoch(away,returned)==1
assert epoch(before,returned)==epoch(before,away,False)==2
assert epoch(before,dict(away,scope="other"))==epoch(before,dict(away,door="ROOMING/02"))==2
