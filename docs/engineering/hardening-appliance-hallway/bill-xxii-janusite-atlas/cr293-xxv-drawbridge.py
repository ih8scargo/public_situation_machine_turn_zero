"""Run in the pinned compiled checkout. No install, receipt or persistent action."""
import json,csv,subprocess,math
from pathlib import Path
import numpy as np
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='0f060a2fe4777e528f7a036c986ec5180991afe2'
code="""alias PublicSituationMachineTurnZero.Architecture.{AtRestGalleryCourse,CardMotor,AtRestFirstTouch,AtRestStagePlate,AtRestInauguralHolding,ClaspedSections}
r=AtRestGalleryCourse.read(CardMotor.initial()).charts
m=AtRestStagePlate.first_touch_monitor()
touches=for uv <- [[0.25,0.5],[0.75,0.5]] do
 {:ok,t}=AtRestFirstTouch.capture(%{"sequence"=>0},%{"mode"=>"pointer","viewport"=>uv,"origin"=>m.eye,"ray"=>[0,0,1],"monitor"=>m.source},"trial")
 t
end
alias PublicSituationMachineTurnZero.Architecture.{CardThreshold,VolumetricStanding,AtRestSeventhBridge}
cards=Map.put(CardMotor.initial(),"inaugural_coming_aboard",%{"firstTouch"=>hd(touches),"phase"=>"seated"})
step=fn c,l,owner,id,occasion,operation ->
 AtRestInauguralHolding.operate(c,l,owner,id,%{"occasion"=>occasion,"operation"=>operation})
end
{:ok,held}=step.(cards,%{},"local","trial",1,"hold")
{:ok,bought}=step.(cards,held,"local","trial",1,"purchase")
released=put_in(cards,~w(inaugural_coming_aboard firstTouchRelease),%{"occasion"=>1})
guards=for {c,l,owner,id,occasion,op} <- [
 {cards,held,"local","trial",2,"purchase"},{cards,held,"local","prior",1,"purchase"},
 {cards,held,"other","trial",1,"purchase"},{released,held,"local","trial",1,"purchase"},
 {cards,bought,"local","trial",1,"purchase"},{cards,held,"local","trial",1,"hold"}] do
 {:error,reason}=step.(c,l,owner,id,occasion,op)
 [owner,id,occasion,op,reason]
end
{:ok,withdrawn}=step.(cards,bought,"local","trial",1,"withhold")
{:error,_}=step.(cards,withdrawn,"local","trial",1,"purchase")
{:ok,^held}=step.(cards,withdrawn,"local","trial",1,"hold")
nil=AtRestSeventhBridge.read(nil,%{})
c=r["A"].roundabout.collar.comparison
[a,b,q,d]=face=c["collarSection"]
n=c["collarNormal"]
center=Enum.zip_with(a,q,&((&1+&2)/2))
from=Enum.zip_with(center,n,&(&1-0.5*&2))
opposite=Enum.map(n,&(-&1))
trials=for {label,f,o,w} <- [
 {"up",face,c["archivedExit"],c["direction"]},{"normal",face,c["archivedExit"],n},
 {"reverse",face,c["archivedExit"],opposite},{"control",face,from,n},
 {"swapped",[a,d,q,b],from,n},{"wrong sign",face,from,opposite}] do
 [label,ClaspedSections.incidence(f,o,w,"B")]
end
IO.puts Jason.encode!([r["B"].roundabout,r["A"].roundabout,touches,ClaspedSections.valve(),guards,trials,CardThreshold.source()["bellows"],VolumetricStanding.registration()["axial"]["boreRadius"],AtRestStagePlate.standing_cob(CardMotor.initial(),"A")])"""
B,A,touches,valve,guards,tests,bellows,bore,tip=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
file=Path(__file__)
v=np.asarray
norm=np.linalg.norm
def check(a,b):np.testing.assert_allclose(a,b,atol=1e-11,rtol=0)
def native(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
def across(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
records=[]
def add(label,p,**kw):
 check(native(across(p)),p)
 records.append(dict(test=label,A=p,B=across(p),**kw))
c=B['collar']['comparison']
Q=v(c['collarSection']);V=v(c['archivedExit']);n=v(c['collarNormal']);up=v(c['direction'])
check(native(Q),A['collar']['comparison']['collarSection'])
for original,q,back in B['collar']['ordered']:check(original,back)
check(c['lineReturn']['pretending']['points'][::-1],c['lineReturn']['pretending']['return'])
assert c['support'] is None and c['intersection'] is None
for name,r in tests:
 # Positive incidence is only the orientation of this control.
 directed=r['forwardInsideSection'] and r['signedIncidence']>0 and 0<r['parameter']<=.5+1e-12
 assert directed==(name=='control')
 pt=v(r['origin']);direction=v(r['direction']);end=pt+.5*direction
 check(end-.5*direction,pt)
 add(name,native([pt,end]),hitB=r['intersection'],incidence=r['signedIncidence'],distance=r['parameter'],finite=r['forwardInsideSection'],control=directed)
gap=c['planeSeparation']
for delta in [0,.02,.06,.105,.15,.28,.5]:
 p=V+delta*up
 check((p-Q[0])@n,gap)
 foot=p-gap*n;edge=Q[1]+np.clip((foot-Q[1])@up,0,.22)*up
 add('up '+str(delta),native([p,foot,edge]),gap=gap,finiteMiss=norm(edge-p),lateral=norm((edge-foot)-up*((edge-foot)@up)))
print('at +.15, axial miss',gap,'best possible along line',c['finiteParallel']['parallelLineDistance'])
for t in touches:
 assert t['chaining']['actualJoint'] is None and all(h['actualEndpoint'] is None for h in t['halves'])
 add('ray',t['presentation']['finitePoint']['A'],uv=t['presentation']['uv'],viewport=t['presentation']['viewport'])
check(*[t['presentation']['uv'] for t in touches])
assert touches[0]['presentation']['viewport']!=touches[1]['presentation']['viewport']
chain=touches[0]['chaining'];s,j,k=v(chain['B']);d,e=j-s,k-j
check([norm(d),norm(e),d@e],[.5,.5,0]);check(k-e-d,s)
for name,p in [('two prepared',k),('repeat first',j+d),('reversed entering',j-e),('extra entering',k+e),('swapped order intermediate',s+e)]:
 add(name,native(p),error=norm(p-(j if 'intermediate' in name else k)))
# Pure detached comparison of directed, successive halves. Never grants authority.
def contiguous(first,second):
 return (first['id'],second['id'])==tuple(chain['sourceOrder']) and first['preparedReference']['B'][1]==second['preparedReference']['B'][0]
l,r=touches[0]['halves']
assert contiguous(l,r) and not any(contiguous(x,y) for x,y in [(l,l),(r,r),(r,l)])
for row in guards:add('native refusal',native(s),guard=row)
for sign in [-1,1]:
 for i in (range(4,-1,-1) if sign<0 else range(5)):
  row=B['stations'][i];p=v(row['trial']);a=v(row['reference'])
  t=i/4;h=.2*t*(1-t)
  check(native(p),A['stations'][i]['trial']);check(p-h*up,a)
  assert row['detent'] is None
  add(row['id']+' '+str(sign),native([a,p,a]),rise=h,helical=row['helical_up'],sample=row['sample'],wrongSign=norm(p+h*up-a))
for i in range(9):
 t=i/8;h=.2*t*(1-t)
 linear=np.interp(t,np.arange(5)/4,[r['signed_up'] for r in B['stations']])
 if i%2:check(h-linear,.003125)
 add('interpolation '+str(t),[3.18,1.17+h,-3.02],parabolic=h,linear=linear,sourceSample=i%2==0)
for y in [1.169,1.17,1.19,1.23,1.245,1.275,1.32,1.321]:
 p=v([3.18,y,-3.02]);allowed=1.17<=y<=1.32
 add('local STEP trial',p,inside=allowed,offset=y-1.17,relativeToExit=y-1.19)
check(A['fold']['returned'],A['fold']['original'])
assert not tip['pointer_elected']
stock=json.load(open('docs/architecture/inspectioning/machine-atlas/source-world.json'))['stock']
low,high=v(stock['cb:glass']['bounds'])
for row in bellows:
 eye,target=v(row['sight']);d=target-eye
 for z in [low[2],high[2]]:
  f=(z-eye[2])/d[2];p=eye+f*d
  check(p-f*d,eye)
  inside=bool(np.all((p[:2]>=low[:2])&(p[:2]<=high[:2])))
  add('Bellows '+str(row['index']),p,frame=row['basis'],angle=row['angle'],datum=eye,direction=d/norm(d),fraction=f,finite=inside and 0<=f<=1,section=row['section'],comparator=row['comparator'])
  print(row['angle'],z,p.round(7),round(f,7),inside)
# Bound the Table independently using the registered bore and concentric inscribed/circumscribed circles.
lo,hi=v(stock['cb:table']['bounds']);center=(lo+hi)/2;radius=(hi[0]-lo[0])/2
def table(o,end):
 d=end-o
 assert o[1]>hi[1]>lo[1]>end[1]
 p,q=[o+(y-o[1])/d[1]*d for y in [hi[1],lo[1]]]
 a,b=(p-center)[[0,2]],(q-center)[[0,2]];w=b-a
 small=norm(a+np.clip(-a@w/(w@w),0,1)*w);big=max(norm(a),norm(b))
 state='solid' if small>bore and big<radius*math.cos(math.pi/16) else 'clear' if small>radius or big<bore else 'rim unresolved'
 return [p,q],state,small,big
for door,row in A['courses'].items():
 for j,pocket in enumerate(row['courses']):
  camera=pocket['table'];states=[]
  for i,sample in enumerate(camera['samples']):
   pq,state,small,big=table(v(camera['origin']),v(sample['point']))
   add(door+' Table '+str(j+1)+' sample '+str(i),pq,table=state,minRadius=small,maxRadius=big,originalCuts=sample['cuts'])
   states.append(state)
  print(door,j+1,states.count('solid'),states.count('clear'),states.count('rim unresolved'))
with file.with_suffix('.csv').open('w') as f:
 w=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for row in records for k in row)),lineterminator=chr(10));w.writeheader()
 for row in records:w.writerow({k:json.dumps(z,default=lambda x:x.tolist(),ensure_ascii=False) if k!='test' else z for k,z in row.items()})
