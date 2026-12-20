"""Join seated, sweep and paired Wall records to the native NEXT construction."""
import numpy as np,json,subprocess
from pathlib import Path
p=Path(__file__)
rev='c61b18683288638d37da7343dda2e809bd099d94'
def read(path):return json.loads(subprocess.check_output(['git','show',rev+':'+path+'.json']))
def prior(key):return json.loads(p.with_name(key+'-xxv.json').read_text())
A=np.array
X,Y,Z=np.eye(3)
norm=np.linalg.norm
def unit(q):return q/norm(q)
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
def rx(deg):
    t=np.radians(deg);c=np.cos(t);s=np.sin(t)
    return A([X,[0,c,s],[0,-s,c]])
R=A([X,Z,-Y]).T
def B(q):return q@R+[3,5.02,.4]
def inv(q):return (q-[3,5.02,.4])@R.T
base='docs/architecture/inspectioning/'
motor=read(base+'one-working-machine/motor-witness')['composition']
world=read(base+'machine-atlas/source-world')
law=read('priv/grounding/twentieth/lawful-relationings')
config=read('priv/grounding/eighteenth/configurationings')
seat=prior('seated');wall=prior('wall');net=prior('tunnel');chair=prior('chair')
S=A(seat['SW']['start']);W=A(motor['monitor']['origin']);P=A(law['pivot'])
eq(W,config['things']['computer']['point'])
zero,G,H=A(world['fixed']['zero_one'])
eq(H,law['seat'])
J=A(wall['seam']).mean(0)
T=A(chair['points']['Table']);F=A(net['poses']['original']['pivot'])
landing=motor['landings'];move=A(landing['upOne'])-A(landing['rest'])[[0,2]].mean(0)
eq(move,Y+Z)
u=A(motor['monitor']['axes'][0]);v=unit(W-P);n=np.cross(u,v);h=(W+P)/2
uv=A([[-2,-2],[2,-2],[2,2],[-2,2]])
here=h+uv@A([u,v]);nxt=h+move+uv@A([u,n])
field=law['squares'][-1];placed=A(field['boundary'][:4])
eq(here,law['squares'][1]['boundary'][:4]);eq(nxt,field['sourceBoundary'][:4])
eq(B(nxt),placed);eq(inv(placed),nxt)
# Counterfactual bridge between ordered frames. No native time law.
O=h+Z
def rotate(q,o,t):return o+(q-o)@rx(t)
eq(rotate(here,O,90),nxt);eq(rotate(nxt,O,-90),here)
Q=placed[2];tip=S+6*unit(Q-S);eq(norm(Q-S),6.456073441)
def route(points):
    q=A(points);steps=np.diff(q,axis=0);L=norm(steps,axis=1)
    eq(q[-1]-steps[::-1].cumsum(0),q[-2::-1]);eq(inv(B(q)),q)
    return dict(points=q,steps=steps,lengths=L,total=L.sum(),chord=norm(q[-1]-q[0]),B=B(q),reverseSteps=-steps[::-1])
out=dict(rev=rev,source=field,move=move,here=here,vertices=[],tip=tip,miss=Q-tip,
         straight=route([S,Q]),viaW=route([S,W,Q]),firstXt=route([G,W]),zeroOne=route([zero,G,H]),
         half=route([H,H-.5*Z,H-.5*Z+.5*X]),six=route([G,G+6*Y]),paired=[],owners={},foldReceiver=None)
for i,(a,b,c) in enumerate(zip(here,nxt,placed)):
    out['vertices'].append(dict(index=i,here=a,source=b,placed=c,sourceReach=norm(b-S),
        consistentChartReach=norm(c-B(S)),placedReach=norm(c-S),address=norm(c-S)/6,
        hereToNextChord=norm(b-a),analyticalArc=np.pi/2*norm((a-O)[1:]),wallResidual=norm(rotate(a,J,90)-b)))
eq(out['viaW']['lengths']<6,[True,True])
out['endpointTest']=dict(axisPoint=O,axis=X,seamDistance=norm((J-O)[1:]),motion=None,
                        landingSegments=landing['interpolation'],signedStart=B(here),signedEnd=placed)
# Test the actual prepared THREE to FOUR to FIVE path and its inverse.
D=unit(T-S);four=T+D;five=T+1.5*D
face=A(wall['charts']['A']['wall']['face']);eq(face.mean(0),four)
out['purchase']=route([T,four,five])
out['purchase']['face']=face
def nearest(q,a,b):
    d=b-a;t=(q-a)@d/(d@d);p0=a+np.clip(t,0,1)*d
    return dict(t=t,point=p0,gap=norm(q-p0))
out['nearestFive']=nearest(Q,T,five)
def rectangle(q,f):
    a,b,_,d=f;axes=A([b-a,d-a]);uv=(axes@(q-a))/(axes**2).sum(1)
    close=a+np.clip(uv,0,1)@axes
    return dict(uv=uv,point=close,gap=norm(q-close))
out['toWall']=rectangle(Q,face)
out['toField']=rectangle(five,placed)
# First contact going from FIVE to the axle foot through finished rim plane.
t=(F[1]-five[1])/(G[1]-five[1]);hit=five+t*(G-five)
out['table']=dict(t=t,point=hit,radius=norm(hit-F))
# Compare actual field ray against active annular section.
t0=(F[1]-S[1])/(Q[1]-S[1]);cross=S+t0*(Q-S)
out['fieldAtF']=dict(t=t0,point=cross,radius=norm(cross-F))
neutral=A(wall['edges'][0]['points'])
for i,e in enumerate(wall['edges'][:5]):
    l,r=e['l'],e['r'];moved=[];restored=[];travel=[]
    for a,k in zip(neutral,[l,r,r,l]):
        q=rotate(a,J,9*k)+.4*k*X
        moved.append(q);restored.append(rotate(q-.4*k*X,J,-9*k))
        travel.append(np.hypot(.4*k,np.radians(9*k)*norm((a-J)[1:])))
    moved=A(moved);eq(moved,e['points']);eq(B(moved),wall['edges'][5+i]['points']);eq(restored,neutral)
    out['paired'].append(dict(L=l,R=r,common=(l+r)/2,difference=(r-l)/2,points=moved,restored=restored,
         chord=norm(moved-neutral,axis=1),constantRateComparison=travel,steps=moved-neutral))
out['flaps']={}
for part in ['lower','upper']:
    orig=A(chair['faces'][part+'0'])
    for k in [-1,1]:
        target=rotate(orig,J,k*45)
        eq(target,chair['faces'][part+str(k)]);eq(rotate(target,J,-k*45),orig)
        out['flaps'][part+str(k)]=dict(points=target,home=orig,arc=np.pi/4*norm((orig-J)[:,1:],axis=1))
for owner,row in net['owners'].items():
    basis=A(row['basis']);scale=row['scale'];s=A(row['origin'])
    def place(q):return s+((q-S)@basis)*scale
    def undo(q):return S+(q-s)@basis.T/scale
    paths=dict(direct=A([S,tip,Q]),viaW=A([S,W,Q,W,S]),here=here,source=nxt,placed=placed,
        purchase=A([T,four,five,four,T]),half=out['half']['points'],seam=A(wall['seam']),
        perch=A(seat['owners'][owner]['joints']['J04']),table=A([F,H]),bellows=A([f['corners'] for f in net['bellows']]))
    paths.update({'pair'+str(i):e['points'] for i,e in enumerate(out['paired'])})
    for q in paths.values():eq(undo(place(q)),q)
    out['owners'][owner]=dict(source=row['source'],receiver=row['receiver'],paths={k:place(q) for k,q in paths.items()},
        scale=scale,basis=basis)
for k in ['nearestFive','toWall','toField','table','fieldAtF','tip']:print(k,out[k])
for v0 in out['vertices']:print(*[round(v0[k],8) for k in ['sourceReach','placedReach','hereToNextChord','analyticalArc','wallResidual']])
print('axis',O,norm(O-J),'via',out['viaW']['total'])
root=Path(subprocess.check_output(['git','rev-parse','--show-toplevel'],text=True).strip())
src=base+'one-working-machine'
subprocess.run(['git','diff','--exit-code',rev,'--',src],cwd=root,check=True)
js="""import {architecture as a} from './seventeenth-d-turn.mjs'
const {wall,squares}=a.quarter
console.log(JSON.stringify({pins:wall.pins,legs:wall.legs,next:squares.toward.boundary}))"""
trace=json.loads(subprocess.check_output(['node','--disable-warning=MODULE_TYPELESS_PACKAGE_JSON','--input-type=module','-e',js],cwd=root/src))
eq(trace['next'][:4],nxt);eq(trace['pins']['corners'],here)
eq(trace['pins']['from'],here[3]);eq(trace['pins']['toward'],here[1])
eq(placed-here,np.tile([3,2.1825,-.2625],(4,1)))
cfg=A(config['things']['five']['paths'][0]);eq(cfg,[here[3],h])
long=A(config['things']['wall']['paths'][0][:4]);eq(long,law['piece']['fixed']['longhouse-wall'][0][:4])
fifth=T+norm(cfg[1]-cfg[0])*unit(T-zero)@rx(45)
out.update(native=trace,diagonal=route([here[3],h,here[1]]),longhouse=long,
           fifthProjection=route([T,fifth]),fifthGap=Q-fifth,longhouseGap=rectangle(Q,long),
           offDiagonal=nearest(Q,placed[3],placed[1]),hereShift=placed[2]-here[2])
print('FIFTH',fifth,Q-fifth,norm(Q-fifth),out['longhouseGap'],out['offDiagonal'])
for a,b in [(S,Q),(W,Q),(five,G)]:
    for y in [2.98,3.02]:
        q=a+(b-a)*(y-a[1])/(b-a)[1];print('at',y,q,norm((q-F)*[1,0,1]))
out['variance']=[]
for k in range(-5,6):
    c,d=1.686090151801,1.825054052722
    f=abs(k)/5;r=d-c;eq(c+f*r,d-(1-f)*r)
    out['variance'].append(dict(station=k,allocated=f*r,remaining=(1-f)*r,read=c+f*r))
out['tableChecks']={}
for name,a,b in [('S-Q',S,Q),('W-Q',W,Q),('FIVE-G',five,G)]:
    tests=[]
    for y in [2.98,3.02]:
        t=(y-a[1])/(b-a)[1];q=a+t*(b-a);r=norm((q-F)*[1,0,1])
        stock=bool(0<t<1 and .32<=r<=1.5)
        assert stock==(name!='W-Q')
        tests.append(dict(y=y,t=t,point=q,radius=r,annulus=stock))
    out['tableChecks'][name]=tests
eq(fifth,[8,3+np.sqrt(2),-2+np.sqrt(2)])
eq(out['offDiagonal']['gap'],np.sqrt(8))
eq(out['table']['t'],.160246579)
eq(out['vertices'][2]['address'],1.076012240)
out['placedReturn']=dict(inverseChart=inv(placed),endpointComparison=rotate(inv(placed),O,-90),material=None)
p.with_suffix('.json').write_text(json.dumps(out,indent=1,default=lambda x:x.tolist())+'\n')
ink='#192d44';red='#bd3924';blue='#274eb3';teal='#007766';gold='#a26000';violet='#8a3a91';grey='#86939c'
s=['<svg xmlns="http://www.w3.org/2000/svg" width="1620" height="1170" font-family="DejaVu Sans"><rect width="100%" height="100%" fill="#f4f3ed"/>']
def label(x,y,t,size=15,col=ink):
    s.append(f'<text x="{x}" y="{y}" fill="{col}" font-size="{size}">{t}</text>')
def line(points,col,w=2,dash='none'):
    coords=' '.join('%.2f,%.2f'%tuple(q) for q in points)
    s.append(f'<polyline points="{coords}" stroke="{col}" stroke-width="{w}" stroke-dasharray="{dash}" fill="none"/>')
def mark(point,t,col=ink,dx=6,dy=-6):
    x,y=point
    s.append(f'<circle cx="{x}" cy="{y}" r="4" fill="{col}"/>')
    label(x+dx,y+dy,t,15,col)
label(28,43,'XXV    /    Excursioning through the Fold     •     signed assembly from NINTH',29)
for i,(name,col) in enumerate(zip(['Straight SIX','Via W','Placed field','Wall and fold','Purchase','Source frames'],[red,teal,blue,violet,gold,grey])):
    label(29+263*i,78,'━━  '+name,17,col)
for row,owner in enumerate(['alpha','beta']):
    rec=out['owners'][owner];basis=rec['basis'];y0=120+row*365
    label(28,y0,f"{owner.upper()}   →   {rec['receiver']['holding'].upper()}       /       TURN {rec['source']['turn']}       /       Q in room metres   {rec['paths']['direct'][2].round(5)}       /       SIX short by {rec['scale']*norm(Q-tip):.6f} m",18)
    for j,title in enumerate(['Plan     +X →   +Z ↑','Elevation     +X →   +Y ↑','Transverse     +Z →   +Y ↑','Oblique    X − .45Z   /   Y + .3Z']):
        x0=24+397*j
        s.append(f'<rect x="{x0}" y="{y0+14}" width="384" height="315" fill="white"/>')
        label(x0+14,y0+41,title,16)
        def xy(q):
            x,y,z=(q-A([4.5,3.5,-1.5]))@basis
            a,b=[(x,z),(x,y),(z,y),(x-.45*z,y+.3*z)][j]
            return x0+192+24*a,y0+176-24*b
        def draw(seq,col,w=2,dash='none',closed=False):
            line([xy(q) for q in ([*seq,seq[0]] if closed else seq)],col,w,dash)
        for f in [here,nxt]:draw(f,grey,1.3,'4 4',True)
        draw([here[3],here[1]],grey)
        draw([G,G+6*Y],grey,1,'2 3')
        draw([G,H,P,S],ink)
        for part in ['lower','upper']:
            for seq in law['piece'][part]:draw(seq,ink,1)
        for k in ['original','seatCenter']:
            for i in [0,2]:draw(net['poses'][k]['steps'][i]['outer'],'#afbcc1',1,'3 3' if i else 'none')
        for f in net['bellows']:draw(f['corners'],teal,1,'none',True)
        draw([seat['owners'][owner]['joints']['J04'][0],W],grey,1,'4 3')
        draw(long,gold,1.5,'none',True)
        draw([T,four,five],gold,3);draw([T,fifth],gold,2,'6 3')
        draw(out['half']['points'],violet,3)
        draw([J-2*X,J+2*X],violet,2)
        draw(out['paired'][2]['points'],violet,1.5,'5 3',True)
        draw(placed,blue,2,'none',True)
        draw([S,W,Q],teal,2.3)
        draw([S,tip],red,3);draw([tip,Q],red,2,'2 2')
        for q,t,c in [(S,'S',ink),(W,'W',teal),(Q,'Q',blue),(tip,'',red),(A(seat['owners'][owner]['joints']['J04'][0]),'9',ink)]:
            mark(xy(q),t,c,-17 if t=='S' else 6,-12 if t=="W" else -7)
        label(x0+14,y0+313,'Signed room axes   /   equal native scale',14)
for i,t in enumerate(['01     HERE and placed ordinals','02     Independent Bar edges','03     SIX and the separate reappointment']):
    label(32+530*i,878,t,18)
for i,b in enumerate([here,placed]):
    cx=128+245*i
    def point(k):return A([cx,982])+uv[k]*[31,-31]
    line([point(k) for k in [0,1,2,3,0]],blue if i else ink,2)
    line([point(3),point(1)],gold,3)
    for k in range(4):mark(point(k),str(k),red if k==2 else ink)
    label(cx-35,1072,['HERE','Field'][i])
label(210,986,'→',28)
for i,e in enumerate(out['paired'][:5]):
    cx=592+i*97
    def profile(q):return [cx+15*(q[2]+1),982-26*(q[1]-1.63)]
    line([profile(q) for q in [*e['points'],e['points'][0]]],grey,1)
    for a,b,c in [(0,3,blue),(1,2,violet)]:line([profile(e['points'][a]),profile(e['points'][b])],c,3)
    label(cx-22,1072,f"{e['L']:+},{e['R']:+}",14)
for i,(a,b,t,c) in enumerate([(0,6,'S → tip    6',red),(0,norm(W-S),'S → W    2.143105',teal),(0,norm(Q-W),'W → Q    5.628575',teal)]):
    y=936+i*63;label(1092,y-11,t,15,c);line([(1092,y),(1092+69*b,y)],c,5)
line([(1506,936),(1092+69*norm(Q-S),936)],red,4,'3 3')
label(1448,922,'+.456073',14,red)
label(28,1120,'Gold diagonal runs 3 → 1. Corner 2 lies off it. Grey outlines retain the source, Table and displaced trial. Paired edges show the YZ profile.',17)
label(28,1150,'The second SIX appointment begins at W. Reverse each ordered leg separately. No fitted transfer between previews is assumed.',16)
p.with_suffix('.svg').write_text('\n'.join(s+['</svg>'])+'\n')
