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
        for role,o,p in [('Eye',H,target),('UP .10',H+[0,.10,0],target+[0,.10,0]),('UP .13',H+[0,.13,0],target+[0,.13,0]),('Return .13',H+[0,.13,0],target),('Return .20',H+[0,.20,0],target),('Light',n(D['light']),target),('TABLE',C,target)]:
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
            if role in ('Eye','UP .10','UP .13','Return .13','Return .20'):
                assert ('seat-back' in events)==(i in (5,6) and role not in ('UP .13','Return .20'))
                probe=g['probes'][(j-1)*5+['Eye','UP .10','UP .13','Return .13','Return .20'].index(role)]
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
sheet=dict(gallery=[dict(d=r['d'],q=r['q'],four=r['four'],p=[p['footprint'] for p in r['pockets']]) for r in G],pockets=pocket,H=H,C=C,seat=D['seat'],light=D['light'],stock=bounds,stations=stations,placed=P,comparison=compare,frame=path['u13']['placement'],cup=cup,collar=D['collar'],held=D['purchase']['A']['held'],bands={k:[dict(id=r['letter']+str(m+1),a=r['interval'],sample=r['samples'],toes=[r['signed']['A'][side]['point'] for side in ('leading','trailing')]) for m,r in enumerate(rows)] for k,rows in bands.items()},snap=snap,blend=blend)
(out/'plate.json').write_text(pack(sheet))
