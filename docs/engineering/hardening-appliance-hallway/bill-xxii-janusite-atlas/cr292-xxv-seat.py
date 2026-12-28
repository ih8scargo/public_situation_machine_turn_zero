"""MIX_ENV=test, compiled c68ef19fe, NumPy. Replay sealed probes without rewriting them."""
from pathlib import Path
out=Path(__file__)
previous=out.with_name('cr292-xxv-ground.py').read_text().replace('3d464d8e3239814985663b174ef20276610223fc','c68ef19fe1fbf84aa031ea7b75e238ba33d7cfb5')
exec(previous[:previous.rindex("with out.with_suffix('.csv')")]+previous[previous.index("for i,(p,q) in enumerate(zip(cap,foot)):"):previous.rindex("svg=[")]+previous[previous.index('register=read('):])
u={}
exec(out.with_name('cr292-xxv-u13.py').read_text().replace('4008d213b8dcc57dc8b7f6db80160fa9c246a64d',cut).split('def point(')[0],dict(__file__=str(out)),u)
print(u['A']['w']['center'],u['A']['w']['aperture'])
print(native['rooms'][0].keys())
extra="""
alias PublicSituationMachineTurnZero.Architecture.{AtRestCenteredCourse,CardThreshold,AtRestRoomingSurvey,CardRelationings,TraversalingPurchase}
m=TraversalingPurchase.medium()
p=[m["hips"]["left"],m["sacral"],m["hips"]["right"]]
a=for c <- ~w(B A), theta <- [-45,0,45] do
  AtRestCenteredCourse.hip_trial(%{points: Enum.map(p,&CardRelationings.point(&1,c))},theta,%{},c)
end
b=for i <- 1..8 do
  g=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
  r=AtRestRoomingSurvey.read(g)
  %{pair: r.pair, footprints: Enum.map(g.pockets,& &1.footprint)}
end
IO.puts(Jason.encode!([a,b]))
"""
trials,pairs=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',extra],text=True).splitlines()[-1])
ledger=[]
def save(kind,key,source,points,**fields):
    p=v(points)
    close(A(B(p)),p)
    ledger.append(dict(kind=kind,key=key,source=source,native=p,signed=B(p),inverse=A(B(p)),mounted='NIL',**fields))
P=v(live['sacral'])
axis=v([1,0,0])
up=v([0,1,0])
hip=v([live['Lhip'],P,live['Rhip']])
w=json.loads(witness.read_text())
patch={k:v(q) for k,q in w['contactPatches'].items()}
def pitch(q,degrees):return spin(q,P,axis,degrees)
def yaw(q,degrees):return spin(q,seat,up,degrees)
for t in trials:
    f=B if t['out_reading']['chart']=='B' else v
    theta=t['pitch']
    pose=pitch(hip,theta)
    close(t['out_reading']['after'],f(pose))
    close(t['returned'],f(hip))
    close(t['relative_height'],pose[2,1]-pose[0,1])
    assert t['physical_turn'] is None
    save('native hips',t['out_reading']['chart']+str(theta),'AtRestCenteredCourse.hip_trial',pose,delta=t['relative_height'])
print('Hip',[(t['pitch'],t['relative_height']) for t in trials[:3]])
contacts=[]
for side,q in patch.items():
    close(q.mean(0),L[side+'seat'])
    close(normal(q),-up)
    close(normal(B(q)),[0,0,1])
    for angle in [0,-.001,.001,-45,45]:
        for turn_angle in [0,90,-90,180,-180]:
            moved=yaw(pitch(q,angle),turn_angle)
            recovered=pitch(yaw(A(B(moved)),-turn_angle),-angle)
            close(recovered,q)
            assert np.max(np.abs((moved-seat)[:,[0,2]]))<.35
            height=moved[:,1]-P[1]
            close(height,-(q[:,2]-P[2])*math.sin(math.radians(angle)))
            area=length(np.cross(moved[1]-moved[0],moved[3]-moved[0]))
            close(area,.0144)
            save('contact trial',f'{side}/{angle}/{turn_angle}','body-witness/contactPatches',moved,start=q,angle=angle,yaw=turn_angle,normal=normal(B(moved)),gap=height,flat_area=area if angle==0 else 0,projected_area=area*math.cos(math.radians(angle)),back=A(B(recovered)))
            if side=='L' and turn_angle==0:contacts.append((angle,height.min(),height.max(),area*math.cos(math.radians(angle))))
print('contact',contacts)
segments=[]
for key,l,r,rad in w['segments']:
    old=v([L[l],L[r]])
    new=v([live[l],live[r]])
    d0,d1=[length(q[1]-q[0]) for q in (old,new)]
    close(length(B(new)[1]-B(new)[0]),d1)
    segments.append((key,rad,d0,d1,d1-d0))
    save('segment',key,'body-witness/segments + Gallery',new,start=old,radius=rad,archive_length=d0,current_length=d1,delta=d1-d0,minY=new[:,1].min()-rad)
diff=segments[3][3]-segments[9][3]
print('thigh',diff,.04-diff)
for side in 'LR':
    h,k,a=[v(live[side+x]) for x in ('hip','knee','ankle')]
    # Nearest knee on the intersection of thigh and shin spheres.
    r=length(k-a)
    D=length(a-h)
    e=unit(a-h)
    along=(.52**2-r*r+D*D)/(2*D)
    center=h+e*along
    k2=center+unit(k-center-e*((k-center)@e))*math.sqrt(.52**2-along**2)
    close([length(k2-a),length(k2-h)],[r,.52])
    save('two spheres',side,'detached fixed ankle',k2,start=k,delta=length(k2-k))
    print('knee',side,k2,length(k2-k))
for key,p in L.items():
    save('body',key,'body-witness/landmarks + Gallery',live[key],start=p,opposed=B(opp(live[key])))
for label,p in w['hands'].items():
    target=v(p['target'])
    a,b,c=[v(L['R'+k]) for k in ['shoulder','wrist','fingers']]
    margin=.583-length(a-target)
    distance=length(target-c)
    close([margin,distance],[p['margin'],p['posed_surface_distance']])
    t=np.clip((target-b)@(c-b)/((c-b)@(c-b)),0,1)
    gap=length(target-(b+t*(c-b)))-.017
    save('right hand',label,'body-witness/hands',target,margin=margin,fingers=distance,capsule_gap=gap,t=t)
    print(label,margin,distance,gap,t)
for name in ['head','mouth','eye','Leye','Reye','Lear','Rear']:
    for theta in [30,-30]:
        neck=v(L['neck'])
        q=v([L[name]])
        result=yaw(spin(spin(q,neck,axis,-theta),neck,up,theta),180)
        close(spin(spin(yaw(A(B(result)),-180),neck,up,-theta),neck,axis,theta),q)
        save('head',name+str(theta),'frames.js apparatus',result,start=q)
work=v(u['A']['w']['center'])
ap=v(u['A']['w']['aperture'])
close(B(work),u['B']['w']['center'])
for i,(p,q) in enumerate(zip(cap,foot),1):
    for chart,f in [('B',B),('A',v)]:
        close(ray(f(q),f(work)-f(q),f(ap))[:3],[1,.5,.5])
        hit=ray(f(q),f(work)-f(q),f(cap))
        save('CAP',chart+str(i),'source-world cb:seat-back + ProjectioningLawU13 Workshop',p,start=f(q),end=f(p),face=f(cap),normal=normal(f(cap)),through=f(work),tuvMiss=hit)
        if chart=='B':print('cap',i,hit)
    for location in [q,[q[0],1.1,q[2]]]:
        assert ray(v(location),up,ap) is None
        crossing=ray(v(location),work-v(location),cap)
        assert crossing[3]>0
        save('projection',str(i)+'/'+str(location[1]),'Workshop center trial',location,end=work,tuvMiss=crossing)
margins=[]
for i in [4,0,1,2,3,5,6,7]:
    door=doors[i]
    direction=-v(doors[(i+4)%8]['bearing'])
    face=v(door['points'])
    t,a,b,miss=ray(turn(H),direction,face)
    close([t,a,b,miss],ray(B(turn(H)),R@direction,B(face)))
    margin=.42-abs(a-.5)*.84
    margins.append((door['id'],a,b,margin))
    save('opposite',door['id'],'responsive-registration + AtRestRoomingSurvey',turn(H),end=turn(H)+direction*t,margin=margin,footprints=pairs[i]['footprints'],shell=pairs[i]['pair']['shell_margins'],directed=i==0)
print('margins',[round(row[-1],7) for row in margins])
print('shell',pairs[3]['pair']['shell_margins'])
glass=v(world['stock']['cb:glass']['bounds'])
for depth in [1.5,1.54875,3,4.6]:
    save('scissor',str(depth),'constant HALF-width trial',H+depth*v(doors[0]['bearing']),margin=.42-depth*16/59)
for z0 in glass[:,2]:
    for direction in [v([0,0,1]),v([0,.77,2]),d,v(doors[0]['bearing'])]:
        hit=H+direction*(z0-H[2])/direction[2]
        save('Glass',str(z0)+'/'+str(direction),'Eye line trial',hit,start=H,delta=hit[1]-1.75,side=.8-abs(hit[0]-3))
fprobe="""
alias PublicSituationMachineTurnZero.Architecture.{AtRestScene,AtRestCenterThrough,OriginatingStanding,AtRestNativeIII}
light=Enum.find(AtRestScene.read().things,&(&1.id=="projectioning-light")).registration
{:ok,blank}=AtRestNativeIII.operate(nil,nil,%{prospect: %{"predecessor"=>%{}}},%{"action"=>"cancel-successor"},nil)
true=blank==AtRestNativeIII.initial()
IO.puts(Jason.encode!([light,OriginatingStanding.read()["pointing"]["outComparison"],AtRestCenterThrough.fifth_endpoint_comparison("B"),AtRestCenterThrough.fifth_endpoint_comparison("A")]))
"""
light,pointing,fb,fa=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',fprobe],text=True).splitlines()[-1])
for key in ['from','rotated','unrotated']:
    close(fb[key],B(fa[key]))
    save('FIFTH',key,'AtRestCenterThrough.fifth_endpoint_comparison',fa[key],delta=fb['delta'])
close(R@v(fa['delta']),fb['delta'])
close(v(fb['rotated'])+fb['reciprocal'],fb['unrotated'])
print('Fifth',fb['from'],fb['delta'])
for side,q in patch.items():
    for key in ['from','rotated','unrotated']:
        r=v(fa[key])
        save('FIFTH to patch',side+key,'detached nearest point',np.clip(r,q.min(0),q.max(0)),start=r,delta=length(r-np.clip(r,q.min(0),q.max(0))))
o,b=v(pointing)
for z0 in glass[:,2]:
    t=(z0-o[2])/(b[2]-o[2])
    p=o+t*(b-o)
    save('pointing',str(z0),'OriginatingStanding OUT',p,start=o,t=t,delta=p[1]-(H+(o-H)*(z0-H[2])/(o[2]-H[2]))[1])
    print('pointing',t,p)
for i,door in enumerate(doors):
    q=v(door['points'])
    origin=v(light['origin'])
    direction=v(light['direction'])
    ans=ray(origin,direction,q)
    close(ans,ray(B(origin),R@direction,B(q)))
    save('fixed Light',door['id'],'AtRestScene projectioning-light',origin,end=origin+ans[0]*direction,tuvMiss=ans,delta=direction@normal(q))
    print('Light',i+1,ans.round(3))
for s in 'LR':
    p,k=[v(live[s+j]) for j in ('hip','knee')]
    t=(1.1-p[1])/(k[1]-p[1])
    x=p+t*(k-p)
    assert (abs(x[[0,2]]-seat[[0,2]])<.35).all()
    save('thigh crossing',s,'detached straight capsule axis',x,start=p,end=k,t=t,delta=x[1]-1.1)
    print('pan crossing',s,x)
with out.with_suffix('.csv').open('w') as file:
    wr=csv.DictWriter(file,dict.fromkeys(k for row in ledger for k in row),lineterminator='\n')
    wr.writeheader()
    for row in ledger:wr.writerow({k:encode(x) for k,x in row.items()})
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 522" role="img"><title>Pan occupation in plan and pitch around the Sacral point</title><rect width="960" height="522" fill="#112e3b"/><g font-family="sans-serif" font-size="16" fill="#fff7dd">''']
def text(x,y,s,c='#fff7dd'):
    svg.append(f'<text x="{x}" y="{y}" fill="{c}">{s}</text>')
def path(q,c,w=2,fill='none'):
    pts=' '.join('%g,%g'%tuple(p) for p in q)
    svg.append(f'<polyline points="{pts}" fill="{fill}" stroke="{c}" stroke-width="{w}"/>')
def dot(p,c):
    svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="5" fill="{c}"/>')
gold='#ffd273'
teal='#72ded3'
red='#ff927c'
text(29,36,'01    /    Pan plan     +X →   +Z ↑')
text(492,36,'02    /    Pitch from P     +Z →   +Y ↑')
def plan(q):return v([220,260])+v([500,-500])*(q-seat)[[0,2]]
def elev(q):return v([565,258])+v([1950,-1950])*(q-P)[[2,1]]
path([(45,85),(395,85),(395,435),(45,435),(45,85)],teal)
for k,q in patch.items():
    path([plan(p) for p in [*q,q[0]]],gold,2,'#655435')
    center=plan(q.mean(0))
    text(center[0]-7,292,k)
    dot(plan(live[k+'hip']),teal)
for row in ledger:
    if row['kind']=='thigh crossing':dot(plan(row['native']),red)
dot(plan(P),gold)
text(210,371,'P')
text(63,118,'Pan   .70 × .70')
text(48,474,'● Civic Hip',teal)
text(174,474,'● Thigh axis at Y 1.10',red)
path([(484,258),(906,258),(906,375),(484,375),(484,258)],teal,1,'#234753')
for a,c in [(-45,teal),(0,gold),(45,red)]:
    q=pitch(patch['L'],a)
    path([elev(P),elev(q[0])],c,1)
    path([elev(q[0]),elev(q[3])],c,6)
dot(elev(P),gold)
text(539,249,'P')
text(784,76,'−45°  lift',teal)
text(757,240,'0°  flat',gold)
text(784,457,'+45°  cut',red)
text(498,351,'Pan   .06')
text(493,496,'Both patches coincide in this side view.')
svg.append('</g></svg>')
fig=''.join(svg)
out.with_suffix('.svg').write_text(fig)
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><title>31 · Seat contact and FIFTH</title><style>
@page{size:A4;margin:15mm}body{font:15px/1.42 system-ui;color:#163847;margin:auto;max-width:940px}
section{break-before:page;padding:1em}section:first-child{break-before:auto}h1{font-size:30px;line-height:1.12;margin:14px 0}
b,a{color:#07655d}table{width:100%;font:13px/1.45 monospace;border-collapse:collapse}td,th{text-align:left;padding:4px}tr:nth-child(even),th{background:#e4f2ef}svg{display:block;width:100%}nav{display:flex;gap:19px;flex-wrap:wrap}aside{padding:12px;background:#fff0d6}div{overflow:auto}@media print{section{padding:0}div{overflow:visible}}
</style><section id="home"><b>31　/　BILL GREEN XXV　 /　 CR-292　 /　 c68ef19fe</b>
<h1>When YT rises, what stays seated?</h1><nav><a href="#contact">Contact</a><a href="#body">Body</a><a href="#five">FIFTH</a><a href="#door">Return</a></nav>
<p>The prepared Hip motion holds Sacral P and turns the Hip triangle about +X. Extending it to both archived Seat Squares is a separate rigid trial.</p>''',fig]
add=doc.append
def sheet(k,s):
    add(f'</section><section id="{k}"><a href="#home">31　 /　 TWO SEAT SQUARES</a><h1>{s}</h1>')
def table(h,items):
    add('<div><table><tr>'+''.join('<th>'+k+'</th>' for k in h.split('|'))+'</tr>')
    for row in items:add('<tr>'+''.join(f'<td>{x:.8f}</td>' if isinstance(x,float) else f'<td>{x}</td>' for x in row)+'</tr>')
    add('</table></div>')
table('Pitch|YT − XT height|Lowest gap|Highest gap',[(a,trials[i]['relative_height'],*next(k[1:3] for k in contacts if k[0]==a)) for i,a in enumerate([-45,0,45])])
add('''<p>Each neutral patch covers .0144 square EX-TENT. The thigh axes already cross the finite Pan inside its outline. Plan scale 500 px per unit, profile 1950.</p><aside>At −45° YT is higher, but even the nearest patch edge lifts .01767767. Independent contact motion or a measured support is needed.</aside>''')
sheet('contact','Read the eight corners from B')
def coords(q):return ' '.join(f'{n:.4f}' for n in q)
table('Corner|Signed B|Recovered A',[(side+str(i),coords(B(p)),coords(A(B(p)))) for side,q in patch.items() for i,p in enumerate(q,1)])
add('''<p>Archived winding +X then +Z gives A −Y and B +Z′. Pan UP opposes this normal. Both patches have .115 lateral clearance. Their centers are .350 apart with .230 interior gap and .470 outer span. Sacral is .025 behind the rear edges. It is .085 behind their joint midpoint.</p>
<h2>First departure from the Pan</h2>''')
table('Pitch °|Minimum gap|Maximum gap|Plan area each',sorted(contacts))
add('''<p>Gap = −(Z + 3.175) sin θ. Every nonzero pitch near neutral changes the entire patch contact. At +45°, .007182338 of each square lies inside .06-thick stock. The rest passes through the underside. First underside contact occurs at +24.443335°.</p>
<p>Pure yaw preserves height. The largest corner radius is below .279 so every heading fits the .35 half-width. Steps 0°, ±90°, ±180° returned within 10⁻¹². The opposite heading switches sides and moves the patches forward. It provides no second owner measurement.</p>
<aside>Recover A from (X−3,.4−Z,Y−5.02). Undo seated yaw about Seat, then pitch about P. Native Head motion uses its own Neck pivot. Five ordered W/M strokes and a supported pin remain unfiled.</aside>''')
sheet('body','Fifteen finite body segments')
table('Segment|Radius|Archive|Gallery|Change',segments)
add('''<p>Gallery changes the civic Hip references and retains the Knees. The two resulting thigh lengths differ by .039459640. The .000540360 remaining to .04 has no registered tolerance role.</p>''')
table('Trial|Nearest knee preserving shin and .520 thigh|Move',[(r['key'],coords(r['native']),r['delta']) for r in ledger if r['kind']=='two spheres'])
add('''<p>These nearest points on the intersection of two spheres keep the current Hip and archived Ankle. A knee relocation needs an authored joint constraint and collision check. The two foot capsules bottom at Y .173, clear of Groundward.</p>
<h2>Right Hand comparison</h2>''')
table('Target|Reach margin|Finger point|Capsule gap',[(r['key'][8:],r['margin'],r['fingers'],r['capsule_gap']) for r in ledger if r['kind']=='right hand'])
add('<p>All four target points miss the .017-radius Wrist–fingers capsule. The closest Cage endpoint is Wrist. Target surface thickness is unknown.</p>')
sheet('five','FIFTH • three different tests')
add('''<p><b>01 / Structural comparison</b>　B reference (11,4.434213562,−4.014213562). The two .01 endpoints differ by B (0,+.005,+.002071068), norm .005411961. Subtract that delta to recover the unrotated endpoint. The directed material fifthPoint remains NIL.</p>
<p><b>02 / Horse Stanchion</b>　U13 displays 14. Common Stitch 13, normalized center .50, ONE reserved. At 0°, 360°, 720° the filed winding rises 0, 1, 2 from its start. Two is the upper sampled rise for that course. World maximum and nesting mount are open.</p>
<p><b>03 / Workshop center trial</b>　B center (18,5.02,−2.6). Vertical CAP rises run parallel to the aperture. Directing each base toward this center hits aperture center but crosses the CAP plane far outside the stock.</p>''')
table('Pair|B CAP endpoint|CAP t|Miss',[(r['key']+' ↔ A'+r['key'][1],coords(r['signed']),r['tuvMiss'][0],r['tuvMiss'][3]) for r in ledger if r['kind']=='CAP' and r['key'][0]=='B'])
add('''<p>Each start shares its endpoint X′,Y′ at Z′ .4. The A wound face normal +Y becomes B −Z′. The .650 from contact to CAP differs from the 1.750 Groundward rise. Glass lower boundary and inclined FOUR center share elevation only. Fitted TENTH corners remain NIL.</p>
<h2>Through Glass</h2>
<p>The seated Eye toward Cross meets near and far Glass at Y 2.38691 and 2.390375. Pointing OUT from Cross must run backwards to meet them at 2.366 and 2.375. The fixed horizontal Bar misses low by .12. The independent Light misses all eight finite Doors on its fixed course.</p>
<aside>The first missing join is a measured owner-local Seat and directed receiver at the same occasion, with support and an inverse. Retain the whole .01.</aside>''')
sheet('door','FIVE first • eight opposite rays')
add('<p>Trial origin T in plan at Eye height 1.63. Reverse the opposite bearing. A positive jamb margin enters the finite Door. Source eligibility is independent.</p>')
table('Door|u|v|Margin|Own FIRST',[(k,x,y,z,'yes' if k.endswith('01') else 'NIL') for k,x,y,z in margins])
add('''<p>At H, reversing FIVE leaves +15.172915346° to ONE. Constant half-width .42 minus depth × 16/59 gives +.013220339 at 1.50, zero at 1.54875, −.393559322 at THREE and −.827457627 at 4.60. At FOUR the second footprint shell margin remains −.678525328.</p>
<h2>Ordinary Return • isolated Chromium</h2>
<p>NINTH → Measuring Diorama → TWO → Registered Body. Cards TWO, FIVE and NINE returned focus to the opener at 1440 pointer, 390 touch and 900 keyboard. All 32 Gallery selections returned. On phone, Withhold retained the FIVE and ONE centers. Back restored standing and view, with a new context generation.</p>
<p>ONE preview closed without receipt. Two disposable owners were refused 02 as FIRST. Another took 01 then its eligible 02 after stale sequence refusal. No second directed source arose from FIVE.</p>
<p>Support still stops at the 27→28 transfer. Keep the original terminal pin. Valve to Collar signed gap −.490233987. No loaded Cloth or simultaneous two-Footing claim.</p>
<aside>Station 31　 /　 CR-292 OPEN　 /　 AT REST YELLOW　 /　 TURN ZERO</aside></section></html>''')
out.with_suffix('.html').write_text(''.join(doc))
