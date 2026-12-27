"""CR-291 Station 26. Run with Python 3 and NumPy. Input is the sealed native extraction."""
from pathlib import Path
import csv,sys,json,math
import numpy as np
src=Path(__file__).resolve().parent
out=Path(sys.argv[1]);out.mkdir(exist_ok=True,parents=True)
D=json.loads((src/'witness.json').read_text())
n=lambda x: np.asarray(x,dtype=float)
norm=np.linalg.norm
unit=lambda x:n(x)/norm(x)
eps=1e-9
R=n([[1,0,0],[0,0,1],[0,-1,0]])
B=lambda x:n(x)@R.T+[3,5.02,.4]
A=lambda x:(n(x)-[3,5.02,.4])@R
identity=lambda x:n(x)
def pack(d):return json.dumps(d,ensure_ascii=False,default=lambda a:a.tolist(),separators=(',',':'),allow_nan=False)
def check(x,y):
    err=np.max(abs(n(x)-n(y)))
    assert err<eps,(x,y,err)
def csvout(name,rows):
    with (out/name).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def fmt(x):return ' '.join(format(p,'.12g') for p in x)
def clip(o,v,L,box):
    lo,hi=n(box); enter=0;leave=L; plane=[]
    for k,a,b,x,d in zip('XYZ',lo,hi,o,v):
        if abs(d)<1e-13:
            if x<a-eps or x>b+eps:return
            if min(abs(x-a),abs(x-b))<eps:plane.append(k)
        else:
            c,e=sorted([(a-x)/d,(b-x)/d])
            enter=max(enter,c);leave=min(leave,e)
    if leave<enter-eps:return
    def names(p):
        return '/'.join(k+sign for k,x,a,b in zip('XYZ',p,lo,hi) for sign,q in [('-',a),('+',b)] if abs(x-q)<eps) or 'interior'
    return dict(t=[enter,leave],sides=[names(o+v*t) for t in [enter,leave]],kind='touch' if abs(leave-enter)<eps else 'graze' if plane else 'inside start' if enter==0 else 'cross')
def incidence(o,d,f):
    a,b,c,h=n(f);check(b+h-a,c)
    t,u,v=np.linalg.solve(n([d,a-b,a-h]).T,a-o)
    return t,u,v,d@unit(np.cross(b-a,h-a))
H=n(D['eye']);foot=n(D['here'][1]);C=n(D['camera'])
bounds={k[3:]:v for k,v in D['stock'].items() if k in ('cb:seat-back','cb:monitor','cb:glass','cb:seat','cb:square-axle')}
lo,hi=n(bounds['seat-back']);f=n(D['back']['corners']);normal=n(D['back']['normal'])
check(f[0],lo);check(unit(np.cross(f[1]-f[0],f[3]-f[0])),-normal)
G=D['gallery']; dirs=[]; ledger=[]; pocket=[]; counts=[]
for i,g in enumerate(G,1):
    q=n(g['q']);d=unit(q-H);dirs.append(d);check(d,g['d'])
    for j,pk in enumerate(g['pockets'],1):
        target=n(pk['center']);four=n(pk['footprint']);check(four.mean(0),target)
        depth=norm(target-H);check(H+d*depth,target);check(norm(q-H)-depth,pk['shell_margin'])
        for role,o,p in [('Eye',H,target),('UP .10',H+[0,.10,0],target+[0,.10,0]),('UP .13',H+[0,.13,0],target+[0,.13,0]),('Return .13',H+[0,.13,0],target),('Return .20',H+[0,.20,0],target),('Rim',H+[0,.13,0],target+[0,.09975,0]),('Edge',H+[0,.13,0],target+[0,.1,0]),('Light',n(D['light']),target),('TABLE',C,target)]:
            L=norm(p-o);v=unit(p-o);t,u,w,side=incidence(o,v,four);check(t,L)
            events={}
            for chart,sign in [('A',identity),('B',B)]:
                e,r=sign(o),sign(p);dv=unit(r-e)
                check(incidence(e,dv,sign(four)),[t,u,w,side])
                hits=[]
                for k,box in bounds.items():
                    b=np.sort(sign(box),axis=0);hit=clip(e,dv,L,b)
                    if hit is None:continue
                    reverse=clip(r,-dv,L,b);check(hit['t'],L-n(reverse['t'][::-1]))
                    x,y=hit['t'];first=e+x*dv;last=e+y*dv
                    check(last,r-(L-y)*dv);check(first,r-(L-x)*dv);check(r-L*dv,e)
                    if chart=='B':
                        z=events[k];check(A(first),z['first']);check(A(last),z['last'])
                    hits.append(dict(stock=k,**hit,first=first,last=last,back=[L-y,L-x]))
                hits.sort(key=lambda x:x['t'][0])
                if chart=='A':events={z['stock']:z for z in hits}
                else:assert set(events)==set(z['stock'] for z in hits)
                tied=[z['stock'] for z in hits if abs(z['t'][0]-hits[0]['t'][0])<eps]
                for z in hits or [None]:
                    ledger.append(dict(door=i,pocket=j,observer=role,chart=chart,O=fmt(e),aim=fmt(r),direction=fmt(dv),length=L,faceU=u,faceV=w,orderedDot=side,first='/'.join(tied),thing=z['stock'] if z else '',event=z['kind'] if z else 'none listed',faces=' → '.join(z['sides']) if z else '',near=z['t'][0] if z else '',far=z['t'][1] if z else '',entry=fmt(z['first']) if z else '',exit=fmt(z['last']) if z else '',reverse=fmt(z['back']) if z else ''))
            def verify_cap(cap):
                assert bool(cap)==('seat-back' in events)
                if not cap:return
                x=events['seat-back']
                check(cap['interval'],x['t'])
                for ch,trans in [('A',identity),('B',B)]:
                    q=cap['charts'][ch]
                    check(q['origin'],trans(o));check(q['target'],trans(p))
                    for k0 in (0,1):
                        s=q['forward'][k0];back=q['reverse'][1-k0]
                        check(s['point'],trans(x[['first','last'][k0]]));check(back['point'],s['point'])
                        check(s['distance']+back['distance'],L)
                        check(s['faces'][0]['side'],-back['faces'][0]['side'])
            if role in ('Eye','Light','TABLE'):
                verify_cap(pk[{'Eye':'eye_cap','Light':'light_cap','TABLE':'camera_cap'}[role]])
            if role in ('Eye','UP .10','UP .13','Return .13','Return .20','Rim','Edge'):
                assert ('seat-back' in events)==(i in (5,6) and role not in ('UP .13','Return .20','Rim','Edge'))
                probe=g['probes'][(j-1)*7+['Eye','UP .10','UP .13','Return .13','Return .20','Rim','Edge'].index(role)]
                verify_cap(probe['cap'])
                check(probe['render']['endpoint'],p)
                if role=='Return .13' and i in (5,6):
                    tangency=.12/(1-pocket[-1]['eye']['seat-back']['t'][1]/depth)
                    point=H+[0,tangency,0]
                    touching=clip(point,unit(target-point),norm(target-point),[lo,hi])
                    assert touching['kind']=='touch'
                    pocket[-1]['clear']=tangency
                    print('tangent lift',i,j,tangency)
                if 'seat-back' in events:
                    z=events['seat-back'];check(z['last'][2],lo[2]);check(z['first'][2],hi[2])
                    check(B(z['first'])[1],1.68);check(B(z['last'])[1],1.62)
                if role=='Eye':
                    assert ('monitor' in events)==(i in (2,3) and j==2)==bool(pk['eye_monitor'])
                    check([u,w],[.5,.5]);counts.append((i,j,probe['first_limit']))
                    if j==1 and 'seat-back' in events:
                        print('CAP',i,z['t'],z['last'],v@normal)
                    pocket.append(dict(i=i,j=j,eye=events,limit=probe['first_limit'],depth=depth,margin=pk['shell_margin']))
                if i==5 and j==1:print(role,w,probe['first_limit'])
assert [(z['i'],z['j']) for z in pocket if z['margin']<0]==[(4,2)]
assert len(D['locative'])==2 and len(D['refusals'])==14
csvout('Courses.csv',ledger)
# Contrary segments. Check true corner tangency, boundary travel, inside start, short ray, endpoint and a tied edge.
for name,a,b,kind in [
 ('short',H,H+dirs[4]*.2,None),
 ('inside',(lo+hi)/2,[3,1.4,-4],'inside start'),
 ('graze',[3,hi[1],-3],[3,hi[1],-4],'graze'),
 ('corner',hi+[-.1,.1,0],hi+[.1,-.1,0],'touch'),
 ('end',H,[3,1.63,hi[2]],'touch'),
 ('edge',hi+[.1,0,.1]-[0,.1,0],hi+[-.1,-.1,-.1],'cross')]:
    a=n(a);b=n(b);v=unit(b-a);L=norm(b-a);h=clip(a,v,L,[lo,hi])
    assert (h and h['kind'])==kind,(name,h)
    if h:
        check(h['t'],L-n(clip(b,-v,L,[lo,hi])['t'][::-1]))
        if name=='edge':assert h['sides'][0]=='X+/Z+'
    print(name,h)
# Sector and 25 ordered occurrences. Parameterize by developed length on the filed chords.
P=n(D['placed']);s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]
assert P.shape==(145,3)
check(s[-1],D['developed'])
def interpolate(t):
    target=t*s[-1];k=min(143,max(0,int(np.searchsorted(s,target))-1))
    u=(target-s[k])/(s[k+1]-s[k])
    return P[k]+u*(P[k+1]-P[k])
bands=D['bands'];toes=[];peak=0
for k,band in bands.items():
    assert len(band)==25
    for m,l in enumerate(band):
        check(l['interval'],[m/25,(m+1)/25])
        for t,p in zip(np.linspace(*l['interval'],int(k)+1),l['samples'],strict=True):
            peak=max(peak,norm(interpolate(t)-p))
            check(p,interpolate(t))
        for side in ['leading','trailing']:
            a,b=[l['signed'][c][side] for c in ['A','B']]
            check(B(a['point']),b['point']);check(A(b['point']),a['point'])
            check(n(a['rim_frame'])@R.T,b['rim_frame'])
            check(interpolate(a['material_address']),a['rim_center'])
            check(n(a['rim_center'])+.5*n(a['ribbon_normal']),a['point'])
            for rim in [a,b]:
                edge=np.mean(rim['ordered_rim_edge'],0)
                check(edge,n(rim['rim_center'])+.5*n(rim['rim_frame'][2 if side=='leading' else 1]))
                check(norm(edge-rim['point']),0 if side=='leading' else math.sqrt(.5))
            toes.append(dict(divisions=k,index=m+1,glyph=l['letter'],face=a['face'],address=a['material_address'],center=fmt(a['rim_center']),A=fmt(a['point']),B=fmt(b['point']),basis=pack(a['rim_frame']),carrier=l['source'],edge=pack(a['ordered_rim_edge'])))
csvout('Toes.csv',toes)
print('sample residual',peak)
for i in (7,8,9,13,18,19):
    a,b=[bands[k][i-1]['signed']['A']['leading'] for k in ('4','8')]
    check(a['rim_center'],b['rim_center'])
    print('Toe difference',i,norm(n(a['point'])-b['point']))
for i in [7,8,18]:
    for k in bands:
        left,right=bands[k][i-1:i+1]
        a=left['signed']['A']['trailing'];b=right['signed']['A']['leading']
        check(a['rim_center'],b['rim_center'])
        print('seam',i,k,norm(n(a['point'])-b['point']))
path=D['charts']['A'];M=n(D['shell']).mean(0);M[1]=H[1]
table=n(D['table']['surface']);U=n([0,1,0]);stations=[]
for j,row in enumerate(path['frame']):
    sample=48-3*j;pt=P[sample];a=sample/144
    check(pt,interpolate(a));check(A(B(pt)),pt)
    align=(n(row['native'])-foot)*[1,0,1]
    gauge=n(D['overlay'][3*j])-table
    check(unit(align),unit((pt-foot)*[1,0,1]));check(gauge,-unit(align)*1.5)
    check(norm(gauge)-norm(align),.2);check(pt[1]-P[48,1],j/32)
    if 0<j<4:
        entered=path['gauge']['comparisons'][j-1]
        check(entered['inverse'],table-align)
        check(entered['raised_gauge'],table+[gauge[0],-gauge[2],0])
        check(entered['raised_traversal'],table+[-align[0],align[2],0])
    idx=int(a*25)+1
    p=bands['8'][idx-1]
    stations.append(dict(station=j+24,division=3*j,sample=sample,angle=j*11.25,up=pt[1]-P[48,1],trial=D['trial'][j]['magnitude'],address=a,id=p['letter']+str(idx),point=pt,frame=row['native'],radial=norm(gauge)-norm(align)))
csvout('Stations.csv',[dict(z,point=fmt(z['point']),frame=fmt(z['frame'])) for z in stations])
for i,z in enumerate(D['helix']['stations']):
    check(P[96-12*(i%8)]+U*(i//8),z['point'])
assert len(D['helix']['stations'])==17
print('levels',[D['helix']['stations'][k]['point'] for k in [0,8,16]])
t=7/24;L=interpolate(.29);H2=interpolate(.295);T=interpolate(t)
check(T,P[42])
snap=norm(T-L);blend=norm(T-(2*L+H2)/3)
print('I8',T,snap,blend,'sample45 separation',norm(T-P[45]))
def az(v):return math.degrees(math.atan2(v[0],v[2]))
for k,i in enumerate(range(7,-1,-1)):check((az(n(G[i]['q'])-M)-90-45*k+180)%360-180,0)
face=n(G[3]['four']);v=unit((n(stations[1]['frame'])-foot)*[1,0,1])
compare=[]
for o,d in [(H,dirs[3]),(H,v),(H,n([-1,0,0])),(M,n([-1,0,0])),(M,dirs[3])]:
    t1,u,w,signed=incidence(o,d,face);p=o+t1*d
    gap=(u-.5)*norm(face[1]-face[0])
    compare.append(dict(o=o,d=d,az=az(d),u=u,gap=gap,point=p,t=t1))
    print('FOUR',az(d),u,gap,p)
# Two-tine placement and the through-aperture comparison stay separate.
for ch in ['A','B']:
    reg=D['charts'][ch]
    ap=reg['aperture'];l,r=n(ap['approach'])
    for a,b,x in [(l,r,.6),(r,l,.4)]:
        check(incidence(a,b-a,ap['aperture'])[:3],[x,.5,.5])
    placement=reg['u13']['placement'];basis=n(placement['basis'])
    check(basis@basis.T,np.eye(3));check(np.linalg.det(basis),1)
    for u in placement['tines']:
        for p,q in zip(u['source'],u['endpoints']):
            check((n(p)-D['law']['center'])@basis+placement['origin'],q)
            check((n(q)-placement['origin'])@basis.T+D['law']['center'],p)
    assert placement['mounted']==None and reg['u13']['actual_return']['finite_line']==None
assert D['law']['actual_return']['finite_line']==None
print('U13 placement inverse passed')
cup=n(D['cup']);front=unit(cup-H)
print('Eye to Cup comparison',clip(H,front,norm(cup-H),[lo,hi]),norm(cup-H))
print('Light',G[1]['pockets'][0]['light_camera_contrary']['A']['light_arrival'])
# The two Returns, raised comparisons and their inverses. Save the removed height and projection depth.
zero,ground,seat=n(D['here'])
tr=D['turn'];edge=n(tr['A']['fore']['forward']);root=edge[0];axis=unit(edge[1]-root)
check(ground,foot);check(ground,[3,0,-3]);check(axis,[1,0,0]);check(edge,[[2.94,0,-2.94],[3.06,0,-2.94]])
def rotate(p,ref,a,degrees):
    m=n(p)-ref;r=np.radians(degrees)
    return ref+m*np.cos(r)+np.cross(a,m)*np.sin(r)+a*(m@a)*(1-np.cos(r))
def rising(p):return rotate(p,root,axis,90)
def turn_back(p):return rotate(p,root,axis,-90)
def groundpoint(p):return n([p[0],ground[1],p[2]])
front=n(D['parent']);flat=n(D['ninth']['readable']['corners'])
def depth_point(d,v):return H+d/(-v[2])*v
def uv(p,face):
    a,b,c,h=face
    return n([(p-a)@q/(q@q) for q in [b-a,h-a]])
def finite(x):return min(x)>=-eps and max(x)<=1+eps
grid=[];clearance=[];courses=[]
for i in (5,6):
    d=dirs[i-1];R0=depth_point(.39,d)
    for dep in (.34,.36,.38,.39,.40):
        p=depth_point(dep,d);y=p[1]
        q=groundpoint(p);r=rising(q);check(r,[p[0],dep+.06,-2.94])
        wrong=turn_back(q);check(wrong[1],-dep-.06)
        N=r+[0,0,front[0,2]-r[2]];margin=max(edge[0,0]-p[0],p[0]-edge[1,0])
        check(turn_back(N-[0,0,1.94])+[0,y,0],p)
        check(A(B(N)),N)
        assert margin>0 and finite(uv(N,front)) and not finite(uv(N,flat))
        assert not finite(uv(N,n(D['ninth']['aperture'][0])))
        if dep==.34:check(uv(N,front)[1],0)
        grid.append(dict(door=i,depth=dep,original=p,foot=q,raised=r,parent=N,signed=B(N),parentUV=uv(N,front),flatUV=uv(N,flat),overhang=margin,wrongY=wrong[1]))
    for kind,new in [('fixed X',R0+[0,0,.01]),('fixed bearing',depth_point(.38,d))]:
        delta=new-R0;check(delta[2],.01);check(new-delta,R0)
        for _ in range(1000):
            candidate=R0+delta
            check(A(B(candidate))-delta,R0)
        courses.append(dict(door=i,method=kind,original=R0,end=new,delta=delta,length=norm(delta),off=norm(new-depth_point(.38,d))))
    print('Returns',i,courses[-1]['delta'],courses[-1]['length'])
    for j in (1,2):
        L=pocket[2*(i-1)+j-1]['depth']
        trange=-.40/d[2];minimum=.13-.01*L/trange
        for name,dy,tip in [('Eye',0,0),('Horizontal .10',.10,.10),('Horizontal .13',.13,.13),('Re-aim',.13,0),('Upper trial',.13,.09975),('Low contrary',.13,.09948),('Upper edge',.13,.10),('Tangent',.13,minimum)]:
            o=H+[0,dy,0];aim=H+L*d+[0,tip,0];dr=unit(aim-o)
            h=clip(o,dr,norm(aim-o),[lo,hi])
            eq=o+trange/(dr@d)*dr
            gap=eq[1]-hi[1]
            check(gap,.13+H[1]-hi[1]+(tip-.13)*trange/L if dy==.13 else H[1]+dy-hi[1])
            t0,u,w,dotface=incidence(o,dr,G[i-1]['pockets'][j-1]['footprint'])
            check(u,.5);check(t0,norm(aim-o))
            if name=='Upper trial':
                assert gap>eps and not h and 0<w<1
                check(w,.99875)
                print('Upper',i,j,gap,minimum,'pitch',math.degrees(math.atan2(tip-dy,L)))
            if name=='Tangent':assert h and h['kind']=='touch'
            clearance.append(dict(door=i,pocket=j,trial=name,lift=dy,aim=tip,length=L,entry=-.34/d[2],rear=trange,clearance=gap,top=.10-tip,u=u,v=w,incidence=dotface,hit=h['kind'] if h else 'clear',min_lift_at_target=minimum,pitch=math.degrees(math.atan2(tip-dy,L))))
assert len([r for r in clearance if r['trial']=='Upper trial' and r['hit']=='clear'])==4
assert next(r for r in clearance if r['trial']=='Low contrary')['hit']=='cross'
for file,arr in [('Depths',grid),('Returns',courses),('Clearance',clearance)]:csvout(file+'.csv',[{k:fmt(x) if isinstance(x,np.ndarray) else x for k,x in r.items()} for r in arr])
# Fold and sweep are two attitude trials, distinct from chart change.
folds=[];native=tr['A'];center=n(D['seam']).mean(0);pivot=n(native['closure']['sacral'])
check(pivot,[3,1.10,-3.175]);check(center,[3,1.10,-1]);check(norm(n(D['seam'][1])-center),2)
origin=n(D['out']['point']);outvec=.01*unit(D['out']['offset'])
print('OUT',origin,outvec,B(origin+outvec)-B(origin))
for ch,sign in [('A',identity),('B',B)]:
    read=tr[ch];gauge=D['charts'][ch]['gauge']['sector']
    check(sign(origin),read['outpoint']);check(sign(edge),read['fore']['forward'])
    check(read['projection']['original'],read['projection']['inverted'])
    check([x['extent'] for x in read['section']['intervals']],[.06,.04,.06])
    check(read['closure']['tongue']['ordered_path'],read['closure']['tongue']['return_path'][::-1])
    assert read['closure']['tongue']['engagement'] is None and read['closure']['operation']=='none'
    steps=read['steps']['stages'];check([p['reference_height'] for p in steps],[2.63,2.76,2.89,3.02])
    for row in steps:
        check(row['tail'],steps[0]['tail'])
        check(n(row['corners'])+row['inverse_displacement'],steps[0]['corners'])
    cloth=read['collar']['cupToCollar'];valve=read['collar']['valve']
    check(cloth['purchases'],cloth['recovered']);check(valve['roundTripResidual'],0)
    check((n(cloth['purchases'])-cloth['cup'])@n(cloth['cupBasis']).T@n(cloth['collarBasis'])+cloth['collar'],cloth['transported'])
    check(n(valve['collarCoordinates'])@n(cloth['collarBasis'])+cloth['collar'],valve['section'])
    assert valve['matchedAttachment'] is None
    check(gauge['address_26']['exact'],sign(P[42]));check(gauge['address_26']['fraction'],7/24)
    check(gauge['n18_comparison']['leading_toe_separation'],.022277571534)
    check([r['sample'] for r in gauge['rows']],[48,45,42,39,36])
    for k,readout in gauge['address_26']['resolutions'].items():
        for side in ('leading','trailing'):check(readout['toes'][side]['point'],bands[k][7]['signed'][ch][side]['point'])
    for key in ['purchases','transported','recovered','cup','collar']:
        a=n(native['collar']['cupToCollar'][key]);check(sign(a),cloth[key]);check(A(B(a)),a);check(B(A(B(a))),B(a))
    for r in read['folds']:
        z=r['ordered'];a,b=n(r['seam']);sv=unit(b-a);b0=n(r['basis'])
        before=n(z['before']);p=rotate(before,a,sv,r['angle'])
        check(p,z['point']);check(b0@b0.T,np.eye(3))
        check(rotate(p,a,sv,-r['angle']),before)
        if ch=='A':
            swung=rotate(p,root,axis,90)
            restored=rotate(turn_back(swung),a,sv,-r['angle']);check(restored,before)
            corners=[r['after'][i] for i in (1,2,3)]
            tri=n(corners);normal=unit(np.cross(tri[1]-tri[0],tri[2]-tri[0]))
            check(normal,rotate(b0[2],np.zeros(3),sv,r['angle']))
            check(normal@(p-tri[0]),0)
            folds.append(dict(deg=r['angle'],before=before,fold=p,after=r['after'],swing=swung,restored=restored,normal=normal,basis=b0))
        else: check(p,B(folds[int(r['angle']/30)]['fold']))
# Planar square display proposal, preserving the independent ordered Flat and an exact inverse.
# Perspective is a separate analytical trial. Retain the depth of each source point.
facecenter=n(D['ninth']['origin']);side=.68;focus=(lo+hi)/2;focus[1]=H[1]
forward=unit(focus-origin);right=unit(np.cross(forward,U));up=np.cross(right,forward)
basis=n([right,up,forward]);check(basis@basis.T,np.eye(3))
def image(p):
    q=basis@(n(p)-origin);return n([q[0]/q[2],q[1]/q[2],q[2]])
opts=[r['original'] for r in grid]+[H,lo,hi]+[c['end'] for c in courses]
scale=.44/max(np.max(abs(image(p)[:2])) for p in opts)
def screen(p):
    u,v,z=image(p);xy=side*scale*n([u,v]);display=facecenter+[-xy[0],xy[1],0]
    check(origin+basis.T@(n([*xy/(side*scale),1])*z),p)
    assert finite(uv(display,flat))
    return dict(point=display,distance=z,square=[.5+scale*u,.5+scale*v])
targets=[]
for p in grid:
    p['screen']=screen(p['original'])
    # Restoring the Eye point from the spatial parent requires the saved discarded ordinates.
    v=unit(p['original']-origin);lens=norm(p['original']-origin)
    boxes=bounds|{b['id']:b['bounds'] for b in D['ninth']['supports']+[D['ninth']['plate']]}
    pieces=sorted([(m['t'][0],k,m['t'][1]) for k,box in boxes.items() if (m:=clip(origin,v,lens,box))])
    p['stock']=pieces
    if p['depth'] in (.34,.38,.39,.40):print('structural sight',p['door'],p['depth'],pieces)
for c in courses:
    c['screen']=screen(c['end'])
    z=c['end']-origin
    h=clip(origin,unit(z),norm(z),[lo,hi])
    assert h and h['kind']=='cross'
    c['through']=h['t'][1]-h['t'][0]
    check(rising(groundpoint(c['original']))-rising(groundpoint(c['end'])),[-c['delta'][0],.01,0])
# Four ordered cuts. Run the two chart starts, with the chart switch at the rear.
for row in pocket[8:12]:
    cap=row['eye']['seat-back'];E,R0=n(cap['first']),n(cap['last'])
    check(B(E)[1],1.68);check(B(R0)[1],1.62)
    check(A(B(R0))+(E-R0),E)
    check(B(A(B(R0)))+(B(E)-B(R0)),B(E))
    assert norm(R0-E)>.06
# Transverse direction in its own ordered across / plane frame.
wall=unit([-1,1]);check(math.degrees(math.atan2(wall[1],wall[0])),135)
check(math.degrees(math.acos(wall@n([-1,0]))),45)
for section,count in zip(tr['A']['section']['intervals'],[3,2,3]):
    check(n(section['from'])+count*.02*U,section['toward'])
for ch,other,transform,inverse in [('A','B',B,A),('B','A',A,B)]:
    cloth=tr[ch]['collar']['cupToCollar']
    twin=tr[other]['collar']['cupToCollar']
    start=n(cloth['purchases'])
    for name in ['cup','collar','purchases','transported','recovered']:
        check(transform(cloth[name]),twin[name])
    arrive=transform(cloth['transported'])
    undo=(arrive-twin['collar'])@n(twin['collarBasis']).T@n(twin['cupBasis'])+twin['cup']
    check(inverse(undo),start)
    assert len(start)==4 and tr[ch]['collar']['valve']['matchedAttachment'] is None
    for f in tr[ch]['folds']:
        assert f['ordered']['side']=='moving' and f['ordered']['station']==[3,3]
print('Two chart starts, rear switch, four purchases, separate 135/45 reference, eight intervals passed')
for p in opts:screen(p)
assert origin[2]>facecenter[2]
check(origin+.01*unit(D['out']['offset'])-outvec,origin)
print('scale',scale,'fold',folds[1]['swing'],'restored',folds[1]['restored'])
# Sacral .175 / 1.75 UP. From the same native witness. H earlier denotes the Eye ray origin.
s=D['extension'];wt=s['wedge'];m=s['landmarks']
pan=n(D['stock']['cb:seat']);rear,frontZ=pan[:,2];lengthZ=frontZ-rear
contact=n(list(s['patches'].values())).reshape((-1,3)).mean(0)
sac=n([n(D['stock']['cb:monitor']).mean(0)[0],contact[1],rear+lengthZ*.25])
check(sac,pivot);check(lengthZ,.70);check(frontZ-sac[2],.525);check(sac[2]-rear,.175)
check(sac-seat,[0,.10,-.175]);check(B(sac)-B(seat),[0,-.175,-.10])
check(n(m['hip'])-sac,[0,.08,.085]);check(n(m['Lhip'])-m['hip'],[.175,0,0]);check(m['eye'],H)
check(wt['seam'],[[1,2.4,-1],[5,2.4,-1]])
check(wt['waist_seam'],D['seam']);check(s['primary']-frontZ,.15);assert wt['actual_pinning'] is None
check(n(wt['seam'])-wt['waist_seam'],[[0,1.3,0]]*2)
check(s['square']['center'][1],hi[1]);check(B(s['square']['center'])[2],-1.35)
levels=[n([3,hi[1],z]) for z in [hi[2],(lo[2]+hi[2])/2,lo[2]]]
for q in [sac,seat,*levels,contact,*m.values()]:check(A(B(q)),q)
hips=n([s['hips']['left'],s['hips']['right']]);delta=hips[1]-hips[0]
check(norm(delta),.35)
def read_basis(key):
    r=s[key];basis=n([r[k] for k in ['u','v','normal']])
    check(basis@basis.T,np.eye(3));check(np.linalg.det(basis),1)
    local=(hips-r['center'])@basis.T;check(local@basis+r['center'],hips)
    check((B(hips)-B(r['center']))@(basis@R.T).T,local)
    return local[1]-local[0]
inc=read_basis('square');flatread=read_basis('flat')
check(inc[1:],[.052168564059,.031181210702]);check(flatread[1:],[-.060776862183,0])
pitch=[]
for a in (0,-45,-90):
    points=n([rotate(p,sac,axis,a) for p in hips])
    check([rotate(p,sac,axis,-a) for p in points],hips)
    check([rotate(B(p),B(sac),axis,a) for p in hips],B(points))
    pitch.append(points)
check(pitch[1][:,1],[1.194271637228,1.237247368617])
assert norm(pitch[1]-pitch[2])>.01
wrong=rotate(hips[0],n(m['hip']),axis,-45);assert norm(wrong-pitch[1][0])>.08
print('S/P',sac,'top lengths',[float(norm(p-ground)) for p in levels],'wrong pivot',norm(wrong-pitch[1][0]))
print('YT-XT',inc,flatread,'twice',pitch[2][:,1])
# Shared address 26 with one ordered edge per interval.
pipe=n(s['pipe']);assert len(pipe)==13 and len(set(s['facets']))==96
mid=ground+3.6*U
rr=pipe-mid;check(np.linalg.norm(rr,axis=1),1.3);check(pipe[:,1],3.6)
angles=np.degrees(np.arctan2(rr[:,2],-rr[:,0]));check(np.diff(angles),11.25)
check(pipe[4:9],[t['frame'] for t in stations]);check(A(B(pipe)),pipe)
check(pipe[:7][-1],pipe[6:][0]);check(angles[[6,12]]-angles[[0,6]],67.5)
arcs=s['arcs']
for k in ('reference','excursion'):
    a=n(arcs['A'][k]['native']);check(B(a),arcs['B'][k]['points'])
    check(a,arcs['A'][k]['points']);check(A(B(a)),a)
    check(a[:,[0,2]],pipe[4:9,[0,2]])
    check(a[:,1]-3.6,0 if k=='reference' else [row['trial'] for row in stations])
for ch,fn in [('A',identity),('B',B)]:
    u=D['charts'][ch]['walk']['u13']
    check(u['point'],fn(P[72]));check(u['purchase'],.5);check(u['interval'],[.48,.52])
assert norm(P[72]-P[42])>1
check(6+6-(min(.4,-2)-max(-5.6,-8)),8.4)
ring=[]
for j,p in enumerate(pipe):
    ring.append(dict(station=20+j,A=fmt(p),B=fmt(B(p)),angle=angles[j],following=21+j if j<12 else '',faces=' '.join(map(str,s['facets'][8*j:8*j+8]))))
csvout('Pipe.csv',ring)
print('pipe',angles,'chord',norm(pipe[1]-pipe[0]),'u13',P[72])
sections35=[];f=n(D['back']['corners']);normal=n(D['back']['normal'])
for i in (5,6):
    p=depth_point(.35,dirs[i-1]);q=rising(groundpoint(p));check(q[1],.41)
    check(turn_back(q)+H[1]*U,p)
    sections35.append(dict(original=p,raised=q))
    for d0 in (.34,.40):
        m0=depth_point(d0,dirs[i-1]);assert finite(uv(groundpoint(m0),n(s['flat']['boundary'][:4])))
        assert min(norm(groundpoint(m0)-p0) for p0 in s['flat']['boundary'])>1
        # Swapping the two rear corners reverses incidence.
        check(unit(np.cross(f[3]-f[0],f[1]-f[0])),normal)
        assert norm(m0-(sac+dirs[i-1]*(m0[2]-sac[2])/dirs[i-1][2]))>.5
s.update(sac=sac,pan=pan,contact=contact,top=levels,inc=inc,flatread=flatread,pitch=pitch,half=sections35,angles=angles)
sheet=dict(s=s,H=H,C=C,light=D['light'],held=D['purchase']['A']['held'],stock=bounds,grid=grid,courses=courses,clearance=clearance,edge=edge,folds=folds,center=center,pivot=pivot,parent=front,ninth=D['ninth'],out=origin,outvec=outvec,screenScale=scale,screenBasis=basis,side=side,seat=D['seat'],tongue=native['closure']['tongue']['ordered_path'],steps=native['steps']['stages'],stations=stations,placed=P,bands={k:[dict(id=r['letter']+str(m+1),a=r['interval'],sample=r['samples'],toes=[r['signed']['A'][side]['point'] for side in ('leading','trailing')]) for m,r in enumerate(rows)] for k,rows in bands.items()},snap=snap,blend=blend,targets=[dict(i=g['door'],p=[pk['center'] for pk in g['pockets']],d=g['d']) for g in G],caps=pocket)
(out/'plate.json').write_text(pack(sheet))
