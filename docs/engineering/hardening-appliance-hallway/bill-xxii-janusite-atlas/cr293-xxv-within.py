"""From compiled 901a44e9, supply the capture's stdout as argument one."""
import csv, json, subprocess, sys
from math import dist, sin, cos, radians, hypot, acos, degrees
from pathlib import Path
code="""alias PublicSituationMachineTurnZero.Architecture.{AtRestScene,AtRestConjoint,BoundedStageOne,HelicalNext,CardMotor,CardThreshold,AtRestGalleryCourse,InscriptionResolution,CubicalFaceRegistration,AtRestRoomingSequence}
alias PublicSituationMachineTurnZero.Workshop.OneCubicalDoorway
scene=AtRestScene.read()
sources=Map.new(scene.things,&{&1.id,&1})
cards=CardMotor.initial()
context=BoundedStageOne.context("fixture",scene.geometry_revision,"disposable signed Groundward Holding",%{turn: 0},cards)
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
for i <- 0..9, s <- ~w(A B), do: nil=CardMotor.nav_regard(i,s).cob_course
g=AtRestGalleryCourse.read(cards)
bodies=Map.new(~w(B A),fn s ->
 read=AtRestConjoint.read(cards,sources,s,%{folder: nil,file: nil},HelicalNext.reference(),context)
 b=read.tupleship.gallery_handle.bodies
 nil=b.supported_world_join
 nil=b.b.mounted_pose
 {s,%{a: b.a.landmarks,local: b.a.local_landmarks,b: b.b.presented_landmarks,bearing: g.charts[s].tuple[if(s=="B",do: "ROOMING/05",else: "ROOMING/01")].bearing}}
end)
cs=for c <- InscriptionResolution.curved_cages(), do: [c["id"],c["allocation"],c["native"]["ribbon"],CubicalFaceRegistration.read(c,"A")]
IO.puts Jason.encode!([bodies,cs,OneCubicalDoorway.unit_half_extent(),CardThreshold.source()["seam"]["halfSections"]])"""
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='901a44e96e7cf1273101d68d0ddd0aca0a58029d'
bodies,cages,half,h=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
lines=Path(sys.argv[1]).read_text().splitlines()
b,ub,a,ua=json.loads(next(l[4:] for l in lines if l.startswith('PAIR')))
assert json.loads(lines[-1])['returned']
rows=[['comparison','source or office','measurements (native EX-TENTS unless labelled)']]
def row(name,key,**fields):
    rows.append([name,key,json.dumps(fields,ensure_ascii=False)])
def at(p,t,v):return [x+t*y for x,y in zip(p,v)]
def dot(p,v):return sum(x*y for x,y in zip(p,v))
def diff(p,q):return at(p,-1,q)
def unit(v):return [x/hypot(*v) for x in v]
def B(p):return [p[0]+3,p[2]+5.02,.4-p[1]]
def A(p):return [p[0]-3,.4-p[2],p[1]-5.02]
def centered(r):return r['passage']['centered']
c=centered(a)
p,d=c['center'],c['direction']
for r in (a,b,ua,ub):
    z=centered(r)
    assert r['occasion']==1 and r['actual']==None and z['material_marks']==z['supported_receipt']==None
    assert z['before']['line']==z['after']['line'] and z['stanchion']['before']==z['stanchion']['after']
    for k in ['here','center','across']:
        assert dist(c[k] if r['chart']=='A' else B(c[k]),z[k])<1e-12
    row('same YT /05 occasion 1',r['chart']+z['office'],line=z['before']['line'],post=z['stanchion']['before'],table=r['table']['marks'][0],preview=r['preview'])
for i in [-500,-50,-45,-20,-5,0,5,20,45,50,500]:
    v=at(p,i/1000,d)
    assert dist(v,A(B(v)))<1e-12
    row('axis',i,address=.5+i/1000,A=v,B=B(v),inverse=dot(diff(A(B(v)),p),d))
key=('FT','B','/05',1,a['station']['id'],'YT','halfSections/1',tuple(d),tuple(p))
pieces=[(key,-5,0),(key,0,5)]
def recover(parts):
    left,right=-50,50
    for i,(owner,l,r) in enumerate(parts):
        if owner!=key or (l,r)!=((-5,0),(0,5))[i]:return None
        if i==0:left+=r-l
        else:right-=r-l
        row('BACK accounting only',i,outer=[left,right],removed=[l,r])
    return left,right
assert recover(pieces)==(-45,45)
for bad in [pieces[::-1],pieces[:1]*2,[(key[:-1],-5,0),pieces[1]]]:
    assert recover(bad)!=(-45,45)
n=c['seam']['square_normal']
assert n==[0,1,0]
def cut(o,v,w,tag):
    k=dot(n,v)
    if abs(k)<1e-8:
        row(tag,w,incidence=k,refusal='parallel' if not k else 'grazing')
        return False
    ok=True
    for side in (1,-1):
        t=(side*w/2-dot(diff(o,p),n))/k
        q=at(o,t,v)
        rim=2-max(abs(q[i]-p[i]) for i in (0,2))
        ok &= min(rim,.5-abs(t))>=0
        row(tag,w,side=side,t=t,outwardDot=side*k,A=q,B=B(q),rim=rim,end=.5-abs(t),travel=w/abs(k),authority=None)
        if tag=='normal' and w==.04:
            assert dist(c['seam']['faces'][int(side>0)]['incidence']['point'],q)<1e-12
    return ok
for w in [.01,.04,.09,.1]:
    assert cut(p,d,w,'normal') and cut(p,[-x for x in d],w,'reverse')
    for o,v,t in [(p,[1,0,0],'parallel'),(p,unit([1,1e-10,0]),'grazing'),(at(p,3,[1,0,0]),d,'outside')]:
        assert not cut(o,v,w,t)
u=h[1]['path'][-2]
v=h[2]['path'][1]
assert p==h[1]['path'][-1]==h[2]['path'][0]
assert max(dist(unit(diff(y,x)),d) for x,y in [(u,p),(p,v)])<1e-12
path=h[0]['path']+h[1]['path'][1:]+[v]
length=sum(map(dist,path,path[1:]))
assert abs(length-1-dist(p,v))<1e-12
row('mesh','first node past ONE',previous=u,next=v,chord=dist(u,v),incoming=dist(u,p),outgoing=dist(p,v),left=dist(u,p)-.045,right=dist(p,v)-.045,axial=length-1-.055,normalBudget=length-1-.045-.01/abs(d[1]))
for y in sorted(set([i/1000 for i in range(1170,1321,5)])):
    t=(y-p[1])/d[1]
    row('elevation',y,down=1.75-y,vertical=[3,y,p[2]],axis=at(p,t,d),t=t,end=.5-abs(t),protected=[3,y,-2.5])
for s,sign in [('A',1),('B',-1)]:
    m=bodies[s]['local' if s=='A' else 'b']
    S=m['sacral']
    def pitch(q,angle):
        x,y,z=diff(q,S)
        r=radians(sign*angle)
        return at(S,1,[x,y*cos(r)-z*sin(r),y*sin(r)+z*cos(r)])
    for deg in [0,-45,45]:
        x,y=[pitch(m[k],deg) for k in ('Lhip','Rhip')]
        assert dist(pitch(x,-deg),m['Lhip'])<1e-12 and dist(pitch(y,-deg),m['Rhip'])<1e-12
        line=unit(diff(y,x))
        mid=at(x,.175,line)
        plan=[mid[0],0,mid[2]]
        radius=hypot(*plan)
        if not deg:assert abs(radius-.092476858445)<1e-12
        row('owner local '+s,deg,seat=m['seat'],S=S,XT=x,YT=y,d=line,rise=y[1]-x[1],mid=mid,plan=radius,delta=radius-.09,minus=at(plan,-.01,unit(plan)),plus=at(plan,.01,unit(plan)))
        for level in [.23,mid[1]]:
            for offset in [-.02,-.005,0,.005,.02]:
                t=(level+offset-mid[1])/line[1] if abs(line[1])>1e-10 else None
                row('hip '+s,deg,level=level,offset=offset,dot=line[1],t=t,end=None if t is None else .175-abs(t),hit=None if t is None else at(mid,t,line))
l=bodies['A']['bearing']
i,j,k=bodies['B']['bearing']
r=[i,-k,j]
total=at([0]*3,.045,at(l,1,r))
row('survey','01/05',a=l,b=r,error=degrees(acos(-dot(l,r))),sum=total,length=hypot(*total))
assert len(cages)==25 and half==.5
for name,box,ribbon,read in cages:
    assert box==[[-half,half]]*3 and len(read['faces'])==34
    for f in read['faces']:
        assert f['inverse_residual']<1e-10 and len(f['ordered_four'])==4
        row('cage',f['id'],corners=f['ordered_four'],normal=f['normal'],inverse=f['inverse_residual'])
    for t in read['toes'].values():
        f=next(j for j in read['faces'] if j['id']==t['face'])
        uvw=[dot(diff(t['point'],f['center']),v) for v in f['basis']]
        row('toe',t['face'],point=t['point'],uvw=uvw,margin=.5-max(map(abs,uvw[:2])),address=t['material_address'])
with Path(__file__).with_suffix('.csv').open('w') as out:csv.writer(out,lineterminator=chr(10)).writerows(rows)
