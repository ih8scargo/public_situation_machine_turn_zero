"""CR-120 Second Witness. Run from any directory inside the Bill checkout."""
import json,subprocess,math,re
from pathlib import Path
import numpy as np
p=Path(__file__).resolve()
root=Path(subprocess.check_output(['git','rev-parse','--show-toplevel'],text=True).strip())
atlas=str(p.parent.relative_to(root))+'/'
old='dd101f589b49c590f41dc4294698721289bfe82f'
new='cdda751431afcd7702fb767620fe5560ff08b957'
native='161fc1ba5b164e5d2e5464a97fbd65eea2c830d5'
def raw(path,rev=native):return subprocess.check_output(['git','show',rev+':'+path],cwd=root,text=True)
def get(path,rev=native):return json.loads(raw(path+'.json',rev))
def prior(key):return get(atlas+key+'-xxv',old)
A=np.array;N=np.linalg.norm
def eq(a,b):np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
def unit(d):return d/N(d)
X,Y,Z=np.eye(3)
xxvi=get(atlas+'ground-xxvi',new)
fold=prior('fold');sweep=prior('tunnel');seated=prior('seated')
gd='priv/grounding/'
world=get('docs/architecture/inspectioning/machine-atlas/source-world')
law=get(gd+'twentieth/lawful-relationings')
ct=get(gd+'twentieth/twentieth-c-relationings')
civic=get(gd+'eighteenth/civic-registration')
survey=get(gd+'eighteenth/responsive-registration')
out=dict(inherited=old,first=new,native=native,ground={},owners={},appointments={},wedges=[],perimeter={},mount=None)
pts={k:A(v) for k,v in xxvi['points'].items()}
S,W,C,P,G,O,F,Q=[pts[k] for k in 'SWCPGOFQ']
eq(S,seated['SW']['start']);eq(W,civic['cross']['point']);eq(P,law['pivot']);eq(O,law['seat'])
eq(C,W-2*Y);eq(Q,law['squares'][-1]['boundary'][2]);eq(Q,fold['straight']['points'][1])
eq(G,world['fixed']['post'][0]);eq(F,P*[1,0,1])
R=A(law['chart']['basis'])
def B(q):return A(law['chart']['table'])+(q-A(law['chart']['native']))@R
def back(q):return A(law['chart']['native'])+(q-A(law['chart']['table']))@R.T
eq(np.linalg.det(R),1)
# Keep every boundary in its own scope, including signed distance to the nearest edge.
def xz(q):return A(q)[...,[0,2]]
bounds=dict(closure=xz(xxvi['floor']),worldSix=xz(world['six']),worldEight=xz(world['eight']),
            groundedHere=xz(law['squares'][0]['boundary']))
def margin(q,f):
    v=xz(q)
    return min(np.min(v-f.min(0)),np.min(f.max(0)-v))
out['floorBounds']=bounds
pieces=A(json.loads(raw('lib/public_situation_machine_turn_zero/architecture/at_rest_axle_section.ex').split('@floor ')[1].split('def read')[0].strip()))
# Fixed Y slice at the mid-depth of the floor coupon.
for a,b,end in [('W','P','X'),('C','P','Y'),('P','C','Y'),('P','F','F')]:
    start=pts[a];delta=pts[b]-start;t=-start[1]/delta[1];q=start+t*delta
    eq(q,pts[end]);eq(back(B(q)),q)
    mid=start+(.14-start[1])/delta[1]*delta
    out['ground'][a+b]=dict(t=t,forward=bool(t>0),point=q,range=N(q-start),chartB=B(q),
        margins={key:margin(q,f) for key,f in bounds.items()},slice=mid,
        pieces=[i for i,(l,h) in enumerate(pieces) if np.all(l<=mid) and np.all(mid<=h)])
eq(out['ground']['WP']['margins']['closure'],-1/65)
eq(out['ground']['WP']['margins']['worldSix'],.5-1/65)
assert out['ground']['PF']['pieces']==[2]
axle=A(world['stock']['cb:square-axle']['bounds'])
eq([G[2]-pieces[2,1,2],pieces[2,1,2]-F[2],axle[0,2]-F[2]],[.10,.075,.115])
# Source triangles vs their filed trial axis.
parts=get('docs/architecture/geometry/diagrams/co-building-v7-witness')['parts']
wa,wb=[next(x for x in parts if x['id']=='cb:wedge-'+k) for k in 'AB']
ta,tb=A(wa['points']),A(wb['points']);eq(ta[:2],tb[:2]);eq(ta,[pts['Z'],G,O])
axis=A(wb['pivot']['origin']);eq(wb['pivot']['axis'],-Z)
# +90 around +Z takes the first material plane to the second on the common edge.
rot=A([Y,-X,Z])
eq(G+(ta-G)@rot,tb)
shift=axis+(ta-axis)@rot-tb
out['xt']=dict(first=ta,second=tb,trialOrigin=axis,trialDistance=N(np.cross(axis-G,Z)),
    quarterComparisonResidual=shift,cornerGap=N(shift[0]),hinge=None)
eq(shift,np.tile(shift[0],(3,1)))
def leg(a,b):
    d=b-a;l=N(d);u=unit(d);tip=a+6*u
    eq(a+u*l,b);eq(b-u*l,a);eq(B(b)-B(a),d@R)
    return dict(start=a,target=b,direction=u,length=l,address=l/6,tip=tip,remaining=6-l,back=-d)
fifth=A(fold['fifthProjection']['points'][-1]);table=A(fold['fifthProjection']['points'][0])
cup=A(civic['soundingCup']['anchor']);eq(cup,law['piece']['fittings']['cup'][0][0])
eq(civic['cup']['point'],P)
pts.update(fifth=fifth,table=table,cup=cup,example=W+.5*X+.5*Y)
for a,b in [('S','W'),('S','C'),('S','Q'),('W','Q'),('S','fifth'),('W','fifth'),('W','X'),('P','Y'),('S','example')]:
    out['appointments'][a+'-'+b]=leg(pts[a],pts[b])
eq(N(Q-fifth),.546442094)
eq(out['appointments']['S-Q']['tip'],fold['tip'])
eq(out['appointments']['S-W']['length']+out['appointments']['W-Q']['length'],fold['viaW']['total'])
# A finite projection address. Orthogonal chart edges need no fitted camera.
def hit(a,b,f):
    x,y,_,z=A(f[:4]);u,v=y-x,z-x;n=np.cross(u,v)
    eq(u@v,0);t=(x-a)@n/((b-a)@n);q=a+t*(b-a)
    uv=A([(q-x)@d/(d@d) for d in (u,v)])
    eq(x+uv[0]*u+uv[1]*v,q)
    return dict(t=t,uv=uv,point=q,strict=bool(np.all((1e-9<uv)&(uv<1-1e-9))),inside=bool(np.all((0<=uv)&(uv<=1))))
faces={'two':civic['cross']['paths'][0],'four':law['squares'][2]['boundary'],
       'source':law['squares'][3]['sourceBoundary'],'placed':law['squares'][3]['boundary']}
for name,f in faces.items():
    test=hit(S,W,f);other=hit(B(S),B(W),B(A(f)));eq(test['uv'],other['uv'])
    out['perimeter'][name]=dict(ray=test,example=hit(S,pts['example'],f),Q=hit(S,Q,f))
eq(out['perimeter']['two']['example']['uv'],[.75,.75]);eq(out['perimeter']['four']['example']['uv'],[.625,.625])
eq(out['perimeter']['placed']['Q']['uv'],[1,1])
for key in ['source','placed']:
    r=xxvi['owners']['alpha']['squares']['field-side']['source' if key=='source' else 'out']
    eq(out['perimeter'][key]['ray']['t'],r['k'])
out['cup']=hit(O,cup,faces['four'])
for w in civic['wedgings']:
    f=A(w['opening'][:4]);q=(f[0]+f[2])/2;dx,dy,dz=q-W
    read=hit(W,q,f);eq(read['uv'],[.5,.5])
    out['wedges'].append(dict(id=w['id'],azimuth=math.degrees(math.atan2(dx,-dz)),center=q,
        fromW=leg(W,q),cupBearing=unit(q-cup),reverse=unit(cup-q),selected=False))
# Measure the developed path and signed turns of the recorded dots.
def chain(q,axis):
    d=np.diff(q,axis=0);l=N(d,axis=1);assert l.min()>0
    arc=l.sum();chord=N(q[-1]-q[0])
    turns=[math.degrees(math.atan2(np.cross(a,b)@axis,a@b)) for a,b in zip(d,d[1:])]
    eq(q[-1]+np.cumsum(-d[::-1],axis=0),q[-2::-1])
    return dict(points=q,intervals=l,length=arc,chord=chord,excess=arc-chord,turns=turns,totalTurn=sum(turns))
seam=ct['seam'];dots=[W]
for f in seam['halfSections']:
    q=A(f['path']);eq(q[0],dots[-1]);eq(chain(q,X)['length'],.5);dots.extend(q[1:])
dots=A(dots);out['seam']=chain(dots,X);out['seam']['remaining']=seam['totalSampleLength']-out['seam']['length']
eq(chain(dots[::-1],X)['totalTurn'],-out['seam']['totalTurn'])
bell=A([q['reference'] for q in ct['bellows']]);out['bellows']=chain(bell,Y)
out['bellows']['comparisonArc']=.9*math.radians(36)
tube=A(civic['card']['paths'][0]);out['tubeSamples']=len(tube)
rim=A(survey['table']['paths'][0]);pivot=A(survey['table']['point'])
poses=[]
for c,k in [(pivot,0),(pivot,45),(pivot,90),(O,90),(O,45),(O,0)]:
    t=math.radians(k);r=A([X,[0,math.cos(t),math.sin(t)],[0,-math.sin(t),math.cos(t)]])
    q=c+(rim[24]-pivot)@r;eq(pivot+(q-c)@r.T,rim[24]);poses.append(q)
out['rim24']=A(poses)
eq(poses[3],[3,2.5,-3]);eq(poses[2],[6,4.52,-2]);eq(poses[0],[6,3.02,-3.5])
for owner,row in seated['owners'].items():
    first=xxvi['owners'][owner];scale=row['scale'];basis=A(row['basis']);origin=A(row['seat'])
    assert first['receiver']==row['receiver']['holding']!=owner==row['source']['holding']
    eq(first['basis'],basis);eq(first['scale'],scale)
    def place(q):return origin+(q-S)@basis*scale
    for k,q in first['local'].items():eq(place(pts[k]),q)
    for q in (dots,bell,tube,ta,tb,A(poses),A(list(pts.values()))):
        eq(S+(place(q)-origin)@basis.T/scale,q)
    for face in faces.values():eq(hit(place(S),place(W),place(A(face)))['uv'],hit(S,W,face)['uv'])
    for a,b in first['edges']:eq(A(b)-a,6*scale*Y)
    out['owners'][owner]=dict(phase=row['source'],receiver=row['receiver'],scale=scale,basis=basis,
        example=place(pts['example']),dots=place(dots),rimReturn=place(A(poses)[::-1]),gap=scale/65)
for k in ('seam','bellows'):
    print(k,len(out[k]['points']),*[round(out[k][x],9) for x in ('length','chord','excess','totalTurn')])
print('wedge azimuth and range',[(round(i['azimuth'],3),round(i['fromW']['length'],4)) for i in out['wedges']])
print('ranges',[(k,round(v['length'],7)) for k,v in out['appointments'].items()])
for k,v in out['ground'].items():print(k,v['margins'])
print('window',out['perimeter']['four']['Q'],'cup',out['cup'])
# Reliable FOUR winds down from the shared edge, opposite projected FOUR.
reliable=C+A([[-2,-2],[2,-2],[2,2],[-2,2]])@A([X,-Y])
out['cupReliable']=hit(O,cup,reliable)
eq(out['cupReliable']['t'],out['cup']['t']);assert out['cupReliable']['inside'] and out['cup']['t']<0
for item,door in zip(out['wedges'],survey['doors']):
    assert item['id']==door['id']
    u=A(door['bearing']);eq(N(u),1)
    eq(door['first'],S+1.5*u);eq(door['threshold'],S+3*u)
    q=item['center'];eq(q,G+4.6*u+1.025*Y)
    eq(hit(S,q,A(door['points']))['uv'],[.5,.5])
    item.update(first=door['first'],threshold=door['threshold'],eyeLevel=S+4.6*u,fromSeat=leg(S,q),
                seatHit=hit(S,S+4.6*u,A(door['points'])),fromSeatBearing=u)
assert [i['id'] for i in out['wedges'] if i['fromW']['remaining']<0]==['ROOMING/05','ROOMING/06','ROOMING/07']
# Reconstruct each signed quarter from its dots and validate all 32 intervals.
def quarter(q):
    trial=chain(q,X);a,b,c=q[[0,16,32],1:]
    center=np.linalg.solve(2*A([b-a,c-a]),[b@b-a@a,c@c-a@a])
    center=A([q[0,0],*center]);radial=q-center
    radius=N(radial[0]);eq(N(radial,axis=1),radius)
    sign=np.sign(trial['totalTurn'])
    eq(trial['turns'],sign*90/32);eq(trial['intervals'],2*radius*math.sin(math.pi/128))
    trial.update(radius=radius,center=center,developed=radius*math.pi/2,
                 tangent0=sign*unit(np.cross(X,radial[0])),tangent1=sign*unit(np.cross(X,radial[-1])))
    return trial
medium,tiny=[A(q) for q in ct['paths']['c-seam-quarter'][:2]]
eq(medium[0],W);eq(medium[-1],P);eq(tiny[0],W);eq(tiny[-1],A(fold['native']['next'][:4]).mean(0))
m,t=quarter(medium),quarter(tiny[::-1])
eq(m['length'],seam['totalSampleLength'])
def turn(a,b):return math.degrees(math.atan2(np.cross(a,b)@X,a@b))
out['bends']=dict(incoming=t,outgoing=m,tangentChange=turn(t['tangent1'],m['tangent0']),
             secantChange=turn(W-tiny[1],medium[1]-W))
for key,row in out['owners'].items():
    basis=row['basis'];scale=row['scale'];origin=A(xxvi['owners'][key]['local']['S'])
    def room(q):return origin+(q-S)@basis*scale
    q=np.vstack([tiny[:0:-1],medium])
    row['curves']=room(q)
    eq(S+(row['curves']-origin)@basis.T/scale,q)
    eq(chain(row['curves'],X@basis)['totalTurn'],chain(q,X)['totalTurn'])
    row['openings']=[room(i['center']) for i in out['wedges']]
    row['return']=row['curves'][::-1]
    eq(row['return'][-1],room(tiny[-1]))
    eq(row['return'][0],room(P))
for bend in [t,m]:print('bend',*[bend[k] for k in ('radius','chord','length','developed','totalTurn')])
print(out['bends']['tangentChange'],out['bends']['secantChange'],out['cupReliable'])
# A source address is neither normalized UV nor the center of a Gallery opening.
out['particulars']=[]
span=ct['address']['addressHalf']
for pocket in ct['pockets']:
    q=A(pocket['center']);basis=A(pocket['basis']);half=A(pocket['halfSpans'])
    eq(q,S+pocket['distance']*A(pocket['signedRay']))
    eq(basis@basis.T,np.eye(3))
    for u,v in [(0,0),(.25,-.25),(.5,.5)]:
        address=A([u,v]);uv=address*half/span
        target=q+uv@basis[:2]
        eq(((target-q)@basis[:2].T)*span/half,address)
        eq(back(B(target)),target)
        here=A(ct['here']['center'])+address@A(ct['here']['basis'][:2])
        loc=dict(key=pocket['key'],sample=pocket['sourceSample'],road=pocket['road'],turn=pocket['turn'],
                 address=address,source=W+u*X+v*Y,here=here,offset=uv,point=target,chartB=B(target),
                 eye=leg(S,target),eyeToReliable=hit(S,target,reliable),eyeToPocket=hit(S,target,pocket['footprint']),
                 margin=half-abs(uv),room={})
        for key,row in out['owners'].items():
            origin=A(xxvi['owners'][key]['local']['S'])
            local=origin+(target-S)@row['basis']*row['scale']
            eq(S+(local-origin)@row['basis'].T/row['scale'],target)
            loc['room'][key]=local
        out['particulars'].append(loc)
        if u==.25: print('address',pocket['ordinal'],target,loc['chartB'],loc['here'],loc['eyeToPocket'],loc['eyeToReliable'])
eq(ct['pockets'][0]['center'],survey['doors'][0]['first'])
out['secondOffset']=N(A(ct['pockets'][1]['center'])-A(survey['doors'][0]['threshold']))
eq(out['secondOffset'],.228035085)
# Bound each whole footprint in the elected neutral plane without sampling angles.
light=A(law['piece']['fittings']['main-projection'][0][0])
out['edgeTests']=[]
for pocket in ct['pockets']:
    dx,dy,dz=pocket['signedRay'];L=pocket['distance']
    uEdge=L*(dx-dz)/(.30*(dx+dz))
    eq(uEdge,L/3)
    footprint=A(pocket['footprint'])
    assert all(q[2]>S[2] for q in footprint)
    cuts=[hit(S,q,reliable) for q in footprint]
    assert min(f['point'][0] for f in cuts)>=5-1e-9
    out['edgeTests'].append(dict(key=pocket['key'],uEdge=uEdge,cuts=cuts))
    for loc in out['particulars']:
        if loc['key']==pocket['key']:
            loc['lightToReliable']=hit(light,loc['point'],reliable)
            eq(loc['lightToReliable']['t'],0)
            assert not loc['lightToReliable']['strict']
            assert not loc['eyeToReliable']['strict']
            eq(loc['eyeToPocket']['strict'],loc['address'][0]<.5)
out['twiceSecond']=2*ct['pockets'][1]['distance']
out['difference']=N(Q-S)-out['twiceSecond']
eq(out['secondOffset'],math.hypot(.18,.14))
assert out['difference']>1e-9
print('edge and length distinction',[(a['uEdge'],min(x['point'][0] for x in a['cuts'])) for a in out['edgeTests']],out['difference'])
p.with_suffix('.json').write_text(json.dumps(out,indent=1,default=lambda q:q.tolist())+'\n')
# One reading plate. Labels are tied to the tested values above.
ink='#172f44';muted='#475f6c';red='#b43d26';green='#00695f';blue='#204fb3';gold='#976014';grey='#9aabb1';purple='#754093'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1520" height="1450" font-family="DejaVu Sans"><title>One machine, two pointing origins and three floor comparisons</title><rect width="100%" height="100%" fill="#f1f2ed"/>']
def label(x,y,s,size=17,c=ink,w=400):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{w}" fill="{c}">{s}</text>')
def line(q,c=ink,w=2,dash='none'):
    coords=' '.join('%.2f,%.2f'%tuple(v) for v in q)
    svg.append(f'<polyline points="{coords}" stroke="{c}" stroke-width="{w}" fill="none" stroke-dasharray="{dash}"/>')
def mark(q,s='',c=ink,dx=7,dy=-7,r=4):
    x,y=q;svg.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>')
    if s:label(x+dx,y+dy,s,16,c,600)
def box(x,y,w,h,title):
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="white"/>')
    label(x+20,y+36,title,21,ink,700)
def draw(mapper,seq,*args):line([mapper(A(q)) for q in seq],*args)
label(32,43,'BILL GREEN   /   XXV   +   XXVI                                         SECOND WITNESS     •     CR-120',18,muted,600)
label(30,96,'The same dot from another bearing',40,ink,700)
label(32,132,'Native EX-TENTS    /    Dashed lines are comparisons. No mounted transfer is assumed.',19)
box(28,160,726,605,'01    Gallery plan     /     +X right, +Z up')
def plan(q):return A([360+44*(q[0]-3),453-44*(q[2]+3)])
for name,c in [('worldEight',grey),('worldSix',gold),('closure',blue)]:
    lo,hi=bounds[name].min(0),bounds[name].max(0)
    draw(plan,[[x,0,z] for x,z in [lo,[hi[0],lo[1]],hi,[lo[0],hi[1]],lo]],c,1.7,'7 4')
for i,w in enumerate(out['wedges']):
    f=A(civic['wedgings'][i]['opening']);q=w['center']
    col=red if w['fromW']['length']>6 else green
    draw(plan,[S,q],grey,1.3);draw(plan,[W,q],col,1.6,'4 4')
    for k in ['first','threshold']:mark(plan(w[k]),c=ink,r=2.6)
    draw(plan,f[:2],col,6);mark(plan(q),w['id'][-2:],col,8,-8)
mark(plan(S),'S / G',ink,6,19);mark(plan(W),'W / C',blue,8,-9)
mark(plan(pts['X']),'X',red,8,19)
label(55,700,'Blue   Closure SIX       Ochre   World SIX       Grey   EIGHT',16,muted)
label(55,734,'All eight centers fit from S. 05, 06 and 07 exceed SIX from W.',17,red)
box(766,160,726,605,'02    Long Leg     /     X = 3, +Z right, +Y up')
def side(q):return A([862+78*(q[2]+5.5),509-78*q[1]])
for y in [0,1,2,3]:
    draw(side,[[3,y,-5.5],[3,y,1]],'#dde3e4',1);label(829,side(A([3,y,0]))[1]+6,y,15,muted)
for i in range(-5,2):label(side(A([3,0,i]))[0]-8,542,i,15,muted)
draw(side,[W,pts['X']],red,2.5);draw(side,[P,pts['Y']],green,2.5)
draw(side,[P,F],purple,2,'4 3');draw(side,[G,S],ink,2);draw(side,[S,W],gold,2)
draw(side,[W,C],blue,1.5,'5 4');draw(side,[pieces[2,0],pieces[2,1]],ink,5)
for k,dx,dy,c in [('X',-15,-10,red),('Y',8,-10,green),('W',9,0,red),('C',7,-8,green),('S',-17,-9,ink),('P',-27,0,purple),('F',-20,-8,purple),('G',8,-8,ink)]:
    mark(side(pts[k]),k,c,dx,dy)
for j,(name,z1,z2,c) in enumerate([('Closure SIX',-5,1,blue),('World SIX',-5.5,.5,gold),('Grounded FOUR',-5,-1,muted)]):
    y=576+32*j;a,b=[side(A([3,0,z]))[0] for z in (z1,z2)]
    line([(a,y),(b,y)],c,4);label(1085,y-7,name,15,c)
    for k in ['X','Y']:
        x=side(pts[k])[0];mark((x,y),c=green if a<=x<=b else red,r=5)
label(790,699,'X is 1/65 outside Closure SIX and 63/130 inside World SIX.',16,red)
label(790,735,'P → F meets the rear floor piece. The Post starts at G.',17)
box(28,782,726,621,'03    Return through W     /     signed YZ section')
def curve(q):return A([177+187*(q[2]+3.175),1223-187*(q[1]-1.1)])
for path,col in ((tiny[::-1],blue),(medium,green)):
    draw(curve,path,col,2)
    for q in path:mark(curve(q),c=col,r=2.8)
for i,f in enumerate(seam['halfSections']):
    q=A(f['path'][-1]);mark(curve(q),f'{(i+1)/2:.1f}',gold,8,20,5)
for k,q,c in [('NEXT',tiny[-1],blue),('W',W,ink),('P',P,ink)]:mark(curve(q),k,c,10,-7,5)
for unit0,col in [(t['tangent1'],blue),(m['tangent0'],green)]:draw(curve,[W-.43*unit0,W+.43*unit0],col,1.6,'5 3')
label(55,850,'33 source dots per quarter. Gold marks every complete HALF.',16,muted)
label(55,1290,'Incoming tangent → outgoing tangent    −16.830566°',18,ink,600)
label(55,1325,'Nearest dot chords give −14.018066°. Preserve the turn at W.',16)
label(55,1360,'2.500000 in five intervals    +    .314167 sampled remainder',16,green)
box(766,782,726,621,'04    Pointing from S     /     screen plane Z = −1')
def screen(q):return A([870+88*(q[0]-1),1262-88*(q[1]-.4)])
for key,col in [('four',blue),('two',green)]:draw(screen,faces[key],col,2.5)
draw(screen,[W,pts['example']],gold,2)
draw(screen,[W,out['perimeter']['four']['Q']['point']],red,1.7,'4 5')
mark(screen(W),'W',blue,-25,18);mark(screen(C),'C',ink,6,21)
mark(screen(pts['example']),'D',gold,8,-8)
mark(screen(out['perimeter']['four']['Q']['point']),'S → Q',red,-56,-11)
label(880,939,'FOUR',17,blue);label(969,1028,'TWO',17,green)
label(795,1320,'D = (3.5, 2.9, −1)     •     TWO (.75, .75)     •     FOUR (.625, .625)',16)
label(795,1358,'S → Q misses FOUR here. Its placed field address is (1, 1).',16,red)
label(32,1432,'Read the origin, surface, chart and phase together. Inverse projection returns an address. Material receipt needs its own witness.',16,muted)
p.with_suffix('.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
