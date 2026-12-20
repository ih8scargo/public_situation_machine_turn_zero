"""Synthetic offline comparison. No sensor, persistence of user input or session."""
import json,subprocess
from pathlib import Path
import numpy as np
p=Path(__file__)
def load(n):return json.loads(p.with_name(n+'-xxv.json').read_text())
chair=load('chair')
ships=load('remembering')
offer=load('engage')
src='bdb464b83545fe9e20c09d688ef99bc52a096df8'
js=subprocess.check_output(['git','show',src+':assets/js/at-rest-wall.js'],text=True)
A=np.array
def eq(a,b):np.testing.assert_allclose(a,b,rtol=0,atol=1e-9)
def B(q):return A([q[0]+3,q[2]+5.02,.4-q[1]])
def back(q):return A([q[0]-3,.4-q[2],q[1]-5.02])
def vec(q):return ' '.join(str(v) for v in q)
def payload(obj):return json.dumps(obj,default=lambda v:v.tolist(),indent=1)
def refuse(f):
    try:f()
    except ValueError:return
    raise AssertionError('unexpected acceptance')
def elect(record,current):
    if record!=current or not record['tracking'] or not record['consent']:raise ValueError
    return record['address']
def solve(xy,pixels,order):
    if order!=['LL','LR','UR','UL']:raise ValueError
    # Solve four labelled planar correspondences in normalized optical coordinates.
    rows=[];rhs=[]
    for (x,y),(u,v) in zip(xy,(pixels-[640,480])/720):
        rows.extend([[x,y,1,0,0,0,-u*x,-u*y],[0,0,0,x,y,1,-v*x,-v*y]])
        rhs.extend([u,v])
    if np.linalg.matrix_rank(rows)!=8:raise ValueError
    H=np.r_[np.linalg.solve(rows,rhs),1].reshape(3,3)
    H/=np.linalg.norm(H[:,0])
    R=np.column_stack([H[:,0],H[:,1],np.cross(H[:,0],H[:,1])])
    if np.linalg.norm(R.T@R-np.eye(3))>1e-8:raise ValueError
    return R,H[:,2]
result=dict(interim=src,rooms={},courses=[])
W=A([3,2.4,-1]);E=A(chair['points']['Eye']);S=A(chair['points']['Seat'])
for owner in ships['owners']:
    name=owner['owner'];alpha=name=='alpha'
    r=chair['rooms'][name];s=r['scale']
    x,y,n=np.eye(3) if alpha else A([[0,0,-1],[0,1,0],[1,0,0]])
    basis=A([x,y,n])
    G=A(r['glass']);g=G.mean(axis=0);Q=A(r['chair']);base=A(r['points']['Seat'])
    def place(q):return base+(q-S)@basis*s
    def native(q):return S+(q-base)@basis.T/s
    f=chair['faces']
    faces={k:f[k] for k in ['projected','historical','reliable','upper0','lower0','c-pane-near','-1.01']}
    faces['lowerSeamFirst']=f['lower0'][::-1]
    spec=dict(chair=vec(Q),normal=vec(n),offset=vec(base-Q),x=vec(x),y=vec(y),right=vec(x),up=vec(y),
              glass=vec(g),six=str(6*s),unit='m',width=str(np.linalg.norm(G[1]-G[0])),height=str(np.linalg.norm(G[3]-G[0])))
    call="""
const {spec,S,E,W,faces,COB}=JSON.parse(process.argv[1])
const m=registerRoom(spec,S)
const compare=q=>incidence(m.edges,m.room(E),sub(m.room(q),m.room(E)))
console.log(JSON.stringify({foot:m.foot,distance:m.distance,inside:m.inside,glass:compare(W),cob:compare(COB),
  inverse:m.native(m.room(W)),faces:Object.fromEntries(Object.entries(faces).map(([k,f])=>[k,incidence(f,E,sub(W,E))]))}))
"""
    j=json.loads(subprocess.check_output(['node','--input-type=module','-e',js+call,payload(dict(spec=spec,S=S,E=E,W=W,faces=faces,COB=[6,4,-2]))]))
    eq(j['foot'],r['foot']);eq(j['inverse'],W)
    assert not j['inside'] and j['glass']['state']=='interior' and j['cob']['state']=='outside'
    eq(j['faces']['lowerSeamFirst']['uv'],[.5,-.325])
    assert j['faces']['reliable']['state']=='boundary'
    marker=A(j['glass']['point'])
    room=result['rooms'][name]=dict(js=j,manual=[],camera=[])
    # First recover the selected Glass point from a ruler address and an elected native face.
    D=marker-place(E)
    for q in [W,W+.5*(W-E)]:
        eq(place(E)+D*((q[2]-E[2])/(native(marker)[2]-E[2])),place(q))
        room['manual'].append(dict(native=q,depth=np.linalg.norm(place(q)-place(E)),glass=marker))
    eq(place(E)+D*(2/(native(marker)[2]-E[2])),place(W))
    xy=((G-g)@basis.T)[:,:2];order=['LL','LR','UR','UL']
    for depth,align in ([(.42,False),(.52,False),(.52,True)] if alpha else [(.56,False),(.70,False),(.70,True)]):
        # Independent physical camera and screen. Screen plane behind optical center.
        C=g+.018*x+.025*y-depth*n
        if align:
            ref=place(E)+D*(1-(depth+.008)/(D@n))
            C=ref+.012*x+.085*y+.008*n
        N=C-.012*x-.026*y-.008*n
        v=(marker-C)@basis.T
        # Ray from the camera intersects its own screen behind. Eye ray is different.
        tc=-.008/v[2];assert tc<0
        te=((N-place(E))@n)/(D@n)
        near=place(E)+te*D
        uv=((near-N)@basis.T)[:2]/[.07,.14]+.5
        assert bool(np.all((uv>0)&(uv<1)))==align
        cam=(G-C)@basis.T
        pixels=cam[:,:2]/cam[:,2:]*720+[640,480]
        assert np.all((pixels>0)&(pixels<[1280,960]))
        R,t=solve(xy,pixels,order)
        eq(g-(R.T@t)@basis,C)
        eq((C-N)@basis.T,[.012,.026,.008])
        recon=np.column_stack([xy,np.zeros(4)])@R.T+t
        assert min(recon[:,2])>0
        error=np.linalg.norm(720*recon[:,:2]/recon[:,2:]+[640,480]-pixels,axis=1).max()
        assert error<1e-8
        # Independent held-out marker and inverse. A doubled scene is pixel-identical.
        spot=720*v[:2]/v[2]+[640,480]
        ray=np.r_[(spot-[640,480])/720,1]
        eq(C+depth*(ray@basis),marker)
        eq(720*(2*cam[:,:2])/(2*cam[:,2:])+[640,480],pixels)
        refuse(lambda:solve(xy,pixels,order[::-1]))
        refuse(lambda:solve(xy*0,pixels,order))
        refuse(lambda:solve(xy,pixels+[[9,0],[0,0],[0,0],[0,0]],order))
        room['camera'].append(dict(depth=depth,C=C,N=N,markerPixel=spot,edgePixels=pixels,error=error,
            eyeScreenUV=uv,eyeScreenT=te,cameraScreenT=tc,screenInterior=bool(np.all((uv>0)&(uv<1)))))
    print(name,j['cob']['uv'],[(c['eyeScreenUV'],c['screenInterior'],c['markerPixel']) for c in room['camera']])
    for turn in owner['turns']:
        assert turn['opening']==1
        for tick in turn['ticks']:assert tick['station_arrival'] is None
assert offer['matched_attachment'] is None and offer['section']==[0,3]
for teacher,student in [ships['owners'],ships['owners'][::-1]]:
    t,b=[u['turns'][1] for u in (teacher,student)]
    assert t['index']==b['index']==2 and t['phase']==b['phase']=='retained'
    ta,sb=[q['ticks'][0]['source'] for q in (t,b)]
    assert ta['file']!=sb['file'] and ta['authored_revision']!=sb['authored_revision']
    for turn,ref in [(t,ta),(b,sb)]:
        assert ref['turn']==turn['index'] and ref['authored_revision']==turn['section']['revision']
    c=t['cloth'];L=A(c['purchases']);M=A(c['transported'])
    eq((L-c['cup'])@A(c['cupBasis']).T@A(c['collarBasis'])+c['collar'],M)
    eq((M-c['collar'])@A(c['collarBasis']).T@A(c['cupBasis'])+c['cup'],L)
    H=A(b['plane']['center']);basis=A(b['plane']['basis'])
    P=A(b['wharf']['sacral']);G=P*[1,0,1]
    def read(q):
        eq(back(B(q)),q)
        local=(q-H)@basis.T
        eq(local@basis+H,q)
        return local
    # Comparison of homologous templates only. No cross-owner physical transform.
    out=dict(teacher=ta,student=sb,fromTable=chair['points']['finished'],road=t['road'],raw=L,cloth=M,
             studentFrame=b['plane'],studentHere=b['road'][0],studentP=P,studentGround=G,
             localCloth=[read(q) for q in M],localP=read(P),localGround=read(G),
             localHere=read(A(b['road'][0])),pairedTransfer=None)
    assert all(v[2]<0 for v in out['localCloth']) and out['localP'][2]<0
    prior=teacher['turns'][0]['cloth']
    along=(A(prior['transported'])-prior['collar'])@A(prior['collarBasis']).T
    eq(along@A(c['collarBasis'])+c['collar'],M)
    eq(along@A(prior['collarBasis'])+prior['collar'],prior['transported'])
    out['registeredSource']=c['sailclothSource']
    out['clothTests']={}
    # Extrapolate only to locate a miss. Keep the sign and the segment limit.
    for tag,q in [('P',P),('floor',G),('HERE',A(b['road'][0]))]:
        tq=read(M[0])[2]/read(q)[2]
        hit=H+tq*(q-H)
        uv=[float((hit-M[0])@u/(u@u)) for u in [M[1]-M[0],M[3]-M[0]]]
        eq(M[0]+uv[0]*(M[1]-M[0])+uv[1]*(M[3]-M[0]),hit)
        assert tq>1 and not all(0<=z<=1 for z in uv)
        out['clothTests'][tag]=dict(t=tq,uv=uv,reverse=1-tq)
    # Trial binding guard, never an authority to transfer.
    key=dict(teacher=ta,receiver=sb,phase=t['phase'],layout=ships['layout'],origin=E.tolist(),
             face='projected',address=t['address'],source=src,tracking=True,consent=True,
             pose=result['rooms'][teacher['owner']]['camera'][0]['C'].tolist(),scale=chair['rooms'][teacher['owner']]['scale'],
             orientation=chair['rooms'][teacher['owner']]['yaw'],ordered=M.tolist())
    snapshot=payload(key);eq(elect(key,json.loads(snapshot)),[0,0])
    for k in key:refuse(lambda:elect(key,{**key,k:None}))
    assert payload(key)==snapshot
    result['courses'].append(out)
    print(teacher['owner'],out['localP'],out['localCloth'][0],out['localGround'])
p.with_suffix('.json').write_text(payload(result)+'\n')

# Signed plate. Separate views avoid overlaying private frames.
ink='#1b344b';blue='#235c9d';teal='#007968';red='#bb482e';gold='#966308';gray='#748391'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1560" height="1000"><rect width="1560" height="1000" fill="#faf9f4"/>']
def label(x,y,s,col=ink,size=15):
    svg.append(f'<text x="{x}" y="{y}" fill="{col}" font-family="DejaVu Sans" font-size="{size}">{s}</text>')
def line(qs,color=ink,dash='none',width=2):
    pts=' '.join('%.2f,%.2f'%xy(q) for q in qs)
    svg.append(f'<polyline points="{pts}" stroke="{color}" stroke-width="{width}" stroke-dasharray="{dash}" fill="none"/>')
def point(q,s,col=ink,dx=6,dy=-6):
    x,y=xy(q)
    svg.append(f'<circle cx="{x}" cy="{y}" r="4" fill="{col}"/>')
    label(x+dx,y+dy,s,col,13)
label(30,42,'XXV   /   TWO TURNING SOUNDING CUPS STANDING TOWARD ASCERTAINING-MENTING FROM HERE.',ink,23)
label(31,76,'Provisional Tuning Fork comparison    •    one Bar, one square axle, reciprocal readings    /    dashed lines are comparisons only',gray,18)
for i,row in enumerate(result['courses'][::-1]):
    a,b=[row[k]['holding'] for k in ('teacher','student')]
    y0=102+i*416
    svg.append(f'<rect x="28" y="{y0}" width="1504" height="40" fill="{ink}"/>')
    label(45,y0+27,f'{a.upper()}    Teacher    →    {b.upper()}    Student       /       own TURN 2, opening ONE each     •     no shared receipt     •     Return to each origin', 'white',18)
    for x0,title in zip([40,548,1045],['01    UP OVER   /   native +X, +Y','02    THROUGH   /   receiver u, normal','03    NEAR   /   room forward, up']):
        label(x0,y0+72,title,ink,17)
    xy=lambda q:(50+q[0]*68,y0+334-q[1]*53)
    line([[0,0],[6.8,0]],gray)
    line([[3,0],[3,4.3]],ink,'5 4')
    line([[1,1.1],[5,1.1]],gold)
    line([[1.8,1.1],[4.2,1.1]],ink,'none',4)
    point([1,1.1],'XT',gold,-24,5);point([5,1.1],'YT',gold)
    line(row['road'],blue)
    for k,col in [('raw',teal),('cloth',red)]:
        pts=list(row[k]);line(pts+pts[:1],col,'none',3)
    point([3,0],'square axle',ink,8,18)
    point([3,1.1],'P',ink,7,16)
    point([3,2.4],'HERE',blue,-48,-7)
    point([6,3.02],'Table',ink,-18,-9)
    point([6,4.1],'SEVENTH',ink,-38,-8)
    point(row['road'][-1],'H',blue)
    point([2.25,1.275],'Collar',red,-57,-8)
    point([3,1.81],'Cup',teal,12,18)
    label(44,y0+386,'Green Cloth → rust fold    /    blue Road to H    /    u')
    xy=lambda q:(732+q[0]*85,y0+125-q[2]*70)
    line([[-2,0,0],[2,0,0]],teal,'none',4)
    point([0,0,0],'H  •  receiver',teal,9,-9)
    point([-2,0,0],'−2',teal);point([2,0,0],'+2',teal)
    line([row['localHere'],[0,0,0],row['localP']],blue,'6 5')
    line([row['localCloth'][0],row['localCloth'][1]],red,'none',5)
    point(row['localHere'],'own HERE',blue,-83,23)
    point(row['localP'],'P / floor',ink,-23,-12)
    point(row['localCloth'][0],'Cloth   −2.891 u',red,-30,21)
    label(548,y0+386,'Same side    /    P −2.009 u    /    no loaded crossing')
    room=result['rooms'][b];r=chair['rooms'][b]
    n=A([0,0,1] if b=='alpha' else [1,0,0])
    base=A(r['points']['Seat'])
    xy=lambda q:(1100+(A(q)-base)@n*430,y0+342-q[1]*200)
    e=A(r['points']['Eye']);mark=room['manual'][0]['glass']
    line([r['glass'][0],r['glass'][3]],teal,'none',5)
    line([r['chair'],r['foot']],gold,'4 3')
    point(r['chair'],'Q',gold,-21,14);point(r['foot'],'foot',gold)
    line([e,mark],blue)
    point(e,'Eye',blue,-32,-4);point(mark,'W',teal,9,4)
    for k,col in [(1,gray),(2,red)]:
        cam=room['camera'][k];N=cam['N'];C=cam['C']
        line([N-[0,.07,0],N+[0,.07,0]],col,'none',4)
        line([C,mark],col,'5 4')
        point(C,'C'+str(k),col,8,-9)
    label(1045,y0+364,'Eye misses at C1   /   inside at C2   •   camera sees W in both',ink,14)
    label(1045,y0+386,f'{b}   •   {r["scale"]} m/u    /    yaw {r["yaw"]}°    /    synthetic only')
label(32,965,'Independent Computatoria    •    dark Bar on gold seam    •    P and axle separated in depth    •    phone screen offset from camera    •    AT REST YELLOW',ink,16)
p.with_suffix('.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
