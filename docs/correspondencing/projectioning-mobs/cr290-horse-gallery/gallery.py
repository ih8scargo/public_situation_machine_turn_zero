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
if __name__=='__main__':calc(sys.argv[1] if len(sys.argv)>1 else '.')

