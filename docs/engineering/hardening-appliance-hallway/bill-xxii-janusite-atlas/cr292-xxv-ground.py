"""Run in compiled Gobbs checkout with MIX_ENV=test. Uses adjacent immutable probe sources."""
from pathlib import Path
import math,json,csv,numpy as np
out=Path(__file__)
cut='3d464d8e3239814985663b174ef20276610223fc'
prior=out.with_name("cr292-xxv-body.py").read_text().split("with out.with_suffix('.csv')")[0]
exec(prior.replace('ce71f06ba6bffe545345e290ab23e7511635d4bc',cut))
print(lines[:6],native['ninth']['corners'])
assert lines.count('{:second_as_first, :error}')==2
def read(p):return json.loads(Path(p+'.json').read_text())
atlas=str(root/'machine-atlas/')
world=read(atlas+'/source-world')
squares=read('priv/grounding/twentieth/lawful-relationings')['squares']
doors=read('priv/grounding/eighteenth/responsive-registration')['doors']
edges=read(atlas+'/third/measurements')['reinspection']['roomings']
assembly=read(str(root/'one-working-machine/operating-witness'))['assembly']
v=np.array
length=np.linalg.norm
def unit(x):return x/length(x)
def normal(q):return unit(np.cross(q[1]-q[0],q[3]-q[0]))
data=[]
def record(key,source,role,p,**kw):
    close(A(B(p)),p)
    data.append(dict(key=key,source=source,role=role,A=p,C=B(p),CR=B(opp(p)),inverse=A(B(p)),independent_B='NIL',**kw))
for row in rows:
    p=row['current_A']
    record(row['id'],row['source'],'Gallery A / signed B',p,archive=row['archived_A'],height=p[1],**{'delta_'+k:p-v(live[k]) for k in ['seat','sacral','Lhip','Rhip']})
(x,y,z),(X,Yh,Z)=world['stock']['cb:seat-back']['bounds']
cap=v([[x,Yh,Z],[X,Yh,Z],[X,Yh,z],[x,Yh,z]])
foot=cap*[1,0,1]
close(normal(B(cap)),[0,0,-1])
close(normal(cap),[0,1,0])
for i,(p,q) in enumerate(zip(cap,foot),1):
    close(B(p)-B(q),[0,0,-1.75])
    for chart_id,f in [('B',B),('A',v)]:
        record(chart_id+str(i),'source-world#/stock/cb:seat-back','stock A / B comparison',p,start=f(q),end=f(p),face=f(cap),up=normal(f(cap)),height=length(p-q),mate=('A' if chart_id=='B' else 'B')+str(i),trigger='owner-local B directed face and independent base')
inc=v(squares[1]['boundary'][:4])
record('inclined','lawful-relationings#/squares/1','center level',v(squares[1]['center']),face=inc,up=normal(inc))
for i,p in enumerate(inc):
    record('inclined'+str(i+1),'constitutional:HERE','side quarters',p,end=inc[(i+1)%4],intervals=np.linspace(p,inc[(i+1)%4],5))
    close(length(p-inc[(i+1)%4]),4)
for k,p in enumerate(native['ninth']['corners']):record('IX'+str(k+1),'NinthPerch','NINTH',v(p))
assert read('priv/grounding/twentieth/twentieth-c-relationings')['seam']['tenthCorner'] is None
things=read(str(root/'one-working-machine/composition'))['things']
through=next(t for t in things if t['id']=='cob-table-through')['paths'][0]
record('through','composition#/things/cob-table-through','fitted X corners NIL',v(through))
H=v([3,1.63,-3])
M=v([4.5,1.63,-2.5])
T=v([6,6,-2])
def turn(p):return (p-M)@Y+M
def az(d):return math.degrees(math.atan2(d[0],d[2]))
one,five=[v(doors[i]['points']) for i in [0,4]]
c1,c5=one.mean(0),five.mean(0)
d=-v(doors[4]['bearing'])
print('door',d,turn(five)-one,length(turn(five)-one,axis=1),len(through))
def ray(o,d,q):
    u,w=q[1]-q[0],q[3]-q[0]
    n=normal(q)
    if abs(d@n)<1e-13:return None
    t=(q[0]-o)@n/(d@n)
    hit=o+t*d
    a,b=[(hit-q[0])@e/(e@e) for e in (u,w)]
    miss=length(hit-(q[0]+np.clip(a,0,1)*u+np.clip(b,0,1)*w))
    close(hit-t*d,o)
    return v([t,a,b,miss])
aims=[]
for i,door in enumerate(doors):
    q=v(door['points'])
    close(normal(q),door['bearing'])
    record(door['id'],'responsive-registration#/doors/'+str(i),'ordered Door',q,first=door['first'],threshold=door['threshold'],edge=edges[i]['edge'],up=normal(q))
close(turn(v(edges[4]['edge'])),edges[0]['edge'])
close(turn(H),[6,1.63,-2])
for name,o,r,q in [('own FIVE',H,-d,five),('reverse H',H,d,one),('reverse M(H)',turn(H),d,one),('reverse M',M,d,one),('camera M(5)',T,turn(c5)-T,one),('camera ONE',T,c1-T,one),('H ONE',H,c1-H,one),('H horizontal',H,v(doors[0]['bearing']),one)]:
    r=unit(r)
    ans=ray(o,r,q)
    close(ans,ray(B(o),r@R.T,B(q)))
    aims.append((name,*ans))
    record(name,'responsive-registration','finite ray',o,end=o+ans[0]*r,direction=r,face=q,tuvMiss=ans)
assert ray(T,v([0,-1,0]),one) is None
print(aims)
def spin(points,p,n,angle):
    a=math.radians(angle)
    w=points-p
    return p+w*math.cos(a)+np.cross(n,w)*math.sin(a)+np.outer(w@n,n)*(1-math.cos(a))
rib={}
for section in assembly['ribbon']:
    i=section['station']
    if not 24<=i<=30:continue
    p,n,u,w,q=[v(section[k]) for k in ['point','normal','width','up','vertices']]
    rib[i]=p
    close(q.mean(0),p)
    close(q[1]-q[0],.12*u)
    close(q[3]-q[0],.02*w)
    close(normal(q),n)
    for sense in [-1,1]:
        a=sense*30*(i-24)
        moved=spin(q,p,n,a)
        close(spin(moved,p,n,-a),q)
        close(normal(moved),n)
        close(spin(B(q),B(p),R@n,a),B(moved))
        record(str(sense)+'/'+str(i),section['id'],'detached material trial',p,face=q,end=moved,signed_end=B(moved),angle=a,axis=n,width=unit(moved[1]-moved[0]),up=unit(moved[3]-moved[0]))
print('ribbon',length(opp(rib[24])-rib[30]),[math.degrees(math.atan2(p[2]+3,p[0]-3)) for p in rib.values()])
def encode(x):return json.dumps(x,default=lambda a:a.tolist(),ensure_ascii=False) if not isinstance(x,str) else x
body_src=out.with_name("cr292-xxv-body.py").read_text()
exec(body_src[body_src.index("assert len(native["):body_src.index("svg=[")],globals().copy())
with out.with_suffix('.csv').open('w') as f:
    wr=csv.DictWriter(f,dict.fromkeys(k for item in data for k in item),lineterminator='\n')
    wr.writeheader()
    for item in data:wr.writerow({k:encode(x) for k,x in item.items()})
for i,(p,q) in enumerate(zip(cap,foot)):
    for face in [cap,inc,v(squares[0]['boundary'][:4])]:
        print('vertical',i,ray(q,p-q,face))
    close(ray(q,p-q,cap)[:3],[1,i in (1,2),i in (2,3)])
    close(ray(B(q),B(p)-B(q),B(cap)),ray(q,p-q,cap))
    close(ray(p,q-p,cap)[0],0)
for mid,width in [(3,6),(3,4),(4.5,6)]:
    a,b=mid-width/2,mid+width/2
    face=v([[a,y,-3.37],[b,y,-3.37],[b,Yh,-3.37],[a,Yh,-3.37]])
    close(normal(face),[0,0,1])
    close(A(B(face)),face)
    print('trial',a,b,normal(B(face)),max(0,min(X,b)-max(x,a)))
for sense in [-1,1]:
    m=math.pi*sense
    rot=v([[math.cos(m),0,math.sin(m)],[0,1,0],[-math.sin(m),0,math.cos(m)]])
    close((five-M)@rot.T+M,turn(five))
    close((turn(five)-M)@rot+M,five)
    close((B(turn(five))-B(M))@R@rot+M,five)
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 940 575" role="img"><title>Ground plan and vertical comparisons at the Seat</title><rect width="940" height="575" fill="#102c38"/><g fill="#f8f1d9" font-family="sans-serif" font-size="15">''']
def label(a,b,s,color='#fff6e3'):
    svg.append(f'<text x="{a}" y="{b}" fill="{color}">{s}</text>')
gold='#ffd373'
blue='#6ddbd4'
rose='#ff9579'
def path(points,c,width=2,dash='none'):
    pts=' '.join('%g,%g'%tuple(p) for p in points)
    svg.append(f'<polyline points="{pts}" stroke="{c}" stroke-width="{width}" fill="none" stroke-dasharray="{dash}"/>')
def box(a,b,c,d,col):
    path([(a,b),(c,b),(c,d),(a,d),(a,b)],col)
def plan(p):return v([55+36*p[0],265-36*p[2]])
def elev(p):return v([500+93*(p[2]+4),420-93*p[1]])
def mark(p,k,color=gold):
    a,b=p
    svg.append(f'<circle cx="{a}" cy="{b}" r="4" fill="{color}"/>')
    label(a+7,b-7,k,color)
label(25,32,'01   /   Ground plan     +X →    +Z ↑')
label(465,32,'02   /   Elevation     +Z →    +Y ↑    (B +Y′ →  −Z′ ↑)')
for a,b,c,e,col in [(0,6,6,0,blue),(0,0,6,-6,blue),(1,-1,5,-5,gold),(.5,1.5,8.5,-6.5,rose),(1.5,.5,7.5,-5.5,'#859baa')]:
    box(*plan([a,0,b]),*plan([c,0,e]),col)
label(70,85,'NEXT',blue)
label(70,469,'HERE',blue)
label(288,475,'EIGHT',rose)
label(294,445,'SIX')
label(111,426,'FOUR',gold)
path([plan(c5),plan(H),plan(c1)],blue)
for o,ans in zip([H,turn(H),M],aims[1:4]):
    path([plan(o),plan(o+d*ans[1])],rose,2,'4 3')
for f in [five,one]:path([plan(k) for k in f[:2]],gold,6)
for p,k in [(H,'H'),(M,'M'),(turn(H),'T'),([3,0,0],'I'),(c5,'05'),(c1,'01')]:mark(plan(p),k)
path([(480,420),(895,420)],blue)
path([elev(inc[0]),elev(inc[2])],gold)
for key in ['cb:seat-back','cb:seat','cb:glass']:
    a,b=world['stock'][key]['bounds']
    box(*elev(a),*elev(b),blue)
path([(481,257.25),(895,257.25)],rose,2,'5 4')
for p,k in [(H,'Eye'),(live['sacral'],'P'),(v(squares[1]['center']),'FOUR center')]:mark(elev(p),k)
for p in cap[:3:2]:path([elev(p),elev(p*[1,0,1])],rose,1)
label(485,241,'CAP',rose)
label(785,233,'Glass',blue)
label(501,447,'Groundward   /   Y 0')
label(488,95,'1.750  •  three separate loci',rose)
label(488,123,'CAP rays cross the inclined face below its center.')
label(25,532,'36 px per unit   /   dashed = reversed FIVE')
label(465,532,'93 px per unit   /   two X pairs coincide in side view')
svg.append('</g></svg>')
fig=''.join(svg)
out.with_suffix('.svg').write_text(fig)
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><title>31 · Groundward SIX</title>
<style>
@page{size:A4;margin:15mm}body{font:15px/1.45 system-ui;color:#183747;margin:auto;max-width:940px}
section{break-before:page;padding:1em}section:first-child{break-before:auto}h1{font-size:31px;line-height:1.14;margin:14px 0}
b,a{color:#086c69}table{width:100%;font:13px/1.6 monospace;border-collapse:collapse}td,th{text-align:left;padding:5px}tr:nth-child(even),th{background:#e4f2ef}img,svg{display:block;width:100%}nav{display:flex;gap:20px;flex-wrap:wrap}aside{padding:12px;background:#fff0d6}div{overflow:auto}@media print{section{padding:0}div{overflow:visible}}
</style><section id="plan"><b>31　/　BILL GREEN XXV　 /　 CR-292　 /　 3d464d8e3</b>
<h1>From FIVE toward ONE</h1><nav><a href="#cap">Four pairs</a><a href="#door">Finite rays</a><a href="#rib">Ribbon</a><a href="#read">Return</a></nav><p>Two adjacent candidate SIX squares share I at (3,0,0). The Eye is 3 away in plan. M bisects H and T. The pale fixed SIX and outer EIGHT share M.</p>''',fig]
add=doc.append
def sheet(key,title):
    add(f'</section><section id="{key}"><a href="#plan">31　 /　 GROUNDWARD SIX</a><h1>{title}</h1>')
def table(head,items):
    add('<div><table><tr>'+''.join('<th>'+h+'</th>' for h in head.split('|'))+'</tr>')
    for row in items:add('<tr>'+''.join(f'<td>{k}</td>' for k in row)+'</tr>')
    add('</table></div>')
add('''<p>Candidate HERE spans X 0…6, Z −6…0. FOUR leaves one on each side. Its diagonal is 5.656854. The Human circle has radius 1.50 about H, while the finished Table has radius 1.50 about T at Y 3.02.</p>
<aside>Read the gold Door segments as finite jambs. The dashed bearing passes between them at ONE only in the M-origin trial. The ordinary Seat stays at H.</aside>''')
sheet('cap','Four ordinate pairs • B first')
add('<p>B UP is −Z′. Subtract the B ground value .4 from the terminal −1.35 and project along UP. Each result is +1.750. Pair by index in the measured winding.</p>')
def vec(p):return ' '.join(f'{x:.4f}' for x in p)
table('Pair|B base|B CAP|A CAP',[(f'B{i} ↔ A{i}',vec(B(q)),vec(B(p)),vec(p)) for i,(p,q) in enumerate(zip(cap,foot),1)])
add('''<p>A bases retain X,Z at Y 0. Winding +X then −Z gives +Y, mapped to −Z′. Each vertical meets a CAP vertex at t=1 and lies strictly inside Groundward FOUR at t=0. Only the last .65 spans back stock. No continuous support follows.</p>
<h2>Where the verticals cross FOUR</h2>''')
table('Pair|A Z|height|inclined u|inclined v',[(i,p[2],*['%.7f'%a for a in (r[0]*1.75,r[1],r[2])]) for i,(p,q) in enumerate(zip(cap,foot),1) for r in [ray(q,p-q,inc)]])
add('''<p>The inclined corners stand at .723911795 and 2.776088205. The level 1.750 crosses both sloping edges halfway. Four equal subdivisions of each side measure 1 each. The center stands 1.2525–1.3125 ahead of the CAP. Glass starts at this level farther ahead.</p>
<h2>Transverse section at Z −3.37</h2>
<p>Trial order lower left → lower right → upper right → upper left, Y 1.10…1.75. Normal A +Z, B +Y′. H SIX [0,6], H FOUR [1,5] and M SIX [1.5,7.5] each intersect .70 × .65 of back stock. H SIX overhangs the fixed SIX by 1.50. The native flat SIX runs along Z.</p>
<aside>Independent B base and oriented mate remain NIL. 4 × 1.750 = 7 and twice that is 14. Neither sum measures a supported run.</aside>''')
sheet('door','Where the bearing lands')
add('<p>Unit ray distance t. Door coordinates u across .84, v up 2.05. Miss is distance from the plane hit to the nearest point of the closed rectangle. Units are native EX-TENTs.</p>')
table('Trial|t|u|v|miss',[(name,*[f'{x:.7f}' for x in values]) for name,*values in aims])
add('''<p>H → FIVE bears −144.462322208° from +Z toward +X. Either half-turn ends at +35.537677792°. From H, another +15.172915346° reaches ONE horizontally. M’s shell bearings are ±180° apart. Rotating about M exchanges shell cuts but leaves the Door centers 2.795849474 apart and corners off by 2.685579939–2.906166881.</p>
<h2>Camera and chart</h2><p>Structural Camera A (6,6,−2), B (9,3.02,−5.60) points down parallel to the Door plane. The aimed camera trials above are independent. M(H) has Y 1.63. It shares only the Camera plan.</p>
<p>C(x,y,z)=(x+3,z+5.02,.4−y). Recover (X−3,.4−Z,Y−5.02). Directions omit translation. For a parent rotation D about M with local offset l, recover M + Dᵀ(C⁻¹(b)−M) − l. Each ray retraces by subtracting t times its direction.</p>
<aside>Only /01 has a directed FIRST. A geometric hit from M confers no /05 source or new Eye.</aside>''')
sheet('rib','Rotating the material section')
add('<p>Filed Ribbon sections use a .12 width and .02 thickness. The ordered width × up normal is the local axis. Test ±30° per station from 24, retaining each filed center. These are detached samples.</p>')
table('Station|A center|B center',[(i,vec(p),vec(B(p))) for i,p in rib.items()])
add('<h2>Signed section vectors in B</h2>')
table('Sense / site|angle|width unit|up unit',[(r['key'],r['angle'],vec(R@r['width']),vec(R@r['up'])) for r in data if 'axis' in r and r['key'].split('/')[1] in ['24','27','30']])
add('''<p>At 27 the two widths point oppositely. At 30 both senses negate width and up, exchanging corners 1↔3 and 2↔4 on the same rectangle. The normal is unchanged. Undo with the opposite angle about each original axis in reverse station order. Signed chart and rotation commute when the axis travels too.</p>
<p>The center bearings from H measured from +X toward +Z differ by 9.508437303°. Seat yaw of 24 misses 30 by 4.432349213. Separate Pan 24 (3.18,1.04,−3.02) turns to (2.82,1.04,−2.98) or charts to (6.18,2,−.64).</p>
<aside>No Pan 30 mate, installed twist law or loaded transfer established. The J axis and 27 purchase keep their own ancestry.</aside>''')
sheet('read','What the ordinary controls returned')
img=Path(os.environ['XXV_PRIVATE_TRIAL'])/'390-body.png'
add('<p>390 × 844 touch • NINTH → Conjoint → B → FIVE → elevation</p><img alt="B survey elevation" src="data:image/png;base64,'+base64.b64encode(img.read_bytes()).decode()+'">')
add('''<p>Survey Return restored all three sampled fields. Four Gallery runs returned 32 selections. ONE previewed its own opening. Seven others lacked a directed receiver. Gallery focus ended on Regard ROOMING.</p>
<h2>Cards TWO, FIVE and NINTH</h2><p>Pointer, touch and keyboard reads exposed nine signed references. Fitted TENTH corners remained NIL. Foreign owner and stale geometry reads were refused. Standing and acquisition matched after Return. Keyboard ended on ninth-course-open, touch and pointer on SUMMARY.</p>
<h2>Body and support</h2><p>Sacral is .10 above and .175 behind Seat. Unpitched hips are .08 above Sacral. The historical 29 keep their keys. Only the two Hip positions shift in the live comparison. A left Wrist charts to (6.175,2.42,−.96), or (5.825,1.62,−.96) after Seat yaw. Eye stays fixed.</p>
<p>The common FOUR joins at zero. The independent Computatorium course misses by 6.934183441, its reverse by 1.686090152. The Valve ray stays −.490233987 from Collar. Cloth and two loaded Footings await physical support.</p>
<aside>Station 31 • review only • CR-292 OPEN · AT REST YELLOW · TURN ZERO</aside></section></html>''')
out.with_suffix('.html').write_text(''.join(doc))
register=read(atlas+'/cr292-letter-i/atlas')
assert len(register['cards'])==10 and len(register['relations'])==16
assert len({c['id'] for c in register['candidate_cells']})==320
assert sum(len(ch['corners']) for rel in register['relations'] for ch in rel['charts'].values())*10==1280
for p in cap:
    close(opp(A(B(opp(p)))),p)
    print('yaw gap',length(opp(p)-p))
for i in range(30,23,-1):
    for row in data:
        if row.get('axis') is not None and row['key'].endswith('/'+str(i)):
            close(A(spin(row['signed_end'],B(rib[i]),R@row['axis'],-row['angle'])),row['face'])
