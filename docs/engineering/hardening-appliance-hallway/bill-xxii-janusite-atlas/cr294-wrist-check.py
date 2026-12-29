"""Station 25. Run from Git root with Python 3 and Node 22+. No application writes."""
import json
from math import cos, dist, pi, sin, sqrt
from subprocess import check_output

CUT = "edf87f6a1fa7747e68f677bf6a6e66a4d3fdd0a5"
def source(path):
    return check_output(["git", "show", CUT+":"+path], text=True)

# Exercise the actual held reducer. All course data below are detached controls.
js = source("assets/js/elementary_opening.js")
result = check_output(["node","--input-type=module"], input=js+"""
const testCourse={length:1,stations:[0,1]}
const step25=(state,cmd)=>treadmillStep(state,testCourse,cmd,1/120)
const run25=(distance,reverse)=>{
  const states=[{distance,velocity:0,reverse}]
  for(let i=0;i<100;i++)states.push(step25(states.at(-1),'working'))
  return states
}
const forward25=run25(0,false), parked25={...forward25.at(-1),velocity:0}
const brake25=(s,v)=>treadmillStep({distance:s,velocity:v,reverse:v<0},{length:1,stations:[0,.5,1]},'brake',1/120)
console.log(JSON.stringify({reverseBrake:brake25(.50001,-.0075),forwardBrake:brake25(.49999,.0075),forward:forward25,back:run25(parked25.distance,true),
  coast:step25(forward25.at(-1),'rest'),brake:step25(forward25.at(-1),'brake'),
  stop:parked25,reverse:step25({distance:1,velocity:0,reverse:true},'working')}))
""", text=True)
motion=json.loads(result)
def close(a,b):
    assert abs(a-b)<1e-10,(a,b)

p=json.loads(source("priv/grounding/twentieth/twentieth-c-relationings.json"))["pockets"][0]
assert p["atlas"]=="ROOMING/01" and p["turn"]==0
C=p["center"]
U,V,N=p["basis"]
def point(x,y):
    return [c+x*u+y*v for c,u,v in zip(C,U,V)]
# SIX visits, including distinct occurrences at one repeated vertex.
vertices=[point(x,y) for x,y in [(0,0),(.25,0),(.25,.25),(0,.25),(0,.125),(0,.25)]]
lengths=[0]
for a,b in zip(vertices,vertices[1:]):
    lengths.append(lengths[-1]+dist(a,b))
close(lengths[-1],1)
assert vertices[3]==vertices[5] and lengths[3]!=lengths[5]
def locate(s):
    assert -1e-10<=s<=1+1e-10
    s=max(0,min(1,s))
    j=next(j for j,end in enumerate(lengths[1:]) if s<=end+1e-12)
    t=(s-lengths[j])/(lengths[j+1]-lengths[j])
    a,b=vertices[j:j+2]
    q=[x+t*(y-x) for x,y in zip(a,b)]
    close(lengths[j]+dist(a,q),s)
    return q
def ticks(states):
    out=[]
    for a,b in zip(states,states[1:]):
        x,y=[round(row["distance"]*32000) for row in (a,b)]
        close(y/32000,b["distance"])
        if x<y: out.extend(k for k in range(101) if x<320*k<=y)
        else: out.extend(k for k in range(100,-1,-1) if y<=320*k<x)
        locate(b["distance"])
    return out
f,b=motion["forward"],motion["back"]
close(f[1]["distance"],1/32000)
close(motion["reverse"]["distance"],1-1/32000)
assert ticks(f)==list(range(1,32))
assert ticks(b)==list(range(31,-1,-1))
close(b[-1]["distance"],0)
close(f[-1]["distance"],.3125)
close(dist(locate(.3125),point(.25,.0625)),0)
for k in range(101):
    local=(k-25)/100
    alternate=-local/.025
    close(25-2.5*alternate,k)
for kind in ("coast","brake","stop"):
    print(kind,motion[kind])
assert motion["coast"]["distance"]>motion["brake"]["distance"]>motion["stop"]["distance"]
for j in range(100,-1,-1):
    close(dist(locate(f[j]["distance"]),locate(j*j/32000)),0)
print("Trial center",locate(.3125),"held C",C)
close(dist(locate(.3125),C),sqrt(.25**2+.0625**2))
# View pivot about +Y only. COB and held reference remain in world coordinates.
def yaw(q,a):
    x,y,z=q
    return [3+(x-3)*cos(a)+(z+3)*sin(a),y,-3-(x-3)*sin(a)+(z+3)*cos(a)]
assert yaw(C,pi)[2]<-3
close(dist(yaw(yaw(C,pi),-pi),C),0)
# Wrist acceptance model, synthetic identities only. Not a native election.
marks=('I1','B2','I3','C4')
binding=('owner-A',p["key"],'FIRST-A','rev1','parent-A','TERM-A',0,'ONE-A',tuple(C),3,'feet','TABLE',marks[2],4)
assert marks[0]!=marks[2] and marks[::-1][1]==binding[-2]
class Trial:
    """Proposed detached guard for 28. No persistence or operative resolution."""
    def __init__(self):
        self.held=self.stage=None
        self.contact=self.drive=self.historical=self.hidden=False
        self.visit=self.withdrawals=0

    def act(self,event,observed=binding):
        if event in ('blur','lift','disconnect'): self.contact=self.drive=False
        if event=='pivot': self.hidden=not self.hidden
        if event=='tap': self.contact=True
        if event=='elect':
            if not observed: return 'empty draft'
            if self.held is None: self.held=observed
        if self.held is None: return 'no Purchase'
        if event=='disconnect' or observed!=self.held:
            self.drive=False
            self.historical=True
            return 'historical'
        if event=='verify': self.historical=False
        if self.historical: return 'verify first'
        if event=='drive': self.drive=True
        if event=='stage': self.stage='trial-1'
        if event=='conflict' and self.stage: return 'resolve stage only'
        if event=='withdraw':
            if not self.stage: return 'no pending operation'
            self.stage=None
            self.withdrawals+=1
        if event=='advance': self.visit=min(6,self.visit+1)
        if event=='reverse': self.visit=max(0,self.visit-1)
        if event=='ONE': self.visit=0
        return 'available'

for pending in (False,True):
    trial=Trial()
    assert trial.act('lift')=='no Purchase'
    assert trial.act('elect',None)=='empty draft'
    for event in ('tap','elect','advance','advance','lift','pause','tap','drive','blur'):
        trial.act(event)
    assert not trial.contact and not trial.drive and trial.visit==2
    if pending: trial.act('stage')
    trial.act('pivot')
    assert trial.hidden and trial.held==binding
    assert trial.act('conflict')==('resolve stage only' if pending else 'available')
    trial.act('pivot')
    assert not trial.hidden and bool(trial.stage)==pending
    assert trial.act('disconnect')=='historical'
    assert trial.act('withdraw')=='verify first'
    for i in (0,3,4,10,12,13):
        stale=list(binding)
        stale[i]='I1' if i==12 else 'changed'
        assert trial.act('verify',tuple(stale))=='historical'
    assert trial.act('verify')=='available' and bool(trial.stage)==pending
    trial.act('withdraw')
    assert trial.act('withdraw')=='no pending operation'
    assert trial.withdrawals==int(pending) and trial.visit==2
    for _ in range(4): trial.act('advance')
    assert trial.visit==6 and trial.held==binding
    trial.act('reverse')
    assert trial.visit==5
    trial.act('ONE')
    assert trial.visit==0 and trial.held==binding
print('Detached Wrist guard passed with and without staging')
# Pin the adverse result so the check calls attention to any future correction.
close(motion['forwardBrake']['distance'],.5)
close(motion['reverseBrake']['distance'],.499994375)
print("Reverse brake miss",.5-motion['reverseBrake']['distance'])
close(.25-f[89]['distance'],.00246875)
close(f[90]['distance']-.25,.003125)
# PRETEND off-center FIVE, position on finite Pocketing only.
P=point(.075,0)
close(dist(P,C),.075)
close(dist([x-.075*u for x,u in zip(P,U)],C),0)
print("FIVE control",P)
T=json.loads(source('docs/architecture/inspectioning/one-working-machine/operating-witness.json'))['route']['table']['center']
Z=json.loads(source('docs/architecture/constitutional-invariants/eighth-geometry-expectations.json'))['frameAuthority']['HEREFloor']
ends=json.loads(source('priv/grounding/eighteenth/configurationings.json'))['things']['five']['paths'][0]
x,y,z=[(t-o)/dist(T,Z) for t,o in zip(T,Z)]
direction=[x,(y-z)/sqrt(2),(y+z)/sqrt(2)]
F=[t+dist(*ends)*v for t,v in zip(T,direction)]
D=[f+p-c for f,p,c in zip(F,P,C)]
close(dist(D,F),.075)
print("table",T,"length",dist(*ends),"structural FIVE",F,"displaced",D)
