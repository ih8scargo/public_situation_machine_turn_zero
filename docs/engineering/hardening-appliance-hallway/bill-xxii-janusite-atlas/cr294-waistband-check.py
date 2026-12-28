"""Station 25 detached check from the repository root with both pinned Git objects."""
import json
from math import acos, atan2, cos, dist, hypot, isclose, pi, sin
from subprocess import check_output

cut = '85dfbdeb638478a74f5984eaff1fe8a158cc6df1'
peer = 'e04a29249af9e8e4857812e534a73dd132e654a1'
def read(path, commit=cut):
    return json.loads(check_output(['git','show',commit+':'+path]))
atlas = 'docs/architecture/inspectioning/machine-atlas/'
world = read(atlas+'source-world.json')
body = read(atlas+'third/human/body-witness.json')['landmarks']
law = read('priv/grounding/twentieth/lawful-relationings.json')
middle = read('priv/grounding/twentieth/twentieth-c-relationings.json')['seam']['halfSections'][0]['path'][0]
W = [middle[0],law['pivot'][1],middle[2]]
assert dist(W,[3,1.1,-1])<1e-12
for j,face in enumerate(world['groundward']['references'][:2]):
    assert face['id']==['HERE','NEXT'][j]
    assert {(x,z+6) for x,y,z in face['points'] if y==0}=={(x,s) for x in (0,6) for s in (6*j,6*j+6)}
letters=read('priv/grounding/eighteenth/civic-registration.json')['registration']['inscription']['letters']
assert len(letters)==25
for j,l in enumerate(letters):
    samples=l['samples']
    assert [samples[0]['purchase'],samples[-1]['purchase']]==[j,j+1]
    for sample in samples:
        p=sample['purchase']
        assert abs(25*(p/25)-p)<1e-12
for row in world['rail']:
    x,y,z=row['point']
    assert dist(row['source'],[-z-2.62,y-1.31,x-.4])<1e-12
print('rail samples',len(world['rail']),'last distance',world['rail'][-1]['distance'])
for a,b,n in [(1260,1320,60),(1170,1260,90),(1630,1750,120),(1170,1320,150),(1600,1750,150)]:
    assert b-a==n and b-n==a

# Detached wrap inferred from Station 26 samples. Parameter s is signed arc length.
controls=read('docs/correspondencing/projectioning-mobs/cr294-waistband-road-26/controls.json',peer)
corners=[(-.48,0),(.48,0),(.48,.22),(-.48,.22)]
def cloth(t,s,h):
    k=t/.24
    x=sin(k*s)/k if t else s
    dz=2*sin(k*s/2)**2/k if t else 0
    return [3+x,1.81-.17*t+h,-3.49+.13*t+dz]
def inverse(t,p):
    x,y,z=p
    k=t/.24
    return (atan2(k*(x-3),1-k*(z+3.49-.13*t))/k if t else x-3,y-1.81+.17*t)
def chart(p):
    x,y,z=p
    return [x+3,z+5.02,.4-y]
def back(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]
for j,(s,h) in enumerate(corners):
    assert dist(cloth(0,s,h),law['piece']['fittings']['sail'][0][j])<1e-12
for row in controls['rows']:
    for sh,p in zip(corners,row['cloth']):
        assert dist(cloth(row['t'],*sh),p)<1e-11
for sign,key in [(-1,'Rear'),(1,'Lear')]:
    ear=body[key]
    assert dist(ear,[3+sign*.074,1.6,-3.045])<1e-12
    assert isclose(1.81-ear[1],.21)
    trial=[ear[0],1.75,-3.12]
    assert dist(back(chart(trial)),trial)<1e-12
    print(key,chart(trial))
for j in range(1001):
    t=j/1000
    for s,h in corners+[(.1,.11),(-.1,.11)]:
        p=cloth(t,s,h)
        assert dist(inverse(t,p),(s,h))<1e-11 and dist(back(chart(p)),p)<1e-11
def radial(p): return hypot(p[1]-W[1],p[2]-W[2])
print('rigid minimum gap',radial(cloth(0,0,0))-radial(trial))
assert radial(cloth(0,0,0))>radial(trial)
lo,hi=0,1
for _ in range(60):
    t=(lo+hi)/2
    if cloth(t,.48,0)[2]<-3.12: lo=t
    else: hi=t
print('edge threshold',hi)
for t in [hi,1]:
    h=.17*t-.06
    s=.24/t*acos(1-t*(.37-.13*t)/.24)
    assert 0<h<.22 and s<=.48+1e-12
    for sign in (-1,1):
        p=cloth(t,sign*s,h)
        reach=sign*(p[0]-3)-.074
        assert reach>0 and dist(p,[p[0],1.75,-3.12])<1e-12
        print(t,sign*s,h,reach,chart(p))
assert abs(.24*pi/2-s)<1e-12
