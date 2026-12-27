"""Horse and Gallery, with the separate archived Footing comparison. Python 3, NumPy, SciPy."""
import csv,json,sys,math as m
from pathlib import Path
import numpy as np
from scipy.optimize import brentq
from scipy.spatial import ConvexHull
root=Path(__file__).resolve().parent
D=json.loads((root/'witness.json').read_text())
V=np.array
norm=np.linalg.norm
S=V([i['corners'] for i in D['sections']])
R=D['globe']['radius']
G=V(D['gap'])
cut=S[0]
eps=1e-10
def close(a,b,tol=eps):
    assert np.max(np.abs(V(a)-V(b)))<tol,(a,b)
def B(p):return V([p[0]+3,p[2]+5.02,.4-p[1]])
def axis(v):return V([v[0],v[2],-v[1]])
def A(p):return V([p[0]-3,.4-p[2],p[1]-5.02])
def unit(x):return x/norm(x)
def point(f,h):return V([3.,h,-3+f])
def arc(t):return point(.65*m.cos(t),.84+.65*m.sin(t))
def rise(h):return point(0,h)
def box(a,b):
    return V([[x,y,z] for x in [a[0],b[0]] for y in [a[1],b[1]] for z in [a[2],b[2]]])
cells={'W%02d'%(i+1):np.vstack([u,v]) for i,(u,v) in enumerate(zip(S,S[1:]))}
boxes={k[3:]:box(*b) for k,b in D['stock'].items() if k in ('cb:seat','cb:seat-back','cb:square-axle')}
allstock={**boxes,**cells}
# Each cell is the source quadrilateral extruded along its common width.
eq={k:ConvexHull(v).equations for k,v in allstock.items()}
def interval(o,v,planes,limit):
    a=planes[:,:3]@v
    b=-(planes[:,:3]@o+planes[:,3])
    if np.any((abs(a)<1e-12)&(b < -1e-10)):return None
    lo=max([0.,*(b[a< -1e-12]/a[a< -1e-12])])
    hi=min([limit,*(b[a>1e-12]/a[a>1e-12])])
    if lo<=hi+1e-10:return lo,hi
def sight(o,p):
    hits=[]
    for k,h in eq.items():
        iv=interval(o,p-o,h,1.)
        if iv is not None and iv[0]<1-1e-9:
            hits.append((iv[0],iv[1],k))
    return sorted(hits)
angle=m.radians(15)
views={'Lip':(V([3.,1.8,-1.2]),V([0.,0.,-1.])),
       'Under':(V([6.,1.8-3*m.tan(angle),-3.]),V([-m.cos(angle),m.sin(angle),0.]))}
def project(name,p,ch='A'):
    o,f=views[name]
    u=unit(np.cross(f,[0,1,0]))
    frame=V([u,np.cross(u,f),f])
    x,y,z=frame@(p-o)
    ray=p-z*f
    inside=abs(x)<=1.25 and abs(y)<=2 and .02<=z<=5.
    hit=sight(ray,p)
    if ch=='B':
        frame=V([axis(a) for a in frame])
        o=B(o)
    q=o+V([x,y,z])@frame
    close(q,p if ch=='A' else B(p))
    close(A(B(p)),p)
    return [x,y,z,inside,hit]
def edge(s):
    a,b=sorted(s,key=lambda p:abs(p[0]-3))[:2]
    return a+(b-a)*((-3-a[2])/(b[2]-a[2]))
right,left=edge(S[0]),edge(S[-1])
# Exact closest point to each rectangular cut. Clip both coordinates independently.
def nearest(p,face=cut):
    orig=face[0]
    return orig+sum(t*np.clip((p-orig)@t/(t@t),0,1) for t in (face[1]-orig,face[3]-orig))
def gap(h):
    p=rise(h)
    return norm(p-nearest(p))-R
alpha=m.atan2(.26,.35)
pan=.65-m.hypot(.35,.26)-R
hmin=right[1]
contact=brentq(gap,2.5,hmin,xtol=1e-14)
exit_h=brentq(gap,hmin,3.5,xtol=1e-14)
lip=[V([x,.05,z]) for x,z in [(2.81,-2.54),(2.81,-2.16),(3.19,-2.16),(3.19,-2.54)]]

def plan(p):return V(p)[[0,2]]
def lift(p,h):return V([p[0],h,p[1]])
E,C,L=map(V,[D['eye'],D['camera'],D['light']])
H=plan(E)
M=(H+plan(C))*.5
lo,hi=map(plan,D['eight'])
doors=sorted(D['gallery'],key=lambda g:g['door'])
def az(p):return m.degrees(m.atan2(*p))
def turn(t):
    r=m.radians(t)
    return V([[m.cos(r),0,m.sin(r)],[0,1,0],[-m.sin(r),0,m.cos(r)]])
def margin(p):
    x=plan(p)
    return min(*(x-lo),*(hi-x))
def boundary(d):
    candidates=[((b-H[k])/d[k],s) for k in range(2) for b,s in [(lo[k],['X−','Z−'][k]),(hi[k],['X+','Z+'][k])] if d[k]!=0 and (b-H[k])/d[k]>0]
    t=min(x for x,_ in candidates)
    return t,H+t*d,' '.join(s for x,s in candidates if abs(t-x)<1e-9)
def finite(o,d,face):
    a,b,_,h=V(face)
    u,v=b-a,h-a
    n=unit(np.cross(u,v))
    if abs(d@n)<eps:return [None,None,None,False]
    t=(a-o)@n/(d@n)
    p=o+t*d
    uv=[(p-a)@r/(r@r) for r in (u,v)]
    close(p-t*d,o)
    return [t,*uv,t>0 and all(1e-9<x<1-1e-9 for x in uv)]
def monitor(o,q):
    t=interval(o,q-o,monitor_eq,1)
    return t[0]*norm(q-o) if t and t[0]<1-1e-9 else None
monitor_eq=ConvexHull(box(*D['stock']['cb:monitor'])).equations
def write(out,name,heads,rows):
    with (out/(name+'.csv')).open('w',newline='') as f:
        w=csv.writer(f)
        w.writerow(heads.split())
        w.writerows(rows)
def compact(x):return json.dumps(x,default=lambda v:v.tolist(),ensure_ascii=False,separators=(',',':'))
def calc(out):
    out=Path(out)
    out.mkdir(exist_ok=True,parents=True)
    close(H,[3,-3])
    close((lo+hi)/2,M)
    for k in ('six','eight'):close(plan(V(D[k]).mean(0)),M)
    close(norm(H-M),m.sqrt(2.5))
    fixed=D['purchase']['A']['held']
    P=V(fixed['point'])
    points=V([*D['post'],D['seat'],E,L,C,P,fixed['reference'],*fixed['line'],*fixed['face']['four'],D['ninth'],D['seventh']['eye']['toward'],D['crossing']['A']['selected']['from']])
    close(B(P),D['purchase']['B']['held']['point'])
    close(D['crossing']['A']['mounted_registration']['aimed']['ray']['cut']['parameter'],5.202898831,1e-9)
    summary=[];ledger=[];cams=[];paths=[];contrary=[];mat=[]
    q2=V(doors[1]['bearing'])
    for i,g in enumerate(doors):
        b=V(g['bearing'])
        t,Q,ties=boundary(plan(b))
        close(t,g['finite_shell_limit'])
        h=az(plan(b))
        center=V(g['four']).mean(0)
        close(plan(center),H+4.6*plan(b))
        close(g['threshold'],E+3*b)
        close(g['pivot'],D['seat'])
        close(g['rotated_seat'],D['seat'])
        am=az(Q-M)
        if abs(abs(am)-180)<eps:am=180.
        close((am-45+i*45+180)%360-180,0)
        assert len(ties.split())==2-i%2
        # Compare direction to the SAME boundary mark, retaining H in both frames.
        m_eye=lift(M,E[1])
        md=unit(lift(Q,E[1])-m_eye)
        aimH=turn(-h)
        aimM=turn(-am)
        nturn=turn(g['degrees'])
        close(nturn@V(g['source_bearing']),b)
        close((V(doors[0]['four'])-E)@nturn.T+E,g['four'])
        for j,p in enumerate(g['pockets']):
            close((V(doors[0]['pockets'][j]['footprint'])-E)@nturn.T+E,p['footprint'])
        # Wrong pivot comparison: rotate the original H about M.
        error=norm(m_eye+nturn@(E-m_eye)-E)
        faceRows=[]
        for j,record in enumerate([g['own_aperture']]+g['pockets']):
            f=V(record.get('footprint',g['four']))
            q=f.mean(0)
            cams0=record['table_camera']
            measured=cams0['A']['aimed']['ray']
            distance=norm(q-C)
            cut=finite(C,unit(q-C),f)
            close(cut[:3],[distance,.5,.5])
            close(cut[:3],[measured['cut']['parameter'],*measured['cut']['uv']])
            blocked=monitor(C,q)
            assert bool(blocked)==bool(measured['obstruction'])
            if blocked:close(blocked,measured['obstruction']['distance'])
            own=finite(E,b,f)
            fromM=finite(m_eye,md,f)
            from2=finite(E,q2,f)
            close(own[:3],[4.6,.5,1.63/2.05] if j==0 else [record['extent'],.5,.5])
            assert bool(from2[-1])==(i==1)
            sign=(q-L)@(-b)
            delta=(C-L)@b
            assert (abs(delta)<eps)==(i==1)
            if j:
                close(record['shell_margin'],t-record['extent'])
                close(record['optics']['A']['projection']['receiving']['signed'],sign)
            margins=[margin(x) for x in f]
            state=measured['state']
            faceRows.append(dict(f=f,q=q,margins=margins,depth=distance,stop=blocked,ray=state,eye=own,m=fromM,two=from2,
               light=sign,sub=sign+delta,eyeStop=monitor(E,q if j else E+4.6*b),lightStop=monitor(L,q),
               shell=t-(4.6 if not j else record['extent']),through=record['optics']['A']['monitorThrough'] if j else None))
            for ch in 'AB':
                reg=cams0[ch]
                xyz=B if ch=='B' else lambda p:p
                vec=axis if ch=='B' else lambda p:p
                close(reg['mount']['origin'],xyz(C))
                close(reg['target']['point'],xyz(q))
                close(reg['aimed']['render']['origin'],C)
                close(reg['aimed']['render']['target'],q)
                close(reg['aimed']['forward'],vec(unit(q-C)))
                close(reg['aimed']['ray']['return'],xyz(C))
                assert reg['installation']['receipt'] is None and reg['vertical']['state']=='parallel'
                for k,r in enumerate([q,*f]):
                    ledger.append([i+1,j,ch,k,*xyz(r),margin(r),ties,t,t-(record['extent'] if j else 4.6)])
                cams.append([i+1,j,ch,*xyz(C),*xyz(q),distance,state,blocked,*reg['aimed']['ray']['cut']['uv'],reg['aimed']['ray']['inverse_residual'],reg['vertical']['state']])
                contrary.append([i+1,j,ch,*own,*fromM,*from2,sign,sign+delta,delta,norm(q-L),norm(q-C),monitor(L,q),monitor(C,q),g['receivers']])
        summary.append(dict(number=i+1,h=h,m=am,Q=Q,t=t,faces=ties,delta=t-4.6,spin=g['degrees'],wrong=error,receivers=g['receivers'],
          rows=faceRows,Hp=aimH@(P-E),Mp=aimM@(P-m_eye),hInM=aimM@(E-m_eye),proj=(C-L)@b))
    for i in [1,3,5,7]:
        close(summary[i]['Q'],(summary[i-1]['Q']+summary[(i+1)%8]['Q'])/2)
    for i,row in enumerate(summary):
        row['step']=(row['h']-summary[(i+1)%8]['h'])%360
    for ch in 'BA':
        for direction,order in [('forward',[2,*range(1,9)]),('return',[*range(8,0,-1),2])]:
            for door in order:
                row=summary[door-1]
                for name,origin,angle in [('H',E,row['h']),('M',lift(M,E[1]),row['m'])]:
                    for cam in ['Eye','TABLE']:
                        c=E if cam=='Eye' else C
                        target=V(doors[door-1]['threshold']) if cam=='Eye' else row['rows'][0]['q']
                        rotation=turn(-angle)
                        f=unit(target-c)
                        r=unit(np.cross(f,[0,1,0]))
                        camera=V([r,np.cross(r,f),-f])
                        world=points if ch=='A' else V([A(B(x)) for x in points])
                        loc=(world-origin)@rotation.T
                        # Camera expressed in this view. Undo camera, then approach.
                        eye=rotation@(c-origin)
                        axes=camera@rotation.T
                        image=(loc-eye)@axes.T
                        close(image,(points-c)@camera.T)
                        recovered=(image@axes+eye)@rotation+origin
                        residual=norm(recovered-points,axis=1).max()
                        close(residual,0)
                        paths.append([ch,direction,door,name,cam,*loc[6],*image[6],*recovered[6],residual])
    for ch in 'AB':
        ht=D['purchase'][ch]['held']['head_tail']
        for k in [0,1,2,1,0]:
            sample=ht['samples'][k]
            for mode in ['flat','folded']:
                a,b=([ht['tail'],sample['head']] if mode=='flat' else [ht['folded_tail'],sample['folded_head']])
                x0,y0=(406,120) if mode=='flat' else (304,174)
                def project_bar(p):
                    u,v,z=p
                    x,y=x0+37*u+14*v,y0-27*v-140*z
                    vv=(y0-y-140*z)/27
                    close([(x-x0-14*vv)/37,vv,z],p)
                    assert 0<x<552 and 0<y<212
                    return V([x,y])
                p0=project_bar([0,0,0] if mode=='flat' else [2,2,0])
                p1,p2=project_bar(a),project_bar(b)
                for width in (552,390,276):
                    mat.append([ch,k,mode,sample['separation'],norm(p1-p0),norm(p2-p1),width,width/552,norm(p2-p1)*width/552])
    close(summary[1]['rows'][0]['margins'][0],.003241167240565)
    close(summary[2]['rows'][0]['margins'][0],-.101103539392753)
    close(summary[6]['rows'][0]['m'][1]*.84,-.006489423378366)
    assert [k['number'] for k in summary if k['delta']<0]==[4,5,6]
    assert [(k['number'],j) for k in summary for j,s in enumerate(k['rows']) if s['m'][-1]]==[(1,0),(2,0),(3,0),(4,0),(4,2),(5,0),(6,0),(8,0)]
    assert [g['receivers'] for g in doors]==[2]+[0]*7
    close(summary[1]['rows'][1]['light'],.3973665961)
    close(summary[1]['rows'][2]['eyeStop']/doors[1]['pockets'][1]['extent'],.64982075039378)
    assert summary[1]['rows'][2]['eyeStop']<doors[1]['pockets'][1]['extent']
    for r in summary:
        for j,t in enumerate(r['rows']):
            if j:assert not t['through']
            assert t['sub']*t['light']!=0
            close(t['sub']-t['light'],r['proj'])
    # Compare two distinct sight appointments at one historical contact.
    close(pan,.023995412868167)
    close(contact,2.791181388689284)
    close(gap(hmin),-.049098143586)
    assert not project('Lip',rise(contact))[-1] and not project('Under',rise(contact))[-1]
    fixedViews={'K-02 ledge':V([2.6,3.3,-2.8]),'K-02 under':V([3.,1.8,-3.7])}
    sweep=[]
    for y in (2.60,2.70,contact,2.90,hmin,exit_h):
        for k,o in fixedViews.items():
            hits=sight(o,rise(y))
            sweep.append([k,y,.4-y,gap(y),hits[0][2] if hits else 'clear',hits[0][0] if hits else ''])
    assert sweep[4][4]!='clear' and sweep[5][4]=='clear'
    write(out,'Corners','door target chart corner X Y Z signed_plan_margin faces t axial_margin',ledger)
    write(out,'Cameras','door target chart Ox Oy Oz X Y Z range status first_monitor_distance u v return_error down',cams)
    write(out,'Controls','door target chart H_t H_u H_v H_inside M_t M_u M_v M_inside fixedTWO_t fixedTWO_u fixedTWO_v fixedTWO_inside light_signed substituted_signed delta light_range table_range light_monitor table_monitor receivers',contrary)
    write(out,'Return','chart sweep door approach camera P_x P_y P_z view_x view_y view_z returned_x returned_y returned_z max_inverse',paths)
    write(out,'Display','chart step view native_PQ OP_px PQ_px CSS_width scale display_PQ',mat)
    write(out,'Sweep','view A_y B_z sphere_margin first_stock t',sweep)
    # Continuous bounds for the archived comparison.
    for k,v in cells.items():
        sep=np.maximum(0,np.maximum(v.min(0)-[3,1.49,-2.35],[3,.24,-3]-v.max(0)))
        assert norm(sep)>.697
        if k not in ('W01','W30'):
            assert v[:,2].min()>-3+R or abs(v[:,0]-3).min()>R
    for face,key in [(S[0],'W01'),(S[-1],'W30')]:
        for h in (contact,hmin,exit_h):
            p=rise(h)
            q=nearest(p,face)
            assert max((cells[key]-q)@(p-q))<eps
            close(norm(p-q)-R,gap(h))
    data=dict(doors=summary,H=H,M=M,E=E,C=C,L=L,P=P,datum=fixed['reference'],line=fixed['line'],four=fixed['face']['four'],head=fixed['head_tail'],post=D['post'],seventh=D['seventh']['eye']['toward'],ninth=D['ninth'],contact=contact,pan=pan,cut=cut,
              residual=max(r[-1] for r in paths),sweep=sweep)
    (out/'geometry.json').write_text(compact(data))
    print('Inverse maximum',data['residual'])
    for r in summary:
        q=r['rows'][0]
        print(r['number'],*(round(t,6) for t in [r['step'],r['wrong'],q['depth'],*q['m'][:2],min(q['margins']),max(q['margins'])]),q['m'][-1],q['stop'],[t['ray'] for t in r['rows']])
    return data

# CR-291. A and B solve the plane independently in their own coordinates.
def experiment(out):
    out=Path(out)
    out.mkdir(exist_ok=True,parents=True)
    F=[V(g['four']) for g in doors]
    V0=[unit(plan(f.mean(0))-H) for f in F]
    Q=[boundary(v)[1] for v in V0]
    O=lift(M,E[1])
    targets=[[F[i]]+[V(r['footprint']) for r in g['pockets']] for i,g in enumerate(doors)]
    def signed(o,d,f):
        a,b,c,h=f
        u,v=b-a,h-a
        n=unit(np.cross(u,v))
        assert norm(c-a-u-v)<eps
        if abs(d@n)<eps:return None
        t,x,y=np.linalg.solve(np.stack([d,-u,-v],axis=1),a-o)
        p=a+x*u+y*v
        close(p-d*t,o)
        return dict(t=t,u=x,v=y,p=p,margin=min(x,1-x)*norm(u),hit=bool(t>0 and 0<x<1 and 0<y<1),sign=d@n)
    trials=[]; rows=[];pairs=[];hops=[];matrix=[]
    for i,v in enumerate(V0):
        k=(i+4)%8
        close(Q[i]+Q[k],2*M)
        close(Q[i]-H,plan(C)-Q[k])
        b=lift(v,0)
        tests={'H':(E,b),'Shift':(O,b),'Reaim':(O,lift(unit(Q[i]-M),0))}
        angular=None
        if i%2:
            left,right=Q[i-1]-H,Q[(i+1)%8]-H
            r,s=norm(left),norm(right)
            close((left+right)*.5+H,Q[i])
            bis=unit(unit(left)+unit(right))
            split=H+(s*left+r*right)/(r+s)
            close(unit(split-H),bis)
            close(norm(split-Q[i]),4*abs(r-s)/(r+s))
            tests['Angle']=(E,lift(bis,0))
            angular=dict(az=az(bis),mark=split,move=norm(split-Q[i]),weight=r/(r+s))
        reads={}
        for name,(o,d) in tests.items():
            reads[name]=[]
            for j,f in enumerate(targets[i]):
                a=signed(o,d,f)
                bb=signed(B(o),axis(d),V(list(map(B,f))))
                for key in ('u','v','t','sign','margin'):close(a[key],bb[key])
                close(A(bb['p']),a['p'])
                if name=='Angle' and j==0:
                    close(a['margin'],norm(f[1]-f[0])/2-4.6*abs(m.tan(m.radians(az(v)-az(bis)))))
                reads[name].append(a)
                for ch,val in [('A',a),('B',bb)]:
                    rows.append([i+1,j,name,ch,*[val[q] for q in ['t','u','v','margin','sign','hit']],*val['p']])
        for j,f in enumerate(targets[i]):
            # Transport the half-turn on plan only, keep elevations unchanged.
            reflect=lambda x:2*M-plan(x)
            z=targets[k][j]
            a=f.mean(0);p=z.mean(0)
            err=norm(reflect(a)-plan(p))
            errors=[norm(reflect(u)-plan(w)) for u,w in zip(f,z)]
            ca=unit(a-C);cb=unit(p-C)
            sep=m.degrees(m.acos(np.clip((V([-1,1,-1])*ca)@cb,-1,1)))
            pairs.append([i+1,k+1,j,err,*errors,sep,norm(plan(C)-H)])
        trials.append(dict(angular=angular,reads=reads,err=pairs[-3][3]))
        for l,faces in enumerate(targets):
            for j,f in enumerate(faces):
                a=signed(E,b,f)
                bb=signed(B(E),axis(b),V(list(map(B,f))))
                ok=bool(a and a['hit'])
                assert ok==bool(bb and bb['hit'])
                if a:
                    close([a[x] for x in ['u','v','t']],[bb[x] for x in ['u','v','t']])
                if j and i==1:assert ok==doors[l]['pockets'][j-1]['transported_two']['finite_hit']
                matrix.append([i+1,l+1,j,ok,*([a[x] for x in ('t','u','v','sign')] if a else ['']*4)])
    write(out,'Rays','door face test chart t u v jamb dot hit x y z',rows)
    write(out,'Opposites','door to face center vertex1 vertex2 vertex3 vertex4 camera_angle_deg origin_miss_plan',pairs)
    write(out,'Addresses','bearing door face hit t u v dot',matrix)
    for i,x in enumerate(trials):
        print('Door',i+1,'matches',[(r[1],r[2]) for r in matrix if r[0]==i+1 and r[3]],'center',round(x['err'],8),'u / jamb',[(k,round(v[0]['u'],8),round(v[0]['margin'],8)) for k,v in x['reads'].items()])
    data=calc(out)
    for i,t in enumerate(trials):data['doors'][i].update(t)
    data['hits']=[x[:3] for x in matrix if x[3]]
    frozen=V([*D['post'],D['seat'],E,C,L,data['P'],data['datum'],*data['line'],*data['four']])
    for ch in 'AB':
        chart=B if ch=='B' else lambda x:x
        for i in range(8):
            for step in [1,-1]:
                j=(i+step)%8
                rot=turn(az(V0[j])-az(V0[i]))
                for l,f in enumerate(targets[i]):
                    moved=E+(f-E)@rot.T
                    close(moved,targets[j][l])
                    new=V(list(map(chart,moved)))
                    recovered=V(list(map(A,new))) if ch=='B' else new
                    err=norm(E+(recovered-E)@rot-f)
                    close(err,0)
                    for cam in [E,C]:
                        # Signed view of the same fixed material, change aim only.
                        z=unit(moved.mean(0)-cam)
                        x=unit(np.cross([0,1,0],z))
                        frame=V([x,np.cross(z,x),z])
                        vals=(frozen-cam)@frame.T
                        ret=cam+vals@frame
                        close(ret,frozen)
                        hops.append([ch,i+1,j+1,l,'Eye' if cam is E else 'TABLE',*vals[6],err,np.max(abs(ret-frozen))])
    write(out,'Adjacent','chart start end face camera P_right P_up P_depth inverse_face inverse_fixed',hops)
    print('Return maxima',max(x[-2] for x in hops),max(x[-1] for x in hops))
    return data

def section(out,data):
    address=json.loads((root/'wall.json').read_text())['cells']
    def patches(w):
        verts={x['id']:V(x['point']) for x in w['vertices']}
        assert w['hinge'] is None
        for c in w['cells']:
            for patch in c['patches']:
                f=V([verts[k] for k in patch['ordered_vertices']])
                n=unit(np.cross(f[1]-f[0],f[-1]-f[0]))
                close(n,patch['normal'])
                yield address[c['id']]['number'],patch['side'],f,n
    def segment(o,p,stock):
        hits=[]
        for label,side,f,n in stock:
            t=(p-o)@n
            if abs(t)<eps:continue
            t=((f[0]-o)@n)/t
            q=o+t*(p-o)
            if -eps<=t<=1+eps and all(np.cross(b-a,q-a)@n>=-eps for a,b in zip(f,np.roll(f,-1,axis=0))):
                hits.append((t,label,side,q,n,(p-o)@n))
        return sorted(hits,key=lambda q:(q[0],q[1]))
    def flat(k,f):
        f=V(f)
        return k,'prepared',f,unit(np.cross(f[1]-f[0],f[-1]-f[0]))
    edges=[]; sec=[]; probes=[];folds=[];results={}
    for ch in 'AB':
        w=D['wall']['charts'][ch]
        point=B if ch=='B' else lambda p:p
        card=w['card'];P=V(card['point']);face=V(card['face']['four'])
        close(P,point(data['P']))
        close(P,V(card['line'][0])+.625*(V(card['line'][1])-card['line'][0]))
        close(P,face[0]+.625*(face[1]-face[0])+.4*(face[3]-face[0]))
        close(face,[point(p) for p in data['four']])
        for num,wall in enumerate(w['walls']):
            stock=list(patches(wall))
            f=V([x['center'] for x in sorted(wall['cells'],key=lambda c:address[c['id']]['number'])])
            start,end=f[3],f[4]
            assert not set(next(x for x in wall['cells'] if address[x['id']]['number']==4)['edges']) & set(next(x for x in wall['cells'] if address[x['id']]['number']==5)['edges'])
            if not num:close(norm(end-start),m.sqrt(10))
            origins={'Eye':point(E),'Light':point(L),'Voice':V(w['sides'][0]['origin']),'Cage':V(w['sides'][1]['origin']),'Wall 4':start,'Wall 5':end}
            named=[flat(k,v) for k,v in w['faces'].items()]+[flat('ONE P1',face)]
            if ch=='A':folds.append(dict(wall4=start,wall5=end,chord=norm(end-start),probes={}))
            # Intersect the actual finite boundaries, with each side kept signed.
            def face_uv(x):
                return [(x-face[0])@d/(d@d) for d in [face[1]-face[0],face[3]-face[0]]]
            edgehits=[]
            for m0,(a,b) in enumerate(zip(face,np.roll(face,-1,axis=0))):
                for t,label,side,q,n,sign in segment(a,b,stock):
                    edgehits.append(face_uv(q))
                    edges.append([ch,wall['deg'],m0+1,label,t,*face_uv(q),*q,*n])
            assert len(edgehits)==(0 if num else 2)
            # Check both Wall halves for separation or a finite join.
            basis=V(w['walls'][0]['basis']);zero=V(w['walls'][0]['origin'])
            assert min(sum(((z-zero)@basis.T)[:2]) for z in face)>4
            moved=next(k for k in stock if k[1]=='moving')
            a0=moved[2][0];n0=moved[3]
            offsets=(face-a0)@n0
            if num:assert max(offsets)<0
            if ch=='A':folds[-1].update(uv=edgehits,offsets=offsets,pointGap=(P-a0)@n0)
            for source,o in origins.items():
                hits=segment(o,P,stock)
                if ch=='A':
                    # Exact section containing o, P and the flat Wall normal.
                    ref=w['walls'][0]
                    n=V(ref['basis'][2])
                    u=unit((P-o)-((P-o)@n)*n)
                    a0=V(ref['origin'])
                    h=unit(np.cross(u,n))
                    def uv(x):return [(x-o)@u,(x-a0)@n]
                    spans=[]
                    for label,side,f,_ in stock:
                        qs=[]
                        for a,b in zip(f,np.roll(f,-1,axis=0)):
                            sa,sb=(a-o)@h,(b-o)@h
                            if abs(sa)<eps:qs.append(uv(a))
                            if sa*sb<0:qs.append(uv(a+sa/(sa-sb)*(b-a)))
                        if len(qs)>1:
                            qs.sort()
                            if norm(V(qs[-1])-qs[0])>eps:spans.append([label,qs[0],qs[-1]])
                    folds[-1]['probes'][source]=dict(origin=o,spans=spans,start=uv(o),end=uv(P),hits=[dict(t=t,cell=k,point=q,n=n,dot=d) for t,k,s,q,n,d in hits])
                for name,collection in [('Wall',stock),('Aperture',named)]:
                    a=segment(o,P,collection)
                    b=segment(P,o,collection)
                    assert len(a)==len(b)
                    for t,k,s,q,n,sign in a:
                        inv=next(v for v in b if v[1:3]==(k,s))
                        close(inv[0],1-t);close(inv[3],q);close(inv[5],-sign)
                        key=(num,source,name,k,s)
                        if ch=='A':results[key]=(q,t)
                        else:close(A(q),results[key][0]);close(t,results[key][1])
                        sec.append([ch,wall['deg'],source,name,k,s,t,inv[0],*q,*n,sign,-sign])
                    if not a:sec.append([ch,wall['deg'],source,name,'none'])
            # Fixed Eye, three separate targets per Door. Test both orders.
            for row in data['doors']:
                for j,r in enumerate(row['rows']):
                    q=point(r['q'] if j else row['reads']['H'][0]['p'])
                    hits=segment(point(E),q,stock)
                    rev=segment(q,point(E),stock)
                    close(sorted([a[0] for a in hits]),sorted([1-a[0] for a in rev])) if hits else None
                    assert len(hits)==len(rev)
                    probes.append([ch,wall['deg'],row['number'],j,' '.join(str(k) for _,k,*_ in hits) or 'none',*(x[0] for x in hits)])
                    if ch=='A':r.setdefault('wall',[]).append([k for _,k,*_ in hits])
        for g in doors:
            for r in g['pockets']:
                ctrl=r['light_camera_contrary'][ch]
                assert ctrl['equal_depth']==(g['door']=='ROOMING/02')
                assert ctrl['replacement']=='refused_distinct_optical_origin'
    write(out,'Edges','chart fold edge cell t u v x y z nx ny nz',edges)
    # Detached substitution challenge in the retained local basis.
    f=V(data['four']);p=V(data['P']);o=V(data['datum'])
    h=D['wall']['charts']['A']['card'];a=V(h['face']['basis'])
    q=V(h['trial']['point'])
    for v in [q,p]:
        close(o+((v-o)@a.T)@a,v)
    close(norm(q-p),.037831864876,1e-9)
    # One operand changes per comparison. No material transform or authority is posited.
    cases=[]
    for ch in 'AB':
        fn=B if ch=='B' else lambda x:x
        for tag in ('both','out only','return only','exchange','reversed FOUR','mark','datum','foreign','stale','withdrawn'):
            original=fn(p);candidate=fn(q if tag=='mark' else p)
            frame=V(h['face']['basis']) if ch=='A' else V(list(map(axis,a)))
            if tag=='reversed FOUR':frame=frame*V([[-1],[1],[-1]])
            origin=fn(o+(q-p) if tag=='datum' else o)
            u=(candidate-origin)@frame.T
            own=origin+u@frame
            close(own,candidate)
            expected=V([.0375,-.02,0.])
            answer=fn(o)+expected@(a if ch=='A' else V(list(map(axis,a))))
            close(answer,original)
            # Compare synthetic identity fields separately from the round trip.
            expected_refs=dict(owner='local',occasion=1,grant=True,out='XT',back='YT',line='ONE',frame=1)
            edits={'out only':dict(back=None),'return only':dict(out=None),'exchange':dict(out='YT',back='XT'),
                   'foreign':dict(owner='foreign'),'withdrawn':dict(grant=False),'stale':dict(occasion=2),
                   'reversed FOUR':dict(frame=-1)}
            check={**expected_refs,**edits.get(tag,{})}
            failures=[k for k in check if check[k]!=expected_refs[k]]
            if norm(own-original)>eps:failures.append('P')
            if norm(origin-fn(o))>eps:failures.append('datum')
            assert bool(failures)==(tag!='both')
            cases.append([ch,tag,norm(own-candidate),norm(own-original),norm(u-expected),norm(origin-fn(o)),
                          '+'.join(failures) or 'signed placement absent','held'])
    write(out,'Identity','chart changed self_error original_error local_error datum_error difference material',cases)
    write(out,'Section','chart fold from stock patch side t reverse_t x y z nx ny nz dot reverse_dot',sec)
    write(out,'Probe','chart fold door target wall_cells order_t',probes)
    audit=[]
    ca,cb=(D['crossing'][ch] for ch in 'AB')
    ta,tb=(V(q['regard']['target']) for q in (ca,cb))
    close(A(tb),ta)
    for a,b in zip(ca['entrances'],cb['entrances']):
        x,y=V(a['from']),V(b['from'])
        close(A(y),x)
        audit.append([a['corner'],norm(x-y),norm(ta-tb),m.degrees(m.acos(unit(ta-x)@unit(tb-y))),norm(A(y)-x),norm(A(tb)-ta)])
    write(out,'Crossing','corner B_as_A_origin B_as_A_target direction_deg inverse_origin inverse_target',audit)
    axes=[]
    for g in data['doors']:
        q=g['Q']
        d=g['rows'][0]['q']
        g['cd']=az(plan(d)-plan(C))
        g['cq']=az(q-plan(C))
        g['ct']=az(plan(g['rows'][1]['q'])-plan(C))
        for j,r in enumerate(g['rows']):
            r['caz']=az(plan(r['q'])-plan(C))
            for ch in 'AB':
                convert=B if ch=='B' else lambda p:p
                for name,origin,goal in [('H',E,g['reads']['H'][j]['p']),('C',C,r['q']),('Light',L,r['q'])]:
                    delta=goal-origin
                    a=convert(origin);b=convert(goal)
                    returned=a+(b-a)-(b-a)
                    close(returned,a)
                    axes.append([g['number'],j,ch,name,*a,*b,az(plan(delta)),norm(delta),g['proj'],g['cq'],g['cd'],r['shell'],r[{'C':'stop','Light':'lightStop','H':'eyeStop'}[name]],norm(returned-a)])
    write(out,'Bearings','door target chart source ox oy oz tx ty tz bearing range C_minus_L C_to_Q_plan C_to_D_plan shell Monitor inverse',axes)
    data['folds']=folds
    data['faceNormal']=D['wall']['charts']['A']['card']['face']['basis'][2]
    for w in folds:
        for q in w['probes'].values():
            close(norm(V(q['start'])-q['end']),norm(V(q['origin'])-data['P']))
    assert D['wall']['owner_refusal'] and len(D['refused'])==14 and len(set(D['locative']))==2
    print('Wall 4–5',[(s['chord'],[(k,[(x['cell'],round(x['t'],6)) for x in v['hits']]) for k,v in s['probes'].items()]) for s in folds])
    (out/'geometry.json').write_text(compact(data))
    return data

if __name__=='__main__':
    out=Path(sys.argv[1])
    section(out,experiment(out))
