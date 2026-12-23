"""Read pinned public evidence and compare one receipt in B."""
from math import cos, sin, pi, dist
from subprocess import check_output
import json

def read(revision, path):
    return json.loads(check_output(['git','show',f'{revision}:{path}']))

def B(p):
    x,y,z=p
    return (x+3,z+5.02,.4-y)

def A(p):
    x,y,z=p
    return (x-3,.4-z,y-5.02)

def direction(p):
    x,y,z=p
    return x,z,-y

def sub(p,q):
    return tuple(a-b for a,b in zip(p,q))

def dot(p,q):
    return sum(a*b for a,b in zip(p,q))

def cross(p,q):
    x,y,z=p
    a,b,c=q
    return y*c-z*b,z*a-x*c,x*b-y*a

hall='docs/engineering/hardening-appliance-hallway'
pedal=read('8c8d986c7988df55ff33af772f7ea86517c1c1c9',
           hall+'/gobbs-groundward-standing/cr173-pedal-evidence.json')
for row in pedal['held']['rows']:
    assert row['acquired'] is None and row['turn']==0 and row['sequence'][0]==row['sequence'][1]
for row in pedal['synthetic']['rows']:
    assert row['expected']==row['acquired'] and row['turn']==1
    assert row['sequence'][1]-row['sequence'][0]==1 and row['duplicateRefused'] and row['reload']
plane=pedal['synthetic']['rows'][0]['acquired']
corners=list(map(B,plane['corners']))
center=tuple(sum(axis)/4 for axis in zip(*corners))
assert dist(A(center),plane['center'])<1e-12
basis=list(map(direction,plane['basis']))
assert dist(cross(*basis[:2]),basis[2])<1e-12
assert all(abs(dot(sub(p,center),basis[2]))<1e-12 for p in corners)
assert all(dist(A(p),q)<1e-12 for p,q in zip(corners,plane['corners']))
old=read('e17d7153bb0215859971074b728389fa3e398f6c',hall+
         '/gobbs-cr143-framing/ordinary.json')['turns'][1]
wrong=list(map(B,old['corners']))
assert dist(center,tuple(sum(axis)/4 for axis in zip(*wrong)))<1e-12 and wrong!=corners
assert corners[::-1]!=corners
range_example=2
eye=tuple(c+range_example*n for c,n in zip(center,basis[2]))
optic=read(pedal['synthetic']['build'],
           'priv/grounding/twentieth/twentieth-c-relationings.json')['tongue']['cup']['centers']
camera,table=map(B,(optic['camera'],optic['table']))
assert dist(sub(camera,table),(0,0,-3))<1e-12
finished=dist(camera,B(optic['tableSurface']))
proposal=B((3,3.02,2))
assert finished!=3 and proposal!=table and eye!=camera

# Exact integer comparison units. The opening 2 is an authored test value here.
state=(2,0,2,frozenset())
def receipt_rule(state,event,identity):
    opening,issued,remaining,seen=state
    if event!='qualified' or identity in seen or remaining<1:
        return state
    return opening,issued+1,remaining-1,seen|{identity}

once=receipt_rule(state,'qualified','fixture-turn-1')
assert once[:3]==(2,1,1)
for event in ('pivot','lock','preview','return','withdraw','reload','reciprocal',
              'history','wrong plane','wrong owner','missing PIN'):
    assert receipt_rule(once,event,'fixture-turn-1')==once
assert receipt_rule(once,'qualified','fixture-turn-1')==once
empty=(0,0,0,frozenset())
assert receipt_rule(empty,'qualified','fixture-turn-1')==empty
assert once[1]+once[2]==once[0]

atlas='docs/architecture/inspectioning/one-working-machine/round-one'
a28=read('05707ba8b19407250111ff65a4bc4753f41e0259',atlas+'/cr173-scoop.json')
stock=read('e17d7153bb0215859971074b728389fa3e398f6c',
           'docs/architecture/inspectioning/machine-atlas/source-world.json')['stock']
boxes={name:data['bounds'] for name,data in stock.items()}
boxes['cushion']=a28['cushion']['cushionTrial']
segments=4096
# Traverse from above the Seat back to the detached lower starting pose.
arc=[(6-.78*sin(pi*i/(2*segments)),2.02,-.44-.78*cos(pi*i/(2*segments)))
     for i in range(segments+1)]
stem=[(5.22,2.02,-.44+.60*i/segments) for i in range(segments+1)]
assert dist(arc[0],a28['side']['end']['B'])<1e-12
assert dist(arc[-1],stem[0])<1e-12 and dist(stem[-1],a28['side']['start']['B'])<1e-12
def bound(bounds):
    p,q=map(B,bounds)
    def gap(point):
        return dist(point,tuple(min(max(x,min(l,h)),max(l,h)) for x,l,h in zip(point,p,q)))-.19
    return min(min(map(gap,arc))-.78*pi/(4*segments),
               min(map(gap,stem))-.60/(2*segments))

clearance={name:bound(box) for name,box in boxes.items()}
assert min(clearance.values())>0
up,down=a28['extension_contact']
assert abs(up-2.791181388689284)<1e-12 and abs(down-3.1546958036663786)<1e-12
assert {r['cell'] for r in a28['contacts']}=={1,30}
def add(p,q,t):
    return tuple(x+t*y for x,y in zip(p,q))

def unit(p):
    return add((0,0,0),p,1/dist(p,(0,0,0)))

def coil(index):
    theta=pi*index/16
    c,s=cos(theta),sin(theta)
    center=(6+.75*s,2.02+.75*(1-c),-2.60+.75*(1-c))
    transverse=unit((0,1,-1))
    normal=unit(cross((c,s,s),transverse))
    return [add(add(center,transverse,w),normal,t)
            for w,t in ((-.08,-.02),(.08,-.02),(.08,.02),(-.08,.02))]

def triangle_distance(p,a,b,c):
    u,v=sub(b,a),sub(c,a)
    n=unit(cross(u,v))
    signed=dot(sub(p,a),n)
    foot=add(p,n,-signed)
    if all(dot(cross(sub(y,x),sub(foot,x)),n)>=-1e-14
           for x,y in ((a,b),(b,c),(c,a))):
        return abs(signed)
    def distance_to_edge(x,y):
        edge=sub(y,x)
        t=max(0,min(1,dot(sub(p,x),edge)/dot(edge,edge)))
        return dist(p,add(x,edge,t))
    return min(distance_to_edge(x,y) for x,y in ((a,b),(b,c),(c,a)))

contacts=[]
faces=((0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7))
for cell in range(1,31):
    points=coil(cell)+coil(cell+1)
    for face in faces:
        for tri in ((0,1,2),(0,2,3)):
            vertices=[points[face[j]] for j in tri]
            def margin(h):
                return triangle_distance((6,2.02,.4-h),*vertices)-.19
            # Distance to each closed triangle is convex along the line.
            lo,hi=1.49,4.
            for _ in range(64):
                s,t=(2*lo+hi)/3,(lo+2*hi)/3
                if margin(s)<=margin(t): hi=t
                else: lo=s
            middle=(lo+hi)/2
            if margin(middle)>0:
                continue
            ends=[]
            for free in (1.49,4.):
                inside=middle
                assert margin(free)>0
                for _ in range(52):
                    m=(free+inside)/2
                    if margin(m)>0: free=m
                    else: inside=m
                ends.append(inside)
            contacts.append((ends[0],ends[1],cell))
contacts.sort()
first,last=contacts[0][:2]
for left,right,_ in contacts[1:]:
    assert left<=last+1e-12
    last=max(last,right)
assert {cell for _,_,cell in contacts}=={1,30}
assert dist((first,last),(up,down))<1e-10

print(json.dumps(dict(corners_B=corners,center_B=center,basis_B=basis,
                      wrong_four_gap=max(map(dist,corners,wrong)),particular_eye_B=eye,
                      example_range=range_example,native_camera_B=camera,
                      table_delta_B=sub(camera,table),finished_delta=finished,
                      accounting_fixture=[state[:3],once[:3]],right_reverse_lower_bounds=clearance,
                      historical_occupied_height=[first,last], touching_cells=[1,30]),indent=2))
