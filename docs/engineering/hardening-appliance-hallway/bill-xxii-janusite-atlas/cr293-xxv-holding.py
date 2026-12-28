"""Run from pinned executable checkout with its compiled dev profile. No writes to Machine."""
import subprocess,json,csv,math
import numpy as np
from pathlib import Path
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='f32688f4592302d77ee802eb10aa3a259cfbeff4'
code="""alias PublicSituationMachineTurnZero.Architecture.{AtRestFirstTouch,AtRestStagePlate,AtRestCobRecognition,CardRelationings}
m=AtRestStagePlate.first_touch_monitor()
rows=for [x,y] <- [[3,2.4],[1.8,1.5],[4.2,1.5],[4.2,3.3],[1.8,3.3],[1.800001,1.500001],[4.199999,1.500001],[4.199999,3.299999],[1.800001,3.299999],[4.21,3.3],[3,1.63],[3,1.72]], sign <- [1,-1] do
 d=[x-3,y-1.63,1.99]
 r=Enum.map(d,&(&1*sign/PublicSituationMachineTurnZero.Workshop.MaterialRibbon.norm(d)))
 {:ok,t}=AtRestFirstTouch.capture(%{"sequence"=>0},%{"mode"=>"pointer","viewport"=>[0.5,0.5],"origin"=>m.eye,"ray"=>r,"monitor"=>m.source},"trial")
 nil=t["actualFinger"]
 nil=t["chaining"]["actualJoint"]
 [x,y,sign,t["presentation"],t["chaining"]["A"]]
end
IO.puts Jason.encode!([rows,CardRelationings.source()["seat"],m.eye,AtRestCobRecognition.through_alongs("A").courses])
"""
raw=subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True)
r,s,e,courses=json.loads(raw.splitlines()[-1])
v=np.array
S,E=v(s),v(e)
root=Path('docs/architecture/inspectioning/machine-atlas')
stock=json.load(open(root/'source-world.json'))['stock']
body=json.load(open(root/'third/human/body-witness.json'))['landmarks']
def B(p):return p[[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (p-[3,5.02,.4])[[0,2,1]]*[1,-1,1]
rows=[]
def record(label,q,expected,unit='EX-TENT'):
 q=v(q);expected=v(expected)
 rows.append([label,q.tolist(),expected.tolist(),float(np.linalg.norm(q-expected)),unit])
def check(x,y):np.testing.assert_allclose(x,y,atol=1e-12,rtol=0)
for x,y,sign,t,chain in r:
 point=t['finitePoint']
 label=f'{x},{y} direction {sign}'
 print(label,t.get('uv'))
 if not point:
  assert sign<0 or x>4.2 or x in (1.8,4.2)
  rows.append([label,'refused',None,None,'finite face'])
  continue
 assert sign==1 and x<=4.2
 P=v(point['A']);check(P,[x,y,-1.01]);check(point['return'],P)
 record(label,point['B'],B(P))
 # Detached registration trial. The two offsets belong to the same occurrence.
 a=E-S;b=P-E
 for origin,eye,offset,name in [(S,E,b,'both'),(S,v(body['head']),b,'HEAD for EYE'),(S,E,-b,'opposite'),(S,E,2*b,'duplicate'),(S+[0,.1,0],E+[0,.1,0],b,'Pan for Seat')]:
  result=A(B(eye+offset))-b-a
  record(label+' '+name,result,S)
  if name=='both':check(result,S)
  else:assert np.linalg.norm(result-S)>.05
 record(label+' center offset control',A(B(P))-(v([3,2.4,-1.01])-E)-a,S)
check(chain,[[3,1,-3],[3,1,-3.5],[3.5,1,-3.5]])
record('return HALF chain',v(chain[2])-[.5,0,0]+[0,0,.5],S)
front=stock['cb:seat']['bounds'][1][2]
for i,p in enumerate(stock['cb:seat-back']['bounds']):record('Seat back '+str(i),front-p[2],.75)
for z in [-1.034,-1.025,-1.01,-.99]:
 for n in [1,-1,2]:record(f'{z} plus {n} Glass',z+n*.009,-1.025)
for i,c in enumerate(courses):record(c['id'],v(c['to'])-c['from'],[0,0,.02])
for dz in [-1,0,1]:record('virtual ledge shift '+str(dz),-30+dz,-30,'mm')
def turn(angle):
 t=math.radians(angle)
 return v([[math.cos(t),-math.sin(t)],[math.sin(t),math.cos(t)]])
up=v([1.1,0]);d=turn(45)@up
for angle in [-45,45,90,0,225]:
 q=turn(angle)@up
 record('UP OUT '+str(angle),q,d)
 check(turn(-angle)@q,up)
record('two plus 45',turn(45)@d,d)
record('opposed 45',turn(-45)@d,d)
check(turn(-45)@d,up)
# TWO is a plan reference only in this trial.
T=E+[0,0,2]
for x,y,sign,t,_ in r:
 if not t['finitePoint']:continue
 P=v(t['finitePoint']['A'])
 correction=T-P
 a=E-S
 b=P-E
 across=B(P)+B(correction)-B(np.zeros(3))
 check(across,B(T))
 back=A(across)-correction-b-a
 check(back,S)
 record(f'{x},{y} TWO via face and back',back,S)
 record(f'{x},{y} missing face correction',A(across)-b-a,S)
for axis in [-1,1]:
 for shift in [0,.009,.018]:
  record(f'Glass datum normal {axis} depth {shift}',-1.034+axis*shift,-1.025)
record('UP OUT exchanged at 45',d[::-1],d)
record('UP OUT exchanged at 30',(turn(30)@up)[::-1],turn(30)@up)
with Path(__file__).with_suffix('.csv').open('w') as f:
 w=csv.writer(f,lineterminator=chr(10));w.writerow(['comparison','observed','reference','distance','units']);w.writerows(rows)
print(len(rows),courses)
