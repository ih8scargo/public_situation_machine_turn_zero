"""Replay inside the Atlas checkout. All transforms are read-only."""
from pathlib import Path
import json,subprocess,re,ast
import numpy as np
p=Path(__file__)
rev='3b91328248b6e95f027510aac851210c862480c4'
def read(path):
    return subprocess.check_output(['git','show',rev+':'+path],text=True)
def data(path):return json.loads(read(path+'.json'))
def prior(name):return json.loads(p.with_name(name+'-xxv.json').read_text())
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
A=np.array
norm=np.linalg.norm
X,Y,Z=np.eye(3)
B=A([X,Z,-Y]).T
def chart(q):return q@B+[3,5.02,.4]
def unit(d):return d/norm(d)
def rx(t):
    c,s=np.cos(np.radians(t)),np.sin(np.radians(t))
    return A([X,[0,c,s],[0,-s,c]])
old=prior('seated')
survey=data('priv/grounding/eighteenth/responsive-registration')
law=data('priv/grounding/twentieth/lawful-relationings')
civic=data('priv/grounding/eighteenth/civic-registration')
world=data('docs/architecture/inspectioning/machine-atlas/source-world')
bell=data('docs/architecture/constitutional-invariants/ninth-geometry-witness')['optics']['eyes']['bellows']
S,W=map(A,[old['SW']['start'],civic['cross']['point']])
H=A(law['seat']);F=A(survey['table']['point']);T=F-.02*Y;G=A(survey['origin'])
eq(H,G+Y)
rims=A(survey['table']['paths'])
eq(rims[0],old['scissors']['table']['points']@rx(-90)+F-F@rx(-90))
lo,hi=A(world['six']);axis=(hi+lo)/2
eq(axis,(G+T)*.5+1.5*Y)
output=dict(source=rev,table='responsive-registration#/table',rims=rims,landinging=[lo,hi],opening=survey['cylinder'],
            stationaryTunnel=civic['card']['paths'],owners={},poses={},gallery=[],bellows=[],mount=None)
outline=A(ast.literal_eval(re.search(r'@octagon (.*)',read('lib/public_situation_machine_turn_zero/workshop/wedging_geometry.ex')).group(1).replace('{','(').replace('}',')')))
def az(q):return np.degrees(np.arctan2(q[0],-q[-1]))%360
n=unit(S-W);side=np.cross(X,n)
for i,(a,b) in enumerate(zip(outline,np.roll(outline,-1,axis=0))):
    mid=(a+b)/2
    eq(az(mid),45*i)
    door=survey['doors'][i];r=A(door['bearing'])
    tri=A([[0,0],a,b])
    output['gallery'].append(dict(id=i,triangle=tri,angle=az(mid),width=(az(b)-az(a))%360,
        schematicAtW=W+tri@A([X,side]),roomIdByIndexOnly=door['id'],roomBearing=r,roomAngle=az(r),
        roomTable=old['roomOptions'][door['id']]['table']))
far=A(law['squares'][-1]['boundary'][2])
eq(norm(far-S),6.456073441)
def hit(a,b,c,basis):
    u,v,n=basis
    den=(b-a)@n
    if abs(den)<1e-12:return dict(parallel=True)
    t=((c-a)@n)/den
    uv=(a+t*(b-a)-c)@basis[:2].T
    return dict(t=t,offset=uv,inSection=bool(max(abs(uv))<=.31+1e-9),onSegment=bool(0<=t<=1))
for angle,section in zip(bell['sectionAngles'],bell['sections']):
    c=A(section['center']);basis=A(section['basis'])
    eq(c,A(bell['aperture'])+.9*(X-basis[0]));eq(basis@basis.T,np.eye(3))
    corners=c+.31*A([[-1,-1],[1,-1],[1,1],[-1,1]])@basis[:2]
    output['bellows'].append(dict(angle=angle,center=c,basis=basis,corners=corners,SW=hit(S,W,c,basis),WS=hit(W,S,c,basis),
        ninth=hit(A(old['owners']['alpha']['joints']['J04'][0]),W,c,basis)))
# Exact coordinate extrema on each circular arc, including interior critical angles.
def bounds(points,origin):
    x,y,z=(points-origin).reshape(-1,3).T
    a,b=[y,-z],[z,y]
    def extrema(pair):
        u,v=pair
        hi=np.where((u>=0)&(v>=0),np.hypot(u,v),np.maximum(u,v))
        lo=np.where((u<=0)&(v<=0),-np.hypot(u,v),np.minimum(u,v))
        return [lo.min(),hi.max()]
    return origin+A([[x.min(),x.max()],extrema(a),extrema(b)]).T
# Fix the Table identity and carry all four rims. Express fixed Bellows in moving Table axes.
for name,P in [('original',F),('overPost',G+F[1]*Y),('seatCenter',H),('structuralAtSeat',H+.02*Y)]:
    seq=[]
    for t in (0,45,90,45,0):
        R=rx(t);q=P+(rims-F)@R
        eq(F+(q-P)@R.T,rims)
        local=[]
        for f in output['bellows']:
            coords=(f['corners']-P)@R.T;eq(P+coords@R,f['corners'])
            local.append(coords)
        seq.append(dict(tilt=t,outer=q[0],sectionLocal=local,tip=q[0,8]))
    output['poses'][name]=dict(pivot=P,slide=P-F,slideB=(P-F)@B,length=norm(P-F),
        envelope=bounds(rims-F+P,P),steps=seq)
for owner,row in old['owners'].items():
    axes=A(row['basis']);scale=row['scale'];base=A(row['seat'])
    def local(q):return base+((q-S)@axes)*scale
    def restore(q):return S+((q-base)@axes.T)/scale
    samples={}
    for k,pose in output['poses'].items():
        P=pose['pivot'];tips=[]
        for step in pose['steps']:
            arr=P+(rims-F)@rx(step['tilt'])
            eq(restore(local(arr)),arr)
            eq((chart(arr)-[3,5.02,.4])@B.T,arr)
            tips.append(local(step['tip']))
        samples[k]=dict(localPivot=local(P),tip=tips,axis=X@axes)
    def reach(target):
        points=A([S,W,target])
        legs=[]
        for a,b in zip(points,points[1:]):
            L=norm(b-a);u=unit(b-a);assert L<=6
            eq(a+L*u,b);eq(b-L*u,a);eq(norm(local(b)-local(a)),L*scale)
            legs.append(dict(start=a,end=b,length=L,fraction=L/6,full=a+6*u,returnFull=b-6*u,
                             room=local(A([a,b])),chartB=chart(A([a,b]))))
        return dict(direct=norm(target-S),outward=legs,home=points[::-1])
    dest={'placedField':far,'K':A(row['pointing']['COB']['point']),'perch':A(row['joints']['J04'][0]),'opening':A(row['joints']['J04'][1])}
    output['owners'][owner]=dict(source=row['source'],receiver=row['receiver'],scale=scale,basis=axes,origin=base,
        poses=samples,pointing={k:reach(q) for k,q in dest.items()},bellows=[local(f['corners']) for f in output['bellows']],
        ray=local(A([S,W])),fixedFaces={k:local(A(f['A'])) for k,f in old['squares'].items()})
for k,v in output['poses'].items():print(k,v['length'],v['envelope'])
for f in output['bellows']:print(f['angle'],f['SW'],f['ninth'])
for k,v in output['owners']['alpha']['pointing'].items():print(k,v['direct'],v['outward'][1]['length'])
print([round(i['roomAngle'],4) for i in output['gallery']])
# VolumetricStanding compares the signed crossing against the World Table.
# Transforming the whole scene would be a different test.
def bore(direction):
    o=chart(W);t=(F[1]-o[1])/direction[1];q=o+t*direction
    return dict(t=t,point=q,margin=.32-norm(q-F))
output['axial']={'normal':bore(-Y),'return':bore(chart(S)-chart(W))}
eq(output['axial']['normal']['margin'],.32)
eq(output['axial']['return']['margin'],-.065)
# A deliberately conditional shared pivot control for the SIX cylinder.
rings=A([[axis+[3*np.cos(t),h,3*np.sin(t)] for t in np.linspace(0,2*np.pi,65)] for h in [-3,3]])
output['cylinderTrial']={}
for key,pose in output['poses'].items():
    P=pose['pivot']
    trial=P+(rings-F)@rx(90)
    eq(F+(trial-P)@rx(-90),rings)
    output['cylinderTrial'][key]=dict(coupling=None,axisEnds=P+(A([axis-3*Y,axis+3*Y])-F)@rx(90),
        envelope=bounds(rings-F+P,P))
print(output['cylinderTrial']['original'])
# Preserve source curve and historical passage independently.
route=data('docs/architecture/inspectioning/one-working-machine/operating-witness')['route']
path=route['nativeRoute'];i=path.index(route['floor'])
output['galleryPassage']=path[i:path.index(route['longhouse'],i)]
output['pieceId']=law['piece']['id']
for i,w in enumerate(civic['wedgings']):
    g=output['gallery'][i];assert w['id']==g['roomIdByIndexOnly']
    f=A(w['floor']);o=A(w['opening'])
    eq(o[:4],survey['doors'][i]['points']);eq(f[1:3],survey['floor'][i:i+2])
    eq((G+f[1]+f[2])/3+1.025*Y,g['roomTable'])
    g.update(civic=w,apexOffset=f[0]-G,floorAngles=[az(q-f[0]) for q in f[1:3]],
             fromApex=az(o[:4].mean(0)-f[0]))
def window(a,b,f):
    t=(f[0,2]-a[2])/(b[2]-a[2]);q=a+t*(b-a)
    m=np.minimum(q[:2]-f[:4,:2].min(0),f[:4,:2].max(0)-q[:2])
    return dict(t=t,q=q,margins=m,inside=bool(min(m)>=-1e-9))
for f,row in zip(output['bellows'],data('priv/grounding/twentieth/twentieth-c-relationings')['bellows']):
    eq(f['corners'],row['section'][:4]);eq(f['basis'],row['basis'])
    o=A(row['opening'])
    f.update(opening=o,throughW=window(S,W,o),nativeSight=window(*map(A,row['sight']),o))
    print(f['angle'],f['throughW']['margins'],f['nativeSight']['inside'])
print(output['gallery'][0]['apexOffset'])
for k,row in output['owners'].items():
    def room(q):return row['origin']+(A(q)-S)@row['basis']*row['scale']
    row['piece']={part:[room(line) for line in law['piece'][part]] for part in ['lower','upper']}
    row['wedgings']=[dict(id=w['id'],floor=room(w['floor']),opening=room(w['opening'])) for w in civic['wedgings']]
p.with_suffix('.json').write_text(json.dumps(output,indent=1,default=lambda q:q.tolist())+'\n')

ink='#16344a';red='#bf4027';green='#007765';blue='#255bbb';gold='#a56500';purple='#8b418d'
s=['<svg xmlns="http://www.w3.org/2000/svg" width="1500" height="1060" font-family="DejaVu Sans"><rect width="100%" height="100%" fill="#f3f2ec"/>']
def label(x,y,t,size=15,c=ink):
    s.append(f'<text x="{x}" y="{y}" fill="{c}" font-size="{size}">{t}</text>')
label(30,44,'XXV    /    ONE Table     •     Seat displacement, Gallery and curved Netting',28)
for i,(t,col) in enumerate(zip(['Original F','Seat trial H','S → W','Bellows','Standing SIX','Seat and axle'],[blue,red,gold,green,purple,ink])):
    label(32+240*i,79,'━━  '+t,17,col)
for row,owner in enumerate(['alpha','beta']):
    rec=output['owners'][owner];axes=rec['basis'];origin=rec['origin'];scale=rec['scale']
    y0=119+row*338
    label(30,y0,f"{owner.upper()} → {rec['receiver']['holding'].upper()}      /      {scale} m per unit      /      room slide to H  {np.round((H-F)@axes*scale,5)} m",18)
    for j,title in enumerate(['Plan     +X →   +Z ↑','Elevation     +X →   +Y ↑','Oblique     X − .55Z    /    Y + .35Z']):
        x0=30+485*j
        s.append(f'<rect x="{x0}" y="{y0+12}" width="470" height="286" fill="white"/>')
        label(x0+15,y0+39,title,16)
        def xy(q):
            x,y,z=(q-axis)@axes
            a,b=[(x,z+(1 if row==0 else -1.5)),(x,y),(x-.55*z,y+.35*z)][j]
            return x0+230+22*a,y0+163-22*b
        def draw(seq,c,w=2,dash='none'):
            pts=' '.join('%.3f,%.3f'%xy(q) for q in seq)
            s.append(f'<polyline fill="none" points="{pts}" stroke="{c}" stroke-width="{w}" stroke-dasharray="{dash}"/>')
        if j==0:
            for w in civic["wedgings"]:
                draw(w["floor"],"#c6cbd2",1);draw(w["opening"],ink,2)
        for part in ["lower","upper"]:
            for line in law["piece"][part]:draw(line,ink,1.3)
        for ring in rings:draw(ring,purple,1,'4 4')
        for i in range(0,64,16):draw(rings[:,i],purple,1,'3 4')
        for key in ['cb:seat','cb:seat-back','cb:square-axle']:
            l,h=A(world['stock'][key]['bounds'])
            for y in [l[1],h[1]]:
                draw([[x,y,z] for x,z in [(l[0],l[2]),(l[0],h[2]),(h[0],h[2]),(h[0],l[2]),(l[0],l[2])]],ink,1)
            draw([l,[l[0],h[1],l[2]]],ink)
        draw([F,H],ink,1,'4 3')
        for key,c in [('original',blue),('seatCenter',red)]:
            pose=output['poses'][key]
            for i,step in enumerate(pose['steps'][:3]):draw(step['outer'],c,1.7,'4 4' if i==1 else 'none')
            for i in (8,24):
                draw([pose['pivot']+(rims[0,i]-F)@rx(t) for t in range(91)],c,3)
        for f in output['bellows']:draw([*f['corners'],f['corners'][0]],green)
        draw([S,W],gold,3)
        draw([H,A(law['pivot']),S],ink,2)
        label(x0+12,y0+285,'0°   ·   45° dashed   ·   90°      /      civic floor in plan',14)
label(30,805,'Gallery door IDs   /   unitless',17)
for f in output['gallery']:
    a,b=f['triangle'][1:]
    pts=' '.join('%.2f,%.2f'%tuple([167,917]+41*q) for q in f['triangle'])
    s.append(f'<polygon points="{pts}" fill="white" stroke="{blue}"/>')
    label(*([162,922]+15*(a+b)),f['id'])
label(348,805,'Bellows plan   /   +X →   +Z ↑',17)
for f in output['bellows']:
    pts=' '.join('%.2f,%.2f'%tuple([475,988]+218*(q-A(bell['aperture']))[[0,2]]*[1,-1]) for q in f['corners'][:3:2])
    s.append(f'<polyline points="{pts}" stroke="{green}" stroke-width="4"/>')
    q=f['corners'][2];label(*([551,993]+218*(q-A(bell['aperture']))[[0,2]]*[1,-1]),str(f['angle'])+'°')
label(800,805,'Finite checks    /    native units',18)
for i,t in enumerate(['S → W reaches only the first Bellows section before W.',
    'The placed field corner takes 2.143105 + 5.628575 via W.',
    'H trial reaches Y = −0.500533 below the Ground plane.',
    'The Gallery inset has its own scale. The cylinder stays fixed.',
    'One source rim in two poses. Coupling and capture held.']):
    label(800,846+34*i,t,17)
label(30,1040,'Owner axes are local. The outlines compare poses and do not establish occupied passage.',15)
p.with_suffix('.svg').write_text('\n'.join(s+['</svg>'])+'\n')
