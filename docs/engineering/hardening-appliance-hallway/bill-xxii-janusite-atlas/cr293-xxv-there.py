"""Station 31. Run from the pinned compiled dev checkout. Geometry and refusal tests only."""
from pathlib import Path
import numpy as np
import json,subprocess,csv,math
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='cea38e4369b313af2f4eaf72f8e05163a5827d22'
code="""alias PublicSituationMachineTurnZero.Architecture.{AtRestStationRegistration,AtRestGalleryCourse,CardMotor,CardThreshold,HelicalNext,AtRestFirstTouch,AtRestStagePlate,Computatorium}
r=AtRestStationRegistration.ring("B")
nil=r.physical_join
g=AtRestGalleryCourse.read(CardMotor.initial()).charts
h=HelicalNext.reference()
{:ok,t}=AtRestFirstTouch.capture(%{"sequence"=>0},nil,"prepared")
alias PublicSituationMachineTurnZero.Architecture.AtRestPipeFaces
faces=for id <- (Enum.map(r.faces,& &1.address) ++ r.additional_face_addresses),do: AtRestPipeFaces.occurrence(id)
IO.puts Jason.encode!([faces,r,g["B"].roundabout,g["A"].roundabout,CardThreshold.source()["seam"],t["chaining"],Enum.map(h.roundabout.spatial,& &1.a),Computatorium.native_world()["stock"],AtRestStagePlate.standing_cob(CardMotor.initial(),"A")])"""
faces,ring,B,A,seam,seat,helix,stock,mark=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
v=np.asarray
norm=np.linalg.norm
def unit(d):return d/norm(d)
def check(x,y):np.testing.assert_allclose(x,y,atol=1e-10,rtol=0)
def across(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def native(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
rows=[]
def add(label,p,**kw):
 check(native(across(p)),p)
 rows.append(dict(test=label,A=p,B=across(p),**kw))
def length(p):return norm(np.diff(p,axis=0),axis=1).sum()
def frame(d):
 x=unit(d);y=unit(np.cross([0,1,0],x));z=np.cross(x,y)
 M=v([x,y,z]);check(M@M.T,np.eye(3));check(np.linalg.det(M),1);return M
def plane(q,o,d):
 a,b,c,e=v(q);u=unit(b-a);n=unit(np.cross(b-a,e-a));w=np.cross(n,u)
 check((c-a)@n,0)
 den=d@n
 if abs(den)<1e-11:return None
 t=(a-o)@n/den;p=o+t*d
 margin=min(np.cross(unit(y-x),p-x)@n for x,y in zip(q,np.roll(q,-1,axis=0)))
 return [t,den,margin,p]
def intervals(p):
 total=0;out=[]
 for a,b in zip(p,p[1:]):
  d=unit(b-a)
  for k,box in stock.items():
   t=0;end=norm(b-a)
   for lo,hi,o,s in zip(*box['bounds'],a,d):
    if abs(s)<1e-12:
     if not lo<=o<=hi:end=-1
    else:
     i,j=sorted(((lo-o)/s,(hi-o)/s));t=max(t,i);end=min(end,j)
   if t<=end:out.append([k,total+t,total+end])
  total+=norm(b-a)
 return out
cloth=native(B['collar']['comparison']['collarSection'])
check(cloth,A['collar']['comparison']['collarSection'])
for a,q,b in B['collar']['ordered']:check(a,b)
gap=B['collar']['comparison']['planeSeparation']
check(gap,-.49023398720124556)
def nearest(o):
 a,b,c,e=cloth
 return a+sum(np.clip((o-a)@k/(k@k),0,1)*k for k in (b-a,e-a))
def course(name,o,d):
 M=frame(d);path=v([o,o+M[0]])
 local=(cloth-o)@M.T;check(o+local@M,cloth)
 p=plane(cloth,o,M[0]);near=nearest(o)
 check(path[-1]-M[0],o)
 cuts=[]
 for f in faces:
  hit=plane(v(f['corners']),o,M[0])
  if hit and 1e-10<hit[0]<=1 and hit[2]>=-1e-9:cuts.append([hit[0],f['id'],hit[1],hit[2]])
 cuts.sort()
 print(name,'near',round(norm(near-o),8),'plane',None if p is None else np.round(p[:3],7),'pipe',cuts[:1],'boxes',intervals(path)[:1])
 add(name,path,frame=M,nearest=near,minDistance=norm(near-o),clothLocal=local,clothCut=p,pipe=cuts,stock=intervals(path))
 return M
edges=ring['edges'];assert len(faces)==200
s,t=native([edges[7]['offset']['from'],edges[7]['offset']['toward']])
check([s,t],[r['reference'] for r in A['stations'][-2:]])
check(t+v(edges[7]['offset']['reciprocal'])[[0,2,1]]*[1,-1,1],s)
P,T=[v(row['trial']) for row in A['stations'][-2:]]
for name,path in [('pipe 27 to 28',[s,t]),('trial 27 to 28',[P,T]),('L7 samples 39 to 36',helix[36:40][::-1])]:
 p=v(path);add(name,p,developed=length(p),chord=norm(p[-1]-p[0]),inverse=p[::-1])
 print(name,length(p),norm(p[-1]-p[0]))
M=course('28 inherited edge',t,t-s)
course('28 reversed',t,s-t)
course('28 trial',T,T-P)
course('28 smooth tangent comparison',t,[1,0,1])
course('28 next edge',t,native(edges[8]['offset']['toward'])-t)
course('L7 sample 36',v(helix[36]),v(helix[36])-helix[37])
# Unsigned local targets have no effect on the native apparatus.
def face(o,F,d):
 return o+v([[d,-.1,-.1],[d,.1,-.1],[d,.1,.1],[d,-.1,.1]])@F
for name,x,flip,side in [('positive',.75,False,1),('start',0,False,1),('end',1,False,1),('over',1.001,False,1),('behind',-.1,False,1),('wrong face',.75,True,1),('wrong direction',.75,False,-1)]:
 q=face(t,M,x)
 if flip:q=q[::-1]
 distance,inc,margin,hit=plane(q,t,side*M[0])
 ok=distance>1e-10 and distance<=1+1e-10 and inc>0 and margin>1e-10
 assert ok==(name in ['positive','end'])
 check(hit-distance*side*M[0]+s-t,s)
 add('detached '+name,q,clothCut=[distance,inc,margin,hit],geometricOnly=ok)
# Two consecutive HALF sections. Their extent field is cumulative.
h=[v(row['path']) for row in seam['halfSections']]
for a,b in zip(h,h[1:]):check(a[-1],b[0])
for i,p in enumerate(h[:4]):
 check(length(p),.5)
 add('SEAM '+str(i),p,developed=length(p),chord=norm(p[-1]-p[0]),tangent=unit(p[-1]-p[-2]),stock=intervals(p),inverse=p[::-1])
 print('SEAM',i,p[-1],norm(p[-1]-p[0]),unit(p[-1]-p[-2]),intervals(p))
old=np.vstack([h[0],h[1][1:]]);new=np.vstack([h[2],h[3][1:]])
for label,p in [('parent curved',old),('successor curved',new),('parent seated',v(seat['A']))]:
 check(length(p),1);print(label,norm(p[-1]-p[0]),norm(nearest(p[-1])-p[-1]))
 add(label,p,developed=length(p),chord=norm(p[-1]-p[0]),inverse=p[::-1])
course('SEAM terminal tangent',old[-1],old[-1]-old[-2])
course('seated terminal tangent',v(seat['A'][-1]),[1,0,0])
print('joint mismatch',norm(h[0][-1]-seat['A'][1]),'start mismatch',norm(h[0][-1]-s),'end mismatch',norm(old[-1]-t))
print('S T tangent',s,t,M)
print('turn at SEAM',unit(new[1]-new[0])@unit(old[-1]-old[-2]))
assert seat['actualJoint'] is None and not mark['pointer_elected']
def pipe_hits(path):
 out=[];prior=0
 for a,b in zip(path,path[1:]):
  for face in faces:
   res=plane(face['corners'],a,unit(b-a))
   if res and 1e-10<res[0]<=norm(b-a)+1e-10 and res[2]>=-1e-10:
    out.append([prior+res[0],face['id'],res[1],res[2]])
  prior+=norm(b-a)
 return sorted(out)
for tag,path in [('27→28',v([s,t])),('trial 27→28',v([P,T])),('28→27',v([t,s])),('curved',old),('successor',new)]:
 cuts=pipe_hits(path);print(tag,cuts[:2]);add(tag+' boundary',path,pipe=cuts)
# Positive control with an explicitly detached face before first pipe contact.
f=face(t,M,.125)
for direction in [1,-1]:
 q=f[::direction];dist,inc,margin,H=plane(q,t,M[0])
 check(dist,.125);check(inc,direction)
 assert not pipe_hits(v([t,H])) and not intervals([t,H])
 check(H-dist*M[0]-(t-s),s)
 add('clear synthetic '+str(direction),q,clothCut=[dist,inc,margin,H],geometricOnly=inc>0)
# Receiver-local inverse for the complete next ONE, with no placement of either endpoint.
O=old[-1];D=frame(old[-1]-old[-2]);check(unit(new[1]-new[0]),D[0])
local=(new-O)@D.T
check(O+local[::-1]@D,new[::-1]);check(O+local[0]@D,old[-1])
travel=0
for x,y in zip(new,new[1:]):
 d=unit(y-x);cut=plane(cloth,x,d)
 if cut and 0<cut[0]<=norm(y-x):
  print('SEAM next crosses',travel+cut[0],cut)
  assert cut[2]<0
  add('next ONE finite miss',cut[-1],developed=travel+cut[0],clothCut=cut)
 travel+=norm(y-x)
add('next ONE inverse',O+local[::-1]@D,frame=D,local=local,inverse=old[::-1])
check(length(local),1)
for name,q in [('center',cloth.mean(0)),('nearest',nearest(O))]:
 d=unit(q-O);dist,inc,margin,H=plane(cloth,O,d);check(H,q)
 print('SEAM aim '+name,dist,inc,margin,math.degrees(math.acos(d@D[0])))
 add('unappointed aim '+name,[O,H],clothCut=[dist,inc,margin,H],stock=intervals([O,H]),pipe=pipe_hits([O,H]))
# An actual transfer requires more than an intersection in the face plane.
print('SEAM signed side',(O-cloth[0])@unit(np.cross(cloth[1]-cloth[0],cloth[3]-cloth[0])))
with Path(__file__).with_suffix('.csv').open('w') as f:
 w=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for row in rows for k in row)),lineterminator=chr(10));w.writeheader()
 for row in rows:w.writerow({k:json.dumps(z,default=lambda x:x.tolist()) if k!='test' else z for k,z in row.items()})
# Compare three courses in the ordered Cloth plane and in plan.
packet=dict(cloth=cloth,pipe=[s,t],edge=[t,t+M[0]],old=old,new=new,center=[O,cloth.mean(0)],hit=[t+.7610830211764716*M[0],[3,1.193699117452333,-2.0258295465877363],cloth.mean(0)])
Path(__file__).with_suffix('.html').write_text("""<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>31 / ONE FROM THERE</title>
<style>body{max-width:960px;margin:auto;padding:22px;background:#fbfaf6;color:#183248;font:17px/1.45 system-ui}small,b{color:#006754}h1{margin:6px 0;font-size:31px}button{font:inherit;padding:9px;margin:3px 1px;border:1px solid #70948c;border-radius:5px;color:inherit;background:white}button[aria-pressed=true]{background:#006754;color:white}svg{width:100%;background:white;font:15px system-ui;fill:#183248}input{width:100%;accent-color:#006754}output{font-variant-numeric:tabular-nums}section{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin:12px 0}@media(max-width:680px){section{grid-template-columns:1fr}}</style>
<small>31 / PRETEND · PHONE B /05 · TURN ZERO</small><h1>ONE FROM THERE</h1>
<p>Trace a candidate from its proposed origin. Green shows the finite Cloth, gray the parent and rust the test course. Neither view grants a Road receipt.</p>
<nav><button>28 · inherited edge</button><button>Curved SEAM</button><button>Center aim</button></nav>
<section><svg id="plan" viewBox="0 0 440 370"></svg><svg id="face" viewBox="0 0 440 370"></svg></section>
<label>Developed travel <input id="step" type="range" min="0" max="1000" value="0"></label><output id="out"></output>
<p id="detail"></p><button id="cut">Plane crossing</button> <button id="back">BACK to entry</button>
<p><small>Detached comparisons • EX-TENT • The actual COB mark and succeeding Purchase remain NIL.</small></p>
<script>
const data="""+json.dumps(packet,default=lambda x:x.tolist())+"""
const el=id=>document.getElementById(id),buttons=[...document.querySelectorAll("nav button")],step=el('step')
let i=0
const diff=(a,b)=>a.map((x,j)=>x-b[j]),dot=(a,b)=>a.reduce((s,x,j)=>s+x*b[j],0),len=a=>Math.hypot(...a)
const u=diff(data.cloth[1],data.cloth[0]).map(x=>x/.96)
const distances=[.7610830211764716,.6402505540245252,len(diff(...data.center))]
function draw(s){
 buttons.forEach((b,k)=>b.setAttribute('aria-pressed',i===k))
 const path=[data.edge,data.new,data.center][i],parent=i?data.old:data.pipe
 let r=s,p=path[0]
 for(let j=1;j<path.length;j++){const d=diff(path[j],p),l=len(d);if(r<=l){p=p.map((x,k)=>x+d[k]*r/l);break}r-=l;p=path[j]}
 const project=q=>[96+140*dot(diff(q,data.cloth[0]),u),310-107*(q[1]-1.275)]
 for(let [id,xy,title] of [['plan',q=>[32+235*(q[0]-1.7),48+168*(-q[2]-.8)],'A plan · +X right, −Z down'],['face',project,'Cloth projection · UP vertical']]){
 let svg='<text x="18" y="25">'+title+'</text>'
 function line(points,color,w){svg+='<polyline fill="none" stroke="'+color+'" stroke-width="'+w+'" points="'+points.map(q=>xy(q).join(',')).join(' ')+'"/>'}
 function dotAt(q,c,r){let [x,y]=xy(q);svg+='<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'"/>'}
 line([...data.cloth,data.cloth[0]],'#006754',4);line(parent,'#8791a3',2);line(path,'#b43b18',2)
 dotAt(path[0],'#183248',5);dotAt(data.hit[i],'#b43b18',5);dotAt(p,'#d78800',7)
 svg+='<text x="17" y="358">Navy origin · rust plane cut · gold cursor</text>'
 el(id).innerHTML=svg
 }
 el('out').textContent='Travel '+s.toFixed(6)+'  /  A ('+p.map(x=>x.toFixed(5)).join(', ')+')  /  B ('+[p[0]+3,p[2]+5.02,.4-p[1]].map(x=>x.toFixed(5)).join(', ')+')'
 el('detail').textContent=['Pipe boundary at .178540. The plane crossing at .761083 is 2.105 above the Cloth.','Next two filed HALF sections. At .640251 the path misses laterally by .459945 with negative incidence.','Detached aim only. The center is .647563 away and needs a 92.826° departure from the inherited tangent.'][i]
}
function select(k){i=k;step.max=String(i===2?Math.floor(distances[i]*1000):1000);step.value=0;draw(0)}
buttons.forEach((b,j)=>b.onclick=()=>select(j));step.oninput=()=>draw(step.value/1000)
el('cut').onclick=()=>{step.value=Math.round(distances[i]*1000);draw(distances[i])}
el('back').onclick=()=>{select(0);buttons[0].focus()};select(0)
</script>""")
