"""CR-127. Python 3 and NumPy. Run in an output directory with the pinned Git objects."""
import json, math, subprocess
from pathlib import Path
import numpy as np

bill='8d1113f47d711fc9e604a7585049da3ebefd5307'
native='6ab8454d87e24908e6cf30dc1e35dfe83d16f112'
atlas='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
ins='docs/architecture/inspectioning/one-working-machine/'
def read(path,rev=native):
    return json.loads(subprocess.check_output(['git','show',rev+':'+path],cwd=Path(__file__).resolve().parent))
def old(name):
    return read(atlas+name+'.json',bill)
def eq(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
A=np.array
norm=np.linalg.norm
wall=old('wall-xxv')
near=old('near-xxvi')
rooms=old('house-xxvi')['apertures']
chart=read('priv/grounding/twentieth/lawful-relationings.json')['chart']
B=A(chart['basis'])
def across(p):
    return (p-chart['native'])@B+chart['table']
seam=A(wall['seam'])
bar=A(near['prepared'])
C=seam.mean(0)
eq(bar.mean(0),C)
axis=(seam[1]-seam[0])/4
eq(axis,[1,0,0])
base=A(wall['edges'][0]['points'])
S=A(read('docs/architecture/inspectioning/machine-atlas/source-world.json')['eye'])
H=base.mean(0)
def rot(i):
    a=math.radians(9*i)
    c,s=math.cos(a),math.sin(a)
    return A([[1,0,0],[0,c,s],[0,-s,c]])
def pose(p,i):
    return C+.4*i*axis+(p-C)@rot(i)
def pair(l,r):
    q=base.copy()
    for ids,i in [([0,3],l),([1,2],r)]:
        q[ids]=pose(base[ids],i)
        eq(pose(q[ids],-i),base[ids])
    return q
for w in wall['edges']:
    q=pair(w['l'],w['r'])
    eq(q if w['side']=='A' else across(q),w['points'])

def meeting(face):
    p,q,_,s=face
    u,v=q-p,s-p
    n=np.cross(u,v)/norm(np.cross(u,v))
    d=H-S
    t=(p-S)@n/(d@n)
    k=(p-H)@n/(-d@n)
    h=S+t*d
    eq(t+k,1)
    eq(h,H+k*(-d))
    uv=A([(h-p)@z/(z@z) for z in [u,v]])
    eq(p+uv[0]*u+uv[1]*v,h)
    return dict(t=t,back=k,uv=uv,signed=d@n,returned=-d@n,
                finite=bool(-1e-10<=t<=1+1e-10 and min(uv)>=0 and max(uv)<=1))
def metrics(l,r):
    q=pair(l,r)
    u,v=q[1]-q[0],q[2]-q[3]
    widths=A([norm(u),norm(v)])
    return dict(L=l,R=r,common=(l+r)/2,differential=(r-l)/2,
                width=widths,stationMargins=1.2-.4*np.abs([l,r]),
                longitudinal=u[0],crossDot=u@(q[3]-q[0]),
                triple=np.linalg.det(q[1:]-q[0]),
                ray=meeting(q) if l==r else None)
out=dict(native=native,atlas=bill,fixture=wall['rev'],S=S,H=H,bar=bar,seam=seam,poses=[],owners={})
for l in range(-5,6):
    for r in range(-5,6):
        row=metrics(l,r)
        eq(row['width'],metrics(0,r-l)['width'])
        assert np.allclose(row['width'],4,rtol=0,atol=1e-9)==(l==r)
        assert (abs(row['triple'])<1e-9)==(l==r)
        out['poses'].append(row)
        for k,room in rooms.items():
            for name,p in [('A',pair(l,r)),('B',across(pair(l,r)))]:
                U=A(room['basis'])
                scale=room['scale']
                def place(x):
                    return room['G']+scale*(x-[3,0,-3])@U
                local=place(p)
                restored=(local-room['G'])@U.T/scale+[3,0,-3]
                if name=='B':
                    restored=(restored-chart['table'])@B.T+chart['native']
                eq(restored,pair(l,r))
                if (l,r)==(-1,1):
                    out['owners'][k+name]=dict(endpoints=local,unitStep=scale*.4*axis@U,
                        lowerUpperWidthsM=scale*row['width'])

# The two opposite widths can agree only at zero relative rotation
# or at the second root of the axial rotation in the YZ cross-section.
p,q=base[:2]-C
d0=(p[0]-q[0])/.4
out['planeRoot']=[metrics(-d/2,d/2) for d in [d0-.001,d0,d0+.001]]
def gap(d):
    return np.diff(metrics(0,d)['width']**2)[0]
A1=(gap(10)+gap(-10))/2
A2=(gap(10)-gap(-10))/2
for d in np.linspace(-10,10,81):
    a=d*math.pi/20
    eq(gap(d),A1*(1-math.cos(a))+A2*math.sin(a))
out['widthCoefficients']=[A1,A2]
out['otherEqualWidthStep']=math.atan(-A2/A1)*40/math.pi

# Exact piecewise quadratic minimum of squared segment to a closed axis-aligned box.
def closest(start,end,lo,hi):
    d=end-start
    stops={0.,1.}
    for j in range(3):
        if abs(d[j])>1e-12:
            for edge in (lo[j],hi[j]):
                t=(edge-start[j])/d[j]
                if 0<t<1:
                    stops.add(t)
    cuts=sorted(stops)
    for a,b in zip(cuts,cuts[1:]):
        mid=start+(a+b)*d/2
        mask=(mid<lo)|(mid>hi)
        denom=d[mask]@d[mask]
        if denom>0:
            t=((mid.clip(lo,hi)-start)[mask]@d[mask])/denom
            stops.add(float(np.clip(t,a,b)))
    def f(t):
        p=start+t*d
        return norm(p-p.clip(lo,hi))
    t=min(stops,key=f)
    point=start+t*d
    return dict(distance=f(t),t=t,point=point,pad=point.clip(lo,hi))
assembly=read(ins+'operating-witness.json')['assembly']
coil=A(assembly['coil'])
out['pads']=[]
for foot in assembly['footings']:
    pad=A(foot['platform'])
    lo,hi=pad.min(0),pad.max(0)
    eq(hi-lo,[.25,0,.25])
    options=[]
    for i in list(range(49))+list(range(96,145)):
        f=closest(S,coil[i],lo,hi)
        rev=closest(coil[i],S,lo,hi)
        eq(f['distance'],rev['distance'])
        eq(f['t']+rev['t'],1)
        options.append(dict(i=i,reverse=rev['t'],**f))
    best=min(options,key=lambda v:v['distance'])
    out['pads'].append(dict(station=foot['station'],zGap=lo[2]-max(coil[:,2]),best=best))
eq((coil[96:]-coil[:49])@B,np.tile([0,0,1],(49,1)))
g=read(ins+'fourteenth-gauge-office.json')['returnSection']
O=A(g['fromThere'])
eq(S,g['towardTwo'])
lo,hi=A(g['seatBack']['bounds'])
ts=(A([lo[2],hi[2]])-O[2])/(S-O)[2]
cuts=O+ts[:,None]*(S-O)
assert np.all(cuts>=lo-1e-10) and np.all(cuts<=hi+1e-10)
eq(ts,[9/49,15/49])
out['gauge']=dict(section=[O,S],cuts=cuts,t=ts,reverse=1-ts[::-1],arrival=None)
# Controlled comparison against the return section in the opposite direction.
def coincidence(s):
    h=meeting(pair(s,s))
    x=S+h['t']*(H-S)
    y=S+h['t']*(O-S)
    return dict(station=s,parameter=h['t'],residual=h['t']-40/49,
                receiver=x,gauge=y,distance=norm(x-y))
a,b=-2.,-1.
assert coincidence(a)['residual']<0<coincidence(b)['residual']
for _ in range(50):
    m=(a+b)/2
    if coincidence(m)['residual']<0:
        a=m
    else:
        b=m
out['falseLock']=[coincidence(s) for s in [-2,(a+b)/2,-1,0]]
assert out['falseLock'][1]['distance']>0
out['cornerControls']=[]
for l,r in [(-1,1),(1,-1),(0,1),(-d0/2,d0/2),(-1,-1)]:
    p,q,z,v=pair(l,r)
    u,w=q-p,v-p
    N=np.cross(u,w)/norm(np.cross(u,w))
    out['cornerControls'].append(dict(L=l,R=r,offPlane=(z-p)@N,
        fourthCornerError=norm(z-(q+w)),skew=u@w))
for row in out['poses']:
    if row['L']==row['R']:
        k=row['L']
        face=pair(k,k)
        h=row['ray']
        flipped=meeting(face[[1,0,3,2]])
        eq(flipped['uv'],[1-h['uv'][0],h['uv'][1]])
        eq(flipped['signed'],-h['signed'])
        eq(h['back'],flipped['back'])
        eq(pose(H,-k),pair(-k,-k).mean(0))
        h['oppositeUV']=flipped['uv']
        h['reciprocalForward']=bool(h['finite'] and h['back']>1e-9 and -flipped['signed']>1e-9)
assert [r['L'] for r in out['poses'] if r['ray'] and r['ray']['reciprocalForward']]==list(range(-5,0))
Path('lock-xxv.json').write_text(json.dumps(out,default=lambda x:x.tolist(),indent=2,ensure_ascii=False)+'\n')

ink,red,green,grey='#142e43','#a63824','#00665c','#516373'
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 695" width="920" height="695"><title>Common and differential Wall tests from the Chair</title><rect width="920" height="695" fill="#faf9f4"/><g font-family="DejaVu Sans,sans-serif">']
def label(x,y,s,size=16,c=ink,anchor='start'):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{c}" text-anchor="{anchor}">{s}</text>')
def line(x,y,x2,y2,c):
    svg.append(f'<path d="M{x} {y}L{x2} {y2}" stroke="{c}" stroke-width="2"/>')
label(40,37,'BILL GREEN XXV     /     CR-127      •      20 DEC 2026',15,green)
label(40,82,'Where the original sight line stops',32)
label(40,120,'Common station   •   S → H   •   numbers below are the signed plane parameters',18)
for i,r in enumerate([r for r in out['poses'] if r['ray']]):
    x=80+76*i
    c=green if i<5 else ink if i==5 else red
    label(x,163,str(i-5),18,c,'middle')
    label(x,204,'●' if i<5 else '◆' if i==5 else '×',29,c,'middle')
    label(x,238,"%.3f"%r['ray']['t'],16,c,'middle')
label(40,282,'●   Interior in both directions with face reversal',16,green)
label(480,282,'◆   Return starts on H',16)
label(695,282,'×   Beyond H',16,red)
line(40,306,880,306,grey)
label(40,349,'Two edge lengths under differential travel',25)
label(40,382,'EX-TENTS    /    R − L in address steps    /    continuous curves are comparisons',16,grey)
X=lambda d:460+61*d
Y=lambda v:518-43*(v-4)
line(X(-6),Y(4),X(6),Y(4),grey)
for i in range(-6,7):
    label(X(i),655,str(i),15,ink,'middle')
for v in [2,4,6]:
    label(73,Y(v)+5,str(v),15,grey,'middle')
for j,c in enumerate([green,red]):
    pts=' '.join(f'{X(d):.2f},{Y(metrics(0,d)["width"][j]):.2f}' for d in np.linspace(-6,6,121))
    svg.append(f'<polyline points="{pts}" fill="none" stroke="{c}" stroke-width="3"/>')
    for d in range(-6,7):
        svg.append(f'<circle cx="{X(d)}" cy="{Y(metrics(0,d)["width"][j])}" r="4" fill="{c}"/>')
label(845,466,'1–2',15,green)
label(845,606,'4–3',15,red)
label(460,684,'Short-Bar comparison range shown    •    full ±10 separation in signed data',14,grey,'middle')
Path('lock-xxv.svg').write_text(''.join(svg)+'</g></svg>\n')
