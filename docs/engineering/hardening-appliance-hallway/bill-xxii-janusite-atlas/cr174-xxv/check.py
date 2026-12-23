"""CR-174 B-first receiver audit and detached succession controls."""
import json
from math import dist, sqrt
from pathlib import Path
from subprocess import check_output

here = Path(__file__).resolve().parent
def read(name):
    return json.loads((here.parent/name).read_text())

def B(p):
    x,y,z=p
    return [x+3,z+5.02,.4-y]

def A(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]

def quarter(p,pivot,sign):
    x,y,z=p
    _,v,w=pivot
    return [x,v-sign*(z-w),w+sign*(y-v)]

source=read('cr168-xxv/head-tail/evidence.json')
datum=source['one']['fixed_datum']
ground,zero,seat=[B(datum[k]) for k in ('groundward','zero','seat')]
wall=B(source['apertures']['W'])
carried=quarter(zero,ground,-1)
assert dist(carried,seat)<1e-12 and dist(quarter(carried,ground,1),zero)<1e-12
errors=[dist(quarter(zero,pivot,sign),seat) for pivot,sign in [(ground,1),(wall,-1)]]
assert dist(errors,[2,sqrt(19.52)])<1e-10
# The fixed +X axis is a detached local XT trial. YT rotates in the B y,z plane.
poses=[zero,[6,2.02+sqrt(.5),.4-sqrt(.5)],carried]
for point in poses:
    assert point[0]==ground[0] and abs(dist(point,ground)-1)<1e-12
    assert dist(B(A(point)),point)<1e-12
near=source['apertures']['near']['A']['literal_near']
assert near['t']>1 and near['edge_margin']<0
atlas=read('cr173-xxv/eight-bars/results.json')
assert atlas['native_rays']['human-bearing']['forward']['t']>1

rev='d6a17a028c4d68dcda963274ef3db690079e3afb'
path='docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-bars-evidence.json'
data=json.loads(check_output(['git','show',rev+':'+path]))
summary=[]
for lane in ['held','empty','isolated']:
    for row in data[lane]['rows']:
        advance=int(lane=='isolated')
        assert row['turn']==row['sequence'][1]-row['sequence'][0]==advance
        if advance:
            assert row['expected']==row['acquired']
            extent=row['extent']
            assert (extent['opening'],extent['issued'],extent['remaining'])==(1,1,0)
            assert extent['carried']==0 and extent['physicalPayout'] is None
            corners=row['acquired']['corners']
            assert all(dist(A(B(p)),p)<1e-12 for p in corners)
        else:
            assert row['acquired'] is None
        summary.append([lane,row['mode'],row['sequence'],row['turn']])
wrong=read('cr173-xxv/one-extent/results.json')['wrong_four_gap']
assert abs(wrong-.009640030)<1e-9

# Synthetic opportunity stream. Publication of a whole requires both matching phases.
def accept(events):
    current=0
    for i in range(0,len(events),2):
        pending=events[i:i+2]
        expected=[(phase,current,current+1,'B-owner','XT0') for phase in ('Head','Tail')]
        if pending!=expected:
            break
        current+=1
    return current

ordered=[(phase,n,n+1,'B-owner','XT0') for n in range(2) for phase in ('Head','Tail')]
head,tail=ordered[:2]
cases=dict(two=ordered,leading=[tail,head],partial=[head],late=[head,None,tail],
           duplicate=ordered[:2]*2,stale=ordered[:3]+[tail],skipped=ordered[2:],
           foreign=[head,('Tail',0,1,'other','XT0')],moved=[head,('Tail',0,1,'B-owner','XT1')])
counts={k:accept(v) for k,v in cases.items()}
assert counts==dict(two=2,leading=0,partial=0,late=0,duplicate=1,stale=1,skipped=0,foreign=0,moved=0)
print(json.dumps(dict(poses_B=poses,errors=errors,rows=summary,synthetic_wholes=counts,
                      ordered_B=list(map(B,corners)),wrong_gap=wrong),indent=2))
