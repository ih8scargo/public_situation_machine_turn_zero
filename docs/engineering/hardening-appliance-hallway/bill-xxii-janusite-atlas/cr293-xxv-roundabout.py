"""Run from the clean compiled executable. Read B first, then cross-check A."""
import csv,json,math,subprocess
from pathlib import Path
import numpy as np
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='9f79a063ed02c470a9c7cd60a6479abac827c913'
code="""alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard,ProjectioningManifold,CollarRegistration,CardRelationings,CardThreshold,CardMotor,AtRestGalleryCourse,TheatreStanding,Computatorium,ClaspedSections,CivicInstrument,AtRestFiveStations}
[p|_]=InauguralComingAboard.pockets(InauguralComingAboard.prepared())
plane=ProjectioningManifold.receiving(p,[0,0],0,ProjectioningManifold.inherited_plane(nil))
pair=for side <- ~w(B A), do: CollarRegistration.prospective(%{"plane"=>plane},%{"nativePin"=>CardRelationings.source()["seat"]},side)
g=AtRestGalleryCourse.read(CardMotor.initial())
alias PublicSituationMachineTurnZero.Architecture.{AtRestFirstTouch,AtRestStagePlate,AtRestInauguralHolding,SeatEqualization,CageCensus}
m=AtRestStagePlate.first_touch_monitor()
reads=for uv <- [[0.25,0.5],[0.75,0.5]] do
 {:ok,t}=AtRestFirstTouch.capture(%{"sequence"=>0},%{"mode"=>"pointer","viewport"=>uv,"origin"=>m.eye,"ray"=>[0,0,1],"monitor"=>m.source},"detached")
 regs=AtRestInauguralHolding.registrations(t,SeatEqualization.read(CardMotor.initial()))
 nil=List.last(regs["pair"])["authoredOccurrence"]
 [uv,t["presentation"]["uv"],regs["screen"]["presentedPoint"]["B"]]
end
cells=CageCensus.inventory()
faces=for cell <- cells, f <- cell["faces"] do
 nil=f["office"];nil=f["seam"];nil=f["stitch"]
 [f["id"],f["originB"],f["basisB"],f["opposite"],f["interface"]]
end
IO.puts Jason.encode!([reads,faces,pair,g.charts,TheatreStanding.referent("projectioning-cross"),Computatorium.reference().bar,ClaspedSections.valve(),CivicInstrument.source()["registration"]["inscription"]["letters"],PublicSituationMachineTurnZero.Architecture.AtRestStationRegistration.ring("B").stations,PublicSituationMachineTurnZero.Architecture.ThereHereRegard.detent_reference("B")])"""
reads,faces,pair,g,two,bar,valve,letters,ring,detent=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
v=np.asarray
norm=np.linalg.norm
def check(x,y):np.testing.assert_allclose(x,y,atol=1e-10,rtol=0)
L=v([[1,0,0],[0,0,1],[0,-1,0]])
def A(p):return (v(p)-[3,5.02,.4])@L
def B(p):return v(p)@L.T+[3,5.02,.4]
rows=[]
def save(name,p,**kw):
 p=v(p);check(A(B(p)),p)
 rows.append(dict(name=name,A=p,B=B(p),**kw))
def rot(d,k):
 a=math.radians(d);x,y,z=k
 m=v([[0,-z,y],[z,0,-x],[-y,x,0]])
 return np.eye(3)+math.sin(a)*m+(1-math.cos(a))*m@m
X,Y,Z=np.eye(3)
b,a=[p['cupToCollar'] for p in pair]
C,U,Q,S,R=map(lambda key:v(b[key]),['collar','cup','transported','purchases','collarBasis'])
V=v(pair[0]['valve']['nativeThrough']['valve']['intersection'])
check(np.linalg.det(R),1);check(R@R.T,np.eye(3))
D=v(b['cupBasis'])
back=U+(Q-C)@R.T@D
check(back,S);check(A(back),a['purchases']);check(A(Q),a['transported'])
for j in range(4):save('Purchase '+str(j+1),A(Q[j]),inverse=A(back[j]))
u,h,n=R
local=(V-C)@R.T
gap=local[2]-.2
P=V-gap*n
N=C+np.clip(local,[-.48,0,.2],[.48,.22,.2])@R
check(N,Q[1]);check(h@n,0)
print('local, signed gap, near, min, radius bound',local,gap,A(N),norm(V-N),norm((V-C)[:2])-.52)
save('Exit and normal foot and nearest finite',A([V,P,N]),local=local,miss=norm(V-N))
for name,rr,cc,qq in [('original',R,C,Q),('reverse normal',R*[ [1],[1],[-1]],C,Q),('wrong axis',D,C,Q),('common origin',R,U,Q),('exchanged 1/2',R,C,Q[[1,0,2,3]]),('repeat depth',R,C+.2*n,Q),('stock axis as normal',v([u,h,b['nativeCollarAxis']]),C,Q)]:
 ret=U+(qq-cc)@rr.T@D
 err=norm(ret-S,axis=1).max()
 if name!='original':assert err>.01
 save(name,A(ret),orderedError=err,hand=np.linalg.det(rr))
 print(name,err)
root=Path('docs/architecture/inspectioning')
stock=json.load(open(root/'machine-atlas/source-world.json'))['stock']
def hits(o,d,end):
 out=[]
 for key,part in stock.items():
  lo,hi=v(part['bounds']);start=0.;stop=end
  for x,y,z,k in zip(lo,hi,o,d):
   if abs(k)<1e-12:
    if not x<=z<=y:stop=-1
   else:
    t,s=sorted(((x-z)/k,(y-z)/k));start=max(start,t);stop=min(stop,s)
  if start<=stop:out.append([start,stop,key])
 return sorted(out)
rays={};fold={}
for i in range(1,9):
 key='ROOMING/0'+str(i);r=g['B']['tuple'][key]
 d=v(r['bearing'])@L;eye=A(r['eye']);rays[i]=d
 check(d,g['A']['tuple'][key]['bearing'])
 if i==1:check(n@L,d)
 pts=A([p['point'] for p in r['pockets']]);check(pts,eye+v([[1.5],[3.228035085019828]])*d)
 table=A(r['table']['origin'])
 for kind,o,f in [('Eye',eye,d),('Table to TWO',table,v(r['table_pockets'][1]['forward'])@L)]:
  shape=A([V,U,C,*Q])
  depths=(shape-o)@f
  paths=[]
  for pt in pts:
   seg=pt-o;paths.append(hits(o,seg/norm(seg),norm(seg)))
  save(key+' '+kind,pts,origin=o,bearing=f,depthsValveCupCollar1234=depths,pocketBounds=paths,opposite=(i+3)%8+1,flanks=[(i+2)%8+1,(i+4)%8+1])
  print(i,kind,depths.round(3).tolist(),[[s[2] for s in p] for p in paths])
 limits=[(edge-eye[j])/d[j] for j,edge in [(0,1.5),(0,7.5),(2,-5.5),(2,.5)]]
 point=eye+min(k for k in limits if k>0)*d
 save(key+' envelope',point)
 if i in (4,5,6):
  axis,angle=(Z,-90) if i!=6 else (X,90)
  hinge=point-1.63*Y
  fold[i]=hinge+rot(angle,axis)@(point-hinge)
  for name,k,ang,c in [('right',axis,angle,hinge),('wrong sign',axis,-angle,hinge),('wrong axis',Y,angle,hinge),('shift',axis,angle,hinge+.01*Y)]:
   ret=c+rot(-ang,k)@(fold[i]-c)
   err=norm(ret-point)
   if name=='right':check(ret,point)
   else:assert err>.01
   save(key+' '+name,ret,orderedError=err,fold=fold[i])
print(fold)
H=v([3,0,-3]);line=fold[4];r=rays[2]
for angle in [0,97.125016]:
 ray=rot(-angle,Y)@r
 depth=.13/ray[0];q=H+depth*ray
 print('TWO',angle,q,depth)
 save('TWO '+str(angle),H+rot(angle,Y)@(q-H),depth=depth)
for i in [2,4,6,7,8]:
 d=rays[i];plane=line-Z*((line-H)@d)/d[2]
 print('transverse',i,plane)
 save('Transverse '+str(i),plane,depths=(v([fold[4],fold[5]])-H)@d)
check(norm(fold[4]-fold[5]),2.4)
section=v(valve['station_section']).mean(0)
for p in [section,A(V)]:
 lifted=p+rot(90,Z)@(.13*X);check(rot(-90,Z)@(lifted-p),.13*X)
 save('Independent local lift',lifted,inverse=p)
save('TWO and working Bar',[two,*bar])
check(detent['forward'][::-1],detent['inverse'])
save('E return',A(detent['inverse']))
for letter in letters:
 save(letter['id'],[p['point'] for p in letter['samples']],letter=letter['letter'],boundary=letter['index']+1)
rise=json.load(open(root/'one-working-machine/register.json'))['deformationTrial']
for j,station in enumerate(range(24,29)):
 row=next(s for s in ring if s['address'][1]==station)
 check(row['azimuth']-270,j*11.25)
 save(row['id'],A(row['point']),sample=48-3*j,relative=j*11.25,helix=j/32,trial=rise[j],comparison=[9,8,8,7,7][j])
# Native returns
print(reads)
check(reads[0][2],reads[1][2])
check(reads[0][1],reads[1][1])
index={f[0]:f for f in faces}
assert len(index)==3072 and sum(f[3] is None for f in faces)==384
for name,o,axes,opp,iface in faces:
 check(np.linalg.det(axes),1)
 if opp:
  _,other,mate,reverse,same=index[opp]
  assert same==iface and reverse==name
  check(o,other);check(v(axes)@v(mate).T,np.diag([1,-1,-1]))
 save(name,A(o),basisB=axes,opposite=opp,interface=iface)
for k in range(4):
 edge=Q[(k+1)%4]-Q[k]
 check(np.cross(edge,V-Q[k])@n,np.cross(edge,P-Q[k])@n)
print('to foot',A(P),'finite bound',norm(V-N)-.28,'center trial',norm(V-Q.mean(0)),(Q.mean(0)-V)@n/norm(V-Q.mean(0)))
for cam in g['B']['tuple'].values():
 for j,tab in enumerate(cam['table_pockets']):
  assert tab['cut']=='finite_hit' and tab['obstruction'] is None
  check(v(tab['origin'])+tab['depth']*v(tab['forward']),tab['target'])
  save(cam['door']+' Table '+str(j+1),A([tab['origin'],tab['target']]),depth=tab['depth'],basisB=tab['axes'])
def encode(x):return json.dumps(x,default=lambda a:a.tolist(),ensure_ascii=False)
with Path(__file__).with_suffix('.csv').open('w') as f:
 w=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for row in rows for k in row)),lineterminator=chr(10));w.writeheader()
 for row in rows:w.writerow({k:encode(z) if k!='name' else z for k,z in row.items()})
# Linked projections, using the same B operands and fixed scales.
parts=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1100 656" width="1100" height="656" style="font-family:Arial,sans-serif"><rect width="1100" height="656" fill="#faf9f4"/>']
ink='#183047';teal='#006754';rust='#ac391d';gray='#627384'
def label(x,y,s,c=ink,size=16):
 parts.append(f'<text x="{x}" y="{y}" fill="{c}" font-size="{size}">{s}</text>')
def line(a,b,c=ink,w=2,d='none'):
 parts.append(f'<line x1="{a[0]}" y1="{a[1]}" x2="{b[0]}" y2="{b[1]}" stroke="{c}" stroke-width="{w}" stroke-dasharray="{d}"/>')
def mark(p,s,dx,dy,c=ink):
 x,y=p;parts.append(f'<circle cx="{x}" cy="{y}" r="4" fill="{c}"/>');label(x+dx,y+dy,s,c,15)
label(42,40,'31    /    ROUNDABOUT GALLERY                                     B FIRST    •    TURN ZERO',teal,18)
label(42,83,'Where the Valve misses the Sailcloth',ink,30)
line((42,103),(1054,103),gray,1)
label(42,139,'01    /    Receiver plane',teal,20)
label(42,164,'Horizontal along the lower edge   •   Up along −Z′',gray)
def front(p):
 x,y,_=(p-C)@R.T
 return v([198+305*x,292-305*y])
for j in range(4):
 line(front(Q[j]),front(Q[(j+1)%4]),teal,4)
 mark(front(Q[j]),str(j+1),-19 if j in [0,3] else 8,17 if j<2 else -10)
line(front(N),front(P),rust,2,'6 4');mark(front(P),'Normal foot',-95,25,rust)
line(front(N),[front(P)[0],292],gray,1)
label(419,278,'1.343373 beyond edge',rust);label(87,265,'Finite Cloth   .96 × .22',teal)
label(42,386,'02    /    Depth at the Valve',teal,20)
def side(p):
 _,y,z=(p-C)@R.T
 return v([342+520*z,524-520*y])
line(side(V),side(P),rust,2,'6 4');line(side(N),side(Q[2]),teal,5)
line(side(V),side(V+.28*h),ink,3)
mark(side(V),'Exit',-42,6);mark(side(V+.28*h),'/17',-40,4)
mark(side(P),'Foot',10,6,rust);mark(side(N),'Lower edge',10,3,teal)
label(222,553,'Gap  .490234',rust);label(42,618,'The archived path rises .280 parallel to the face. Projection loses depth.',gray)
line((804,123),(804,614),gray,1)
label(831,139,'03    /    Folded course',teal,20)
label(831,164,'A  •  X = 3.13',gray)
def folded(z):return [858,210+145*(-z-2.61)]
line(folded(-2.61),folded(-2.7),rust,2,'4 3');line(folded(-2.7),folded(-5.1),teal,4)
for z,name,dy in [(-2.61,'TWO   −2.61',-8),(-2.7,'FOUR   −2.70',14),(-3.87,'SIX   −3.87',5),(-4.43,'EIGHT   −4.43',5),(-5.1,'FIVE   −5.10',5)]:
 mark(folded(z),name,15,dy)
label(875,311,'1.17',teal);label(875,438,'.56',teal);label(875,530,'.67',teal)
label(831,618,'Detached   •   EX-TENT',gray)
Path(__file__).with_suffix('.svg').write_text(''.join(parts)+'</svg>')
