"""Run at the pinned root with the adjacent Elixir JSON as argv[1]."""
import json,sys,subprocess,math
import numpy as np
def read(rev,path):
    return json.loads(subprocess.check_output(['git','show',rev+':'+path]))
owners=read('654c215345a47517455e42f55a3b20eac0ae2c5f','docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/house-xxvi.json')['apertures']
j=json.load(open(sys.argv[1]))
def check(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
def xyz(v):return '('+', '.join(f'{x:.6f}' for x in v)+')'
def oag(d):
    x,y,z=d
    return [x,y-z,math.sqrt(2)*z]
def charts(p):
    x,y,z=p
    return [x+3,z+5.02,.4-y]
def local(p,k):
    o=owners[k]
    g=np.array([3.,0.,-3.])
    R=np.array(o['basis'])
    v=o['G']+(p-g)@R*o['scale']
    check((v-o['G'])@R.T/o['scale']+g,p)
    return v
def row(i,a,b,label):
    d=b-a
    cells=[f'{i}→{i+1}',label,xyz(a),xyz(oag(d))]
    for key in ['alpha','beta']:
        p,q=local(a,key),local(b,key)
        cells.append(xyz(p)+' → '+xyz(q))
    print('| '+' | '.join(cells)+' |')
def header():
    print('| Interval | Filed office or Gallery indices | Native start | OAG offset | alpha m | beta m |')
    print('|---|---|---|---|---|---|')
files=read('ee09d447','priv/grounding/eighteenth/configurationings.json')['configuration']
start=np.array(j['cards'][0]['A']['world'][0])
delta=np.array(j['cards'][1]['A']['world'][0])-start
def rail(t):return start+t*delta
header()
for i,c in enumerate(j['cards']):
    for side in ['A','B']:
        face=next(f for f in files if f['id']==c[side]['id'])
        check(face['probeInterval'],[.6*i,.6*(i+1)])
        for k,p in enumerate(c[side]['world']):
            check(p,rail(i+k/8))
            check(c[side]['path'][k],p if side=='A' else charts(p))
    row(i,rail(i),rail(i+1),c['A']['title'])
print()
for y in [2.4,2.98,3,3.02]:
    t=(y-start[1])/delta[1]
    p=rail(t)
    r=np.linalg.norm((p-[6,3,-2])[[0,2]])
    if y>2.4: assert .32<r<1.5*math.cos(math.pi/16)
    print(f'Y {y:.2f} at {t:.9f} · {xyz(p)} · radial {r:.9f}  ')
def helix(t):
    a=math.pi*t/4
    return np.array([3+1.5*math.cos(a),-1+t/8,-3-1.5*math.sin(a)])
print()
header()
for i,(a,b) in enumerate(zip(j['coil']['A'],j['coil']['B'],strict=True)):
    p=helix(i)
    check(a['point']['regarded'],p)
    check(b['point']['regarded'],charts(p))
    check(b['point']['inverse'],p)
    assert a['gallery']==b['gallery']==(96-12*i if i<=8 else None)
    if i<16:row(i,p,helix(i+1),f'{96-12*i} → {84-12*i}' if i<8 else 'projected')
print()
for b in j['bearings']:
    print(f'{b["id"]} · {b["yaw"]:.6f}° · opening {b["opening"]["inside"]} · prepared {b["prepared"]["inside"]}  ')
print()
for t in j['targets']:
    if t['extent']>6:print(t['name'],f'{t["extent"]:.9f}  ')
# The actual pointer display from W, not the separate filed H or .5 reference.
boxes=read('308797dc','docs/architecture/inspectioning/machine-atlas/source-world.json')['stock']
w=np.array(j['origin'])
check(w,[3,2.4,-1])
def interval(d,k):
    lo,hi=0.,6.
    for p,v,m,M in zip(w,d,*boxes[k]['bounds']):
        if abs(v)<1e-12:
            if not m<=p<=M:return None
        else:
            a,b=sorted(((m-p)/v,(M-p)/v))
            lo,hi=max(lo,a),min(hi,b)
    if lo<=hi:return lo,hi
print()
print('| W target | Distance | OAG to target | alpha target m | beta target m |')
print('|---|---:|---|---|---|')
for target in j['targets']:
    p=np.array(target['a'])
    d=(p-w)/target['extent']
    check(w+6*d,target['tip'])
    check(p-target['extent']*d,w)
    check(charts(p),target['b'])
    print('|',target['name'],'|',round(target['extent'],8),'|',xyz(oag(p-w)),'|',xyz(local(p,'alpha')),'|',xyz(local(p,'beta')),'|')
    if target['name']=='seated TWO':
        seat_direction=d
print()
for k in boxes:
    v=interval(seat_direction,k)
    if v:
        a,b=v
        print(f'{k} · [{a:.9f}, {b:.9f}] · reverse from SIX [{6-b:.9f}, {6-a:.9f}]')
