"""Station 26. Signed measurements in the two filed charts. Python 3 + NumPy."""
import json,csv,sys,math
from pathlib import Path
import numpy as np
R=Path(__file__).resolve().parent
D=json.loads((R/'witness.json').read_text())
def n(x):return np.asarray(x,dtype=float)
dot=np.dot
norm=np.linalg.norm
def unit(x):return x/norm(x)
def close(a,b,t=1e-9):assert np.max(abs(n(a)-n(b)))<t,(a,b)
eps=1e-10
rot=n([[1,0,0],[0,0,1],[0,-1,0]])
def B(p):return n(p)@rot.T+[3,5.02,.4]
def A(p):return (n(p)-[3,5.02,.4])@rot
def az(v):return math.degrees(math.atan2(v[0],v[2]))
def pitch(v):return math.degrees(math.atan2(v[1],math.hypot(v[0],v[2])))
def serial(j):return json.dumps(j,default=lambda x:x.tolist(),separators=(',',':'),ensure_ascii=False,allow_nan=False)
def inside(x):return all(-eps<=v<=1+eps for v in x)
def cut(o,d,f):
    a,b,c,h=n(f); u,v=b-a,h-a; normal=unit(np.cross(u,v))
    close(c,b+v)
    sign=d@normal
    if abs(sign)<eps:
        return dict(t=None,state='coplanar' if abs((a-o)@normal)<eps else 'parallel',sign=sign)
    t,x,y=np.linalg.solve(np.stack([d,-u,-v],axis=1),a-o)
    p=a+x*u+y*v
    err=norm(p-t*d-o)
    close(err,0)
    clearance=min(x,1-x)*norm(u)
    state=('behind' if t < -eps else 'origin' if abs(t)<=eps else 'outside' if not inside([x,y]) else
           'edge' if min(x,y,1-x,1-y)<=eps else 'interior')
    return dict(t=t,u=x,v=y,sign=sign,margin=clearance,state=state,p=p,err=err)
def slab(o,d,lo,hi):
    l,h=-np.inf,np.inf
    for x,v,a,b in zip(o,d,lo,hi):
        if abs(v)<eps:
            if not a-eps<=x<=b+eps:return None
        else:
            p,q=sorted(((a-x)/v,(b-x)/v));l=max(l,p);h=min(h,q)
    return (l,h) if l<=h+eps else None
def shell(o,d):
    lo,hi=n(D['eight'])
    q=slab(o,d,lo,hi)
    if not q:return None
    ts=[x for x in q if x>eps]
    if not ts:return None
    t=min(ts);p=o+t*d
    return dict(t=t,p=p,sides=' '.join(k+s for k,v,a,b in zip('XYZ',p,lo,hi) for z,s in [(a,'−'),(b,'+')] if abs(v-z)<eps))
def csvfile(name,heads,rows):
    with (out/(name+'.csv')).open('w',newline='') as f:
        w=csv.writer(f);w.writerow(heads.split());w.writerows(rows)
def read(path):return json.loads(Path(path).read_text())
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
W=read(sys.argv[2])
E,L,C=map(n,[D['eye'],D['light'],D['camera']])
Z,F,S=n(D['fixed']['zero_one'])
close(F,D['post'][0]);close(S,D['seat']);close(E-S,[0,.63,0]);close(Z-F,[0,0,1])
M=n(D['eight']).mean(0);M[1]=E[1]
H=E.copy();axis=unit(M-H)
pr=D['perch'];held=D['purchase']['A']['held'];P=n(held['point'])
stock={k[3:]:v for k,v in D['stock'].items() if k!='cb:table'}
stock.update({r['id']:r['bounds'] for r in [*pr['supports'],pr['plate']]})
def encounter(o,d,length):
    hits=[]
    for k,box in stock.items():
        pair=slab(o,d,*box)
        if pair and pair[1]>=-eps and pair[0]<=length+eps:hits.append((max(0,pair[0]),k))
    return sorted(hits)
g=sorted(D['gallery'],key=lambda r:r['door'])
faces=[[n(row['four'])]+[n(u['footprint']) for u in row['pockets']] for row in g]
dirs=[]
for ff in faces:
    v=ff[0].mean(0)-E;v[1]=0;dirs.append(unit(v))
marks=[shell(E,v)['p'] for v in dirs]
ledger=[];par=[];rows=[];trial=[];back=[];forward=[];tops=[]
for i,(row,ff,d,q) in enumerate(zip(g,faces,dirs,marks)):
    close(q,row['selected_plan']['cut']['point'])
    close(q+marks[(i+4)%8],2*M)
    assert len(shell(E,d)['sides'].split())==2-i%2
    r=dict(name=row['door'],faces=ff,d=d,q=q,planes=[],receipts=row['receivers'])
    if i%2:
        u=marks[i-1]-E;v=marks[(i+1)%8]-E
        angle=unit(unit(u)+unit(v));close(unit(u+v),d)
        r['angular']=angle
    tests={'own':(E,d),'axis':(E,axis),'TWO':(E,dirs[1]),'M shift':(M,d),'M aim':(M,unit(q-M))}
    if i%2:tests['angle']=(E,angle)
    for j,f in enumerate(ff):
        p=f.mean(0)
        tests['TABLE']=(C,unit(p-C));tests['Light']=(L,unit(p-L))
        for kind,(o,b) in tests.items():
            s=shell(o,b)
            a=cut(o,b,f);z=cut(B(o),rot@b,B(f))
            assert a['state']==z['state']
            if a['t'] is not None:
                for k in ['t','u','v','sign','margin']:close(a[k],z[k])
                close(A(z['p']),a['p'])
                if a['t']>eps:
                    rev=cut(a['p'],-b,f);close(rev['t'],0)
                hits=encounter(o,b,max(0,a['t']))
                if kind=='own':close(a['u'],.5)
                if kind=='TWO' and j:
                    guard=row['pockets'][j-1]['transported_two']
                    close(guard['parameter'],a['t'])
                    assert guard['finite_hit']==(a['state']=='interior')
                    if a['t']<0:back.append((i+1,j,a['t']))
                if kind=='axis' and j==0:
                    assert a['state']!='interior'
                    par.append([i+1,s['t'],*s['p'],a['t'],*a['p'],a['u'],a['state']])
                if kind=='angle' and not j:print('angle',i+1,a['margin'])
                if kind=='own' and j:
                    ctrl=row['pockets'][j-1]
                    stop=ctrl['eye_monitor']
                    hit=next((x for x,k in hits if k=='monitor'),None)
                    assert bool(stop)==(hit!=None)
                    if stop:close(stop['distance'],hit)
                    ledger.append([i+1,j,ctrl['pretend']['address'],a['t'],a['u'],a['v'],a['sign'],ctrl['shell_margin'],ctrl['light_camera_contrary']['A']['light_arrival'],hit,' / '.join(k for x,k in hits),row['receivers'],'no new election'])
                for ch,m,obj,ori,vec,pt in [('A',a,a['p'],o,b,s['p']),('B',z,z['p'],B(o),rot@b,B(s['p']))]:
                    rows.append([i+1,j,kind,ch,*ori,*vec,s['t'],*pt,m['t'],*obj,m['u'],m['v'],m['sign'],m['margin'],m['state'],' / '.join(k+'@'+str(x) for x,k in hits) if m['t']>eps else '',m['err']])
        r['planes'].append(dict(own=cut(E,d,f),axis=cut(E,axis,f),two=cut(E,dirs[1],f)))
    r['optics']=[dict(light=u['light_camera_contrary']['A']['light_arrival'],monitor=u['eye_monitor'],shell=u['shell_margin'],id=u['pretend']['address']) for u in row['pockets']]
    trial.append(r)
assert len(back)==8 and len(ledger)==16
print('negative',back,'axis',par[3])
csvfile('Axis','door shell sx sy sz plane px py pz u result',par)
csvfile('Addresses','door pocket address depth u v dot shell light_signed monitor_t segment_stock door_locative_count action',ledger)
csvfile('Rays','door face operation chart ox oy oz dx dy dz forward_shell sx sy sz plane_t px py pz u v dot jamb state stock_to_positive_plane inverse',rows)
# Measured registration points, intentionally distinguished even at equal projections.
points={'ZERO':Z,'Post':F,'Seat':S,'Eye':E,'Light':L,'TABLE':W['table']['datum'],'Camera':C,'Snail trial':W['snail']['eye'],'NINTH':pr['origin'],'Screen':W['monitor']['origin'],'HERE':W['here']['center'],'COB root':W['root']['origin'],'Globe':D['globe']['center'],'P':P,'Stanchion top':D['post'][1],'EIGHTH':pr['eighth_reference']}
close(C-n(points['TABLE']),[0,3,0])
close(W['changed']['origin'],W['root']['origin'])
assert W['ceiling']['eye']==None and W['snail']['mount']==None
for k,p in points.items():
    p=n(p);up=p+[0,.1,0];close(B(up)-B(p),[0,0,-.1])
    for i,v in enumerate(dirs):
        t=(p-E)@v;rise=(up-E)@v;close(t,rise)
        right=np.cross([0,1,0],v)
        off=(p-E)@right
        rec=E+t*v+off*right+[0,p[1]-E[1],0]
        close(rec,p);close(A(B(up))-[0,.1,0],p)
        tops.append([k,i+1,*p,*B(p),t,off,p[1]-E[1],rise,up[1]-E[1],*B(up),norm(rec-p)])
csvfile('Elevation','point bearing ax ay az bx by bz depth lateral up depth_after up_after bx_after by_after bz_after inverse',tops)
# Independent boundary fixtures and reversed winding.
f=faces[3][0];p=f.mean(0);v=dirs[3];u=unit(f[1]-f[0])
for k,o,d in [('origin',p,v),('parallel',E,u),('behind',E,-v),('edge',E,unit(f[0]-E)),('interior',E,v)]:
    a=cut(o,d,f);assert a['state']==k
    print(k,a['t'])
a=cut(E,unit(P-E),n(held['face']['four']))
b=cut(E,unit(P-E),n(held['face']['four'])[[1,0,3,2]])
close(a['u']+b['u'],1);close(a['sign'],-b['sign']);close(a['p'],b['p'])
for f,h in zip(pr['aperture']+[pr['eighth']],pr['optics']['eye']['hits']):
    a=cut(E,n(pr['eighth_reference'])-E,n(f))
    close(a['t'],h['parameter']);close([a['u'],a['v']],h['uv'])
print('known stock',[(k,encounter(E,unit(n(p)-E),norm(n(p)-E))) for k,p in points.items() if k in ('Screen','NINTH','EIGHTH')])
print('worst',max(row[-1] for row in rows),max(r[-1] for r in tops))
sheet=dict(doors=trial,points=points,stock=stock,axis=axis,M=M,bounds=D['eight'],held={k:held[k] for k in ('reference','line','face','point')},ninth=pr['readable']['corners'],windows=pr['aperture'],table=W['table'],snail=W['snail'],here=W['here'],landing=W['rim'],globe=D['globe'])
(out/'survey.json').write_text(serial(sheet))
