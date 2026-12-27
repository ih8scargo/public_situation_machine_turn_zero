"""Detached finite sweep on the archived Footing only. Python 3, NumPy, SciPy."""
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
# Exact projected silhouette events. Each of the three legs meets every
# supporting line of each projected polygon at a linear or trigonometric root.
def event_list(name):
    o,f=views[name]
    u=unit(np.cross(f,[0,1,0]))
    matrix=V([u,np.cross(u,f)])
    events=[]
    for leg,move,a,b in [('entry',lambda h:point(.65,h),.24,.84),('bank',arc,0,m.pi/2),('cut',rise,1.49,3.45)]:
        times={a,b}
        for vertices in allstock.values():
            hull=ConvexHull(vertices@matrix.T)
            for x,y,c in hull.equations:
                n=V([x,y])@matrix
                if leg=='bank':
                    r=.65*m.hypot(n[2],n[1])
                    if r<1e-12: continue
                    q=-(n@point(0,.84)+c)/r
                    if abs(q)>1:continue
                    roots=[m.atan2(n[1],n[2])+s*m.acos(q)+k*2*m.pi for s in [1,-1] for k in [-1,0,1]]
                else:
                    roots=[] if abs(n[1])<1e-12 else [-(n@move(0)+c)/n[1]]
                times.update(t for t in roots if a<t<b)
        times=sorted(times)
        last=None
        for i,j in zip(times,times[1:]):
            if j-i<1e-10:continue
            hits=project(name,move((i+j)/2))[-1]
            key=hits[0][2] if hits else 'clear'
            if last!=key:
                events.append([leg,i,key,move(i)])
                last=key
    return events
def rows():
    E,L,C=map(V,[D['eye'],D['light'],D['camera']])
    b2=V(D['gallery'][1]['bearing'])
    for i,g in enumerate(D['gallery'],1):
        b=V(g['bearing'])
        angle=m.atan2(b[0],b[2])
        close(b,[m.sin(angle),0,m.cos(angle)])
        for j,p in enumerate(g['pockets'],1):
            q=V(p['center'])
            n=V(p['basis'][2])
            close(n,-b)
            d=(q-E)@b
            close(q,E+d*b)
            signed=(q-L)@n
            close(signed,2*m.cos(angle)-d)
            delta=(q-C)@n-signed
            assert (abs(delta)<eps)==(i==2)
            a,z,_,h=V(p['footprint'])
            t=((q-E)@n)/(b2@n)
            hit=E+b2*t
            uv=V([(hit-a)@v/(v@v) for v in (z-a,h-a)])
            same=t>0 and min(uv)>0 and max(uv)<1
            assert bool(same)==(i==2)
            for ch in 'AB':
                opt=p['optics'][ch]
                close(opt['projection']['receiving']['signed'],signed)
                yield [i,j,ch,m.degrees(angle),signed,signed+delta,delta,norm(q-L),norm(q-C),
                       opt['eye']['aperture']['parameter'],opt['monitorThrough'],t,*uv,same,
                       p['shell_margin'],g['receivers']]
def result(out):
    out=Path(out)
    out.mkdir(parents=True,exist_ok=True)
    close(D['gap'],[3,3,-3])
    close(D['seat'],[3,1,-3])
    close(R,.19)
    close(right,[3.140901856413837,2.94395042756555,-3])
    close(left,[6-right[0],hmin,-3])
    close(axis([0,.1,0]),[0,0,-.1])
    # Separating bounds for all intermediate poses, not just the rendered marks.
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
        # First / last contact support planes separate the full half-lines.
        for h,s in [(contact,-1),(exit_h,1)]:
            assert s*(h-nearest(rise(h),face)[1])>0
    assert min((v[0]-3) for v in cells['W01'])>=right[0]-3-eps
    close(gap(contact),0)
    close(gap(exit_h),0)
    close(gap(hmin),right[0]-3-R)
    close(pan,.023995412868167)
    tube=V(D['oag']['A']['tube'])
    close(interval(tube[13],tube[14]-tube[13],eq['seat'],1),[4/9,2/3])
    for p,q in zip(tube,D['oag']['B']['tube']):close(B(p),q)
    for i in range(4):
        close(D['oag']['A']['frames'][i]['angle'],i*12)
    events={k:event_list(k) for k in views}
    a0=m.asin((1.5-.10/m.sqrt(2)-.84)/.65)
    close(events['Lip'][2][1],a0)
    close(events['Under'][3][1],2.94982279261685)
    p=D['purchase']['A']
    marks={'Ledge':point(.65,.24),'Bank':arc(0),'Pan minimum':arc(alpha),'Lip sight':arc(a0),
           'Over Seat':rise(1.49),'Cut start':rise(2.30),'First touch':rise(contact),
           'Tightest':rise(hmin),'Under sight':rise(events['Under'][3][1]),
           'Last touch':rise(exit_h),'Beyond':rise(3.45)}
    fixed={'L':left,'R':right,'G':G,'Station axis':G+[0,.60,0],'Seat':V(D['seat']),
           'P':V(p['held']['point']),'Datum':V(p['held']['reference']),
           **{'F'+str(i+1):q for i,q in enumerate(lip)},
           **{k+str(i+1):q for k,s in [('R',S[0]),('L',S[-1])] for i,q in enumerate(s)}}
    for side,signed in zip(p['approaches'],D['purchase']['B']['approaches']):
        close(B(side['from']),signed['from'])
        fixed[side['id']]=V(side['from'])
    close(B(fixed['P']),D['purchase']['B']['held']['point'])
    # A polyline is for display only. The two trials have separate domains.
    course=[point(.65,.24)]+[arc(t) for t in np.linspace(0,m.pi/2,65)]
    slices=[]
    for name,p0 in marks.items():
        slices.append({'name':name,'p':p0,'rays':{k:project(k,p0) for k in views}})
    for j in (6,7):assert all(not z[-1] for z in slices[j]['rays'].values())
    bellows=[]
    for s in D['bellows']:
        a,b,_,h,_=V(s['opening'])
        n=np.cross(b-a,h-a)
        row=[]
        for sight0 in [D['bellows'][0]['sight'],s['sight']]:
            o,z=V(sight0)
            v=z-o
            t=((a-o)@n)/(v@n)
            q=o+v*t
            uv=V([(q-a)@w/(w@w) for w in (b-a,h-a)])
            close(q-v*t,o)
            row.append([t,*uv])
        close(row[1][1:],[.5,.5])
        assert bool(min(row[0][1:])>0 and max(row[0][1:])<1)==(s['angle']<24)
        bellows.append(row)
    data={'bellows':bellows,'d':D,'fixed':fixed,'views':views,'events':events,'stops':slices,'arc':course,
          'nearest':nearest(rise(contact)),'pan':pan,'doors':list(rows())}
    with (out/'Gallery.csv').open('w',newline='') as file:
        w=csv.writer(file)
        w.writerow('door pocket chart azimuth light_signed substituted_signed difference light_range substituted_range eye_aperture_t monitor_through unchanged_02_t u v inside shell_margin receiver_count'.split())
        w.writerows(data['doors'])
    with (out/'Sight.csv').open('w',newline='') as file:
        w=csv.writer(file)
        w.writerow('stage id view chart X Y Z screen_x screen_y depth in_clip first_cell t_enter t_exit reverse_entry inverse_error'.split())
        for name,p0 in marks.items():
            pts={'O':p0,'crown':p0+[0,R,0],'underside':p0-[0,R,0],'near':p0+[0,0,R],'far':p0-[0,0,R],**fixed}
            for ch in 'AB':
                for key,q in pts.items():
                    q1=q if ch=='A' else B(q)
                    for view in views:
                        x,y,z,inside,hits=project(view,q,ch)
                        t,e,k=hits[0] if hits else ('','','')
                        w.writerow([name,key,view,ch,*q1,x,y,z,inside,k,t,e,1-e if hits else '',norm(A(B(q))-q)])
    with (out/'Approaches.csv').open('w',newline='') as file:
        w=csv.writer(file)
        w.writerow('stage side target chart distance first_cell forward_enter forward_exit reverse_enter'.split())
        for name,p0 in marks.items():
            for id0 in ['within_voice','across_cage']:
                o=fixed[id0]
                for key,q in [('P',fixed['P']),('L',left),('R',right),('O',p0)]:
                    hits=sight(o,q)
                    for ch in 'AB':
                        t,e,k=hits[0] if hits else ('','','')
                        w.writerow([name,id0,key,ch,norm(o-q),k,t,e,1-e if hits else ''])
    dump=json.dumps(data,default=lambda v:v.tolist(),ensure_ascii=False,separators=(',',':'))
    (out/'geometry.json').write_text(dump)
    return dump
if __name__=='__main__':
    result(sys.argv[1] if len(sys.argv)>1 else '.')
    print('First touch, minimum, exit',contact,hmin,exit_h,'Pan margin',pan)

