"""Station 31 • run in pinned compiled test checkout with NumPy."""
import csv,json,subprocess,math,base64,os
from pathlib import Path
p=Path(__file__)
cut='0e1cdd6d07a080b0d5f77349787815ebf3403ed9'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==cut
assert os.getenv('MIX_ENV')=='test'
nav=p.with_name('cr292-xxv-nav.py').read_text()
exec(nav[nav.index('import numpy'):nav.index("cut =")]+nav[nav.index('probe ='):nav.index("refs = {")])
probe="""
alias PublicSituationMachineTurnZero.Architecture.{EmbodiedRegarding,AtRestCenteredCourse,ResoundingReadiness,NeedleMixingRegarding,CardMotor,AtRestFootings,TraversalingPurchase,InauguralComingAboard,ResponsiveApproach,ProjectioningManifold,CardRelationings}
c=CardMotor.initial()
{:ok,seated,_,_}=InauguralComingAboard.seat(c)
{:ok,within,_,_}=InauguralComingAboard.within(seated)
[first|_]=InauguralComingAboard.pockets("ROOMING/01")
rooms=for door <- ResponsiveApproach.source()["doors"] do
  id=door["id"]
  {:ok,next,_,frame}=InauguralComingAboard.elect_rooming(within,%{"door"=>id})
  nil=next["pocket"]
  {:ok,^within,_,_}=InauguralComingAboard.close_rooming(next)
  stock=InauguralComingAboard.pockets(id)
  proposal=InauguralComingAboard.prospect(id,first["key"],[0,0],ResponsiveApproach.initial())
  true=(elem(proposal,0)==:ok)==(id=="ROOMING/01")
  faces=Map.new(~w(B A),fn side ->
    sign=&CardRelationings.point(&1,side)
    orig=sign.([3,1.63,-3])
    corners=Enum.map(door["points"],sign)
    dir=Enum.zip_with(sign.(door["threshold"]),orig,&-/2)
    {side,ProjectioningManifold.finite_incidence(corners,orig,dir)}
  end)
  %{door: door,faces: faces,frame: frame,stock: stock}
end
f=AtRestFootings.read(c)
m=TraversalingPurchase.medium()
hips=for s <- ~w(B A), angle <- [0,45,-45] do
 tri=Enum.map([m["hips"]["left"],m["sacral"],m["hips"]["right"]],&CardRelationings.point(&1,s))
 h=AtRestCenteredCourse.hip_trial(%{points: tri},angle,%{},s)
 nil=h.physical_turn
 [s,angle,tri,h.returned,h.relative_height]
end
swings=for s <- ~w(B A), angle <- [0,135,180,135,0] do
 body=EmbodiedRegarding.read(angle,ResponsiveApproach.initial().seated_plane,nil,s)
 cup=body["hipRegistration"]["cup"]
 [s,angle,body["axis"],body["hipRegistration"]["reClasping"],EmbodiedRegarding.toward_sacral(body,cup,s)]
end
IO.puts(Jason.encode!(%{swings: swings,hips: hips,twist: ResoundingReadiness.twist(c),roll: NeedleMixingRegarding.terminal_orientation("B"),rooms: rooms,foot: Map.take(f,[:filed_trials,:signed_intervals,:interference,:extent,:native_clasped,:footings]),medium: Map.take(TraversalingPurchase.medium(),~w(seat sacral hips soundCup))}))
"""
res=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',probe],text=True).splitlines()[-1])
refs={r['id']:np.array(r['points'],float) for r in d['refs']}
xx,xy,yy,yx=[refs[k] for k in ['xt-to-xt','xt-toward-yt','yt-toward-yt','yt-to-xt']]
close(xy,yx[::-1])
close(xx[-1],xy[0]-[0,2.4,0])
for s,angle,tri,returned,height in res['hips']:
    close(tri,returned)
    print(s,angle,height)
def B(a): return np.asarray(a)@R.T+o
def A(b): return (np.asarray(b)-o)@R
def unit(a): return a/norm(a)
def fmt(a): return ' '.join(f'{x:.9f}' for x in a)
def bearing(v): return math.degrees(math.atan2(v[0],v[2]))
def rotate(v,axis,theta):
    h=math.radians(theta)
    return v*math.cos(h)+np.cross(axis,v)*math.sin(h)+axis*(axis@v)*(1-math.cos(h))
# Rotate only the filed terminal frame. No pivot is attached to a Door.
roll=res['roll']['roll']
start,_,axis=np.asarray(roll['start'])
partial=rotate(start,axis,135)
end=rotate(partial,axis,45)
close(end,roll['toward'][0])
close(rotate(rotate(end,axis,-45),axis,-135),start)
assert res['roll']['angular_interchange']=='refused'
assert not res['twist']['applied'] and res['twist']['receiving_axis'] is res['twist']['supported_cup'] is None
cloth=d['cloth']
c0,c1=[np.array(cloth[k]) for k in ('cup','collar')]
original=np.array(cloth['purchases'])
placed=np.array(cloth['transported'])
U=np.array(cloth['collarBasis'])
close((original-c0)@U+c1,placed)
close((placed-c1)@U.T+c0,original)
close(B(placed)-B(c1),(B(original)-B(c0))@R@U@R.T)
medium=res['medium']
seat,sacral,cup=[np.array(medium[k]) for k in ('seat','sacral','soundCup')]
close(cup,c0)
close(A(B([seat,sacral,cup])),[seat,sacral,cup])
print('seat',B(seat),B(sacral),B(cup),'cup-sacral',B(cup)-B(sacral))
print('roll',partial,end,'valve',B(route),'cloth',B(placed))
foot=res['foot']
assert not foot['native_clasped'] and all(not x['acquired'] for x in foot['footings'])
assert foot['interference']['reason']=='occupied_common_aperture_contact'
for t in foot['filed_trials']:
    close(B(t['corners_A']),t['corners_B'])
    close(A(t['corners_B']),t['corners_A'])
for i,t in enumerate(foot['footings'],1):
    close(t['trial']['minimum_center_height'],3/2**i)
    print('underfold',i,t['trial']['material_length'],t['trial']['minimum_center_height'])
for t in foot['signed_intervals']:
    c=t['chord']
    r=t['developed']-c
    for fraction in [0,.5,1]:
        q=fraction*r
        close(c+q+(r-q),t['developed'])
        close((c+q-c)/r,fraction)
survey=json.load(open('docs/architecture/inspectioning/machine-atlas/third/measurements.json'))['reinspection']['roomings']
H=np.array([3,1.63,-3])
M=np.array([4.5,1.63,-2.5])
rows=[]
frames=[]
for i,(w,m) in enumerate(zip(res['rooms'],survey),1):
    door=w['door']
    assert door['id']==m['id']==f'ROOMING/0{i}' and door['installed'] is None
    assert len(w['stock'])==(2 if i==1 else 0)
    n=unit(np.array(m['edge'])-H)
    close(n,door['bearing'])
    close(door['first'],H+1.5*n)
    close(door['threshold'],H+3*n)
    corners=np.array(door['points'])
    center=corners.mean(axis=0)
    close(center[[0,2]],(H+4.6*n)[[0,2]])
    u=unit(corners[1]-corners[0])
    v=unit(corners[3]-corners[0])
    close(np.cross(u,v),n)
    basis=np.stack([u,v,n],axis=1)
    F=np.eye(4)
    F[:3,:3]=R@basis
    F[:3,3]=B(center)
    frames.append(F)
    close(A(B(corners)),corners)
    for s in 'BA':
        hit=w['faces'][s]
        assert hit['inside']
        close(hit['parameter'],4.6/3)
        close(hit['uv'],[.5,1.63/2.05])
        close(A(hit['point']) if s=='B' else hit['point'],H+4.6*n)
    # Fixed-source comparisons only. No per-room P(n) registration is claimed.
    delta=yy[0]-xy[-1]
    gap=(xy[-1]-center)@n
    close(gap,-4.6)
    close((R@n)@(R@(xy[1]-xy[0])),0)
    close(A(B(xy[-1])),xy[-1])
    close(m['angle'],bearing(n))
    rows.append(dict(room=door['id'],cut=cut,H_deg=bearing(n),M_deg=bearing(np.array(m['edge'])-M),
        first_B=B(door['first']),threshold_B=B(door['threshold']),center_B=B(center),center_A=center,
        ordered_B=B(corners).tolist(),normal_B=R@n,UV=w['faces']['B']['uv'],t=w['faces']['B']['parameter'],
        signed_P_to_plane=gap,reference_P_B=B(xy[-1]),YY_minus_P_B=R@delta,reference_error=norm(delta),
        local_P='nil',local_J='nil',stock=len(w['stock']),first_trial='prospective' if i==1 else 'refused',
        support='nil',turn=0,scope='fixed source PRETEND comparison only'))
assert len(rows)==8
def transfer(i,j): return np.linalg.inv(frames[j])@frames[i]
close(transfer(1,2)@transfer(0,1),transfer(0,2))
cycle=np.eye(4)
for i in range(8): cycle=transfer(i,(i+1)%8)@cycle
drift=np.max(abs(np.linalg.matrix_power(cycle,1000)-np.eye(4)))
p1,p2=res['rooms'][0]['stock']
offset=np.subtract(p2['center'],p1['center'])
local=np.array(p1['basis'])@offset
close(offset,np.array(p1['basis']).T@local)
close(B(p2['center'])-R@offset,B(p1['center']))
print('offset',offset,local,'drift',drift,'delta',R@delta,norm(delta))
print([(r['room'],r['H_deg'],r['M_deg']) for r in rows])
p=Path(__file__)
with p.with_suffix('.csv').open('w') as out:
    writer=csv.DictWriter(out,rows[0],lineterminator='\n')
    writer.writeheader()
    for row in rows: writer.writerow({k:json.dumps(v.tolist() if isinstance(v,np.ndarray) else v) if isinstance(v,(np.ndarray,list)) else v for k,v in row.items()})
for j,(s,theta,ax,path,ray) in enumerate(res['swings']):
    transform=B if s=='B' else np.asarray
    close(path[1:],transform([sacral,seat]))
    close(rotate(np.subtract(path[0],path[1]),np.array(ax),-theta)+path[1],transform(cup))
    close(ray['inverse_a']['toward'],sacral)
    if j<5: close(path,B(res['swings'][j+5][3]))
    for h in ray['sections']:
        assert h['incidence']['locality']=='shared finite vertex'
        close(h['incidence']['parameter'],1.)
        close(h['incidence']['point'],path[1])
    print(s,theta,[h['incidence']['signed'] for h in ray['sections']])
q=Path(os.environ['XXV_PRIVATE_TRIAL'])
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 930 564" role="img">
<title>Station 31 • eight rays and the unjoined J pin</title>
<rect width="930" height="564" fill="#102936"/><g font-family="sans-serif" font-size="15" fill="#f0f6ec">''']
def label(x,y,t): svg.append(f'<text x="{x}" y="{y}">{t}</text>')
def line(a,b,c,width=2):
    svg.append(f'<line x1="{a[0]}" y1="{a[1]}" x2="{b[0]}" y2="{b[1]}" stroke="{c}" stroke-width="{width}"/>')
def dot(a,c,r=4): svg.append(f'<circle cx="{a[0]}" cy="{a[1]}" r="{r}" fill="{c}"/>')
def plan(a): return np.array([257,282])+43*np.array([1,-1])*(np.asarray(a)-H)[[0,2]]
mint='#6de3ca'
gold='#ffc56d'
rose='#ff8ea9'
label(22,31,'31   /   PLAN     +X′ right     +Y′ up     43 px / EX-TENT')
for i,w in enumerate(res['rooms'],1):
    dh=w['door']
    n=np.array(dh['bearing'])
    line(plan(H),plan(H+n*4.6),'#417182')
    for a in ['first','threshold']: dot(plan(dh[a]),mint)
    c=dh['points']
    line(plan(c[0]),plan(c[1]),gold,5)
    x,y=plan(H+5.2*n)
    label(x-5,y+6,i)
for t in (p1,p2):
    a,b=t['footprint'][:2]
    line(plan(a),plan(b),rose,5)
for a,n in [(H,'H'),(M,'M')]:
    dot(plan(a),gold)
    x,y=plan(a)
    label(x-5,y+21,n)
label(22,530,'Mint  1.50 / 3.00     •     Gold  Door 4.60     •     Rose  /01 stock')
label(500,31,'J    /    ELEVATION    +X′ right    −Z′ up')
label(500,58,'Projection along Y′     •     45 px / EX-TENT')
def side(a): return (558+45*(a[0]-3),477-45*a[1])
for points,color in [(xx,mint),(xy,gold),(yy,rose)]:
    a,b=map(side,points)
    line(a,b,color,4)
    for pos in (a,b): dot(pos,color,6)
label(526,104,'P')
label(635,119,'YT → YT   /   separate origin')
label(635,172,'Δ B from P to its filed start')
label(635,197,'(+1.160936, +0.949857, +6.77)')
label(635,222,'Gap 6.934183441')
label(635,280,'Gold   XT → YT ↑')
label(635,303,'YT → XT ↓ retraces gold')
label(635,429,'Rose   start at first approach')
label(580,482,'XT → XT projects to one point')
label(502,530,'Bill Green XXV   /   TURN ZERO   /   0e1cdd6d0')
svg.append('</g></svg>')
fig=''.join(svg)
p.with_suffix('.svg').write_text(fig)
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><title>31 • Eight ROOMINGS</title>
<meta name="viewport" content="width=device-width,initial-scale=1"><style>
body{font:16px/1.4 system-ui;color:#102936;margin:auto;max-width:960px;padding:3%}
a,b{color:#08645b}svg,img{width:100%}h2{border-top:3px solid teal;padding-top:12px}
section{margin-bottom:3em}table{width:100%;font-size:85%;border-collapse:collapse}
td,th{text-align:left;padding:5px;border-bottom:1px solid #c4ddd8}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:16px}figure{margin:0}
@media(max-width:620px){.grid{display:block}table{font-size:70%}body{overflow-wrap:anywhere}}
@page{size:A4;margin:14mm}@media print{section{break-before:page}body{padding:0;font-size:10pt}figure,tr{break-inside:avoid}}
</style><section id="home"><b>CR-292　 /　 31　 /　 AT REST YELLOW　 /　 TURN ZERO</b>
<h1>Eight Doors and the returning pin</h1>
<p><a href="#doors">Survey</a>　<a href="#j">J and Sacral</a>　<a href="#foot">Footings</a>　<a href="#s1">Screens 1–4</a>　<a href="#s5">5–8</a>　<a href="#controls">Controls</a>　<a href="cr292-xxv-u13.html">Prior U13</a></p>''',fig]
add=doc.append
def page(key,title):
    add(f'</section><section id="{key}"><a href="#home">↑ Whole view</a><h2>{title}</h2>')
def table(headers,items):
    add('<table><tr>'+''.join('<th>'+k+'</th>' for k in headers.split('|'))+'</tr>')
    for row in items: add('<tr>'+''.join(f'<td>{v}</td>' for v in row)+'</tr>')
    add('</table>')
add('''<p>From NINTH, take FIRST TOUCH. Direct Door TOUCH centers any of eight marks. BACK restores the entering view. Swirl FROM WITHIN and choose a Door. Only ONE admits the ordinary ROOMING action on this cut. A centered mark alone commits nothing.</p>
<p>B = (x+3,z+5.02,.4−y). Restore A = (x′−3,.4−z′,y′−5.02). Directions omit translation. H is the seated plan reference. M is the EIGHT center. The J elevation shows the fixed source registrations. Per-Door J support remains open.</p>''')
page('doors','M · Signed survey from the same Seat')
table('Door|H °|M °|First B · X′ Y′|Threshold B · X′ Y′|Door B · X′ Y′',[[i+1,round(r['H_deg'],6),round(r['M_deg'],6)]+[fmt(r[k][:2]) for k in ('first_B','threshold_B','center_B')] for i,r in enumerate(rows)])
add('''<p>H = (3,−3) and M = (4.5,−2.5) in A plan, degrees from +Z toward +X. Door ray starts at height 1.63, B Z′ −1.23. Geometric Door center stands at 1.025, B Z′ −.625. The eye-height ray is .605 above it.</p>''')
table('Door|B outward normal|Stock|Ordinary action',[[r['room'],fmt(r['normal_B']),r['stock'],'rooming' if r['stock'] else 'no directed receiver'] for r in rows])
add(f'''<p>All eight ordered Door faces give UV (.5,.795121951) at t=4.60/3. The threshold segment falls short by 1.60. The extended line hits the face. Its intersection is independent of a Pocketing receipt. The fixed P has signed distance −4.60 to every Door plane. The fixed issuing line runs parallel to each.</p>
<p>Let F map the local ordered Door axes and center into B. Re-reference i→j by Fⱼ⁻¹ Fᵢ. Via TWO and directly to THREE agree within 10⁻¹². Across 1,000 circuits the maximum absolute matrix drift was {drift:.4g}. Computational frame comparison only. History and eligibility do not transfer.</p>''')
page('j','G–J · Which line comes back?')
table('Reference|B FROM|B TOWARD',[[k,fmt(B(x[0])),fmt(B(x[1]))] for k,x in zip(['XT→XT','XT→YT','YT→YT','YT→XT'],[xx,xy,yy,yx])])
add('''<p>YT→XT starts exactly at P and ends 2.4 above the XT→XT terminal in A. Dropping along −Y reaches that endpoint. No shared supported attachment follows. The filed YT→YT origin instead matches first approach ONE. Keep P unaltered. Neither a translation nor a coincident copy establishes its identity for another ROOMING.</p>''')
table('Body trial|Axis|Cup B|Cup A',[[s[1],fmt(s[2]),fmt(s[3][0]),fmt(A(s[3][0]))] for s in res['swings'][:5]])
add(f'''<p>Fixed Seat B {fmt(B(seat))}. Fixed Sacral B {fmt(B(sacral))}. At each angle the Cup→Sacral ray meets each hip third at its shared vertex, t=1, signed incidence +.864622516. Counter-rotation restores the Cup. Sacral→Seat is (0,+.175,+.10). The body axis passes through Sacral. P is .175 off its line. The Cup test therefore cannot supply the fixed J pin.</p>
<p>Independent terminal roll axis B {fmt(axis)}. A detached 135° rotation of its first vector gives {fmt(partial)}. Adding 45° gives {fmt(end)}. Invert −45°, −135°. The source refuses exchanging a 135° bearing with a 180° roll. U13–P attachment and intermediate handoff remain unset.</p>
<h3>Valve → Collar → Sail Cloth</h3><p>Valve B {fmt(B(route[1]))}, UV (.5,.5). Direction (0,0,−1), perpendicular to Collar normal. Signed gap −.490233987 survives reversal. Reversing normal changes its sign. Lateral excess 1.343373037, finite distance 1.430028139. All four transported Cloth points invert. No real crossing.</p>''')
page('foot','H–M · Two places and one common aperture')
table('ONE stock|Center B|Half spans|Authority',[[t['ordinal'],fmt(B(t['center'])),str(t['halfSpans']),t['authority']] for t in [p1,p2]])
add(f'''<p>Signed local shift {fmt(local)} on the first basis. World B shift {fmt(R@offset)}. Shared normal, separated parallel footprints. Subtract the world shift before undoing the parent frame. No through-thickness clearance or loaded support follows. The two candidate records precede occupancy. The second depends on the first confirmation. No other room has a local pair on this cut.</p>''')
table('Underfold|Radius|Low center|Sampled material length',[[i,.75,t['trial']['minimum_center_height'],round(t['trial']['material_length'],9)] for i,t in enumerate(foot['footings'],1)])
add('''<p>Workshop minimum 3·2⁻ⁿ predicts .375 for a third placement. Common aperture contact already occurs at segment zero of the first two. The folded material lengths differ. A geometric trial does not grant a third Pocketing. The two stations 12 and 24 stay unacquired. Footing 3, Framing 6, Table at 3, cube side 6 and face diagonal 6√2 keep their units.</p>''')
table('Native arc|Chord c|Developed d|Reserve|Half used c+r/2',[[f"{t['first']} → {t['last']}"]+[round(v,12) for v in (t['chord'],t['developed'],t['developed']-t['chord'],(t['chord']+t['developed'])/2)] for t in foot['signed_intervals']])
add('''<p>Fractions 0, .5 and 1 are detached controls. Recover f = (used−c)/(d−c). Neither arc supplies the elected Road fraction. A vertical interval of −.125 is independent of the decreasing underfold spacing.</p>''')
table('Sail Cloth|Original B|Transported B',[[i+1,fmt(B(x)),fmt(B(y))] for i,(x,y) in enumerate(zip(original,placed))])
add('<p>Restore with the transposed basis about the original Cup. The prospective ONE frame carries no grant to any other Door.</p>')
def capture(width,tag):
    encoded=base64.b64encode((q/f'{width}-{tag}.png').read_bytes()).decode()
    return f'<img alt="{width} • {tag}" src="data:image/png;base64,{encoded}">'
for first in (1,5):
    page('s'+str(first),'Q · Direct Door TOUCH　 /　 390 × 844')
    add('<p>Actual seated controls in frame A. First Purchase remains uncommitted. Compare signed B positions on the survey sheet.</p><div class="grid">')
    for i in range(first,first+4): add(f'<figure><b>Door {i}</b>'+capture(390,i)+'</figure>')
    add('</div><p>BACK restores Standing and view. Context generation advances. The later swirl and entry request are separate.</p>')
page('controls','Q–R · Ordinary controls and consequences')
for width,i in [(800,2),(1440,8)]:
    add(f'<p>{width} px viewport · Direct Door {i} · center A {fmt(rows[i-1]["center_A"])}</p>'+capture(width,i))
add('<p>1280 × 960 · Horse Stanchion B and A</p><div class="grid">'+capture(1280,'B')+capture(1280,'A')+'</div>')
add('''<p>U13 stays selected through winding 0°, 360°, 720°, with elevations 0, 1, 2. The new exact-limit control on the separate /01 successor fixture returns .2735118856906871 in both charts. Typing .273511886 still exceeds capacity.</p>
<a href="cr292-xxv-j-return.md">Evidence and limits</a> · <a href="cr292-xxv-j.csv">Eight signed rows</a><p>Bill Green XXV　 /　 31　 /　 AT REST YELLOW　 /　 TURN ZERO　 /　 CR-292 OPEN</p></section></html>''')
p.with_suffix('.html').write_text(''.join(doc))
