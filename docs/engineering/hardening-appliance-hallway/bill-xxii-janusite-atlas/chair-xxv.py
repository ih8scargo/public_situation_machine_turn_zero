"""Offline Atlas. Requires the held git object and the adjacent signed records."""
import json, subprocess
from pathlib import Path
from math import cos,sin,radians,dist,hypot,sqrt
from collections import Counter
p=Path(__file__)
held='3ec878c980960026b01c45b19451530493448bb3'
def source(name):
    return json.loads(subprocess.check_output(['git','show',held+':priv/grounding/'+name+'.json']))
def prior(name):return json.loads(p.with_name(name+'-xxv.json').read_text())
L=source('twentieth/lawful-relationings')
C=source('twentieth/twentieth-c-relationings')
step=source('twentieth/continuing-relationings')['pivot']['upper']
hips=source('eighteenth/civic-registration')['registration']['hips']
a=prior('annex')
m=a['monitor']
r=prior('seventh')['reliable']
def add(q,v,k=1):return [x+k*y for x,y in zip(q,v)]
def sub(q,v):return add(q,v,-1)
def dot(q,v):return sum(x*y for x,y in zip(q,v))
def B(q):return [q[0]+3,q[2]+5.02,.4-q[1]]
def A(q):return [q[0]-3,.4-q[2],q[1]-5.02]
def check(q,v):assert dist(q,v)<1e-9,(q,v)
def oag(v):
    x,y,z=v
    w=[x,sqrt(2)*z,y-z]
    check(v,[w[0],w[2]+w[1]/sqrt(2),w[1]/sqrt(2)])
    return w
X,Y,Z=[[1,0,0],[0,1,0],[0,0,1]]
S,P,E,K,T,U=L['seat'],L['pivot'],m['eye']['origin'],m['camera'],a['table']['table']['center'],m['hipRegistration']['cup']
J=[3,P[1],-1]
assert step==dict(axis=X,step=45)
points=dict(Seat=S,Pitton=P,Eye=E,Camera=K,Table=T,Cup=U,Zero=a['tenth']['A']['zero'],Seam=J,**hips)
def corners(c,x,y,w,h):
    return [add(add(c,x,i*w),y,j*h) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
W=[3,2.4,-1]
wall=corners(W,X,Y,2,2)
squares={s['id']:(s.get('sourceBoundary') or s['boundary'])[:4] for s in L['squares']}
for q,v in zip(squares['monitor-FOUR-projected-HERE'],wall):check(q,v)
faces=dict(projected=wall,reliable=r['monitor']['corners'])
for k in ['c-slate','c-pane-near','c-pane-far']:faces[k]=C['paths'][k][0][:4]
for z in [-1.01,-.99]:faces[str(z)]=corners([3,2.4,z],X,Y,1.2,.9)
historic=squares['constitutional:HERE']
for q,v in zip(historic,corners(C['here']['center'],*C['here']['basis'][:2],2,2)):check(q,v)
faces['historical']=historic
faces['two']=source('eighteenth/civic-registration')['cross']['paths'][0][:4]
table=source('eighteenth/responsive-registration')['table']
F=table['point']
points['finished']=F
def tilt(q,i):return add(F,sub(swing(add(J,sub(q,F)),i),J))
def at(f,u,v):return add(add(f[0],sub(f[1],f[0]),u),sub(f[3],f[0]),v)
def cast(f,o,d):
    x,y=sub(f[1],f[0]),sub(f[3],f[0])
    assert abs(dot(x,y))<1e-9
    n=[x[i-2]*y[i-1]-x[i-1]*y[i-2] for i in range(3)]
    if hypot(*d)<1e-12:return ['zero']
    if abs(dot(d,n))<1e-11:return ['parallel']
    t=dot(sub(f[0],o),n)/dot(d,n)
    q=add(o,d,t)
    uv=[dot(sub(q,f[0]),v)/dot(v,v) for v in (x,y)]
    check(at(f,*uv),q)
    return [('behind' if t<0 else 'origin') if t<=0 else
            'hit' if min(uv)>=-1e-10 and max(uv)<=1+1e-10 else 'outside',t,*uv]
def swing(q,i):
    x,y,z=sub(q,J);b=radians(i*step['step'])
    return add(J,[x,y*cos(b)-z*sin(b),z*cos(b)+y*sin(b)])
sweep={}
for q in sum(table["paths"],[]):check(tilt(tilt(q,2),-2),q)
for i in [-1,0,1]:
    for sign in [-1,1]:
        f=corners(add(J,Y,2*sign),X,Y,2,2)
        key=('upper' if sign>0 else 'lower')+str(i)
        faces[key]=[swing(q,i) for q in f]
        for q in f:check(q,swing(swing(q,i),-i))
        row={}
        for k,q in points.items():
            x,y,z=sub(swing(q,-i),J)
            near=swing(add(J,[min(2,max(-2,x)),sign*min(4,max(0,y*sign)),0]),i)
            row[k]=dict(normal=z,finite=dist(q,near),nearest=near,delta=oag(sub(near,q)))
        sweep[key]=dict(clearance=row,edge=oag(sub(swing(add(J,Y,4*sign),i),J)))
def readings(o,d):
    return {k:cast(f,o,d) for k,f in faces.items()}
cards={c['id']:readings(c['from'],sub(c['toward'],c['from'])) for c in L['cards']}
assert len(cards)==20
circuit=[0,3,2,1]
local={office+' '+level:[historic[j] for j in circuit] for office in ['FROM HERE','FOR OVER ACROSS'] for level in ['ON','UPON']}
out=dict(held=held,points=points,faces=faces,squares=squares,local=local,cards=cards,sweep=sweep,
         body={k:readings(m[k]['origin'],m[k]['direction']) for k in ['light','eye']},rooms={})
out['cup']={k:cast([add(q,Z,C['slate'][k]+1) for q in faces['reliable']],S,sub(U,S)) for k in ['monitorPlane','nearPlane','farPlane']}
assert all(h[0]=='behind' for h in out['cup'].values())
assert [cast(wall,E,d)[0] for d in [X,[0,0,-1],[3,0,1],[0,0,0]]]==['parallel','behind','outside','zero']
for k,f in squares.items():
    for j in range(4):
        check(A(B(f[j])),f[j])
        assert abs(dist(f[j],f[j-2])-4*sqrt(2))<1e-8
for actor in prior('remembering')['owners']:
    name=actor['owner']
    print(name)
    alpha=name.startswith('alpha')
    scale,b,O,H,d,w,h,offset=(.3048,0,[1,0,2],.45,.60,.54,.32,0) if alpha else (.5,90,[-2,0,1],.50,.85,.65,.38,.08)
    x,z=(X,Z) if alpha else ([0,0,-1],X)
    def place(q):return add(add(add(O,x,scale*(q[0]-3)),Y,scale*q[1]),z,scale*(q[2]+3))
    def recover(q):return add([3,0,-3],[dot(sub(q,O),v)/scale for v in (x,Y,z)])
    chair=add(add(O,Y,H),x,-.04)
    foot=add(chair,z,d)
    center=add(add(place(E),z,d),Y,.385*d)
    glass=corners(add(center,x,offset),x,Y,w/2,h/2)
    native=list(map(recover,glass))
    footHit=cast(glass,chair,z)
    assert footHit[0]=='outside'
    for q in [*points.values(),*native,*sum(faces.values(),[])]:
        check(A(B(recover(place(q)))),q)
    room=dict(scale=scale,yaw=b,origin=O,points={k:place(q) for k,q in points.items()},
              chair=chair,foot=foot,footHit=footHit,glass=glass,native=native,coverage={},examples={},turns=[])
    room['receiver']=[]
    for t in actor['turns']:
        f=t['plane']['corners']
        room['receiver'].append([t['index'],f,cast(f,E,sub(W,E)),cast(f,E,sub(at(f,.5,.5),E))])
        assert t['opening']==1
        for tick in t['ticks']:
            assert tick['station_arrival'] is None
            frame=tick['road_pose']
            basis=[frame[k] for k in ['side','up','tangent']]
            v=sub(W,frame['origin'])
            localW=[dot(v,u) for u in basis]
            check(v,[dot(localW,row) for row in zip(*basis)])
            room['turns'].append([t['index'],localW,oag(v)])
    for deg in [0,45,90]:
        angle=radians(deg)
        pivotEye=add(P,[-.175*sin(angle),.53,.175*cos(angle)])
        room['examples']['body'+str(deg)]=dict(origin=pivotEye,flight=readings(pivotEye,[-sin(angle),0,cos(angle)]))
    for label,o in [('eye',E),('eye90',pivotEye),('camera',K),('reverseProbe',[3,2.4,1])]:
        count=Counter()
        for i in range(33):
            for j in range(33):
                u,v=i/32,j/32
                q=at(wall,u,v);ray=sub(q,o)
                for face,origin,direction in [(wall,o,ray),(list(map(B,wall)),B(o),sub(B(q),B(o))),
                                               (list(map(place,wall)),place(o),sub(place(q),place(o)))]:
                    hit=cast(face,origin,direction)
                    assert hit[0]=='hit'
                    check(hit[1:],[1,u,v])
                for ref in [historic,faces['reliable'],faces['lower0'],faces['upper0']]:
                    target=at(ref,u,v)
                    h1=cast(ref,o,sub(target,o))
                    assert h1[0]=='hit'
                    check(h1[1:],[1,u,v])
                hit=cast(native,o,ray)
                count[hit[0]]+=1
                if len(hit)>1 and abs(hit[1])>1e-10:
                    check(q,add(o,sub(at(native,*hit[2:]),o),1/hit[1]))
                if i%16==j%16==0:
                    room['examples'][f'{label}/{i}/{j}']=dict(glass=hit,faces=readings(o,ray))
        room['coverage'][label]=count
    assert room['examples']['eye/16/16']['glass'][0]=='hit'
    assert room['examples']['eye/32/32']['glass'][0]=='outside'
    out['rooms'][name]=room
    print(footHit,room['coverage'],room['examples']['eye/32/32']['glass'],room['turns'][-1])
assert len(out['rooms'])==2
# Equal address and same directed line are different comparisons.
out['diagonals']={}
for k,f in squares.items():
    for j,l in [(0,2),(3,1),(2,0),(1,3)]:
        v=sub(f[l],f[j])
        check(add(f[j],v,.5),at(f,.5,.5))
        out['diagonals'][k+str(j)]=[j,l,oag(v),B(f[j]),B(f[l])]
for k in [-1,0,1]:
    q=add(J,Y,-1.1/cos(radians(45*k)))
    assert abs(swing(q,k)[1])<1e-9
    check(swing(q,k),[3,0,-1-1.1*k])
for row in out['rooms'].values():
    for f in [wall,historic,faces['lower0'],faces['upper0']]:
        for j in circuit:
            target=at(f,.5,.5)
            assert cast(f,f[j],sub(target,f[j]))[0]=='parallel'
            check(add(f[j],sub(target,f[j])),target)
    check(at(row['glass'],*row['footHit'][2:]),row['foot'])
    assert row['receiver'][-1][2][0]=='behind'
out['table']={'axis':X,'center':F,'rim':[[i,tilt(table['paths'][0][5],i)] for i in (0,1,2)]}
p.with_suffix('.json').write_text(json.dumps(out,indent=1)+'\n')
for k,t in sweep.items():print(k,*[round(t['clearance'][q]['finite'],5) for q in ['Pitton','Seat','Eye','Camera','Table']])
print(Counter(q['projected'][0] for q in cards.values()),out['cup'])

# Four coordinated views per room. Draw in native u after the inverse room map.
ink='#172f44';teal='#00776e';red='#c14c2b';gold='#a06a10';blue='#4560ab';grey='#81909c'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="1010" viewBox="0 0 1600 1010"><rect width="1600" height="1010" fill="#faf9f5"/>']
def label(x,y,s,size=15,color=ink):
    svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}" font-family="DejaVu Sans">{s}</text>')
label(30,44,'XXV    /    The ordinary Chair and the whole OVER ACROSS',30)
label(31,76,'One Snail House    •    two independent hypothetical rooms    /    native u after inverse registration    /    plan, section, face and oblique comparison',17)
for i,(name,room) in enumerate(sorted(out['rooms'].items())):
    y=103+i*405
    svg.append(f'<rect x="24" y="{y}" width="1552" height="42" rx="4" fill="{ink}"/>')
    label(42,y+28,['α    6 ft   /   yaw 0°     •     Glass 540 × 320 mm     •     foot +600 mm     •     Eye 135 of 1089 Glass hits',
                     'β    3 m   /   yaw +90°     •     Glass 650 × 380 mm     •     foot +850 mm     •     Eye 84 of 1089 Glass hits'][i],18,'white')
    glass=room['native']
    chair,foot=[[3+(q[2]*-1+1 if i else q[0]-1)/room['scale'],q[1]/room['scale'],-3+(q[0]+2 if i else q[2]-2)/room['scale']] for q in [room['chair'],room['foot']]]
    for j,title in enumerate(['01   Plan    +X →   +Z ↑','02   Elevation    +Z →   +Y ↑','03   Transverse    +X →   +Y ↑','04   Oblique    /    directed rays']):
        x=34+j*389
        label(x,y+71,title,17)
        def xy(q):
            b,c,d=sub(q,[3,0,-1])
            h,v=[(b,d+1),(d+.4,c-1.5),(b,c-2.4),(b-.65*d,c+.33*d-2.05)][j]
            scale=[42,31,51,34][j]
            return x+[154,172,180,161][j]+scale*h,y+211-scale*v
        def line(seq,color=ink,w=2,dash='',fill='none'):
            pts=' '.join('%.2f,%.2f'%xy(q) for q in seq)
            svg.append(f'<polyline points="{pts}" stroke="{color}" stroke-width="{w}" stroke-dasharray="{dash or "none"}" fill="{fill}" fill-opacity=".11"/>')
        def dotlabel(q,s,col=ink,dx=6,dy=-6):
            u,v=xy(q)
            svg.append(f'<circle cx="{u}" cy="{v}" r="4" fill="{col}"/>')
            if s:label(u+dx,v+dy,s,13,col)
        def loop(f,col,w=2,dash=''):line(f+[f[0]],col,w,dash,col)
        if j==0:
            for k in [0,2]:line([E,wall[k]],blue,1)
            line(wall[:2],teal,4)
            line(glass[:2],red,2)
            line([chair,foot],red,2,'5 3')
            line([add(chair,X,-.8),add(chair,X,.8)],red)
            line([add(F,X,-.7),add(F,X,.7)],gold,3)
            for q,s,col,dx,dy in [(chair,'Chair',red,-56,13),(foot,'foot',red,10,-16),(E,'Eye / Seat',ink,7,16),(U,'Cup',ink,-36,18),(T,'Table +X',gold,-28,24),(points['Zero'],'ZERO',ink,8,-3)]:dotlabel(q,s,col,dx,dy)
        if j==1:
            line([[3,0,-5],[3,0,3]],grey)
            for k,col in [(-1,gold),(1,blue),(0,teal)]:
                line([swing(add(J,Y,-4),k),swing(add(J,Y,4),k)],col,2)
            line([E,W],blue,1)
            line([chair,foot],red,2,'3 2')
            line([glass[0],glass[3]],red,4)
            line([add(chair,Y,-.6),add(chair,Y,.7)],red)
            for q,s,col,dx,dy in [(E,'Eye',ink,7,-12),(U,'Cup',ink,-51,-16),(S,'Seat',ink,-40,9),(P,'P',ink,7,21),(F,'Table',gold,-36,-10),(J,'seam',teal,26,0),(foot,'F',red,-15,12)]:dotlabel(q,s,col,dx,dy)
        if j==2:
            loop(wall,teal,3)
            loop(faces['-1.01'],grey)
            loop(glass,red)
            line([wall[0],wall[2]],blue,1)
            line([wall[3],wall[1]],blue,1)
            line([add(J,X,-2),add(J,X,2)],gold,2,'4 4')
            for k,q in enumerate(wall):dotlabel(q,['LL','LR','UR','UL'][k],teal,[-24,8,8,-24][k],4)
            dotlabel(W,'W')
            dotlabel(foot,'F',red,6,13)
        if j==3:
            loop(wall,teal)
            loop(historic,grey,1,'4 3')
            loop(glass,red)
            for k in [0,.5,1]:
                for l in [0,.5,1]:line([E,at(wall,k,l)],blue,1)
            line([K,W],gold,2)
            line([[3,2.4,1],W],red,2,'4 4')
            dotlabel(K,'Camera',gold,5,13)
            dotlabel(E,'Eye',ink,12,19)
            dotlabel(W,'W')
            dotlabel([3,2.4,1],'probe',red,-64,-6)
        label(x,y+375,['Chair plane trace   /   normal to Glass','−45°   /   0°   /   +45°    •    floor Y = 0','Stock grey   /   sacral seam dashed','Historical HERE outline dashed'][j],14)
for j,(col,s) in enumerate([(teal,'Projected FOUR / rest'),(red,'Trial Glass / foot F'),(blue,'Eye rays / +45°'),(gold,'Table / −45°')]):
    label(34+389*j,940,s,17,col)
label(34,982,'W  (3, 2.4, −1)     •     P  (3, 1.1, −3.175)     •     PRETEND comparisons only     /     no mounted hinge, passage or bodily contact',17)
p.with_suffix('.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
