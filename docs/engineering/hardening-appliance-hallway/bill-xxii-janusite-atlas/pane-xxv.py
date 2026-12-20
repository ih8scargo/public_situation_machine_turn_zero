"""Rebuild the two-face NINTH comparison without appointing a new camera."""
import json
from pathlib import Path
from itertools import product
from math import dist, sqrt, atan, degrees

out = Path(__file__).resolve().with_suffix('.svg')
root = out.parents[4]
def read(p): return json.loads((root/p).read_text())
atlas='docs/architecture/inspectioning/machine-atlas/'
world=read(atlas+'source-world.json')
stock=world['stock']
route=read('docs/architecture/inspectioning/one-working-machine/operating-witness.json')['route']
trial=read(atlas+'third/perch-plates/measurements.json')['perchTrial']['ray']
g='priv/grounding/'
law=read(g+'twentieth/lawful-relationings.json')
centers=read(g+'twentieth/twentieth-c-relationings.json')['tongue']['cup']['centers']
fit=law['piece']['fittings']
chart=law['chart']
def dot(a,b):return sum(x*y for x,y in zip(a,b))
def sub(a,b):return [x-y for x,y in zip(a,b)]
def at(a,b,t):return [x+t*(y-x) for x,y in zip(a,b)]
def B(p):return [x+dot(sub(p,chart['native']),e) for x,e in zip(chart['table'],zip(*chart['basis']))]
def inverse(p):return [x+dot(sub(p,chart['table']),e) for x,e in zip(chart['native'],chart['basis'])]
def vertices(box):return list(product(*zip(*box)))
def check(p,q):assert dist(p,q)<1e-12,(p,q)
pan=stock['cb:seat']['bounds']
cloth=fit['sail'][0][:4]
eye,tip=fit['human-bearing'][0]
light,ltip=fit['main-projection'][0]
P=law['pivot']
C=centers['clothChord']
check(at(cloth[0],cloth[2],.5),C)
table=centers['table']
five=at(eye,table,1+1.5/dist(eye,table))
O=trial['toward']
lo,hi=world['eight']
check(O,[(lo[0]+hi[0])/2,hi[1]-abs(trial['delta'][1]),hi[2]])
screens=read(g+'eighteenth/responsive-registration.json')['screens']['perch']
ax,ax2=stock['cb:square-axle']['bounds']
stile=round(ax2[0]-ax[0],12)
left,right=ax[0],screens[2][0]-3*stile
bottom,top=stock['cb:monitor']['bounds'][1][1]+2*stile,screens[2][1]-stile
near=screens[0][2]
far=near+stile
def project(p,z):
    t=(z-O[2])/(p[2]-O[2])
    return at(O,p,t),t
def inside(q):
    return left<=q[0]<=right and bottom<=q[1]<=top
def hit(p,z):
    q,t=project(p,z)
    reverse=at(p,O,1-t)
    check(q,reverse)
    check(B(q),at(B(p),B(O),1-t))
    check(inverse(B(q)),q)
    return 0<=t<=1 and inside(q)
print('NINTH',left,right,bottom,top,near,far)
for name,p in [('Eye',eye),('Light',light),('FIVE',five),('P',P),('Seat',law['seat']),('Cloth center',C)]:
    print(name,[(hit(p,z),*[round(v,7) for v in project(p,z)[0][:2]]) for z in [near,far]])
for i in [0,3,1,2]:
    p=cloth[i]
    print('purchase',i,B(p),[hit(p,z) for z in [near,far]])
for z in [near,far]:
    p=[project(x,z)[0] for x in vertices(pan)]
    f=[project(x,z)[0] for x in cloth]
    assert all(left<x[0]<right for x in p+f)
    gap=min(x[1] for x in f)-max(x[1] for x in p)
    assert gap>0
    print('projected gap',z,gap)
# Invert the upper stop at the first cut from O and lower stop at the second.
ymax=O[1]+(top-O[1])*(C[2]-O[2])/(far-O[2])
print('Cloth maximum Y and clear fraction',ymax,(ymax-cloth[0][1])/.22)
assert cloth[0][1]<ymax<C[1]
for y in [pan[0][1],pan[1][1]]:
    zmax=O[2]+(near-O[2])*(y-O[1])/(bottom-O[1])
    print('pan Y, cutoff Z, clear fraction',y,zmax,(zmax-pan[0][2])/.7)
    assert pan[0][2]<zmax<pan[1][2]
    for x in [pan[0][0],pan[1][0]]:
        for eps in [-1e-6,1e-6]:
            assert all(hit([x,y,zmax+eps],z) for z in [near,far])==(eps<0)
for eps in [-1e-6,1e-6]:
    assert all(hit([3,ymax+eps,C[2]],z) for z in [near,far])==(eps<0)
assert min(x[2] for x in vertices(pan))-C[2]>.13999
for z in (near,far):
    assert hit(eye,z) and not hit(five,z)
    assert hit(light,z)
    assert hit(P,z)
assert min(q[2] for q in cloth)==max(q[2] for q in cloth)
collar=fit['collar'][0]
u=sub(collar[1],collar[0])
t=dot(sub(P,collar[0]),u)/dot(u,u)
print('collar',dist(*collar),t,dist(P,at(*collar,max(0,min(1,t)))))
print('angle',degrees(atan(1/sqrt(2))),'Eye to SEAM',dist(eye,centers['issuing']))
print('Valve',route['valve'],'Mixing',[(v['id'],v['point']) for v in route['ribbon'] if 'Mixing' in v['id']])
# R59 retained wall, local X projected into its plane.
def unit(v):return [x/sqrt(dot(v,v)) for x in v]
def cross(u,v):return [u[i-2]*v[i-1]-u[i-1]*v[i-2] for i in range(3)]
four=at(table,five,1/1.5)
N=unit(sub(five,table))
U=unit(sub([1,0,0],[N[0]*x for x in N]))
V=cross(N,U)
wall=[[x+i*y+j*z for x,y,z in zip(four,U,V)] for i,j in [(-.8,-1),(.8,-1),(.8,1),(-.8,1)]]
def testwall(p,q):
    t=dot(sub(four,p),N)/dot(sub(q,p),N)
    e=sub(at(p,q,t),four)
    return t,dot(e,U),dot(e,V)
check(testwall(five,table),[1/3,0,0])
check(testwall(table,five),[2/3,0,0])
print('Wall from Opening to FIVE',testwall(O,five))
print('R59 reverse',testwall(five,O))
S=centers['issuing']
print('Eye-Table to SEAM plane',at(eye,table,(S[2]-eye[2])/(table[2]-eye[2])))
print('SEAM center ray at Table level',at(eye,S,(table[1]-eye[1])/(S[1]-eye[1])))
for z in (near,far):
    print('Wall center',project(four,z))
for p in [P,eye,light,table,five,four,O,*cloth,*vertices(pan),*wall]:
    check(inverse(B(p)),p)
for i in [0,1,2,3]:
    assert hit(cloth[i],near)
    assert hit(cloth[i],far)==(i in (0,1))
print('C',C,'P',P,'plate',B(O),B(P),B(C))
gates={q['id']:q for q in route['gates']}
gate=gates['Projectioning Crossing']
check(gate['origin'],light)
def gatehit(p):
    n=gate['axis']
    t=dot(sub(light,O),n)/dot(sub(p,O),n)
    r=sub(at(O,p,t),light)
    return [t,dot(r,gate['width']),dot(r,gate['up'])]
for name,p in [('Eye',eye),('Light',light),('P',P),('C',C)]:
    print(name,gatehit(p))
print('gate edges', [dist(p,q) for p,q in zip(gate['aperture'],gate['aperture'][1:])])
for obj in [vertices(pan),cloth]:
    vals=[gatehit(p) for p in obj]
    assert all(0<q[0]<1 for q in vals)
    print('gate UV',[(min(col),max(col)) for col in list(zip(*vals))[1:]])
    assert min(q[1] for q in vals)>.5
    for p,(t,x,y) in zip(obj,vals):
        check(B(at(O,p,t)),at(B(p),B(O),1-t))
        check(at(O,p,t),[a+x*b+y*c for a,b,c in zip(light,gate['width'],gate['up'])])
# The default Light follows its own source. The passage test above aims a comparison at O.
assert dot(sub(ltip,light),sub(O,light))!=0
assert dist(unit(sub(ltip,light)),unit(sub(O,light)))>.1
assert testwall(O,five)[0]<0 and testwall(five,O)[0]>1
ink,grey,teal,gold,red,blue='#eef6fc','#9fb9cc','#60dfc4','#ffcd77','#ff9191','#93baff'
s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1260 1250"><rect width="1260" height="1250" fill="#102237"/><g font-family="sans-serif">']
def label(x,y,msg,c=ink,n=16):
    s.append(f'<text x="{x}" y="{y}" fill="{c}" font-size="{n}">{msg}</text>')
def line(ps,c=grey,w=2,dash='none'):
    pts=' '.join(f'{x:.3f},{y:.3f}' for x,y in ps)
    s.append(f'<polyline points="{pts}" stroke="{c}" stroke-width="{w}" fill="none" stroke-dasharray="{dash}"/>')
def mark(p,c):
    s.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="4" fill="{c}"/>')
def hull(ps):
    pts=sorted(set(ps))
    def half(seq):
        out=[]
        for x,y in seq:
            while len(out)>1:
                (a,b),(c,d)=out[-2:]
                if (c-a)*(y-b)>(d-b)*(x-a): break
                out.pop()
            out.append((x,y))
        return out
    return half(pts)[:-1]+half(reversed(pts))
def outline(points,c):line(hull(points),c,2.6)
label(35,46,'XXV     /     Computatorium     •     Sight from the inherited upper opening O',ink,26)
for i,(name,col) in enumerate([('Pan',teal),('Sail Cloth',gold),('Collar',red),('R59 Wall',blue),('Table',grey),('Gauge / axis',ink)]):
    label(42+i*200,85,name,col,18)
door=gates['CUBICAL Letter Cage']['origin']
rim=[4.5,-.32,-3]
mix=[x['point'] for x in route['ribbon'] if x['id'] in ('Mixing · ONWARD','Groundward Selectioning Valve','Mixing · UPSTANDING')]
for j in (0,1):
    X=42+612*j
    label(X,132,['01    A plan    +X right, +Z up','02    B elevation    +X′ right, −Z′ up'][j],ink,19)
    def plane(p):
        x,y,z=B(p) if j else p
        return (X+82*(x-(4.65 if j else 1.65)),423-40*(.4-z) if j else 233-52*p[2])
    for box,col in [(stock['cb:table']['bounds'],grey),(pan,teal),(stock['cb:square-axle']['bounds'],ink)]:
        outline(list(map(plane,vertices(box))),col)
    line(list(map(plane,[rim,door])),ink)
    line(list(map(plane,mix)),red,3)
    line(list(map(plane,collar)),red,4)
    line(list(map(plane,[eye,table,four,five])),grey,1,'5 4')
    outline(list(map(plane,wall)),blue)
    outline(list(map(plane,cloth)),gold)
    for pt,col in [(P,teal),(route['valve'],red),(door,ink),(rim,ink),(O,ink),(table,grey),(route['cob'],gold)]:
        mark(plane(pt),col)
    label(X+248,171,'O')
    label(X+67,182,'COB',gold)
    label(X+8,340 if j==0 else 360,"Collar",red)
    label(X+150,382,"Valve",red)
    label(X+493,242,"Wall",blue)
    label(X+222,459,'Floor rim → Door',ink)
    label(X+280,302 if j==0 else 278,'Table',grey)
line([(35,482),(1225,482)])
label(40,520,'03    NINTH sections    /    from O toward the two finite cuts',ink,20)
for j,z in enumerate([near,far]):
    X=45+j*610
    def view(p):return (X+248*(p[0]-left),776-248*(p[1]-bottom))
    label(X,558,f'A Z = {z:.2f}    /    B Y′ = {z+5.02:.2f}',grey)
    outline([view([x,y]) for x,y in product((left,right),(bottom,top))],grey)
    for obj,col in [(cloth,gold),(vertices(pan),teal)]:
        outline([view(project(p,z)[0]) for p in obj],col)
    for p,col in [(eye,ink),(P,teal),(light,blue),(C,gold)]:mark(view(project(p,z)[0]),col)
    label(X+260,682,'Eye',ink)
    label(X+260,724,'P',teal)
    label(X+13,735,'Light',blue)
    label(X+300,621,'Cloth',gold)
    label(X+260,775,'Pan',teal)
label(45,874,'Below sill = clipped pan. Above header = clipped Cloth. Both cuts must pass. Reverse path uses the same points.',grey)
line([(35,884),(1225,884)])
label(42,915,'04    Projectioning Crossing    /    signed width and up',ink,19)
def gateview(pt):return (155+205*pt[0],976-108*pt[1])
outline([gateview(p) for p in product((-.5,.5),(-.165,.165))],ink)
for obj,col in [(cloth,gold),(vertices(pan),teal)]:
    outline([gateview(gatehit(p)[1:]) for p in obj],col)
mark(gateview([0,0]),blue)
label(44,1031,'Gate 1 × .33',ink)
label(430,1004,'Cloth',gold)
label(423,1152,'Pan',teal)
label(610,934,'05    Signed section    /    +Z right, +Y up',ink,19)
def side(p):return (705+86*(p[2]+3.49),1192-35*p[1])
for p,col in [(C,gold),(P,teal),(eye,ink),(light,blue)]:line([side(O),side(p)],col,1.6)
for z in (near,far):line([side([0,bottom,z]),side([0,top,z])],red,4)
outline(list(map(side,vertices(pan))),teal)
line([side(cloth[0]),side(cloth[2])],gold,4)
label(1150,967,'O')
label(607,1127,'Cloth',gold)
label(732,1224,'Pan',teal)
label(928,1132,'NINTH cuts',red)
out.write_text('\n'.join(s+['</g></svg>'])+'\n')

# Convex Z slabs for every possible target in the closed native pan.
for source in [centers['camera'],eye]:
    check(inverse(B(source)),source)
    for q in vertices(pan):
        assert C[2]<min(source[2],q[2])<=max(source[2],q[2])<near
        assert B(C)[1]<min(B(source)[1],B(q)[1])<=max(B(source)[1],B(q)[1])<B([0,0,near])[1]
check(sub(centers['camera'],table),[0,3,0])
print('Camera',centers['camera'],B(centers['camera']))
print('O to pan top P fraction',project(P,near)[1])
