"""Run from any directory using Python, NumPy and Matplotlib."""
import json
from pathlib import Path
import numpy as np
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt

root=Path(__file__).resolve().parent
read=lambda p: json.loads(p.read_text())
d=read(root.parent/'native.json')
v=read(root.parents[1]/'gobbs-cr109/verification.json')['native']
s=v['issuing']
scene={t['id']:t for t in d['scene']['things']}
arr=np.array
norm=np.linalg.norm
unit=lambda x:x/norm(x)
bar=arr(scene['transverse-bar']['shapes'][0]['points'])
C=bar.mean(0)
P=arr(d['pin'])
F,M,T=arr(scene['reciprocal-five']['registration']['reciprocal_five'])
n=unit(F-T)
x=np.eye(3)[0]
u=unit(x-x.dot(n)*n)
wall=M+arr([[-.8,-1],[.8,-1],[.8,1],[-.8,1]])@arr([u,np.cross(n,u)])
Q=arr(s['section'])
screen=arr(s['screen'])
L=arr(s['purchase'])
H=L.mean(0)
assert np.allclose(H,screen.mean(0)) and np.allclose(H,Q.mean(0))
assert np.allclose(L,v['commonPurchase']['boundary']) and v['commonPurchase']['area']==0
def xt(a):
    if isinstance(a,dict):
        if 'xtToXt' in a:return a
        a=a.values()
    elif not isinstance(a,list):return
    return next((z for y in a if (z:=xt(y))),None)
axes=xt(d['optics'])
ink,teal,brown,rose='#182e3e','#007875','#905336','#ba3859'
mpl.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'122','text.color':ink,'font.size':12})
def sheet(i,title,subtitle,titles):
    global fig,num
    num=i
    fig=plt.figure(figsize=(16,9),facecolor='#f8f7f2')
    def text(x,y,t,size=12,c=ink):
        fig.text(x,y,t,fontsize=size,color=c,weight='bold')
    text(.04,.94,f'MACHINE ATLAS    /    F06–S{i}      •      CR–122                                        BILL GREEN XX     /     ENGINEERING',13,teal)
    text(.04,.86,title,29)
    text(.04,.81,subtitle,14)
    out=[]
    for j,t in enumerate(titles):
        a=fig.add_axes([.04+j*.315,.36,.29,.37])
        a.set_aspect('equal',adjustable='datalim')
        a.margins(.18)
        a.tick_params(labelsize=9,colors=ink,length=0)
        for b in a.spines.values():b.set_visible(False)
        a.grid(color='#e3e9e8',lw=.7)
        text(.04+j*.315,.747,t,13)
        out.append(a)
    return out
def draw(a,p,c=teal,ij=(0,1),loop=False,w=2):
    p=arr(p).reshape(-1,3)[:,ij]
    if loop:p=np.vstack([p,p[0]])
    a.plot(*p.T,color=c,lw=w,ls='-' if c==teal else '--',marker='o',ms=4)
def tag(a,p,t,ij=(0,1),offset=(4,6)):
    a.annotate(t,arr(p)[list(ij)],xytext=offset,textcoords='offset points',fontsize=10,weight='bold')
def finish(lines,gap):
    for j,ls in enumerate(lines):
        fig.text(.04+.315*j,.293,ls,va='top',linespacing=1.48,fontsize=12)
    fig.text(.055,.12,str(num),ha='center',weight='bold',color='black',bbox=dict(boxstyle='circle',fc='#ffed00',ec='black',lw=2))
    fig.add_artist(mpl.lines.Line2D([.066,.096],[.126,.126],color='black',lw=1.5))
    fig.text(.103,.118,gap,weight='bold',fontsize=14)
    for j,(label,color) in enumerate([('━━   Registered source',teal),('– –   Prepared comparison',brown),('– –   Adverse or limit',rose),('REVIEW ONLY    /    All holds continue',ink)]):
        fig.text(.04+j*.235,.045,label,color=color,weight='bold',fontsize=11)
    for ext in ['svg','png']:
        fig.savefig(root/f'F06-S{num}.{ext}',dpi=144,metadata={'Date':None} if ext=='svg' else {})
    plt.close(fig)
plan=(0,2)
a,b,c=sheet(1,'Where does FIVE take Purchasing?','World A    /    Independent registrations share coordinates. Only the retained material record carries the particular SEVENTH.',
['01    TWO through THREE    ·    X / Y','02    FOUR toward FIVE    ·    X / Z','03    Retained cut    ·    X / Y'])
draw(a,s['squares'][0],loop=True)
draw(a,bar,w=5)
for key,name,off in [('cob','COB',(6,3)),('projectioning-light','Light',(5,5)),('regarding-eye','Eye',(6,3)),('ninth-perch','NINTH',(5,5)),('table','Table',(-40,6))]:
    p=scene[key]['origin']
    draw(a,p);tag(a,p,name,offset=off)
tag(a,bar[0],'Bar  +X',offset=(0,-16))
draw(b,[T,M,F],ij=plan)
draw(b,wall,brown,plan,True)
for p,t,o in [(T,'III',(-19,-9)),(M,'IV',(4,-13)),(F,'V',(6,5))]:tag(b,p,t,plan,o)
for line in axes.values():draw(b,line,ij=plan)
tag(b,axes['xtToXt'][0],'XT',plan,(-20,-14))
draw(b,d['sweeps'][1]['a'],rose,plan)
tag(b,d['sweeps'][1]['a'][0],'HALF trial',plan)
draw(c,screen,loop=True)
draw(c,Q,loop=True)
draw(c,L,w=4)
draw(c,[(Q[0]+Q[3])/2,(Q[1]+Q[2])/2],w=3)
draw(c,H);tag(c,H,'½, ½')
tag(c,Q[2],'VII')
finish(['Seam X = 1 … 5 at Y 1.10, Z −1.\nBar spans 1.8 … 4.2 within the seam.\nEye and Light differ by (0, 2, 2).\nNINTH reads through VII toward VI.',
'R59 structural V lies .50 beyond IV.\nDashed Wall is a 1.6 × 2 trial face.\nOptical XT lines each span SIX.\nReserve .01 HERE and .01 ACROSS.',
'A  /  File 02   •   TURN 1   •   carried 0\nScreen ∩ VII runs across at Y 1.63.\nVertical purchase meets it once.\nSIX retains calibrated Return.'],
'FIVE   /   Missing signed material contact on the supported face through the common PITTONING.')

# Native angle controls only. No assignment of the second axis to the Table.
cont=read(root.parents[4]/'priv/grounding/twentieth/continuing-relationings.json')['pivot']
def rotation(row):
    a,b,c=row['axis']
    k=arr([[0,-c,b],[c,0,-a],[-b,a,0]])
    t=np.deg2rad(row['step'])
    return np.eye(3)+np.sin(t)*k+(1-np.cos(t))*k@k
R,S=map(rotation,[cont['upper'],cont['lower']])
def turn(q,r,p=P):return p+(q-p)@r.T
def err(q):return float(np.max(norm(q,axis=-1)))
K=R@S
q1=turn(Q,R)
q2=turn(Q,K)
rev=turn(Q,S@R)
axis=R@cont['lower']['axis']
foot=arr([cont['seat'],P,C,*bar,H])
assert np.allclose(q2,turn(q1,R@S@R.T))
assert np.allclose(turn(q2,K.T),Q) and np.isclose(np.linalg.det(K),1)
reverse=err(q2-rev)
shift=err(turn(Q,R,C)-q1)
assert min(reverse,shift)>1
yz=(2,1)
a,b,c=sheet(2,'What moves with the first pivot?','Signed side elevations    /    +Z right, +Y up    •    Native square control at left. Conditional transport of the same VII at center and right.',
['01    Bar through the seam','02    First frame    /    +45° about X','03    Inherited axis    /    order test'])
for ax in [a,b,c]:
    ax.set_xlim(-6,5);ax.set_ylim(-4,7)
    ax.set_aspect('equal',adjustable='box')
    draw(ax,[P,C],ij=yz)
    tag(ax,P,'P',yz,(-16,-12))
    tag(ax,C,'Bar',yz)
for square in s['squares']:
    sq=arr(square)
    draw(a,sq,ij=yz,loop=True)
    for r in [R,R.T]:draw(a,turn(sq,r,C),brown,yz,True)
draw(b,Q,ij=yz,loop=True)
draw(b,q1,brown,yz,True)
draw(b,[P,P+2*axis],brown,yz,w=4)
tag(b,P+2*axis,'R (−Y)',yz,(-12,-17))
draw(c,q2,brown,yz,True)
draw(c,rev,rose,yz,True)
tag(c,q2[0],'carried',yz)
tag(c,rev[0],'reversed',yz)
finish(['Two FOURs swing about the +X Bar.\n±45° gives 2.82843 vertical span.\nP is 2.175 behind that line.\nParallel axes have distinct footings.',
'Dashed VII uses sacral P as a control.\nThe carried −Y is (0, −.7071, −.7071).\nUsing the Bar origin instead shifts\nevery first image by %.6f.'%shift,
'Prepared +90° follows the carried axis.\nReversing order moves a corner by\n%.6f. The inverse restores VII.\nWorld Table and camera stay fixed.'%reverse],
'SECOND   /   Missing signed Table axis and its footing in the first carried support frame.')

B=arr([[1,0,0],[0,0,1],[0,-1,0]])
offset=arr([3,5.02,.4])
def inverse_error(A,b):
    return err((b-offset)@B-A)
tri=arr(d['triangle'])[:,[0,2]]
def margins(poly,p):
    e=np.diff(poly,axis=0)
    cross=lambda a,b:a[:,0]*b[:,1]-a[:,1]*b[:,0]
    return np.sign(sum(cross(poly[:-1],e)))*cross(e,p-poly[:-1])/norm(e,axis=1)
rows=d['sweeps']
calc=[]
for row in rows:
    o,t=arr(row['a'])
    m=[margins(tri,h[[0,2]]) for h in [o,t]]
    assert np.isclose(norm(t-o),.5) and np.isclose(min(m[1]),row['margin'])
    inv=inverse_error(arr(row['a']),arr(row['b']))
    assert inv<1e-12
    calc.append(dict(yaw=row['yaw'],u=unit(t-o),shift=norm(o-rows[1]['a'][0]),margins=m,inverse=inv))
assert np.allclose(calc[0]['u'],calc[1]['u'])
# Signed local distances in the acquired ordered section.
U=unit(Q[1]-Q[0])
V=unit(Q[3]-Q[0])
N=np.cross(U,V)
basis=arr([U,V,N])
local=(Q-H)@basis.T
assert np.allclose(local[:,2],0) and np.allclose(abs(local[:,:2]),2)
cut=(L-H)@basis.T
controls=[]
for z in [-.5,0,.5,2.01]:
    controls.append([z,min(margins(np.vstack([local,local[0]])[:,:2],arr([z,0]))),z*N[1]])
assert controls[-1][1]<0 and np.isclose(cut[0,2],-cut[1,2])
a,b,c=sheet(3,'HALF reach survives a change of purchase','ROOMING/01    /    X–Z plan at Y 1.025    •    Signed section at right uses its own local coordinates. No sweep interval is inferred.',
['01    Three elected origins','02    Distance inside sampled triangle','03    VII    /    conditional local test'])
draw(a,d['triangle'],ij=plan)
for r in rows:
    draw(a,r['a'],rose,plan,w=3)
    tag(a,r['a'][1],'%+d°'%r['yaw'],plan)
b.set_aspect('auto')
b.barh([2,1,0],[r['margin'] for r in rows],color='#f9e6ed',edgecolor=rose,ls='--',lw=2,height=.46)
b.set_yticks([])
b.set_xlim(-.55,.05)
for j,r in enumerate(rows):b.text(-.44,2-j,'%+3d°      %+.9f'%(r['yaw'],r['margin']),va='center',weight='bold')
b.axvline(0,color=ink)
draw(c,local,loop=True)
draw(c,[[-.5,0,0],[0,0,0],[.5,0,0]],brown,w=4)
tag(c,[-.5,0,0],'HERE',offset=(-36,9))
tag(c,[.5,0,0],'ACROSS',offset=(-5,-18))
draw(c,[[2,0,0],[2.01,0,0]],rose)
tag(c,[2,0,0],'−.01',offset=(-18,10))
finish(['Origins shift 1.864330 and 1.373417.\n−24° and zero give the same bearing.\nThe sampler elects a perimeter point\nafter each yaw change.',
'All three tips finish outside.\nThe signed edge test uses ROOMING.\nA → B → A restores both endpoints.\nRegarding alone changes the view.',
'Conditional center ±.50 along local U.\nSide margin +1.50 before stock.\nAt +2.01 the edge refuses.\nVertical ±.50 leaves this plane.'],
'SWEEP   /   Missing held O and signed limiting contacts of the supported SIDE-SIDE section.')
w=dict(registered=dict(bar=bar,sacral=P,XT=axes,R59=[F,M,T],trialWall=wall,screen=screen,section=Q,
    purchase=L,center=H,phase=s['phase'],turn=s['turn'],localFrame=basis,localPurchase=cut,
    localSection=local,structuralOffset=F-H,screenToSectionGap=(screen-H)@N),
    conditional=dict(first=R,secondLocal=S,axisAfterFirst=axis,footingsSeatPinSeamBarCenter=[foot,turn(foot,R),turn(foot,K)],
    VII=[q1,q2,rev],maxOrderDifference=reverse,originChange=shift,inverse=err(turn(q2,K.T)-Q),
    localU_margin_verticalNormal=controls),survey=calc,mount=None,permittedInterval=None)

# The two planes meet along U, independently of the vertical purchase.
common=arr([H-2*U,H+2*U])
assert np.allclose(common,[(screen[0]+screen[3])/2,(screen[1]+screen[2])/2])
assert np.allclose(common,[(Q[0]+Q[3])/2,(Q[1]+Q[2])/2])
assert abs(N[1])>.8 and np.isclose(norm(common[1]-common[0]),4)
w['registered']['finiteScreenVIIIntersection']=common
# Frozen CR-112 synthetic replay, distinct from the issuing record.
held={'material': 'card-pretend/10',
 'occurrence': '91e652c38f7e35e5237eda9cced9bf3243787ac88bc190038e8bd9e14e613b10',
 'order': '07af5efadb18400e6517cca382e29cd7a2dfa35b56f4d38be67a1fc537d1423d',
 'phase': {'carried': 0, 'office': 'new-aperture', 'prepared': None},
 'pocket': 'rooming:pretend/01/pocketing/02',
 'road': 'bddd8da0c64b63e7131fa8b2190e6c586609ef6bc049b03f59c3cf4096845c11',
 'seventh': {'carried': [[7.541286237625805,
                          0.6039117953136977,
                          0.7095268944153457],
                         [6.8349271515594054,
                          0.6039117953136977,
                          -3.2276112593114745],
                         [3.4554363946452114,
                          2.656088204686302,
                          -2.6212992861936044],
                         [4.161795480711611,
                          2.656088204686302,
                          1.3158388675332158]],
             'fraction': 0,
             'inverse': 9.930136612989092e-16,
             'source': [[2.5, -0.9000000000000001, -2.0900000000000003],
                        [6.5, -0.9000000000000001, -2.0900000000000003],
                        [6.5, 3.0999999999999996, -2.0900000000000003],
                        [2.5, 3.0999999999999996, -2.0900000000000003]]},
 'source': {'id': 'synthetic', 'revision': 'synthetic-file-revision'},
 'term': '6125b0e94c3d56f5148c249ddcfdecc790e82ece1e67cf7adf1da7c0d8077e5e',
 'turn': 2}
def admits(candidate,origin,original,margin):
    return candidate==held and np.array_equal(origin,original) and margin>=0
origin=rows[1]['a'][0]  # negative-control fixture only
assert admits(held,origin,origin,1.5)
for key in held:
    assert not admits({**held,key:None},origin,origin,1.5)
assert not admits({**held,'phase':v['receiving']['phase']},origin,origin,1.5)
assert not admits(held,rows[0]['a'][0],origin,1.5)
assert not admits(held,origin,origin,controls[-1][1])
other=arr(held['seventh']['carried'])
assert np.allclose(other.mean(0),H) and err(other-Q)>.05
w['separateReplay']=dict(record=held,maxCornerChange=err(other-Q),centerGap=norm(other.mean(0)-H),
    inverse=err(turn(turn(other,K),K.T)-other))
(root/'witness.json').write_text(json.dumps(w,default=lambda v:v.tolist(),indent=2)+'\n')
