from pathlib import Path
from math import *
import json
out=Path(__file__).parent
load=lambda f:json.loads(Path(f).read_text())
sub=lambda a,b:[x-y for x,y in zip(a,b)]
add=lambda a,b:[x+y for x,y in zip(a,b)]
mul=lambda a,k:[x*k for x in a]
dot=lambda a,b:sum(x*y for x,y in zip(a,b))
cross=lambda a,b:[a[i-2]*b[i-1]-a[i-1]*b[i-2] for i in range(3)]
unit=lambda a:mul(a,1/hypot(*a))
angle=lambda a,b:degrees(atan2(hypot(*cross(a,b)),dot(a,b)))
C=lambda p:[p[0]+3,p[2]+5.02,.4-p[1]]
V=lambda p:[p[0],p[2],-p[1]]
A=lambda p:[p[0]-3,.4-p[2],p[1]-5.02]
def eq(x,y):assert abs(x-y)<1e-9,(x,y)
def same(x,y):eq(dist(x,y),0)
def at(p,v,t):return add(p,mul(v,t))
import re,subprocess
refs=["4b1c05c1ff2c4caca07fbad7972750fa17d34e40:docs/architecture/inspectioning/machine-atlas/cr290/general-geometry/cr293-eight-roomings.json","54afa481a6b149b140632a47db18a5ed8d7311e4:docs/architecture/inspectioning/machine-atlas/cr290/general-geometry/actuarial.json","201364adc16aa91a7c1bbf17bae0c36fbdb2d11f:docs/correspondencing/inspectioning-er-mobs-cr292-atlas/cells.json"]
survey,register,cells=[json.loads(subprocess.check_output(['git','show',ref])) for ref in refs]
rows=survey['measured']['roomings']['rows']
joins=survey['measured']['source_joins']
things=load('priv/grounding/eighteenth/configurationings.json')['things']
wedges=load('priv/grounding/eighteenth/civic-registration.json')['wedgings']
doors=load('priv/grounding/eighteenth/responsive-registration.json')['doors']
eye=things['eye']['point'];up=[0,1,0]
base=Path('docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye')
def points(s):
 return [[float(n) for n in m.split(', ')] for m in re.findall(r'\(([-0-9., ]+)\)',s) if m.count(',')==2]
def normal(f):return unit(cross(sub(f[1],f[0]),sub(f[3],f[0])))
def rotate(v):return [v[2],v[1],-v[0]]
def pivot(c,r):
 left=at(c,r,-2);xt=at(left,up,-2);end=at(c,r,2)
 same(mul(add(left,end),.5),c);same(at(xt,up,2),left)
 return dict(C=c,R=r,L=left,XT=xt,end=end,normal=cross(r,up))
def pair(p):
 same(A(C(p)),p)
 return [p,C(p)]
def inspect(r,matched=False):
 i=int(r['door'][-1])-1;d=doors[i];w=rows[i];assert w['id']==d['id']
 assert r['build']=='f8f98c559404683a9b16f92224eba146066e17d5' and r['turn']==0 and r['occasion']==1
 assert r['fileRetained'] and r['revision']==load(base/'file/courses.json')['native'][0]['revision']
 assert r['upper']==r['openingBefore'] and 'actual NIL' in r['closure']
 chart=r['owner'][-1];native=A if chart=='B' else lambda p:p
 face=d['points'];b=d['bearing'];right=unit(sub(face[1],face[0]));u=mul(right,-1)
 same(b,normal(face));same(mul(b,-1),normal(face[::-1]))
 for x,y,z in zip(face,w['finite_face']['A'],points(r['receiving'])[2:]):
  same(x,y);same(x,native(z))
 for jump in w['from_all_eight']:
  v=jump['before_and_after'];back=jump['inverse']
  for x,y,z in zip(v['A'],v['B'],back['A'][::-1]):same(x,A(y));same(x,z)
 assert len(w['from_all_eight'])==8
 center=mul(add(face[0],face[2]),.5)
 within=r['arrangement']=='WITHIN'
 a,h,z=(.06,.02,.03) if matched else (.02 if within else .04,0,0)
 def xyz(o,x,y,t):return at(at(at(o,u,x),up,y),b,-t)
 one=xyz(d['first'],a,h,z)
 two=xyz(one,-.01,.02,.01) if within else xyz(one,.31,.06,-.03)
 local=[dot(sub(one,center),axis) for axis in [right,up,b]]
 same(local,points(r['signedAddress'])[0])
 same(xyz(center,-local[0],local[1],-local[2]),one)
 for p in (one,two):pair(p)
 def ray(q):
  v=sub(q,eye);t=dot(sub(face[0],eye),b)/dot(v,b)
  hit=at(eye,v,t);same(at(hit,v,-t),eye)
  x,y=[dot(sub(hit,center),axis) for axis in [right,up]]
  return dict(parameter=t,finite=0<=t<=1,extension=hit,uv=[x,y],margin=min(.42-abs(x),1.025-abs(y)))
 result=ray(one)
 assert not result['finite'] and result['margin']>0
 eq(result['margin'],float(re.search('finite margin ([-.0-9]+)',r['signedAddress'])[1]))
 marks=[(-.15,-.10),(.15,-.10),(.15,.10),(-.15,.10)]
 proposals=[]
 for j,(p,key) in enumerate([(one,'first'),(two,'second')]):
  display=list(map(native,points(r[key])))
  same(display[0],p)
  size=.5 if j and within else 1
  origin=w['prepared_receiver'] if j else d['first']
  for k,(x,y) in enumerate(marks):
   same(display[1+k],xyz(p,x*size,y*size,0));same(display[5+k],xyz(origin,x,y,0))
  upper=native(points(r['upper'])[j])
  same(at(upper,up,-.07),p)
  proposals.append(dict(center=p,upper=upper,foot=display[9],upperFoot=at(display[9],up,.07)))
 corners=[ray(xyz(one,x,y,0)) for x,y in marks]
 assert all(not hit['finite'] for hit in corners)
 xs,ys=zip(*(hit['uv'] for hit in corners))
 clipped=[max(-.42,min(xs)),min(.42,max(xs)),max(-1.025,min(ys)),min(1.025,max(ys))]
 if matched:
  for hit,margin in zip(corners,[.138367347,-.237142857,-.237142857,.044489796]):
   eq(hit['margin'],margin);eq(hit['parameter'],3.129251701)
 if within and not matched:eq(result['margin'],.358666667)
 offset=mul(add(u,up),1/sqrt(2));measured=sub(w['prepared_receiver'],d['first'])
 shift=points(r['fixedAndMoving'].split('Square trial ')[1])[0]
 same(shift,V(offset) if chart=='B' else offset)
 purchase=[8,3+sqrt(2),sqrt(2)-2]
 aimed=rotate(unit(cross(sub(w['prepared_receiver'],things['table-camera']['point']),up)))
 sense=1 if dot(aimed,sub(eye,purchase))>=0 else -1
 return dict(quarterTable=sense*90,door=d['id'],chart=chart,plan=r['arrangement'],address=local,opening=proposals,
             incidence=dot(unit(sub(one,eye)),b),centerRay=result,corners=corners,clipped=clipped,
             pivot=pivot(center,right),eyeTrial=pivot(w['prepared_receiver'],rotate(mul(b,-1))),
             tableTrial=pivot(purchase,mul(aimed,sense)),
             offset=offset,residuals=[sub(measured,mul(offset,k)) for k in [0,1,-1,2]],fitted=None)
raw=load(out/'courses.json')
matrix={}
for k,total in [('a',16),('b',16),('c',4),('retry',2)]:
 *readings,last=raw[k]
 assert len(readings)==total and last['circuit'] and last['firstRetained'] and last['foreignRefused']
 assert len(set((r['door'],r['arrangement']) for r in readings))==total
 matrix[k]=[inspect(r,k=='retry') for r in readings]
for r in matrix['a']:
 opposite=next(x for x in matrix['b'] if (x['door'],x['plan'])==(r['door'],r['plan']))
 assert r['corners']==opposite['corners']
assert [w['own_initializer'] is not None for w in rows]==[True]+[False]*7
# In each receiving presentation start along the sightline back toward the Human.
eq(angle(doors[0]['bearing'],mul(doors[4]['bearing'],-1)),15.172915346)
trial=matrix['a'][8]
assert trial['door']=='ROOMING/05'
for name in ['eye','table']:
 same(trial[name+'Trial']['R'],load(base/'file/results.json')[name]['R'])
# Ordered HALF references and signed reverse. Test two successive bends with and without turning.
past=load(base/'half/controls.json')['charts']
a,b=past['A']['rows'][0]['halves']['offices']
assert [a['office'],b['office']]==['human-retained','cob-toward-finger']
s,j=a['endpoints'];k,t=b['endpoints'];same(j,k)
for office,other in zip([a,b],past['B']['rows'][0]['halves']['offices']):
 assert office['actual'] is None and office['extent']==.5
 for p,q in zip(office['endpoints'],other['endpoints']):same(A(q),p)
v,w=sub(j,s),sub(t,k)
eq(dot(v,w),0);eq(hypot(*v)+hypot(*w),1);eq(dist(t,s),1/sqrt(2))
same(sub(sub(t,w),v),s)
assert dist(t,s)>0 and dist(j,t)>0
halves=[]
for second in [[v,w],[rotate(v),rotate(w)],[mul(w,-1),mul(v,-1)]]:
 q=add(t,second[0]);end=add(q,second[1])
 eq(dist(s,t)+dist(t,end),sqrt(2));same(sub(sub(end,second[1]),second[0]),t)
 halves.append(dict(path=[s,j,t,q,end],turn=angle(w,second[0]),net=sub(end,s),developed=2))
# Constitutional course vs separate 45 degree Wall.
nineteen=load('priv/grounding/nineteenth-registration.json')
sac=things['sacral']['point'];here=things['here-square']['point'];monitor=nineteen['cross']
same(mul(add(sac,monitor),.5),here)
paths=[things[q]['paths'][0][:4] for q in ['here-square','understage','wall']]
hh,uu,wall=paths
under=mul(add(uu[0],uu[2]),.5)
same(sub(under,here),[0,1,1]);eq(dist(here,under),sqrt(2))
eq(angle(normal(hh),normal(uu)),90)
wallStart=mul(add(*wall[:2]),.5)
wallCenter=load('docs/architecture/inspectioning/one-working-machine/operating-witness.json')['route']['longhouse']
eq(dist(wallStart,wallCenter),.45)
def level(p):return p[1]-p[2]
offset=level(wallStart)-level(here)
eq(offset,.4625);eq(offset/sqrt(2),.327036886);eq(offset-.45,.0125)
for p in wall:eq(level(p),4.3)
def wedge(p):
 hits=[]
 for room in wedges:
  poly=room['floor'];tests=[cross(sub(b,a),sub(p,a))[1] for a,b in zip(poly,poly[1:])]
  if min(tests)>0 or max(tests)<0:hits.append(room['id'])
 return hits
oblique=[3,0,-level(here)];down=[3,0,here[2]]
assert wedge(oblique)==['ROOMING/04'] and wedge(down)==['ROOMING/02']
gallery=things['gallery-floor']['paths'][0]
assert min(p[0] for p in gallery)>3
sixes=[things[k]['paths'][0] for k in ['here-approaching','next-approaching']]
same(sixes[0][2],sixes[1][1]);same(sixes[0][3],sixes[1][0])
def length(p):return sum(dist(a,b) for a,b in zip(p,p[1:]))
bow=nineteen['bow']['points'];bc=mul(add(bow[0],bow[-1]),.5)
rise=dist(bc,bow[len(bow)//2]);eq(rise,.12)
assert all(y[2]>x[2] for x,y in zip(bow,bow[1:]))
eq(length(bow),length(bow[::-1]))
# Native BOW and detached upright comparison. No physical join implied.
crossing=[bow[8],at(bc,up,rise)]
eq(dist(*crossing),sqrt(2)*rise)
for p in bow:pair(p)
assert len(cells['cards'])==20 and len(cells['signed'])==32
assert len(set(c['id'] for c in cells['cells']))==320
assert len(set(c['relation'] for c in cells['cells']))==16
assert sum(c['identity'] for c in cells['cells'])==80
for c in cells['cells']:
 assert c['observed']=='four rendered corners matched' and len(cells['signed'][c['geometry']]['corners'])==4
assert len(register['rows'])==joins['occurrences']==29 and joins['registered']==24
nil=[r['id'] for r in joins['raw_unregistered_rows'] if r['rawValue'] is None]
assert len(nil)==5
assert len(joins['nav_twenty_signed_readbacks'])==20 and all(r['rail']['cob_course'] is None for r in joins['nav_twenty_signed_readbacks'])
# Independent crossing control in plan, with two depth-ordered branches.
figure=[[2,1,-4],[4,1,-2],[2,1.07,-2],[4,1.07,-4],[2,1,-4]]
mids=[mul(add(figure[i],figure[i+1]),.5) for i in [0,2]]
same(sub(mids[1],mids[0]),[0,.07,0])
eq(length(figure[::-1]),length(figure))
test8=dict(trialOnly=True,path=figure,incident=[unit(sub(figure[i+1],figure[i])) for i in [0,2]],cross=mids,support=None)
summary=dict(figureControl=test8,courses=matrix,chains=halves,course=[pair(p) for p in [sac,here,monitor,under,wallStart,wallCenter,down,oblique]],
             planeNormals=list(map(normal,paths)),bow=dict(length=length(bow),chord=dist(bow[0],bow[-1]),points=crossing,
             incident=[unit(sub(bow[8],bow[7])),unit(sub(bow[9],bow[8]))],support=None),
             register=dict(occurrences=29,registered=24,rawNil=nil,cells=320,corners=1280,whole=None))
(out/'results.json').write_text(json.dumps(summary,indent=1)+'\n')
print(summary['bow'],summary['planeNormals'])
for k in ['a','retry']:
 for row in matrix[k][:2]:print(row['address'],row['centerRay'],[x['margin'] for x in row['corners']],row['clipped'])
# Scaled inspection drawing. Left uses X,Z in plan. Right uses Z,Y at X=3.
ink='#183345';teal='#007766';red='#bd462d';grey='#94a5aa'
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 846" width="1120" height="846" font-family="DejaVu Sans" font-size="15"><rect width="1120" height="846" fill="#f7f6ef"/>']
def label(x,y,t,size=15,color=ink):
 svg.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}">{t}</text>')
def path(pts,color=ink,width=2,dash=''):
 coords=' '.join(f'{x:.3f},{y:.3f}' for x,y in pts)
 svg.append(f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="{width}" stroke-dasharray="{dash or "none"}"/>')
def mark(p,t,dx=10,dy=-7,color=ink):
 x,y=p
 svg.append(f'<circle cx="{x}" cy="{y}" r="4" fill="{color}"/>')
 label(x+dx,y+dy,t,14,color)
label(38,38,'30   /   CR-294      Where the proposed passage stops',26)
label(38,68,'PLAN     X →   Z ↑     30 px per EX-TENT',16,teal)
plan=lambda p:(70+30*p[0],273-30*p[2])
for poly in sixes:path(list(map(plan,poly)),ink)
for w in wedges:path(list(map(plan,w['floor'])),grey,1)
path(list(map(plan,gallery)),red,3)
mark(plan(sixes[1][0]),'shared edge',10,-8)
mark(plan([3,0,3]),'NEXT  +3')
mark(plan([3,0,-3]),'HERE  −3',104,5)
mark(plan(down),'/02',-48,-3,teal)
mark(plan(oblique),'/04',-48,10,teal)
label(280,399,'Gallery Floor',14,red)
path([(200,364),(270,392)],red,1)
label(460,68,'SECTION     Z →   Y ↑     80 px per EX-TENT',16,teal)
side=lambda p:(886+80*p[2],450-80*p[1])
path([(480,450),(1050,450)],grey)
path(list(map(side,[oblique,under])),teal,3)
path(list(map(side,[down,here])),grey,2,'5 5')
path(list(map(side,[wallStart,add(wallStart,mul(unit([0,1,1]),.9))])),red,4)
path(list(map(side,[sac,monitor])),ink,2,'7 4')
for q,title,dx,dy in [(oblique,'/04',-18,22),(down,'/02',-15,22),(sac,'Sacral',-74,4),(here,'HERE  1.750',-119,-8),(monitor,'Monitor',15,13),(under,'Understage  2.750',16,-4),(wallStart,'Wall inlet',15,4)]:
 mark(side(q),title,dx,dy)
label(462,108,'45° ray and Wall remain parallel',17)
label(462,133,'Perpendicular gap  .327036886',15)
path([(38,500),(1082,500)],grey,1)
label(38,536,'/01    Extended outline on the receiving face',21)
label(38,564,'Local right →   Up ↑     120 px per EX-TENT. Orange is outside. Green is the clipped region.')
for key,x,title in [('a',200,'Gobbs'),('retry',724,'Station 25')]:
 row=matrix[key][0]
 def screen(p):return x+120*p[0],706-120*p[1]
 path(list(map(screen,[[-.42,-1.025],[.42,-1.025],[.42,1.025],[-.42,1.025],[-.42,-1.025]])),ink)
 poly=[r['uv'] for r in row['corners']]
 path(list(map(screen,poly+[poly[0]])),red,3)
 a,b,c,d=row['clipped']
 path(list(map(screen,[(a,c),(b,c),(b,d),(a,d),(a,c)])),teal,3)
 mark(screen(row['centerRay']['uv']),'',color=ink)
 label(x+80,627,title,19)
 label(x+80,659,'Center margin  +%.6f'%row['centerRay']['margin'])
 label(x+80,689,'Worst corner  %.6f'%min(q['margin'] for q in row['corners']),15,red)
 label(x+80,719,'Extension  %.6f ×'%row['centerRay']['parameter'])
 label(x+80,759,'Finite segment misses',15,teal)
(out/'section.svg').write_text(''.join(svg)+'</svg>\n')
