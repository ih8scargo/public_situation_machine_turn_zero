"""Run in compiled 81302a55 checkout with the capture's stdout as argument."""
import numpy as np
import sys,json,csv,subprocess
from pathlib import Path
v=np.asarray
norm=np.linalg.norm
def unit(p):return p/norm(p)
def check(x,y):np.testing.assert_allclose(x,y,atol=1e-10,rtol=0)
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='81302a558185ba4ff9c4ec209cb824b12f8a2e12'
code="""alias PublicSituationMachineTurnZero.Architecture.{AtRestStanchion,Computatorium,CardThreshold,AtRestRoundaboutGallery}
IO.puts Jason.encode!([AtRestStanchion.reference_line("B"),Computatorium.native_world()["stock"],CardThreshold.source()["seam"]["halfSections"],AtRestRoundaboutGallery.collar("A").ordered])"""
post,stock,h,orders=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
log=Path(sys.argv[1]).read_text().splitlines()
b,a=json.loads(next(x[4:] for x in log if x.startswith('PAIR')))
assert any('"passageReturned":true' in x for x in log)
r=a['passage'];S=r['succeeding']
assert r['supported_side'] is r['road_receipt'] is r['actual_purchase'] is a['material_step'] is None
cloth=v(r['cloth']['bounds'])
for k,(original,q,back) in enumerate(orders):check(original,back);check(q,cloth[k])
parent=v(r['entering']['path']);check(parent,h[1]['path'])
check(r['return'],(h[0]['path']+h[1]['path'][1:])[::-1])
seat=v(a['halves']['inverse'][::-1]);P=parent[-1];d=unit(P-parent[-2])
check(d,S['direction']);check(P,S['origin']);check(B(P),b['passage']['succeeding']['origin'])
check(B(P+d)-B(P),b['passage']['terminal_tangent'])
check(norm(P-v(At28:=next(k['reference'] for k in r['stations'] if k['station']==28))),2.324648040227372)
post=A(post);check(post,[[3,0,-3],[3,1,-3]])
sq=json.loads(Path('priv/grounding/twentieth/lawful-relationings.json').read_text())['squares']
def receiver(face,p,t):
 q=v(face)[:4];x,y,_,z=q;n=unit(np.cross(y-x,z-x))
 inc=t@n;dist=(x-p)@n
 if abs(inc)<1e-11:return dict(incidence=inc,offset=dist)
 s=dist/inc;hit=p+s*t;check(hit-s*t,p)
 edge=[np.cross(unit(j-i),hit-i)@n for i,j in zip(q,np.roll(q,-1,axis=0))]
 return dict(incidence=inc,s=s,margin=min(edge),edges=edge,hit=hit,inCentered=abs(s)<=.5+1e-10,inForward=-1e-10<=s<=1+1e-10,positive=inc>1e-9 and s>1e-9 and s<=.5+1e-10 and min(edge)>1e-9)
rows=[]
def record(label,pts,**extras):
 check(A(B(pts)),pts)
 rows.append(dict(test=label,A=pts,B=B(pts),**extras))
def stockcuts(p,t):
 for name,z in stock.items():
  lo=-.5;hi=.5
  for low,high,o,speed in zip(*z['bounds'],p,t):
   if abs(speed)<1e-12:
    if not low<=o<=high:hi=-2
   else:
    x,y=sorted([(low-o)/speed,(high-o)/speed]);lo=max(lo,x);hi=min(hi,y)
  if lo<=hi:yield [name,lo,hi]
for kind,path in [('SEAM',parent),('Seat',seat[1:])]:
 p=path[-1];t=unit(p-path[-2])
 addresses=v([-.5,-.02,0,.02,.5])
 points=p+addresses[:,None]*t
 check((points[0]+points[-1])/2,p);check(points[-1]-points[0],t)
 check(norm(np.diff(points[[0,2,4]],axis=0),axis=1),[.5,.5])
 check((points-p)@t,addresses)
 check(B(points[-1])-B(points[0]),B(p+t)-B(p))
 assert not np.allclose(points[0]-points[-1],t)
 deltas=path-p;proj=deltas@t;off=norm(deltas-proj[:,None]*t,axis=1)
 assert np.all(np.diff(proj)>0)
 assert len(off)==2 or np.all(off[:-2]>1e-9)
 overlap=norm(path[-2]-p)
 print(kind,points.tolist(),'overlap',overlap,'joint gap',norm(path[0]-points[0]),'stock',list(stockcuts(p,t)))
 record(kind+' directed marks',points,signed=addresses,overlap=overlap,stock=list(stockcuts(p,t)))
 record(kind+' incoming',path,signed=proj,offAxis=off)
 record(kind+' old control',[p,p+t])
 record(kind+' reversed',points[::-1],signed=addresses[::-1])
 for label,face in [('Cloth',cloth)]+[(z['id'],z['boundary']) for z in sq]:
  cut=receiver(face,p,t);record(kind+' '+label,face,**cut)
  print(kind,label,[round(float(cut[k]),8) for k in ('incidence','s','margin') if k in cut])
# Keep the prepared detached control's ordered edges and original local labels.
old=v(S['boundary']);u=unit(old[1]-old[0]);w=unit(old[3]-old[0]);check(np.cross(u,w),d)
M=v([u,w,d]);check(np.linalg.det(M),1)
def panel(s):return old+(s-1)*d
for s in [-.5,-.02,0,.02,.25,.5,.501,1]:
 q=panel(s);check(q.mean(0),P+s*d)
 for sense in [1,-1]:
  face=q[::sense];cut=receiver(face,P,d);check(cut['incidence'],sense)
  assert cut['positive']==(0<s<=.5 and sense==1)
  record('control '+str(s)+' order '+str(sense),face,**cut)
for i in range(4):
 j=(i+1)%4
 wall=v([panel(-.02)[i],panel(-.02)[j],panel(.02)[j],panel(.02)[i]])
 check(norm(wall[3]-wall[0]),.04)
 record('SEAM side '+str(i+1),wall,normal=unit(np.cross(wall[1]-wall[0],wall[3]-wall[0])))
for y in [1.169,1.17,1.23,1.275,1.30,1.32,1.321]:
 s=(y-P[1])/d[1];q=P+s*d;check(q[1],y)
 record('pin '+str(y),q,s=s,insideBand=1.17<=y<=1.32,inCentered=abs(s)<=.5,preparedPreview=[3,y,-2.5])
 print(y,s,q)
check(a['preview'],[3,1.32,-2.5])
print('cloth',receiver(cloth,P,d))
# PRETEND office exchange only. The geometry and labels are fixed.
out=dict(points=points.tolist(),parent=parent.tolist(),post=post.tolist(),cloth=cloth.tolist(),p=P.tolist(),d=d.tolist(),seat=seat.tolist())
for office in ['UP FOR PRETENDING FROM THERE','FROM DOWN UNDER','BACK']:
 record(office,[P-.5*d,P,P+.5*d],post=post,source=a['source'],camera=a['camera']['eye'],originalMark=a['reference'],ordered=[1,2,3,4])
for r in rows[-2:]:
 for k in ['A','B','post','camera','originalMark','ordered']:check(rows[-3][k],r[k])
with Path(__file__).with_suffix('.csv').open('w') as f:
 wr=csv.DictWriter(f,fieldnames=list(dict.fromkeys(k for r in rows for k in r)),lineterminator=chr(10));wr.writeheader()
 for r in rows:wr.writerow({k:json.dumps(x,default=lambda a:a.tolist()) if k!='test' else x for k,x in r.items()})
