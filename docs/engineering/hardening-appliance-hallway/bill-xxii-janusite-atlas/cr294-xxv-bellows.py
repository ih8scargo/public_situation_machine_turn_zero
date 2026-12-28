"""Run at compiled 422a22cf with three capture stdout files a b c."""
from pathlib import Path
import numpy as np, math, sys, json, csv, subprocess
cut='422a22cfcfde20eacb72b4fdca330e548561d8f1'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==cut
code="""alias PublicSituationMachineTurnZero.Architecture.{CardMotor,CardThreshold,Computatorium,AtRestGalleryCourse,AtRestRoomingSequence,AtRestGalleryNav,AtRestGalleryFraming,AtRestGalleryFile,TheatreStanding}
{:ok,c}=CardMotor.command(CardMotor.initial(),:ft,"inaugural_seat",%{"holding"=>"own"})
touch=get_in(c,~w(inaugural_coming_aboard firstTouch))
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
for i <- 0..9, s <- ~w(A B), do: nil=CardMotor.nav_regard(i,s).cob_course
course=AtRestGalleryCourse.read(c)
rows=for id <- course.tuple_order do
 g=CardThreshold.gallery_rotation(id)
 [one,two]=g.pockets
 cameras=for z <- ~w(A B),do: Map.take(two.table_camera[z].aimed,[:axes,:render])
 [id,g.selected_plan.cut.point,g.bearing,g.regarding.eye,g.own_aperture.charts["A"].four,one.center,two.center,cameras]
end
g=CardThreshold.gallery_rotation("ROOMING/01")
navs=for side <- ~w(A B), arrangement <- ~w(within alongside) do
 p=%{"holding"=>"own","occasion"=>touch["occasion"],"chart"=>side,"view"=>"current"}
 {:ok,f}=AtRestGalleryFraming.read(c,"own",g,p)
 d=%{f.draft|"arrangement"=>arrangement,"ceiling"=>1.75,"opening"=>1.82,"rule"=>"both","first"=>%{"across"=>0.02,"up"=>0,"depth"=>0,"foot"=>1.76},"second"=>%{"across"=>-0.01,"up"=>0.02,"depth"=>0.01,"foot"=>1.76}}
 {:ok,r}=AtRestGalleryFraming.read(c,"own",g,Map.put(p,"draft",d))
 place=AtRestGalleryFile.placement(r,g,nil)
 nav=AtRestGalleryNav.read(c,r,%{placement: place,marks: nil},"along",0)
 [side,arrangement,Map.drop(nav,[:readiness]),place.outline_incidence]
end
IO.puts Jason.encode!([rows,course.charts["A"].five.purchase,Computatorium.optics().invariant_camera,Computatorium.native_world()["stock"],CardThreshold.source()["bellows"],navs])"""
rows,F,T,stock,slices,navs=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
v=np.asarray
norm=np.linalg.norm
def unit(x):return x/norm(x)
def check(a,b):np.testing.assert_allclose(a,b,atol=1e-10,rtol=0)
def data(x):return x.tolist() if isinstance(x,np.ndarray) else float(x)
ledger=[]
def log(group,key,**values):ledger.append([group,key,json.dumps(values,default=data,separators=(',',':'))])
U=v([0.,1,0]);H=v(rows[0][3]);T=v(T);F=v(F);M=(H+T)/2;M[1]=0
Z=v([[1,0,0],[0,0,1],[0,-1,0]])
shift=v([3,5.02,.4])
def B(x):return Z@x+shift
def plan(x):return x-U*x[1]
def bearing(x):return math.degrees(math.atan2(x[0],x[2]))
def wrap(x):return (x+180)%360-180
def rot(a):
    c,s=math.cos(math.radians(a)),math.sin(math.radians(a))
    return v([[c,0,s],[0,1,0],[-s,0,c]])
def pivot(x,o,a):return o+rot(a)@(x-o)
def mat(o,axes):
    m=np.eye(4);m[:3,:3]=v(axes).T;m[:3,3]=o
    check(m[:3,:3].T@m[:3,:3],np.eye(3));check(np.linalg.det(m),1)
    return m
def pose(o,q):
    f=unit(q-o);r=unit(np.cross(f,U));u=np.cross(r,f)
    return mat(o,[r,u,-f])
def record(name,i,m,**kw):
    b=m.copy();b[:3,:3]=Z@m[:3,:3];b[:3,3]=B(m[:3,3])
    log(name,i,A=m,Ainv=np.linalg.inv(m),B=b,Binv=np.linalg.inv(b),**kw)
def firstbox(o,q):
    hits=[]
    for k,item in stock.items():
        lo,hi=0.,1.
        for a,b,x,d in zip(*item['bounds'],o,q-o):
            if abs(d)<1e-12:
                if not a<=x<=b:hi=-1
            else:
                l,h=sorted([(a-x)/d,(b-x)/d]);lo=max(lo,l);hi=min(hi,h)
        if lo<=hi:hits.append([lo,k,hi])
    return sorted(hits)
def swing(q,eye=H):
    r=pose(T,q)[:3,0];candidate=rot(90)@r
    test=candidate@(eye-F)
    sign=1 if test>=0 else -1
    return test,sign,-2*sign*candidate
angles={};cams={};pts={};cuts={}
for i,(id,q,d,h,door,one,two,raw) in enumerate(rows,1):
    q,d,h,door,one,two=map(v,[q,d,h,door,one,two])
    check(h,H);D=door.mean(0)
    t=min(((8.5 if d[0]>0 else .5)-H[0])/d[0],((1.5 if d[2]>0 else -6.5)-H[2])/d[2])
    check(H+t*d,q);cuts[i]=plan(q);pts[i]=two
    R=unit(door[1]-door[0]);N=np.cross(R,U)
    check(N,d);check(unit(plan(D-H)),d)
    record('ordered aperture',i,mat(D,[R,U,N]),corners=door,Q=q,faces=[k for k,x,y in [('X',q[0],4.5),('Z',q[2],-2.5)] if abs(abs(x-y)-4)<1e-10],NdotSurvey=N@d,reciprocal=-d,landing=None)
    cams[i]=pose(H,two)
    for label,o,target in [('eye',H,two),('table',T,two),('table-door',T,D),('eye-door',H,D),('door-table trial',D,T)]:
        cam=pose(o,target);f=-cam[:3,2]
        record(label,i,cam,target=target,forward=f,pitch=math.degrees(math.asin(f[1])),boxes=firstbox(o,target))
    check(pose(T,two)[:3,:3].T,raw[0]['axes']);check(v(raw[0]['axes'])@Z.T,raw[1]['axes'])
    test,sense,left=swing(two)
    right=-left/2
    over=unit(plan(H-two));er=rot(90)@over
    for name,C,r in [('TABLE Flat',F,right),('EYE Flat',two,er)]:
        n=np.cross(r,U);L=C-2*r;xt=L-2*U
        corners=[xt,xt+4*r,xt+4*r+4*U,xt+4*U]
        check((L+C+2*r)/2,C)
        check(rot(-90*(sense if name.startswith('TABLE') else 1))@(L+4*r+2*r-C)/4,pose(T,two)[:3,0] if name.startswith('TABLE') else over)
        record(name,i,mat(C,[r,U,n]),corners=corners,L=L,XT=xt,double_left_center=L,wrong_origin_dot=unit(plan(D-H))@r)
    angles[i]=v(list(map(bearing,[q-M,D-H,T-D,D-T,two-T,left])))
    log('schedule',i,angles=angles[i],test=test,sense=sense,left=left,door=D,two=two,eye_origin=H,table=T,pivot=F,door_control=swing(D),reverse_control=swing(two,2*F-H))
for x,y in [(2,4),(4,6),(8,1),(1,2)]+[(i,i%8+1) for i in range(1,9)]:
    delta=wrap(angles[y]-angles[x])
    log('change',f'{x}-{y}',delta=delta,back=wrap(-delta),wrongEyeDot=unit(plan(pts[x]-H))@unit(plan(pts[y]-H)),Mdot=unit(cuts[x]-M)@unit(cuts[y]-M))
    print(x,y,delta.round(6))
check(pivot(cuts[2],M,-90),cuts[4]);check(pivot(cuts[4],M,-90),cuts[6])
for o1,o2,label in [(M,M,'M M'),(plan(H),plan(T),'H T'),(plan(T),plan(H),'T H'),(plan(H),plan(H),'H H')]:
    a=pivot(cuts[2],o1,-90);b=pivot(a,o2,-90)
    check(pivot(pivot(b,o2,90),o1,90),cuts[2])
    log('two quarter turns',label,joint=a,end=b,correction=cuts[6]-b)
    print(label,a,b,cuts[6]-b)
w=json.load(open('priv/grounding/eighteenth/civic-registration.json'))['wedgings']
floor=v(json.load(open('priv/grounding/eighteenth/configurationings.json'))['things']['gallery-floor']['paths'][0])
A=v([3.,0,-2.0875]);J=A-1.75*v([0,0,1])
for label,pt in [('vertical',A),('45 extension',J),('rotate vertical',pivot(A,M,-90)),('twice',pivot(A,M,-180)),('rotate extension',pivot(J,M,-90)),('prior of extension',pivot(J,M,90))]:
    accepted=[]
    for j,item in enumerate(w,1):
        a,b,c=v(item['floor'][:3])
        x,y=np.linalg.lstsq(v([b-a,c-a]).T,pt-a,rcond=None)[0]
        if min(x,y,1-x-y)>=-1e-10:accepted.append([j,x,y,1-x-y])
    margin=min(min(pt[i]-min(floor[:,i]),max(floor[:,i])-pt[i]) for i in (0,2))
    log('theatre',label,point=pt,wedges=accepted,finite_floor_plan_margin=margin)
    print(label,pt,accepted,margin)
q=pts[1];segment=plan(q-pts[8]);u=plan(T-pts[8])@segment/(segment@segment)
log('chord',1,t=u,nearest=norm(plan(pts[8]-T)+u*segment),radial=norm(plan(q-H))-norm(plan(T-H)))
for dx in [-.005,0,.005]:
    p=q+[dx,0,0];print('perturb',dx,swing(p));log('held TABLE',dx,target=p,trial=swing(p))
for test in [-1e-12,0.,1e-12]:log('branch',test,sense=1 if test>=0 else -1)
for row in slices:
    o,e=map(v,row['sight'])
    for y in ([1.275,1.17,1.23,1.32] if row['index']==3 else [1.275]):
        target=e+(y-1.275)*U;d=target-o
        hits=[]
        for sign,face in zip([-1,1],stock['cb:glass']['bounds']):
            t=(face[2]-o[2])/d[2];p=o+t*d
            check(p-t*d,o)
            hits.append([sign,t,p,sign*unit(d)[2],min(p[0]-2.2,3.8-p[0],p[1]-1.75,3.05-p[1]),0<=t<=1])
        log('bellows',row['angle'],datum=y,target=target,section=row['section'],basis=row['basis'],hits=hits,stock=firstbox(o,target),monitor=row['nativeOcclusion'])
        print('glass',row['angle'],y,[round(j[2][1],9) for j in hits])
for side,mode,n,outline in navs:
    assert n['actual_debit']==n['receiving_support']==n['carried_loop']==None
    check(v(n['floor']['surface'])+n['inverse'],n['preceding']['surface'])
    h=n['purchase']['halves'];check(h[0]['endpoints'][1],h[1]['endpoints'][0])
    assert [x['office'] for x in h]==['human-retained','cob-toward-finger']
    assert h[0]['endpoints'][1]!=h[0]['endpoints'][0] and not outline['segment_receives']
    log('nav',side+mode,frame=n,outline=outline)
# Controls are detached comparisons on emitted operands. Never change the application.
for across,y,z in [(.02,0,0),(.06,.02,.03),(.02,.03,.04),(.04,0,0)]:
    ratio=4.6/(1.5-z)
    hits=[]
    for dx,dy in [(0,0),(.15,-.1),(-.15,-.1),(-.15,.1),(.15,.1)]:
        x,h=(dx-across)*ratio,.605+(dy+y)*ratio
        hits.append([x,h,min(.42-abs(x),1.025-abs(h))])
    assert hits[0][-1]>0 and hits[2][-1]<0 and hits[3][-1]<0
    log('adverse /01',str([across,y,z]),depth=-3.1-z,hits=hits,ratio=ratio,projected_width=.3*ratio,minimum_axial_distance=.3*4.6/.84)
    print('corners',across,y,z,[round(r[-1],9) for r in hits])
for i,point in pts.items():
    x=[T+(point-T)*((Y-T[1])/(point[1]-T[1])) for Y in [3.02,3,2.98]]
    radii=[norm(plan(p-T)) for p in x]
    log('TABLE slab',i,cuts=x,radii=radii,solid=min(radii)>.32 and max(radii)<1.5*math.cos(math.pi/16),bore=max(radii)<.32)
for trial in [0,1]:
    o,to=map(v,slices[trial]['sight'])
    d=unit(to-o)
    for label,q in [('center',v([6.,3,-2])),('near nominal rim',v([6.,3,-2])+1.5*unit(plan(H-T)))]:
        a=q-o
        log('TABLE edge trial',str([label,trial]),target=q,angle=math.degrees(math.acos(unit(a)@d)),axis_distance=norm(a-(a@d)*d),depth=a@d)
for i,j in [(2,3),(3,2),(2,2),(3,3)]:
    o,q=map(v,slices[i]['sight']);plane=v(slices[j]['opening'])
    t=(plane[0,2]-o[2])/(q-o)[2];p=o+t*(q-o)
    margin=min(np.minimum(p-plane.min(0),plane.max(0)-p)[:2])
    log('aperture cross',str([12*i,12*j]),hit=p,margin=margin,t=t)
    print('swap',i,j,t,margin)
n=navs[0][2];half=n['purchase']['halves'];f0,f1=v(half[0]['endpoints']);f2=v(half[1]['endpoints'][1])
for tag,path in [('prepared',[f0,f1,f2]),('reversed',[f2,f1,f0]),('duplicate',[f0,f1,f0]),('wrong bearing',[f0,f1,2*f1-f2])]:
    log('chain',tag,path=path,developed=sum(norm(y-x) for x,y in zip(path,path[1:])),chord=norm(path[-1]-path[0]),same_order=bool(np.array_equal(path,[f0,f1,f2])),receipt=None)
for side,mode,n,_ in navs:
    u=U if side=='A' else Z@U
    err=v(n['offset'])-.07*u
    log('wrong floor',side+mode,vertical_only_residual=err,length=norm(err),reverse=bool(np.allclose(v(n['offset'])+n['inverse'],0)),debit=None)

for path,count in zip(sys.argv[1:],[16,16,4],strict=True):
    lines=Path(path).read_text().splitlines()
    responses=[json.loads(l) for l in lines if l.startswith('{')]
    assert len(responses)==count+1 and responses[-1]['circuit']
    for r in responses[:-1]:
        assert r['build']==cut and r['fileRetained'] and r['inverse'] and r['turn']==0
        assert 'finite segment MISS' in r['outline']
        log('ordinary',r['owner'],**r)
    seen=[json.loads(l[5:]) for l in lines if l.startswith('VISIT')]
    if count==16:assert [x['index'] for x in seen]==[2,4,6,4,2,8,1,2,1,8,2,3,4,5,6,7,8,1,2,1,8,7,6,5,4,3,2]
    for x in seen:
        if x['same']:assert all(x['same'])
        check(v(x['cam']).reshape(4,4).T,cams[x['index']])
        log('visit',x['index'],**x)
with Path(__file__).with_suffix('.csv').open('w') as file:
    csv.writer(file,lineterminator=chr(10)).writerows([['comparison','source','signed readings'],*ledger])
