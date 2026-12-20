"""Extend the whole Atlas from its existing signed packets. No live owner writes."""
from pathlib import Path
from math import atan2,degrees,sqrt,sin,cos,radians
from itertools import combinations
import json,subprocess,numpy as np
p=Path(__file__)
rev='95c7776a4ccda2c14dafbd1f0d8c8e242ff6f5c0'
def source(fn):return subprocess.check_output(['git','show',rev+':'+fn],text=True)
def load(name):return json.loads(p.with_name(name+'-xxv.json').read_text())
def data(name):return json.loads(source('priv/grounding/'+name+'.json'))
def dump(v):return json.dumps(v,indent=1,ensure_ascii=False,default=lambda q:q.tolist())
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
A=np.array;norm=np.linalg.norm
def unit(q):
    if norm(q)<1e-10:raise ValueError('no direction')
    return q/norm(q)
def B(q):return A([q[0]+3,q[2]+5.02,.4-q[1]])
def back(q):return A([q[0]-3,.4-q[2],q[1]-5.02])
def oag(d):
    x,y,z=d;v=[x,sqrt(2)*z,y-z]
    eq(d,[x,v[2]+v[1]/sqrt(2),v[1]/sqrt(2)])
    return v
def line(a,b,n):
    d=b-a;u=unit(d);v=d@n;w=d-v*n
    eq(a+u*norm(d),b);eq(a,back(B(b)-(B(b)-B(a))))
    return dict(start=a,end=b,delta=d,unit=u,B=[B(a),B(b)],length=norm(d),normal=v,
                transverse=w,planeAngle=degrees(atan2(abs(v),norm(w))),toPositiveNormal=degrees(atan2(norm(w),v)),
                signedPlane=degrees(atan2(v,norm(w))),oag=oag(d))
atlas=load('roundabout');chair=load('chair');ann=load('annex')
survey=data('eighteenth/responsive-registration')
law=data('twentieth/lawful-relationings');ref=load('seventh')['reliable']
X,Y,Z=np.eye(3)
S=A(law['piece']['fittings']['human-bearing'][0][0]);P=A(law['pivot']);one=A(law['seat'])
W=A(data('eighteenth/civic-registration')['cross']['point']);C=A(ref['monitor']['center'])
T=A(chair['points']['Table']);F=A(survey['table']['point']);J=A(chair['points']['Seam'])
post=A(ann['annex']['vertical_rail']['pinning']);G=P*[1,0,1]
eq(S,chair['points']['Eye']);eq(S-one,.63*Y)
out=dict(source=rev,SW=line(S,W,Z),WS=line(W,S,Z),body={},squares={},pairs=[],owners={},triangle={},scissors={})
for key in ['Pitton','left','right','Seat','Eye','Camera','Zero']:
    q=A(chair['points'][key])
    out['body'][key]=dict(A=q,B=B(q),offPost=norm((q-post)*[1,0,1]),offP=norm((q-G)*[1,0,1]))
for i,j in combinations(['Pitton','left','right'],2):
    out['body'][i+'-'+j]=line(A(chair['points'][i]),A(chair['points'][j]),Z)
for k,f in dict(projected=chair['faces']['projected'],two=chair['faces']['two'],stock=chair['faces']['-1.01'],
                reliable=ref['monitor']['corners'],upper=chair['faces']['upper0']).items():
    upper=sorted(sorted(f,key=lambda q:q[1])[-2:],key=lambda q:q[0])
    a,b=map(A,upper)
    u,v=a-P,b-P;angle=degrees(atan2(norm(np.cross(u,v)),u@v))
    out['triangle'][k]=dict(left=line(P,a,Z),right=line(P,b,Z),apex=angle,area=norm(np.cross(u,v))/2)
    print(k,a,b,norm(u),angle)
# Source squares share X. Solve finite intersections in the YZ section.
frames={}
for item in law['squares']:
    k=item['id'];f=A(item.get('sourceBoundary',item['boundary'])[:4]);c=f.mean(0)
    x=unit(f[1]-f[0]);v=unit(f[3]-f[0]);n=np.cross(x,v);R=A([x,v,n])
    eq(x,X);eq(R@R.T,np.eye(3));eq(f[2],f[0]+4*(x+v))
    if 'sourceBoundary' in item:
        eq([B(q) for q in f],item['boundary'][:4]);eq(B(c),item['center'])
    else:eq(c,item['center'])
    frames[k]=(f,c,R)
    circuit=[0,3,2,1,0]
    out['squares'][k]=dict(A=f,B=[B(q) for q in f],center=c,basis=R,source=item['office'],
        perimeter=f[circuit],diagonals=[line(f[i],f[j],n) for i,j in [(0,2),(3,1),(2,0),(1,3)]])
for k,l in combinations(frames,2):
    f,c,R=frames[k];g,d,U=frames[l]
    h,j=np.linalg.solve(A([R[1,1:],-U[1,1:]]).T,(d-c)[1:])
    q=c+h*R[1];eq(q,d+j*U[1])
    # Closest bounded pair by projecting each endpoint onto the other span.
    candidates=[]
    for a,b,r,s in [(c,d,R[1],U[1]),(d,c,U[1],R[1])]:
        for sign in (-2,2):
            e=a+sign*r;near=b+np.clip((e-b)@s,-2,2)*s
            candidates.append(norm(e-near))
    inside=max(abs(h),abs(j))<=2+1e-9
    out['pairs'].append(dict(names=[k,l],signed=[h,j],infinite=[q-2*X,q+2*X],finite=bool(inside),
                             gap=0 if inside else min(candidates)))
    print(k,l,h,j,q,'gap',out['pairs'][-1]['gap'])
def rotate(q,o,deg):
    x,y,z=q-o;c=cos(radians(deg));s=sin(radians(deg))
    return o+A([x,c*y-s*z,s*y+c*z])
def scissor(seq,o,deg):
    moved=A([rotate(q,o,deg) for q in seq])
    eq([rotate(q,o,-deg) for q in moved],seq)
    return dict(pivot=o,angle=deg,points=moved,floor=moved*[1,0,1],height=moved[:,1],
                displacementOAG=[oag(b-a) for a,b in zip(seq,moved)])
rim=A(survey['table']['paths'][0])
out['scissors']['table']=scissor(rim,F,90)
for sign in [-1,1]:
    for label in ['upper','lower']:
        step=scissor(A(chair['faces'][label+'0']),J,sign*45)
        eq(step['points'],chair['faces'][label+str(sign)])
        out['scissors'][label+str(sign)]=step
# Native RoadRelationings J01...J08. Retain all door alternatives when the room key isn't filed.
rooms={}
for i,d in enumerate(survey['doors']):
    a,b=A(survey['floor'][i:i+2]);g=A(survey['origin'])
    center=(g+a+b)/3+1.025*Y
    rooms[d['id']]=dict(table=center,ground=g,floorSource=i,rim=scissor(rim-F+center,center,90))
out['roomOptions']=rooms
def stick(start,q):
    dist=norm(q-start)
    if dist<1e-10:return dict(point=q,state='coincident')
    u=unit(q-start);mid=(start+q)/2
    eq(mid-u*dist/2,start);eq(mid+u*dist/2,q)
    return dict(point=q,B=B(q),length=dist,axis=u,reverse=-u,center=mid,ends=[mid-3*u,mid+3*u],
                fromStart=bool(dist<=3+1e-9),inCenteredSpan=bool(dist<=6+1e-9))
for owner,row in atlas['owners'].items():
    r=chair['rooms'][owner];assembly=row['assembly'];peer=assembly['toward']['holding']
    assert peer!=owner and assembly['toward']==atlas['owners'][peer]['phase']
    eye=A(r['points']['Eye']);axes=np.eye(3) if owner=='alpha' else A([-Z,Y,X])
    def place(q):return eye+(q-S)@axes*r['scale']
    def undo(q):return S+(q-eye)@axes.T/r['scale']
    road=A(assembly['road']);start,stop=road[0],road[-1]
    here=ann['annex']['ninth_join']
    seam=A(ref['seam'])
    joints=dict(J01=[post,one],J02=[one,start],J03=[start,stop],J04=A([here['perch'],here['opening']]),
                J05=[A(survey['origin']),start],J06=[start,stop],J07=seam,J08=[start,stop])
    targets={k:A(q) for k,q in chair['points'].items()}
    targets.update(W=W,C=C,H=stop,Ground=G,NINTH=A(assembly['aperture']),SEVENTH=A([6,4.1,-1]),COB=A(row['netReference']))
    for k,(f,c,R) in frames.items():
        targets[k]=c
        for j,q in enumerate(f):targets[k+str(j)]=q
    for k,qs in joints.items():
        for j,q in enumerate(qs):targets[k+str(j)]=q
    for j,q in enumerate(assembly['cloth']):targets['cloth'+str(j)]=A(q)
    for j,q in enumerate(road):targets['road'+str(j)]=q
    for q in targets.values():
        eq(undo(place(q)),q);eq(back(B(q)),q)
    bind={}
    for k,(f,c,R) in frames.items():
        mapping={}
        for name,(g,d,U) in frames.items():
            Q=U@R.T;v=U@(c-d)
            eq(Q.T@Q,np.eye(3))
            for q in [*f,*g,S,P,W,T]:
                local=R@(q-c);other=Q@local+v
                eq(d+U.T@other,q);eq(Q.T@(other-v),local)
            mapping[name]=dict(rotation=Q,offset=v)
        bind[k]=dict(relativeGround=f-post,relativeTable=f-F,room=[place(q) for q in f],to=mapping)
    out['owners'][owner]=dict(source=row['phase'],receiver=assembly['toward'],basis=axes,scale=r['scale'],
        seat=eye,W=place(W),meterLength=norm(place(W)-eye),bindings=bind,installed=None,
        joints=joints,pointing={k:stick(S,q) for k,q in targets.items()},towardEye=stick(W,S),
        fromLock=scissor(road,start,9),towardLock=scissor(road,stop,-27))
    print(owner,len(targets),out['owners'][owner]['meterLength'])
print('ray',out['SW'])
# Use the actual successor finite test and compare direct signed vectors to
# directions reconstructed by subtraction of two translated points.
driver="""
import {readFileSync} from 'node:fs'
const {faces,S,W,C}=JSON.parse(readFileSync(0,'utf8'))
const B=([x,y,z])=>[x+3,z+5.02,.4-y], V=([x,y,z])=>[x,z,-y]
const ray=(o,q)=>Object.fromEntries(Object.entries(faces).map(([k,f])=>[k,incidence(f,o,sub(q,o))]))
const scans=[]
for(const angle of [89.9999,89.99999,90,90.00001]){
 const r=angle*Math.PI/180, q=add(C,[3*Math.sin(r),0,-3*Math.cos(r)]),d=sub(q,C)
 const delta=sub(B(q),B(C)), signed=V(d)
 const mismatches=[]
 for(const [name,f] of Object.entries(faces)){
   const a=incidence(f,C,d), b=incidence(f.map(B),B(C),delta),c=incidence(f.map(B),B(C),signed)
   if(a.uv&&b.uv&&(Math.abs(a.t-b.t)>eps||norm(sub(a.uv,b.uv))>eps)){
     mismatches.push({name,A:a.state,B:b.state,t:a.t,dt:Math.abs(a.t-b.t),
        duv:norm(sub(a.uv,b.uv)),directDt:Math.abs(a.t-c.t),directUV:norm(sub(a.uv,c.uv))})
   }
 }
 scans.push({angle,q,d,signed,delta,mismatches})
}
console.log(JSON.stringify({forward:ray(S,W),reverse:ray(W,S),scans}))
"""
fs={**chair['faces'],**{k:v['A'] for k,v in out['squares'].items()}}
out['incidence']=json.loads(subprocess.check_output(['node','--input-type=module','-e',source('assets/js/at-rest-wall.js')+driver],
    input=dump(dict(faces=fs,S=S,W=W,C=C)),text=True))
for s0 in out['incidence']['scans']:print(s0['angle'],len(s0['mismatches']),s0['mismatches'][:1])
for k in frames:print(k,out['incidence']['forward'][k],out['incidence']['reverse'][k])
for scan in out['incidence']['scans']:
    assert all(max(q['directDt'],q['directUV'])<=1e-9 for q in scan['mismatches'])
for row in out['owners'].values():
    course={}
    for k,v in row['pointing'].items():
        q=v['point']
        nodes=[S,W,q] if v.get('length',0)>6 else [S,q]
        def steps(seq):
            legs=[stick(a,b) for a,b in zip(seq,seq[1:])]
            assert all(i.get('inCenteredSpan',True) for i in legs)
            return legs
        course[k]=dict(outward=steps(nodes),home=steps(nodes[::-1]))
    row['course']=course
p.with_suffix('.json').write_text(dump(out)+'\n')

# Owner room plans and sections with the same native witnesses.
ink='#192f43';red='#bf412a';blue='#2656af';gold='#aa6300';green='#007868';violet='#804192'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1480" height="926" font-family="DejaVu Sans"><rect width="100%" height="100%" fill="#f4f2eb"/>']
def label(x,y,t,size=15,color=ink):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}">{t}</text>')
label(32,46,'XXV    /    Seated TWO     •     Four Square sections and reciprocal course',29)
for i,(title,color) in enumerate(zip(['Ground','Constitutional','Projected FOUR','Field source','S ↔ W','Table +90°  /  Wall ±45°'],[ink,green,blue,violet,red,gold])):
    label(34+i*226,84,'━━  '+title,16,color)
for rowid,owner in enumerate(['alpha','beta']):
    rec=out['owners'][owner];y0=134+rowid*382
    label(32,y0,f"{owner.upper()}  →  {rec['receiver']['holding'].upper()}       |       S {tuple(rec['seat'].tolist())} m      W {tuple(rec['W'].round(6).tolist())} m       |       length {rec['meterLength']:.6f} m",19)
    for j,title in enumerate(['Room plan   +X →   +Z ↑','Section   +Z →   +Y ↑','Return   −Z →   +Y ↑','Oblique   X − .55Z  /  Y + .3Z']):
        x0=32+358*j;y=y0+16
        svg.append(f'<rect x="{x0}" y="{y}" width="342" height="312" fill="white"/>')
        label(x0+14,y+26,title,16)
        def xy(q):
            x,h,z=q-S
            a,b,scale=[(*(A([x,h,z])@rec['basis'])[[0,2]],39),(z-.55,h-.5,40),(1-z,h-.3,112),(x-.55*z-.7,h+.3*z-.9,37)][j]
            return x0+170+a*scale,y+162-b*scale
        def draw(seq,col,w=2,dash='none'):
            coords=' '.join('%.2f,%.2f'%xy(q) for q in seq)
            svg.append(f'<polyline points="{coords}" fill="none" stroke="{col}" stroke-width="{w}" stroke-dasharray="{dash}"/>')
        def marker(q,name,dx=6,dy=-6,col=ink):
            a,b=xy(q)
            svg.append(f'<circle cx="{a}" cy="{b}" r="4" fill="{col}"/>')
            label(a+dx,b+dy,name,14,col)
        if j<2:
            for (f,c,R),color in zip(frames.values(),[ink,green,blue,violet]):
                draw([*f,f[0]],color,2.5)
            if j==1:
                draw([G,P],gold,2,'4 3');draw([post,S],ink)
                for pair in out['pairs']:
                    if pair['finite']:marker(A(pair['infinite']).mean(0),'',col=red)
                marker(C,'C');marker(P,'P',-18,2)
        if j==2:
            draw([P,one,S],ink);draw([W,W+.77*-Y,S],blue,1,'5 3')
            marker(P,'P');marker(one,'1',-18,10)
            draw([W,S,S+.15*Z+.12*Y,S,S+.19*Z+.01*Y],red,3)
            label(x0+92,y+178,'+2 Z',14,blue);label(x0+12,y+150,'+.77 Y',14,blue)
        if j==3:
            draw([P,frames['monitor-FOUR-projected-HERE'][0][3],frames['monitor-FOUR-projected-HERE'][0][2],P],blue)
            draw([G,P,J],ink)
            draw(rim,gold,1,'4 4');draw(out['scissors']['table']['points'],gold)
            for sign in [-1,1]:
                draw([J,rotate(J+2*Y,J,sign*45)],gold)
            marker(J,'J',-20,-8);marker(F,'F');marker(P,'P',8,4)
        draw([S,W],red,2.5);marker(S,'S',7 if j>=2 else -17,-9,red);marker(W,'W',19 if j==1 else 7,-7,red)
        label(x0+12,y+297,['Local +Z '+('↑' if rowid==0 else '→')+'    •    origin at S','Native YZ    •    X = 3','W → S    •    21.057° from −normal','Upper choice shown as projected'][j],14)
label(32,900,'Synthetic owner rooms    /    Native sections share the same signed geometry.    /    Independent pivots shown separately.    /    Mount held.',17)
p.with_suffix('.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
