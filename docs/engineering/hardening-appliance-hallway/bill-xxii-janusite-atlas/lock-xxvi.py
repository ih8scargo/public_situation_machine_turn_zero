"""Run at review root with Python and NumPy. Native export is a separate fixture."""
import json, math
import numpy as np
from pathlib import Path
from subprocess import check_output
p=Path(__file__).resolve().relative_to(Path.cwd()).with_suffix('')
a=json.loads(p.with_name(p.name+'-sources.json').read_text())
rev=a['native']
def source(path):
    return json.loads(check_output(['git','show',rev+':'+path]))
def atlas(name):
    return json.loads(check_output(['git','show','8d1113f47d711fc9e604a7585049da3ebefd5307:'+str(p.parent/(name+'.json'))]))
base='docs/architecture/inspectioning/one-working-machine/'
g=source(base+'fountain-geometry-sources.json')
op=source(base+'operating-witness.json')
law=source('priv/grounding/twentieth/lawful-relationings.json')
pairs=atlas('pairs-xxvi')
old=atlas('wall-xxv')
rooms=atlas('ring-xxvi')['rooms']
A=lambda q:np.asarray(q,dtype=float)
norm=np.linalg.norm
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
x,y,z=np.eye(3)
B=A(law['chart']['basis'])
def sign(q):return (A(q)-law['chart']['native'])@B+law['chart']['table']
def inverse(q):return (A(q)-law['chart']['table'])@B.T+law['chart']['native']
def turn(degrees):
    c,s=math.cos(math.radians(degrees)),math.sin(math.radians(degrees))
    return A([[1,0,0],[0,c,s],[0,-s,c]])
def root(f,lo,hi):
    assert f(lo)*f(hi)<0
    for _ in range(60):
        m=(lo+hi)/2
        if f(m)==0:return m
        if f(m)*f(lo)<0:hi=m
        else:lo=m
    return (lo+hi)/2
r=a['alpha']
F=A(r['receiver'])
K=A(r['seam']).mean(0)
bar=A(r['bar'])
H=A(r['tail'])
I=A(r['eye']['hit']['point'])
S=A(r['eye']['origin'])
road=A(r['road']['path'])
D=sum(norm(v) for v in np.diff(road,axis=0))
C=norm(road[-1]-road[0])
V=D-C
eq(road,r['course'])
eq(H,F.mean(0))
eq(H,road[-1])
eq(K,bar.mean(0))
eq(C,r['road']['chord'])
eq(D,r['road']['developed'])
def pose(q,k):return K+(q-K)@turn(9*k)+.4*k*x
def face(l,h):return A([pose(q,l if i in (0,3) else h) for i,q in enumerate(F)])
def width(f):return [norm(f[1]-f[0]),norm(f[2]-f[3])]
def twist(f):return norm(f[0]+f[2]-f[1]-f[3])
def basis(f):
    u,v=f[1]-f[0],f[3]-f[0]
    eq([norm(u),norm(v),u@v,twist(f)],[4,4,0,0])
    return A([u/4,v/4,np.cross(u,v)/16])
def clip(f,start,end):
    u,v,n=basis(f)
    d=end-start
    t=n@(f[0]-start)/(n@d)
    pt=start+t*d
    uv=A([u,v])@(pt-f[0])/4
    return dict(t=t,point=pt,uv=uv,signed=n@d,margin=4*min(*uv,*(1-uv)),
                finite=bool(0<t<=1+1e-9 and min(*uv,*(1-uv))>1e-9))
def both(f,start,end):
    out=clip(f,start,end)
    back=clip(f[[1,0,3,2]],end,start)
    eq(back['t'],1-out['t'])
    eq(back['point'],out['point'])
    eq(back['uv'],[1-out['uv'][0],out['uv'][1]])
    eq(back['signed'],out['signed'])
    eq(clip(sign(f),sign(start),sign(end))['uv'],out['uv'])
    return dict(out=out,back=back)
def at(path,length):
    for u,v in zip(path,path[1:]):
        size=norm(v-u)
        if length<=size+1e-10:return u+(v-u)*length/size
        length-=size
    raise ValueError(length)
def key(r):
    i=r['identity']
    return (r['file']['id'],r['file']['revision'],i['holding'],i['pocket'],i['address'],i['material'],
            i['turn'],i['revision'],r['subject']['revision'],i['road'])
assert key(a['alpha'])!=key(a['beta'])
assert a['alpha']['identity']['road']==a['beta']['identity']['road']
for owner in ['alpha','beta']:
    d=a[owner]
    assert d['mounting'] is None and d['piton'] is None
    eq(d['road']['path'],road)
    eq(d['course'],road)
    assert d['identity']['road']==d['toyRoad']['registration']==d['road']['registration']
    assert d['identity']['revision']!=d['subject']['revision']
    assert d['pin']['qualified_same_occasion_meeting'] is None
    for k in ['point_of_purchasing','acquired_pinning']:eq(d['pin'][k],H)
    assert len(d['pairs'])==242 and len(d['curves'])==44 and len(d['gaugeCases'])==12
    for e in d['pairs']:
        s,t=e['l'],e['r']
        f=face(s,t)
        eq(e['corners'],f if e['side']=='A' else sign(f))
        eq([pose(q,-k) for q,k in zip(f,[s,t,t,s])],F)
        eq(inverse(sign(f)),f)
    for e in d['curves']:
        k=e['i']
        fixed=road[0] if e['lock']=='from' else H
        q=fixed+(road-fixed)@turn(9*k)
        eq(e['points'],q if e['side']=='A' else sign(q))
        eq(e['issued'],D*abs(k)/5)
        eq(fixed+(q-fixed)@turn(-9*k),road)
    for e in d['gaugeCases']:
        eq(e['q'],V*e['index']/5)
        q=at(road,C+e['q'])
        eq(e['tip'],q)
        eq(e['signed_tip'],q if e['face']=='A' else sign(q))
        eq(e['residual'],0)
for e in old['edges']:
    f=face(e['l'],e['r'])
    eq(e['points'],f if e['side']=='A' else sign(f))
grid=[]
for s in range(-5,6):
    for t in range(-5,6):
        f=face(s,t)
        c,d=(s+t)/2,(t-s)/2
        eq([c-d,c+d],[s,t])
        residual=twist(f)
        eq(residual,8*abs(math.sin(math.pi*d/20)))
        rigid=bool(residual<1e-9 and max(abs(A(width(f))-4))<1e-9)
        assert rigid==(s==t)
        grid.append(dict(L=s,R=t,common=c,differential=d,widths=width(f),fourth=residual,
                         rigid=rigid,gripMargin=1.2-.4*max(abs(s),abs(t))))
def separation(delta):
    f=face(-delta/2,delta/2)
    return (f[1]-f[0])@x
flat=root(separation,1,3)
other=face(-flat/2,flat/2)
windows={}
for wall in r['walls']:
    assert wall['pivotRefusal']
    upper,lower=map(A,[wall['upper'],wall['lower']])
    eq(upper[:2],r['seam'])
    eq(lower[[3,2]],r['seam'])
    windows[wall['index']]={tag:both(f,I,H) for tag,f in [('upper',upper),('lower',lower)]}
    assert not windows[wall['index']]['lower']['out']['finite']
gate=windows[-1]['upper']['out']
assert gate['finite'] and gate['signed']>0
def order(k):return clip(face(k,k),I,H)['t']-gate['t']
switch=root(order,-3,-2)
seats=[]
for k in range(-5,6):
    ff=face(k,k)
    test=both(ff,I,H)
    moved=pose(H,k)
    eq(moved,ff.mean(0))
    frac=abs(k)/5
    tip=at(road,C+V*frac)
    endFrom=road[0]+(H-road[0])@turn(9*k)
    signed=basis(ff)[2]@(H-ff[0])
    seats.append(dict(k=k,incidence=test,grip=K+.4*k*x,margin=1.2-.4*abs(k),
        windowOrderGap=order(k)*norm(H-I),heldPlane=signed,centerError=norm(H-moved),
        q=V*frac,issued=D*frac,tip=tip,gaugeToPin=norm(tip-H),fromToPin=norm(endFrom-H),
        gaugeMinusIssued=C*(1-frac)))
usable=[v['k'] for v in seats if v['margin']>=-1e-9 and v['incidence']['back']['t']>1e-9
        and v['incidence']['out']['finite'] and v['windowOrderGap']>0]
assert usable==[-2,-1]
# For datum q, solve a continuous equal-pose receiver plane through its actual COB tip.
def plane(k,q):
    f=face(k,k)
    return (q-f[0])@basis(f)[2]
locus=[]
for j in range(6):
    q=j*V/5
    tip=at(road,C+q)
    k=0. if j==5 else root(lambda s:plane(s,tip),-1,0)
    hit=clip(face(k,k),I,tip)
    eq(hit['t'],1)
    assert hit['margin']>0
    locus.append(dict(q=q,k=k,tip=tip,margin=hit['margin'],residual=plane(k,tip),
                      neighbors=[plane(k+h,tip) for h in [-.001,.001]]))
print('window',gate,'switch',switch,'q loci',[e['k'] for e in locus])
print('cases',[(e['k'],e['windowOrderGap'],e['heldPlane'],e['centerError']) for e in seats if -3<=e['k']<=0])

# A04 at the native Table center. Preserve native plan direction and station sign.
T=A(g['table']['surface'])
G=A(pairs['G'])
coil=A(op['assembly']['coil'])
up=A(r['gaugeCases'][0]['axis'])
eq(up,(y+z)/np.sqrt(2))
eq(A(op['assembly']['transitions'][0]['displacement']),np.sqrt(2)*up)
eq(up@B,(y-z)/np.sqrt(2))
eq(np.diff(coil[[0,96]],axis=0)[0]@B,z)
arcs={s['bearing']:A(s['overlay']) for s in g['gauge']['references']}
assert g['gauge']['reading']['addresses']==list(range(25))
angular=[]
for j in range(25):
    u=(arcs[6][j]-T)/1.5
    eq(u,[math.cos(j*math.pi/48),0,-math.sin(j*math.pi/48)])
    eq([arcs[k][j]-T for k in (4,6,8)],[u,1.5*u,2*u])
    eq(coil[96-j]-G,arcs[6][j]-T+(-1+j/96)*y)
    eq((arcs[6][j]-T)@B,(coil[96-j]-G+(1-j/96)*y)@B)
    matches=[i for i in range(-5,6) if 12*abs(i)==5*j]
    angular.append(dict(j=j,degree=3.75*j,placed=96-j,absStations=matches,
                        delta=coil[96-j]-arcs[6][j],nextGap=norm(arcs[6][abs(j-1)]-arcs[6][j])))
assert [e['j'] for e in angular if e['absStations']]==[0,12]
eq(-z@turn(45)@up,0)
eq(y@turn(45),up)
eq(-z@turn(45),y@turn(-45))
# Only a projected component comparison. A04 does not elect a physical station.
gap=next(t for t in pairs['pads'] if t['index']==36)['minimumZGap']
eq(gap,.285-1.5*(.5-math.sqrt(2)/4))
eq(z@B,y)
qGap=root(lambda q:q*up[2]-gap,0,V)
kGap=qGap*5/V
axial=(T-K)@up
trialAngle=root(lambda theta:(T-K)@(y@turn(theta))-10*gap,44,46)
# Ordered native Bar and entered Gauge amounts use distinct origins.
terminal=road[-1]-road[-2]
fixed=H-terminal/norm(terminal)*V
eq(fixed,at(road,C))
eq(norm(fixed-H),V)
assert norm(terminal)>V
fracReverse=root(lambda f:D*(1-f)-(C+V*f),0,1)
opposed=5*fracReverse
tip=at(road,C+V*fracReverse)
opposedGap=norm((tip-H)@turn(opposed*9)+H-tip)
assert opposedGap>0
# The retained Gauge section has no common point with the issued Road:
# every point on the first segment with x <= 3.22 has Y >= 2.4.
O,S2=A(a['gauge'])
eq(S,S2)
assert min(road[1:,0])>O[0] and min(road[:2,1])>O[1]
assert min(road[:,2])>=S[2]-1e-9
eq([S[2]-O[2],O[1]-S[1]],[.49,.1])
eq([a['alpha']['gaugeCases'][5]['tip'],a['beta']['gaugeCases'][11]['tip']],[H,H])
# Signed reciprocal frames, retaining separate room scales and occurrence keys.
roomViews={}
for name,o in rooms.items():
    m,scale=A(o['basis']),o['scale']
    for side in 'AB':
        def place(q):return o['G']+((sign(q) if side=='B' else q)-G)@m*scale
        def restore(q):
            v=(q-o['G'])@m.T/scale+G
            return inverse(v) if side=='B' else v
        checks={}
        for tag,q in dict(bar=bar,seam=A(r['seam']),window=A([I,gate['point'],H]),gauge=A(a['gauge']),road=road).items():
            checks[tag]=place(q)
            eq(restore(checks[tag]),q)
        for row in grid:
            f=face(row['L'],row['R'])
            eq(restore(place(f)),f)
        roomViews[name+side]=checks
result=dict(revision=rev,grid=grid,flat=dict(difference=flat,widths=width(other),fourth=twist(other)),
    angles=angular,window=windows,orderRoot=switch,orderPerturbation=[order(switch+h)*norm(H-I) for h in (-.001,.001)],
    candidates=usable,stations=seats,tipOnPlane=locus,
    prefix=dict(developed=D,chord=C,range=V,reversedStation=opposed,reversedSpatialGap=opposedGap),
    pad=dict(gap=gap,scaled=gap*10,q=qGap,k=kGap,axial=axial,trialAngle=trialAngle,
             residuals=[(i*V/5*up[2]-gap) for i in (1,2)]),
    roomViews=roomViews,physicalLock=None,actualWidthElection=None,stationBinding=None)
p.with_suffix('.json').write_text(json.dumps(result,default=lambda a:a.tolist(),indent=2,allow_nan=False)+'\n')
print(result['prefix'],result['pad'],result['orderPerturbation'],angular[12])

for owner in ('alpha','beta'):
    close,trial=a[owner]['nearControls']
    eq(norm(A(close['tip'])-H),1e-6)
    eq(trial['q'],qGap)
    eq(trial['tip'],at(road,C+qGap))
    assert norm(A(trial['tip'])-H)>.18
    assert a[owner]['identity']['revision']!=a[owner]['subject']['revision']
eq(A(a['alpha']['gaugeCases'][11]['signed_tip']),sign(H))
# The physical axis of the groundward selection valve is not the Wall seam.
assert max(A(a['flap']['outline'])[:,2]) < K[2]-2
assert all(not e['rigid'] or e['L']==e['R'] for e in grid)
eq(twist(face(-1,1)),8*math.sin(math.pi/20))
assert 0<abs(separation(2))<.008
# Test in both orders with the native unit normal, including strict address ordering.
for k in usable:
    hit=both(face(k,k),I,H)
    assert hit['back']['t']<windows[-1]['upper']['back']['t']
    assert hit['out']['signed']>0 and hit['back']['signed']>0
    eq(hit['out']['point'][1],gate['point'][1])
    assert clip(face(k,k),H,I)['signed']<0

# Plate from the exported coordinates, no scene or camera edits.
from html import escape
ink,teal,blue,red,gray,paper='#132f47','#007460','#3258b0','#b44425','#526b76','#fcfaf4'
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 2040" width="960" height="3060">',
     '<title>CR-127 · Shared endpoint and ordered windows</title>',
     f'<rect width="640" height="2040" fill="{paper}"/>']
def text(i,j,s,c=ink,size=21,b=False,anchor='start'):
    svg.append(f'<text x="{i}" y="{j}" font-family="DejaVu Sans" font-size="{size}" fill="{c}" font-weight="{700 if b else 400}" text-anchor="{anchor}">{escape(s)}</text>')
def line(q,c=ink,width=2,dash='none'):
    pts=' '.join(f'{i:.3f},{j:.3f}' for i,j in q)
    svg.append(f'<polyline points="{pts}" fill="none" stroke="{c}" stroke-width="{width}" stroke-dasharray="{dash}"/>')
def dot(q,c,r=6):
    svg.append(f'<circle cx="{q[0]}" cy="{q[1]}" r="{r}" fill="{c}" stroke="{paper}" stroke-width="1.4"/>')
def title(j,s):
    line([[26,j-40],[614,j-40]],'#c6d7d9')
    text(26,j,s,ink,26,True)
text(26,43,'BILL XXVI    /    XXXVI    /    CR–127',teal,19,True)
text(26,103,'What meets at H?',ink,42,True)
text(26,146,'Two synthetic Files share a Road and a point.')
text(26,176,'Their material and revision records differ.')
title(257,'01    Gauge and held end    /    X, Z')
def plan(q):return A([80,503])+A([103,-103])*(A(q)-road[0])[..., [0,2]]
line(plan(road),blue,3)
for q in road:dot(plan(q),blue)
for i in (-5,5):
    path=H+(road-H)@turn(9*i)
    line(plan(path),gray,1.6,'6 5')
line(plan([fixed,H]),teal,6)
for e in r['gaugeCases'][:6]:dot(plan(e['tip']),teal,4)
dot(plan(H),red,7)
text(30,305,'H   full q',red,19,True)
line([[130,296],plan(H)],red,1)
text(34,476,'FROM',blue,17,True)
text(352,405,'Road in blue',blue,18)
text(352,434,'TOWARD held at H',gray,18)
text(26,535,'Dashed   ±45° turns about H. Green   last')
text(26,564,'0.273512 EX-TENTS of the original Road.')
title(646,'02    Ordered cuts    /    fixed I → H')
def station(t):return 61+510*t
for ypos,k in [(737,-3),(815,-2),(893,-1),(971,0)]:
    q=seats[k+5]
    pick=station(q['incidence']['out']['t'])
    col=teal if k in usable else red
    line([[61,ypos],[571,ypos]],gray,1.4)
    line([[station(gate['t']),ypos],[pick,ypos]],col,5)
    dot([station(gate['t']),ypos],blue,7)
    dot([pick,ypos],col,7)
    text(15,ypos+6,str(k).replace('-','−'),ink,18,True)
    text(61,ypos-11,('%+.6f'%q['windowOrderGap']).replace('-','−'),col,18,True)
text(61,690,'I',ink,19,True)
text(station(gate['t']),690,'upper',blue,19,True,'middle')
text(567,690,'H',ink,19,True)
text(26,1019,'Signed length from upper cut to receiver.')
text(26,1050,'−3 reverses order. Zero ends on the face.')
text(26,1081,'Lower Wall misses. Pivot refused in fixture.',red,20)
title(1166,'03    Ordered edges    /    stations L, R')
for e in grid:
    col=gray if not e['rigid'] else (teal if e['gripMargin']>=-1e-9 else red)
    dot([60+25*(e['R']+5),1218+25*(5-e['L'])],col,8 if e['rigid'] else 3)
text(29,1205,'L',ink,17,True)
text(20,1225,'+5',ink,16)
text(20,1474,'−5',ink,16)
for i,j in [(60,'−5'),(185,'0'),(310,'+5')]:text(i,1500,j,ink,17,False,'middle')
text(333,1500,'R',ink,17,True)
for ypos,s,c in [(1254,'7 rigid in span',teal),(1300,'4 rigid beyond',red),(1346,'110 nonrigid',gray),(1414,'WIDTH held',ink),(1452,'No load test',ink)]:
    text(365,ypos,s,c,20,True)
title(1584,'04    A04 SIX and the placed coil')
for j in [0,12,24]:
    q=(arcs[6][j]-T)*121
    text(287+q[0],1635-q[2],str(j),ink,17,True)
for e in angular:
    j=e['j']
    q=arcs[6][j]-T
    dot([259+q[0]*121,1651-q[2]*121],blue,7)
    q=coil[96-j]-G
    dot([259+q[0]*121,1651-q[2]*121],teal,3.8)
text(26,1670,'+X →',ink,18,True)
text(26,1712,'−Z ↓',ink,18,True)
text(26,1780,'A04',blue,20,True)
text(26,1811,'96 − j',teal,20,True)
text(26,1891,'25 plan matches after removing both origins.')
text(26,1923,'Depth changes by 1/96 per sample.')
text(26,1991,'AT REST YELLOW     /     COMPARISON ONLY',teal,20,True)
svg.append('</svg>')
p.with_suffix('.svg').write_text('\n'.join(svg)+'\n')
