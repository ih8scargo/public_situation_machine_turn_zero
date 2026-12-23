"""Run with Python 3.10+ beside the retained Atlas packets."""
import csv,json,subprocess
from math import atan,atan2,cos,degrees,dist,hypot,isclose,radians,sin,sqrt,tan
from pathlib import Path
base=Path(__file__)
def source(name):
    return json.loads((base.parent / (name+'.json')).read_text())
def ab(p):
    x,y,z=p
    B=[x+3,z+5.02,.4-y]
    assert dist(p,[B[0]-3,.4-B[2],B[1]-5.02])<1e-12
    return dict(A=p,B=B,rfh=[3-x,z+3,y])
def angle(r,f):
    return degrees(atan2(r,f))%360
def dot(p,q):
    return sum(x*y for x,y in zip(p,q,strict=True))
def line(a,b,t):
    return [x+t*(y-x) for x,y in zip(a,b,strict=True)]
loaded=source('cr173-loaded-at-rest')['comparisons']
sq=source('squares-evidence')
old=ab(sq['table']['native_pivot'])
assert old['rfh']==[-3,1,3.02]
with base.with_name('cr169-roomings.csv').open() as stream:
    rows=list(csv.DictReader(stream))
az=[float(x['bearing_degrees']) for x in rows]
survey=[(az[0]-x)%360 for x in az]
regular=list(range(0,360,45))
gallery=[]
for i,t in enumerate(regular):
    foot=ab(loaded['pins'][i]['A'][0])
    r,f,_=foot['rfh']
    assert abs(angle(-r,f)-az[i])<1e-8 and isclose(hypot(r,f),4.6)
    x,z=3-3*sin(radians(t)),-1+3*cos(radians(t))
    gallery.append(dict(id=rows[i]['rooming'],foot=foot,relative=survey[i],regular=t,
                        delta=survey[i]-t,table=[ab([x,y,z]) for y in (2.98,3,3.02)]))
for k in range(101):
    centers=line(regular,survey,k/100)+[360]
    assert min(y-x for x,y in zip(centers,centers[1:]))>0
    for i in range(8):
        # Invert each angular interval, including the wrap.
        for u in (0,.25,.5,1):
            x,y=centers[i:i+2]
            assert abs(45*(i+(x+u*(y-x)-x)/(y-x))-45*(i+u))<1e-10
assert survey[5]>247.5
phi=degrees(atan(1/3))
plan=angle(-3,1)-survey[6]
elev=45-degrees(atan(1/sqrt(2)))-phi/2
a,b=[tan(radians(t)) for t in (plan,elev)]
norm=hypot(a,b)
reach=.04/norm
C=[2.25,1.275,-1.425]
t=radians(az[0])
basis=[[cos(t),0,-sin(t)],[0,1,0],[sin(t),0,cos(t)]]
def local(q):
    p=[v+dot(q,col) for v,col in zip(C,zip(*basis))]
    assert dist(q,[dot(axis,[x-y for x,y in zip(p,C)]) for axis in basis])<1e-12
    return ab(p)
faces={}
for i in (-1,1):
    for j in (-1,1):
        faces[f'{i:+d},{j:+d}']=[local([i*a*w,j*b*w,w]) for w in (-.02,.02)]
native=[dot(axis,[-2/sqrt(14),3/sqrt(14),-1/sqrt(14)]) for axis in basis]
hit=[.02*x/native[1] for x in native]
assert max(map(abs,hit))<=.02000000001
miss=abs(.02*native[1]/native[2])-.02
assert abs(miss-.007508394)<1e-9
# Keep the same axis and translate only the local test line in U.
assert .02+.02*a>.02 and .02-.02*a<.02
tilt=atan(.77/2)
def tip(r,f,y,t):
    return [r,f*cos(t)+y*sin(t),y*cos(t)-f*sin(t)]
assert dist(tip(*tip(0,2,.77,tilt),-tilt),[0,2,.77])<1e-12
hips=source('cr173-layering-zero')['motion']['hip_trials'][0]['hips']['A']
assert isclose(dist(*hips),.35)
assert all(len(x['states'])==9 and all(y[x['held']]==0 for y in x['states']) and
           all(-1*v in (-1,0,1) for y in x['states'] for v in y.values())
           for x in loaded['key_holdings'])
controls=[]
for hold in loaded['key_holdings']:
    for state in hold['states']:
        undo={k:-v for k,v in state.items()}
        assert all(state[k]+undo[k]==0 for k in state)
        controls.append([hold['held'],state,undo])
# A common +X upper edge. Angle from downward vertical toward rear.
wedges=[]
for theta in (0,45,-45):
    u=radians(theta)
    toe=[3,2.4-4*cos(u),-1-4*sin(u)]
    wedges.append(dict(angle=theta,toe=ab(toe),gap_to_FIVE=dist(toe,loaded['FIVE']['A'][0])))
for sign in (-1,1):
    lateral=sign/sqrt(2)
    out=lateral*sqrt(2)
    up=1/sqrt(2)-1-out/sqrt(2)
    assert abs(up+out/sqrt(2)-(1/sqrt(2)-1))<1e-12
    wedges[sign]['dual']=[up,out]
history='70a277fbcb5599e6ac1861b1d0c7f0eb02a14dc5:docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-history-evidence.json'
packet=json.loads(subprocess.check_output(['git','show',history]))
for row in packet['separateSwirl']:
    lock=row['locked']
    assert lock['lock'] and lock['turn']==0 and lock['receiverOrdinal']==3
    assert not lock['nativeReceipt'] and not lock['materialPresent']
for row in packet['after']:
    assert row['sameLiveScope'] and row['build'].startswith('0735a490')
    print(row['viewport'],len(row['recorded']),row['activeLogAfterBack'])
out=dict(gallery=gallery,old=old,offset=loaded['scoop']['source_offset'],tip=degrees(tilt),
         hips=list(map(ab,hips)),C=ab(C),basis=basis,faces=faces,native_faces=[local([s*x for x in hit]) for s in (-1,1)],
         native_W_miss=miss,angles=[plan,elev],slopes=[a,b],parallel=[3*(a+b),3*(b-a)],
         perpendicular=[norm*k for k in (.02,1,2,3,4)],reach=reach,uv=[reach*a,reach*b],
         slant=hypot(reach,.04),alternative_regular=.04/hypot(tan(radians(phi)),b),
         held=controls,wedges=wedges)
print({k:v for k,v in out.items() if k in ('tip','angles','slopes','reach','slant','alternative_regular','uv','perpendicular','parallel','wedges')})
base.with_suffix('.json').write_text(json.dumps(out,indent=2)+'\n')

# Additional reciprocal checks after XXV-73. Keep the early packet unchanged.
W=[3,2.4,-1]
five=loaded['FIVE']['A'][0]
dx,dy,dz=[y-x for x,y in zip(W,five)]
up,outward,across=dy-dz,sqrt(2)*dz,dx
assert dist([across,up+outward/sqrt(2),outward/sqrt(2)],[dx,dy,dz])<1e-12
print('OAG',up,outward,across,'span',dist(W,five),'4-unit deficit',dist(W,five)-4)
for h in hips:
    for sign in (-1,1):
        # Independent pitch about a common line through midpoint parallel to X.
        cy,cz=[sum(pair)/2 for pair in list(zip(*hips))[1:]]
        v=tip(0,h[2]-cz,h[1]-cy,sign*radians(45))
        assert dist(tip(*v,-sign*radians(45)),[0,h[2]-cz,h[1]-cy])<1e-12
        print('trial pitch',sign*45,cy+v[2])
handle=source('cr173-one-handle')
cages={x['index']:x for x in handle['motion']['original_Civic_Cages']}
assert all(len(x['native']['faces'])==34 for x in cages.values())
toes=[cages[i]['native'][key] for i in (11,16) for key in ('leadingToe','trailingToe')]
assert toes==handle['leaves']['civic_toes']['A']
assert cages[13]['interval']==[.48,.52]
assert dist(cages[13]['native']['centerline'][4],handle['leaves']['U13']['A'][0])<1e-10
print('Civic Toes and U13 checked')
bar=source('../../../../engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr173-xxv/loaded-rest/evidence')['hand']['bar_courses']['push']['held_B']
print('Bar head in B',bar)
for head in [bar,ab(W)['B']]:
    x,y,z=[t-h for h,t in zip(head,ab(five)['B'])]
    u,o,k=-z-y,sqrt(2)*y,x
    assert dist([k,o/sqrt(2),-u-o/sqrt(2)],[x,y,z])<1e-12
    print('dual from B',u,o,k,'span',hypot(x,y,z))
