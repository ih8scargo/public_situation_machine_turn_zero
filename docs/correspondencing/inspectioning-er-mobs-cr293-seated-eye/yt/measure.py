"""Run from repository root. Rebuild the signed checks from the two synthetic readers."""
from pathlib import Path
from math import atan2, degrees, dist, hypot, sqrt
import json,re
out=Path(__file__).parent
read=lambda p:json.loads(Path(p).read_text())
data=read(out/'courses.json')
native=data['native']
src=read('priv/grounding/twentieth/twentieth-c-relationings.json')
legacy=read('priv/grounding/eighteenth/responsive-registration.json')['cylinder']
sub=lambda a,b:[x-y for x,y in zip(a,b)]
at=lambda a,v,k:[x+k*y for x,y in zip(a,v)]
dot=lambda a,b:sum(x*y for x,y in zip(a,b))
unit=lambda a:[x/hypot(*a) for x in a]
yaw=lambda a:degrees(atan2(a[0],a[2]))
B=lambda a:[3+a[0],5.02+a[2],.4-a[1]]
A=lambda b:[b[0]-3,.4-b[2],b[1]-5.02]
def same(a,b):assert dist(a,b)<1e-10,(a,b)
def pair(p):
 same(A(B(p)),p)
 return dict(A=p,B=B(p))
# Integer addresses. No length-to-elevation conversion.
spans=[[p-20,p+20] for p in (1245,1260,1275)]
lo=max(x for x,y in spans);hi=min(y for x,y in spans)
assert (lo,hi)==(1255,1265) and hi<1270
knots=[1240,lo,1260,hi,1280]
assert sub(knots[1:],knots)==[15,5,5,15]
steps=[1230,1245,1260,1275]
assert sub(steps[1:],steps)==[15]*3
assert sub(steps[:-1],steps[1:])==[-15]*3
assert len(native['bridge'])==60
net={}
for chart,direction,p,r in native['bridge']:
 if not 1170<=p<=1320:
  assert ('Below' if p<1170 else 'Above') in r
  continue
 net[p]=[p-1170,1320-p]
 assert sum(net[p])==150
 same(pair([3,p/1000,-2.5])[chart],r['preview'])
 assert r['actual'] is None and r['authored_i'] is None
 assert abs(r['signed_delta']['directed']-(p/1000-.52)*(1 if direction=='across' else -1))<1e-12
 same(at(r['preview'],r['signed_delta']['vector'],-1),r['reference'])
assert net[1260]==[90,60]
# Four windows. Use the retained Eye Bar ray at the Monitor front.
eye=[3,1.63,-3];bar=[3,2.4,-1]
def plane(end,z):
 v=sub(end,eye);t=(z-eye[2])/v[2]
 q=at(eye,v,t);same(at(q,v,-t),eye)
 return dict(t=t,point=pair(q))
faces=[plane(bar,z) for z in [-1.034,-1.025,-1.010]]
point=faces[-1]['point']['A']
same(point,[3,2.39615,-1.01])
windows=[]
for i,s in enumerate(src['bellows']):
 a,b=s['opening'][0],s['opening'][2]
 def edges(p):return [p[0]-a[0],b[0]-p[0],p[1]-a[1],b[1]-p[1]]
 shifted=at(point,[0,1,0],-.045)
 same(at(shifted,[0,1,0],.045),point)
 n=native['yt'][i]
 assert n['returned']==n['original'] and n['actual_yield'] is None
 assert (n['preview'] is not None)==(i==3)
 for offset,records in [(0,n['original']),(.005,n['preview'] or [])]:
  for z,q in zip([-1.034,-1.025],records):
   same(plane(at(s['reference'],[0,1,0],offset),z)['point']['A'],q['incidence']['point'])
 windows.append(dict(deg=s['angle'],bounds=[a,b],held=edges(point),trial=edges(shifted),
    nativeNear=plane(s['reference'],-1.034),nativeRear=plane(s['reference'],-1.025),
    nativeFront=edges(plane(s['reference'],-1.01)['point']['A'])))
for key,expected in [('held',[.05635,.01585,-.03881,-.08176]),('trial',[.01135,.06085,.00619,-.04715])]:
 assert [round(min(w[key]),5) for w in windows]==expected
for route in [[0,1,0],[0,1,2,3,2,1,0]]:
 assert [windows[i] for i in route]==[windows[i] for i in reversed(route)]
gap=windows[0]['bounds'][0][1]-windows[3]['bounds'][1][1]
assert gap>0
print('gap',gap,'36',windows[3]['trial'])
# HEAD and Road terminal in their actual charts.
h=native['head']['projected'];tail=native['tail']
p=h['point'];q=h['toward'];v=sub(q,p)
same(unit(v),h['direction']);same(q,tail['point'])
same(unit(sub(q,tail['from'])),tail['direction'])
for chart,r in native['charts'].items():
 same(pair(p)[chart],r['interim_head']['point']);same(pair(q)[chart],r['interim_interim_tail']['point'])
 assert r['term'] is None and r['interim_interim_tail']['confirmation'] is None
a=native['receiver']['frame']['basis'][2]
assert native['receiver']['finite']['contact']['inside']
assert native['seam']['commonPoint'] is None and not native['seam']['cage']['contact']['inside']
j=(legacy['threshold'][2]-p[2])/v[2];cut=at(p,v,j)
margin=max(x[0] for x in legacy['points'])-cut[0]
assert 0<j<1 and margin<0
print('legacy',j,cut,margin,'angles',yaw(v),yaw(tail['direction']),'incidence',dot(unit(v),a),dot(tail['direction'],a))
# Ideal unit cylinder controls only. X chord at fixed Y, Z. Positive X entry required.
def chord(start,end,y,z):
 if abs(y)>1:return 'beyond cap'
 if abs(z)>1:return 'outside'
 if abs(z)==1:return 'tangent'
 r=sqrt(1-z*z);ts=sorted((x-start)/(end-start) for x in (-r,r))
 if ts[0]<0 or ts[1]>1:return 'extension only'
 return dict(parameters=ts,length=2*r,face='entry' if end>start else 'reverse')
controls=[chord(*t) for t in [(-2,2,0,0),(-2,-1.5,0,0),(-2,2,0,1),(-2,2,0,1.001),(-2,2,1.001,0),(2,-2,0,0)]]
pan=[3,1.10,-3];valve=[3.18,1.19,-3.02];collar=[2.25,1.275,-1.425]
points={}
for name,x in [('valve',valve),('collar',collar),('seatTop',pan),('eye',eye),('bar',bar)]:
 points[name]=pair(x)
 for chart in 'AB':
  local=sub(pair(x)[chart],pair(pan)[chart])
  same(at(pair(pan)[chart],local,1),pair(x)[chart])
  points[name]['local'+chart]=local
grid=[[(i+u,j+v) for u,v in [(0,0),(1,0),(1,1),(0,1)]] for j in range(4) for i in range(4)]
assert len(sum(grid,[]))==64 and len(set(sum(grid,[])))==25
assert {k for k,v in native['helper'].items() if v}=={'baseline','other_turn','other_predecessor','exchanged','old_text'}
prior=read(out.parent/'bellows/results.json')
pitch=read('docs/correspondencing/inspectioning-er-mobs-cr293-seated-eye/within/geometry.json')['difference']
residual=.010-20*pitch
assert round(residual,12)==.000022541120
for key,run in data['runs'].items():
 assert len(run)==(6 if key=='c' else 18)
 assert all(x['build']=='f5f7aace404a809f11d93efa939deaa64acf42c3' and x['turn']==0 for x in run)
 assert run[0]['sameTwoArrival'] and run[-1]['foreignRefused'] and run[-1]['firstRetained'] and run[-1]['drift']==0
 visits=run[0]['visits']
 assert [int(x['stop'][8:10]) for x in visits]==[2,4,6,4,2,8,1,2,1,8,2,3,4,5,6,7,8,1,2,1,8,7,6,5,4,3,2]
 assert len(set(z['bearings'] for z in visits if z['stop'].startswith('ROOMING/02')))==1
 for z in visits:
  i=str(int(z['stop'][8:10]));t=prior['rows'][i]['table']
  assert abs(float(re.search(r'signed dot ([-.0-9]+)',z['change'])[1])-t['dot'])<1e-9
  left=list(map(float,re.search(r'LEFT offset \(([^)]+)',z['change'])[1].split(', ')))
  x,y,w=t['flat']['left']
  assert dist(left,[x,y,w] if key=='a' else [x,w,-y])<1e-9
 for r in run[1:-1]:
  assert r['inverse'] and r['fileRetained'] and 'finite segment MISS' in r['outline']
  assert 'Ordered authored Ribbon marks' in r['nav'] and '0.000022541120' in r['decimal']
  assert 'height 0.07' in r['floor'] and 'inverse' in r['floor']
(out/'results.json').write_text(json.dumps(dict(spans=spans,flanks=knots,steps=steps,net=net,faces=faces,windows=windows,
 verticalSeparation=gap,legacyPlane=[j,cut,margin],headTailBearings=[yaw(v),yaw(tail['direction'])],
 planeIncidence=[dot(unit(v),a),dot(tail['direction'],a)],mountedCylinder=None,idealControls=controls,
 points=points,grid=grid,pitch=pitch,residual=residual),indent=1)+'\n')
ink='#16334a';teal='#006f69';red='#ae3829';gold='#ad6b00'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="740" viewBox="0 0 1120 740"><rect width="1120" height="740" fill="#fbfaf5"/>']
def label(x,y,s,size=17,color=ink):
 svg.append(f'<text x="{x}" y="{y}" fill="{color}" font-family="DejaVu Sans,sans-serif" font-size="{size}">{s}</text>')
label(42,49,'30    /    Held Cross through four Bellows windows',30)
label(42,85,'Monitor front    Z −1.010      •      Open gold mark = held center      •      Blue point = trial 0.045 down',18)
for i,w in enumerate(windows):
 x=140+248*i;y=222
 a,b=w['bounds'];u=x+(a[0]-3)*850;v=y-(b[1]-point[1])*850
 label(x-16,135,str(w['deg'])+'°',22)
 svg.append(f'<rect x="{u}" y="{v}" width="153" height="119" stroke="{ink}" stroke-width="2" fill="#e6efee"/><path d="M{x} {y}v38.25" stroke="{ink}" stroke-dasharray="3 4"/><circle cx="{x}" cy="{y}" r="7" stroke="{gold}" stroke-width="3" fill="none"/><circle cx="{x}" cy="{y+38.25}" r="4" fill="#2457c9"/>')
 for j,k in enumerate(['held','trial']):
  d=min(w[k]);label(x-75,444+j*30,f'{k}   {d:+.5f}',18,teal if d>0 else red)
label(42,519,'Signed minimum clearance. The symbols indicate position only. Actual rim and crease extents remain open.',16)
label(42,575,'U13    /    Address intervals',22)
for a,b,c in zip(knots,knots[1:],['#cce4df','#f4d498','#f4d498','#cce4df']):
 x=90+(a-1240)*23
 svg.append(f'<rect x="{x}" y="612" width="{(b-a)*23}" height="48" fill="{c}" stroke="{ink}"/>')
 label(x+(b-a)*11.5-24,643,f'{(b-a)/1000:.3f}')
for k in knots:label(90+(k-1240)*23-24,689,f'{k/1000:.3f}')
label(42,725,'The common 0.010 is centered at 1.260. The separate Camera comparison stays centered at 1.275.',16)
(out/'windows.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
