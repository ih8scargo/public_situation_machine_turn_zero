"""Run from compiled successor. Camera samples from marks-capture.py, wide /01."""
from pathlib import Path
import subprocess,json,csv,math
import numpy as np
v=np.array
norm=np.linalg.norm
f=Path(__file__)
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='a246f4ed091effbb5c76e0ee18c298d18ef7c7be'
def check(a,b):np.testing.assert_allclose(a,b,atol=1e-10,rtol=0)
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
rows=[]
def save(label,p,**fields):
    p=v(p);check(A(B(p)),p);check(B(A(B(p))),B(p))
    rows.append(dict(name=label,A=p,B=B(p),inverse=A(B(p)),**fields))
code="""
alias PublicSituationMachineTurnZero.Architecture.{TraversalingPurchase,AtRestStagePlate,SeatEqualization,ConjointZero,CardMotor,AtRestFoldedSquare,AtRestRoomingSequence}
m=TraversalingPurchase.medium()
c=CardMotor.initial()
air=SeatEqualization.read(c)["airCourse"]
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
for i <- 0..9, s <- ~w(A B), do: nil=CardMotor.nav_regard(i,s).cob_course
IO.puts Jason.encode!([AtRestStagePlate.first_touch_monitor(),m["hips"],m["sacral"],air,ConjointZero.cushion_probe(air,m),AtRestFoldedSquare.read(c,"ROOMING/01",181)])
"""
screen,hips,sac,air,cush,fold=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
print('support',cush['point'],cush['support_edge_margins'],cush['inside_cushion_face'])
save('cushion',air['cushionTrial'],probe=cush)
save('Pan',air['seatPan'])
M=v(screen['center']);E=v(screen['eye']);F=v(screen['faces']['A']['origin'])
width,height=screen['dimensions']
check(M,[3,2.4,-1]);check(F,[3,2.4,-1.01])
X,Y,S=map(v,[hips['left'],hips['right'],sac])
def rx(p,d):
    a=np.deg2rad(d);c,s=np.cos(a),np.sin(a)
    return S+(v(p)-S)@v([[1,0,0],[0,c,s],[0,-s,c]])
marks=[X,Y,S]
for d in [-45,0,45]:
    trio=rx(marks,d);check(rx(trio,-d),marks)
    save('XT YT Sacral '+str(d),trio,height=trio[:,1]-1)
    print('THREE',d,trio[:,1],trio[1,1]-trio[0,1])
    if d==-45:raised=trio
raw=Path('priv/grounding/twentieth/twentieth-c-relationings.json')
square=v(json.loads(raw.read_text())['paths']['c-slate-square'][0])
save('Slate',square)
L,R=(square[0]+square[3])/2,(square[1]+square[2])/2
g=(L+R)/2
world=json.loads(Path('docs/architecture/inspectioning/machine-atlas/source-world.json').read_text())
stock={k[3:]:v(z['bounds']) for k,z in world['stock'].items()}
def hits(o,p):
    result=[]
    for k,(low,high) in stock.items():
        a,b=0,1
        for i,h in enumerate(p-o):
            if abs(h)<1e-12:
                if not low[i]<=o[i]<=high[i]:b=-1
            else:
                t,r=sorted([(low[i]-o[i])/h,(high[i]-o[i])/h])
                a,b=max(a,t),min(b,r)
        if a<=b+1e-12:result.append([a*norm(p-o),k,b*norm(p-o)])
    return sorted(result)
def at(o,p,z):return o+(p-o)*(z-o[2])/(p[2]-o[2])
def edges(c):return v([c+[-width/2,0,0],c+[width/2,0,0]])
for i,(sx,sy) in enumerate([(-1,-1),(1,-1),(1,1),(-1,1)]):
    p=F+[sx*width/2,sy*height/2,0]
    axes=v([[1,0,0],[0,1,0],[0,0,1]])
    check((p-F)@axes.T@axes+F,p)
    save('corner '+str(i),[p,p-[0,p[1],0]],basis=axes,Bbasis=B(axes)-B([0,0,0]))
for label,p in [('near',-1.034),('rear',-1.025),('monitor',-1.01),('center',-1),('far',-.99)]:
    t=at(E,M,p);save('pin trial '+label,[E,t],signed=t-[3,2.4,p],receiver=None)
    check(at(E,t,M[2]),M)
    print('pin',label,t)
for label,o in zip(['XT','YT','S','XT raised','YT raised'],[*marks,*raised[:2]]):
    for side,p in zip('LR',edges(F)):
        q=at(o,p,g[2]);check(at(o,q,F[2]),p)
        save(label+' to '+side,[o,q,p],stock=hits(o,p))
        print(label,side,q)
cams={}
cams['EYE']={"origin":[3,1.63,-3],"matrix":[-0.6332377902572628,0,0.773957299203321,0,0,1,0,0,-0.773957299203321,0,-0.6332377902572628,0,3,1.63,-3,1],"projection":[2.475086853416296,0,0,0,0,2.475086853416296,0,0,0,0,-1.0003609090341585,-1,0,0,-0.05000902272585397,0],"fov":44,"aspect":1,"near":0.025,"far":138.56406460551017,"zoom":1}
cams['TABLE']={"origin":[6,6,-2.000000000000001],"matrix":[-0.9596924626966366,0,0.28105226745796724,0,0.2608919167008227,0.3719111754376694,0.8908521119606453,0,-0.10452647914971484,0.9282683219762328,-0.3569203518601778,0,6,6,-2.000000000000001,1],"projection":[2.475086853416296,0,0,0,0,2.475086853416296,0,0,0,0,-1.0003609090341585,-1,0,0,-0.05000902272585397,0],"fov":44,"aspect":1,"near":0.025,"far":138.56406460551017,"zoom":1}
results=[]
for key,cam in cams.items():
    o=v(cam['origin'])
    worldcam=v(cam['matrix']).reshape(4,4).T
    proj=v(cam['projection']).reshape(4,4).T
    mat=proj@np.linalg.inv(worldcam)
    def ndc(p):
        a=mat@np.r_[p,1];b=np.linalg.solve(mat,a/a[3]);check(b[:3]/b[3],p)
        return [*(a[:3]/a[3]),a[3]]
    save(key+' Camera',o,camera=cam)
    for name,p in [('COB',[3,6.13,1.5]),('Table',[6,3,-2]),('COB UP',[6,4,-2]),('pivot',[3,1.75,-2.0875]),('Screen',M),('tip',fold['charts']['A']['tip'])]:
        if abs((mat@np.r_[p,1])[3])>1e-10:save(key+' '+name,p,ndc=ndc(p))
    for name,c in [('front',F),('center',M)]:
        projected=v([at(o,q,c[2]) for q in [L,R]])
        expected=edges(c)
        required=v([at(o,p,g[2]) for p in expected])
        check([at(o,q,c[2]) for q in required],expected)
        resid=projected-expected
        print(key,name,'X',projected[:,0],'Y',projected[:,1],'dx',resid[:,0],'fraction',norm(projected[1]-projected[0])/width,'need',required)
        for i,side in enumerate('LR'):
            p=projected[i];q=required[i]
            check(at(o,p,g[2]),[L,R][i])
            save(key+' '+name+' '+side,[o,[L,R][i],p],required=q,edge=expected[i],residual=resid[i],ndc=ndc(p),edgeNDC=ndc(expected[i]),stock=hits(o,p),signedDepth=(p-o)[2])
            if name=='front':print(side,'ndc',np.round(ndc(p),5),'edge',np.round(ndc(expected[i]),5),'hits',hits(o,p))
        if name=='front':results.append((key,projected,required))
    for i,p in enumerate(marks):
        save(key+' mark '+str(i),p,ndc=ndc(p))
for leg in [1,3*2**.5,6]:
    start=v([3.,0,-3]);end=start+[0,leg,leg]
    save('UP OUT '+str(leg),[start,start+[0,leg,0],end],diagonal=norm(end-start),developed=2*leg)
for sign in [-1,1]:
    center=v([3,1.75,-2.0875])
    normal=v([0,-.8583622481510413,.5130441023431512])
    p=center+sign*8**.5*normal
    check(p-normal*((p-center)@normal),center)
    save('fold 90 '+str(sign),[center,p],depth=(p-center)@normal)
save('rotated tip',fold['charts']['A']['tip'],returned=fold['charts']['A']['tip_return'])
print('tip',fold['charts']['A']['tip'])
# Solve both equalities with one center, for both boundary permutations.
for sign in [1,-1]:
    scale=sign*width/norm(R-L)
    p=g-[0,0,(F[2]-g[2])/(scale-1)]
    points=v([at(p,q,F[2]) for q in (L,R)])
    check(points,edges(F)[::sign])
    save('inverse only '+str(sign),[p,L,R,*points],ratio=scale)
    print('inverse',sign,p,'angle',2*math.degrees(math.atan2(width/2,abs(F[2]-p[2]))))
# No physical axis is assigned to these arithmetic stations.
for j in [3,5,6,9,10]:
    rows.append(dict(name='arithmetic only '+str(j),measure=j*.001,remaining=.01-j*.001,receiver=None))
for view,cam in cams.items():
    eye=v(cam['origin'])
    mat=v(cam['projection']).reshape(4,4).T@np.linalg.inv(v(cam['matrix']).reshape(4,4).T)
    for part,p in [('left',L),('center',g),('right',R)]:
        q=at(eye,p,F[2])
        h=mat@np.r_[p,1]
        save(view+' gap '+part,[eye,p,q],ndc=[*(h[:3]/h[3]),h[3]],stock=hits(eye,q))
    for name,d in [('COB registered',v([3.,6.13,1.5])),('UP',v([6.,4.,-2.])),('OUT after UP',v([6.,4.,-1.]))]:
        h=mat@np.r_[d,1]
        save(view+' '+name+' forward',[eye,d],ndc=[*(h[:3]/h[3]),h[3]],stock=hits(eye,d))
# Bound the highest horizontal point reached by the triangle on the G to S line.
def margin(y):
    q=S*(y/1.1)+v([3.,0,-3])*(1-y/1.1)
    tri=v(marks)[:,[0,2]]
    a,b=np.linalg.solve((tri[:2]-tri[2]).T,q[[0,2]]-tri[2])
    return v([a,b,1-a-b])
print('cushion barycentric',margin(1.10),margin(1.28))
check(margin(1.10),[0,0,1]);assert np.any(margin(1.28)<0)
for d in [0,181]:
    center=v([3,1.75,-2.0875])
    a=np.deg2rad(d)
    def turn(p,t):
        h=p-center
        return center+h*np.cos(t)+np.cross(normal,h)*np.sin(t)+normal*(normal@h)*(1-np.cos(t))
    for name,p in [('tip',v(fold['charts']['A']['tip_return'])),('assembly comparison only',v([3.5,3.1,-1.09]))]:
        q=turn(p,a);check(turn(q,-a),p)
        if d==181 and name=='tip':check(q,fold['charts']['A']['tip'])
        save(name+' at '+str(d),[p,q],returned=turn(q,-a),receiver=None)

for name,o in [('Eye',E),('Table',v([6.,6.,-2]))]:
    for h in [-.2,-.02,.02,.2]:
        p=g+[h,0,0];q=at(o,p,F[2])
        save(name+' hypothetical displacement '+str(h),[o,p,q],residual=q-edges(F)[int(h>0)])
for name,cam in cams.items():
    mat=v(cam['projection']).reshape(4,4).T@np.linalg.inv(v(cam['matrix']).reshape(4,4).T)
    for side,p in zip('LR',edges(F)):
        h=mat@np.r_[p,1]
        check(h[3]>0,True)
        for sg in [-1,1]:
            trial=v([3,1.75,-2.0875])+sg*np.sqrt(8)*normal
            a=mat@np.r_[trial,1]
            save(name+' signed trial '+side+' '+str(sg),trial,ndc=[*(a[:3]/a[3]),a[3]])
with f.with_suffix('.csv').open('w') as out:
    wr=csv.DictWriter(out,dict.fromkeys(k for row in rows for k in row),lineterminator='\n')
    wr.writeheader()
    for row in rows:wr.writerow({k:json.dumps(z,default=lambda x:x.tolist()) if k!='name' else z for k,z in row.items()})
ink='#18344b';green='#006e67';red='#b53e24';slate='#5a7085';blue='#4259ac'
def plate(split=False):
    s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 730" style="font:16px sans-serif;fill:#18344b"><rect width="1120" height="730" fill="white"/>']
    def label(x,y,t,col=ink,size=16):s.append(f'<text x="{x}" y="{y}" fill="{col}" font-size="{size}">{t}</text>')
    def line(x,y,x1,y1,col=slate,size=1):s.append(f'<line x1="{x}" y1="{y}" x2="{x1}" y2="{y1}" stroke="{col}" stroke-width="{size}"/>')
    def point(x,y,col):s.append(f'<circle cx="{x}" cy="{y}" r="5" fill="{col}"/>')
    label(28,36,'31    /    PRETEND DEFLECTIONING      •      SCREEN EDGE INVERSE      /      a246f4ed',green,21)
    label(28,68,'Fixed Screen X in EX-TENT   •   native A and transported B   •   /01   •   center-height section before clipping',slate)
    x=lambda a:560+365*(a-3)
    for j,(key,proj0,req) in enumerate(results):
        y=132+j*160
        label(30,y-28,key+'   /   required at Slate',ink,17)
        label(766,y-28,'L '+format(req[0,0],'.6f')+'     R '+format(req[1,0],'.6f'),blue)
        line(x(1.8),y,x(4.2),y)
        line(x(L[0]),y,x(R[0]),y,green,6)
        for i,q in enumerate(req):
            point(x(q[0]),y,blue)
            line(x(q[0]),y,x(edges(F)[i][0]),y+66,blue,1)
            for delta in ([-2,2] if split else [0]):
                line(x([L,R][i][0])+delta,y,x(proj0[i,0])+delta,y+66,red,1.7)
        line(x(1.8),y+66,x(4.2),y+66,ink,2)
        line(x(proj0[0,0]),y+66,x(proj0[1,0]),y+66,red,5)
        for i in range(2):point(x(edges(F)[i][0]),y+66,ink)
        label(32,y+72,'1.800');label(1015,y+72,'4.200')
        label(150,y+54,'ΔL '+format(proj0[0,0]-1.8,'+.6f'),red)
        label(798,y+54,'ΔR '+format(proj0[1,0]-4.2,'+.6f'),red)
        label(419,y+91,'Projected width   '+format((proj0[1,0]-proj0[0,0])/width,'.4%'),red)
    label(30,423,'Green   .620 Slate trial       Blue   needed edge pair       Red   obtained span       Black   Monitor front',slate)
    line(28,442,1092,442)
    label(32,475,'THREE marks   /   height above Ground',green,20)
    label(32,505,'Prepared −45° about Sacral +X   •   Seat Y 1.000')
    for j,t in enumerate(['XT','YT','Sacral']):
        y=544+j*38
        label(34,y,t)
        line(118,y-5,118+raised[j,1]*256,y-5,green,3)
        point(118+raised[j,1]*256,y-5,green)
        label(453,y,format(raised[j,1],'.6f'))
    label(32,655,'At rest both native Hips read 1.180. Loaded travel NIL.',slate)
    label(591,475,'Eye to Screen CENTER   /   +Z →',green,20)
    for a0,b0,color in [(-1.034,-1.025,'#afd9d5'),(-1.01,-.99,'#cad8e9')]:
        s.append(f'<rect x="{607+(a0+1.04)*9000}" y="508" width="{9000*(b0-a0)}" height="105" fill="{color}"/>')
    line(607,602,1057,525,red,2)
    for z0 in [-1.034,-1.025,-1.01,-1]:
        point(607+(z0+1.04)*9000,602-(z0+1.04)*1540,red)
    label(609,640,'Glass .009');label(876,640,'Monitor .020')
    label(590,673,'Reverse of NEAR unassigned   •   pin withheld',red)
    label(32,706,'TOWARD HERE   /   Fixed Glass   •   '+('4 px display split' if split else 'zero gap display')+'   •   neither limiting pair survives the Camera crop.',slate)
    return ''.join(s)+'</svg>'
svg=plate()
f.with_suffix('.svg').write_text(svg)
page="""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>Station 31 • Edge inverse</title>
<style>body{font:16px/1.5 system-ui;color:#18344b;max-width:1120px;margin:auto}button{font:inherit;background:white;padding:6px;border:1px solid teal;color:teal}button:hover{background:#eaf6f5}main{overflow:auto}svg{width:1120px}output{display:block;background:#ecf6f5;padding:12px} @page{size:A4 landscape;margin:9mm}@media print{nav,output{display:none}svg{width:100%}}</style>
<nav><button onclick="flip()">Split / zero gap</button> <button onclick="owner()">A / B coordinates</button> <button onclick="resetAll()">BACK</button></nav><output aria-live=polite></output><main></main><script>let index=0,other=0;const files="""+json.dumps([svg,plate(True)])+""";function render(){
document.querySelector('main').innerHTML=files[index]
document.querySelector('output').textContent=other?'B • Screen X′ 4.800 → 7.200, Y′ 4.010, center Z′ −2.000. Slate X′ 5.690 → 6.310. Same physical edges, no borrowed view.':'A • Screen X 1.800 → 4.200, Z −1.010, center Y 2.400. Slate X 2.690 → 3.310. Chart below always uses native A values.'}
function flip(){index=1-index;render()}function owner(){other=1-other;render()}function resetAll(){index=other=0;render()}render()</script></html>"""
f.with_suffix('.html').write_text(page)
