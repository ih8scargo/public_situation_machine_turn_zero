"""Station 31 · run from compiled a010b4bb7, MIX_ENV=test with NumPy and sealed adjacent sources."""
from pathlib import Path
out=Path(__file__)
prior=out.with_name("cr292-xxv-closing.py").read_text().replace('df435de849e13ad25c157e3036e46a9eb4acf018','a010b4bb70c6eff0a57090b5d9be7e40f13acf9a')
exec(prior.rsplit("with out.with_suffix('.csv')",1)[0])
assert len(ledger)==119
ledger=[]
room_probe="""
alias PublicSituationMachineTurnZero.Architecture.{CardThreshold,AtRestRoomingSurvey}
rows=for i <- 1..8 do
  g=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
  s=AtRestRoomingSurvey.read(g)
  %{door: s.door, charts: s.charts, first: s.opening != nil, survey: s.survey, pair: s.pair, receivers: s.native_receivers}
end
IO.puts(Jason.encode!(rows))
"""
rooms=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',room_probe],text=True).splitlines()[-1])
summary=[]
for i,row in enumerate(rooms):
    a,b=[row['charts'][s] for s in 'AB']
    close(B(a['forward']),b['forward'])
    close(B(a['inverse']),b['inverse'])
    close(b['forward'][::-1],b['inverse'])
    close(R@v(a['local_offset']),b['local_offset'])
    start,one,two=v(a['forward'])
    theta=a['parent_degrees']
    local=v(a['local_offset'])
    close(yaw(v([start]),theta)[0]+local,two)
    close(yaw(v([two-local]),-theta)[0],start)
    wrong=yaw(v([two]),-theta)[0]-local
    close(length(start-wrong),b['wrong_order_residual'])
    close(yaw(post,theta),post)
    close(yaw(v([H]),theta)[0],H)
    assert row['first']==(i==0) and row['pair']['support'] is None
    q=v(doors[i]['points'])
    proposal=q.mean(0)+.1*unit(q[1]-q[0])
    save('Pocket',row['door'],'AtRestRoomingSurvey.charts',v(a['forward']),back=b['inverse'],offset=b['local_offset'],parent=b['parent_offset'],angle=theta,wrong=b['wrong_order_residual'],first=row['first'],face=B(q),mark=B(q.mean(0)),preview=B(proposal),eye=b['eye'],camera=b['camera'],receiver=row['receivers'])
    summary.append((i+1,theta,local,b['local_offset'],b['wrong_order_residual']))
    print('room',i+1,theta,local.round(6),b['wrong_order_residual'])
print('native',rooms[0]['receivers'],rooms[4]['receivers'],rooms[0]['charts']['B']['eye'])
hips=[]
for side,q in patch.items():
    base=q.mean(0)
    old=v(L[side+'hip'])
    cur=v(live[side+'hip'])
    under=cur-.08*up
    close(old-base,.08*up)
    diff=cur-base
    d=length(diff)
    planGap=length(under-base)
    margin=np.min(np.minimum(under-q.min(0),q.max(0)-under)[[0,2]])
    assert margin>0 and d>.08
    hips.append((side,*diff,planGap,d,margin))
    print('Hip',side,d,d/2,d-.08,margin,under)
    paths={'archive':(base,old),'civic chord':(base,cur),'vertical trial':(under,cur)}
    for name,(origin,end) in paths.items():
        triple=v([origin,(origin+end)/2,end])
        for angle in [0,-.001,.001,-45,45]:
            for idx,turn in enumerate([0,180]+[r['parent_degrees'] for r in [x['charts']['A'] for x in rooms]]):
                moved=yaw(pitch(triple,angle),turn)
                back=pitch(yaw(A(B(moved)),-turn),-angle)
                close(back,triple)
                close(length(moved[2]-moved[1]),length(end-origin)/2)
                step=B(moved[1])-B(moved[0])
                close(B(moved[2])-B(moved[1]),step)
                close(B(moved[2])-step-step,B(moved[0]))
                close(step@v([0,0,-1]),moved[1,1]-moved[0,1])
                corners=yaw(pitch(q,angle),turn)
                close(pitch(yaw(A(B(corners)),-turn),-angle),q)
                save(name,side+'/'+str(angle)+'/'+str(idx),'archive + civic-registration detached',moved,angle=angle,yaw=turn,back=back,offset=step,half=length(step),projection=-step[2],gap=moved[0,1]-1.1,face=B(corners),edge_gaps=corners[:,1]-1.1)
                if idx==0 and angle and name=='vertical trial':print('support',side,angle,moved[0,1]-1.1,-step[2])
for key,z in [('HERE',-3),('NEXT',3)]:
    square=v([[1,0,z+2],[5,0,z+2],[5,0,z-2],[1,0,z-2]])
    if key=='HERE':close(square,squares[0]['boundary'][:4])
    for i,p in enumerate(square,1):
        save('floor rise',key+str(i),'centered FOUR trial',v([p,p+1.75*up,p+6*up]),face=B(square),offset=R@(1.75*up))
for z in [-1.034,-1.025,-1]:
    t=(z+3)/3
    p=H+t*(F-H)
    close(B(F)+(1-t)*(B(H)-B(F)),B(p))
    save('Eye trace',str(z),'direct joint trial',p,gap=p[1]-1.75,offset=R@(.04*up))
wordprobe="""
alias PublicSituationMachineTurnZero.Architecture.{FurnishingSurface,CardMotor,InscriptionResolution,AtRestWobblingSquare,ThereHereRegard,Computatorium}
r=FurnishingSurface.ordinary_proposal(CardMotor.initial()) |> FurnishingSurface.road_registration()
word=InscriptionResolution.transport(r["path"],r["developed"],8,r["projection"]) |> Enum.filter(&(&1["word"]=="SITUATION"))
trial=AtRestWobblingSquare.particularizing_detent("B")
e=ThereHereRegard.detent_reference("B")
IO.puts(Jason.encode!([word,trial,Map.take(e,[:mark,:addresses,:forward]),Computatorium.registration().inscriptions]))
"""
word,trial,e,refs=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',wordprobe],text=True).splitlines()[-1])
assert ''.join(row['letter'] for row in word)=='SITUATION'
for l,r in zip(word,word[1:]):close(l['samples'][-1]['point'],r['samples'][0]['point'])
course=v([row['samples'][0]['point'] for row in word]+[word[-1]['samples'][-1]['point']])
for j in range(1,5):
    for k,points in [('out',course),('return',course[::-1])]:
        save('SITUATION',k+str(j),'InscriptionResolution.transport • repeated comparison',points,back=B(points[::-1]),receiver=None)
close(trial['local_inverse'][::-1],trial['local'])
assert trial['receiving_normal'] is None
save('E',str(e['addresses']),'ThereHereRegard.detent_reference',A(e['forward']),back=e['forward'][::-1])
for row in refs:
    if row['id'] in ['xt-toward-yt','yt-toward-yt']:
        save('Table',row['id'],'Computatorium.registration',row['points'],back=B(row['points'][::-1]))
print('course',course[0],course[-1],length(course[-1]-course[0]),trial['lower_right_depth'],trial['halfway_depth'],trial['remaining_at_zero'])
with out.with_suffix('.csv').open('w') as file:
    wr=csv.DictWriter(file,dict.fromkeys(k for row in ledger for k in row),lineterminator='\n')
    wr.writeheader()
    for row in ledger:wr.writerow({k:encode(x) for k,x in row.items()})
# Four views share one point set. Screen coordinates are for display only.
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 626" role="img"><title>Two FOUR trials inside adjacent SIX with a common point key</title><rect width="960" height="626" fill="#102f3c"/><g font-family="sans-serif" font-size="16" fill="#f7f6e9">''']
teal='#72e2ce'
gold='#ffcf73'
rose='#ff9388'
def text(x,y,s,c='#f7f6e9'):
    svg.append(f'<text x="{x}" y="{y}" fill="{c}">{s}</text>')
def path(points,c,width=2,dash='none'):
    pts=' '.join('%g,%g'%tuple(p) for p in points)
    svg.append(f'<polyline points="{pts}" stroke="{c}" stroke-width="{width}" fill="none" stroke-dasharray="{dash}"/>')
def dot(p,c):
    svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="5" fill="{c}"/>')
def plan(p):return [146-24*(p[0]-3),320-24*p[2]]
def front(p):return [322+31*p[0],268-31*p[1]]
def side(p):return [570+39*p[2],552-31*p[1]]
def ob(p):return [651+22*p[0]+14*p[2],254-23*p[1]-6*p[2]]
text(26,39,'01   Plan')
text(26,66,'−X →    +Z ↑')
text(294,39,'02   Elevation   X / Y')
text(579,39,'03   Oblique')
text(294,335,'04   Longitudinal   Z / Y')
for f in [plan,front,side,ob]:
    for q in frames:
        for h in [0,6]:
            path([f(p+up*h) for p in [*q,q[0]]],'#6d8e9f',1.5)
        for p in q:path([f(p),f(p+6*up)],'#6d8e9f',1.5)
    for k in ['HERE','NEXT']:
        q=[r['native'][0] for r in ledger if r['kind']=='floor rise' and r['key'].startswith(k)]
        for h in [0,1.75]:
            path([f(p+up*h) for p in [*q,q[0]]],teal,2,'5 3' if h else 'none')
        for p in q:path([f(p),f(p+1.75*up)],teal,1)
    path([f(p) for p in post],rose,3)
    path([f(H),f(F)],gold,2)
    for p,c in [(H,rose),(F,gold),(top,teal)]:dot(f(p),c)
text(119,241,'NEXT')
text(118,435,'HERE')
text(29,528,'● Eye / Post',rose)
text(29,554,'● Joint FIFTH',gold)
text(29,580,'● U13 max',teal)
text(305,597,'B mapping     X → X′     Z → Y′     Y → −Z′     /     common identifiers')
svg.append('</g></svg>')
fig=''.join(svg)
out.with_suffix('.svg').write_text(fig)
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>31 · Eight ROOMINGS</title><style>
@page{size:A4;margin:15mm}body{font:15px/1.44 system-ui;color:#153948;margin:auto;max-width:950px}
section{break-before:page;padding:1em}section:first-child{break-before:auto}h1{font-size:30px;line-height:1.14;margin:14px 0}
b,a{color:#08655e}table{width:100%;font:13px/1.5 monospace;border-collapse:collapse}td,th{text-align:left;padding:5px}tr:nth-child(even),th{background:#e4f2ef}svg{display:block;width:100%}nav{display:flex;gap:17px;flex-wrap:wrap}aside{padding:13px;background:#fff0d6}div{overflow:auto}button,select{padding:10px;font:inherit;background:white;border:1px solid #35726d;border-radius:4px;margin:2px}button[aria-pressed=true]{background:#0a615e;color:white}output{display:block;background:#112f3d;color:#eafff4;padding:14px;white-space:pre-wrap;font:14px/1.55 monospace;margin:12px 0} @media print{section{padding:0}div{overflow:visible}button,select{padding:5px}}
</style><section id="home"><b>31　/　BILL GREEN XXV　 /　 CR-293　 /　 a010b4bb7</b>
<h1>What turns from the occupied Seat?</h1><nav><a href="#split">Two HALFs</a><a href="#contact">First lift</a><a href="#floor">Four views</a><a href="#test">Return</a></nav>
<p>Choose a surveyed Door. The table and live comparison use signed B coordinates. The Eye remains at (6, 2.02, −1.23). The offline controls read recorded geometry only.</p>
<div id="doors" aria-label="ROOMING"></div><button id="opposite">Opposite</button><button id="preview">Preview +.10</button><button id="hold">Withhold</button><button id="back">Back</button>
<output id="read" aria-live="polite"></output>''']
add=doc.append
def page(k,title):
    add(f'</section><section id="{k}"><a href="#home">31　 /　 SEATED EYE</a><h1>{title}</h1>')
def tab(head,items):
    add('<div><table><tr>'+''.join('<th>'+k+'</th>' for k in head.split('|'))+'</tr>')
    for row in items:add('<tr>'+''.join(f'<td>{x:.7f}</td>' if isinstance(x,float) else f'<td>{x}</td>' for x in row)+'</tr>')
    add('</table></div>')
def fmt(q):return ' '.join(f'{n:.5f}' for n in q)
tab('Door|Yaw °|ONE → TWO ΔB|Wrong inverse|First',[(i,t,fmt(b),w,'own' if i==1 else 'NIL') for i,t,l,b,w in summary])
add('''<p>Subtract the signed local displacement before undoing parent yaw about Seat. The correct inverse recovered all eight within 10⁻¹². The .10 proposal runs along the Door edge. It is separate from the Pocket offset.</p><aside>Only /01 offers its own FIRST. On the other seven Doors the proposed mark remains inspectable. A positive jamb margin does not grant an opening.</aside>''')
page('split','Can .04 + .04 reach each Hip?')
add('''<p>Each civic Hip rises .080 from the corresponding archived patch center. Both have a sideways component. Their full lengths exceed .080 by .006891042. Bending two .04 links shortens their endpoint distance further.</p>''')
tab('Side|ΔX|ΔY|ΔZ|Plan|Length',[(s,x,y,z,g,d) for s,x,y,z,g,d,m in hips])
add('''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 315" role="img"><title>True scale in the vertical plane of either displacement</title><rect width="800" height="315" fill="#112f3d"/><g fill="#f7f7ea" font-family="sans-serif" font-size="16"><path d="M120 260 V60 H204.781 V260 Z" fill="none" stroke="#71dace" stroke-width="3"/><path d="M120 260 L204.781 60" stroke="#ffcc72" stroke-width="4"/><path d="M95 160 H265" stroke="#fff" stroke-dasharray="5 5"/><circle cx="162.39" cy="160" r="5" fill="#ffcc72"/><text x="12" y="65">Y 1.18</text><text x="12" y="165">Y 1.14</text><text x="12" y="265">Y 1.10</text><text x="92" y="290">Center</text><text x="196" y="290">Foot*</text><text x="98" y="39">Old Hip</text><text x="195" y="39">Civic Hip</text><text x="316" y="79" fill="#ffcc72">Center → civic Hip</text><text x="316" y="108">.043445521 per straight HALF</text><text x="316" y="164" fill="#71dace">Vertical trial from Foot*</text><text x="316" y="192">.040000000 per HALF</text><text x="316" y="246">* Projection onto the patch. No load assigned.</text><text x="316" y="273">Scale 2,500 px per EX-TENT</text></g></svg>
<h2>Where a vertical pair could stand</h2>''')
tab('Side|Projected foot A|Projected foot B|Edge clearance',[(s,fmt(p),fmt(B(p)),m) for s,x,y,z,g,d,m in hips for p in [v(live[s+'hip'])-.08*up]])
add('''<p>With fixed rise .080, equality requires both steps parallel to UP. The foot directly below the civic Hip is the unique vertical solution on the neutral plane. Both feet lie inside the patches. The centered archive separately satisfies two .04 lengths to its own Hip.</p>
<aside>The midpoint level alone does not identify an owner. Ascend A +.04 Y twice, B −.04 Z′ twice. Descend in reverse. HERE and OVER ACROSS still need measured face assignments.</aside>''')
page('contact','What separates first?')
add('''<p>Active pitch α about +X at Sacral P makes a neutral patch point’s gap −(Z+3.175) sin α. The opposite lift-positive convention is β=−α. At neutral the eight ordered corners lie on the Pan. Rigid yaw around Seat preserves that height.</p>''')
tab('α °|Rear|Front|L foot*|R foot*|HALF ↑',[(a,*[-n*math.sin(math.radians(a)) for n in [.025,.145,live['Lhip'][2]+3.175,live['Rhip'][2]+3.175]],.04*math.cos(math.radians(a))) for a in [-45,-.001,0,.001,45]])
add('''<p>* Each trial foot turns with its patch. At −45° the YT Hip stands .042975731 above XT. The moving HALFs keep length .04 but project to .028284271 along fixed UP. Contact fails at the first nonzero pitch. Positive pitch enters stock. Invert the chart, reverse Seat yaw, then reverse pitch around P.</p>
<h2>Three independent checks</h2>
<p><b>Body.</b> Civic Hips with retained Knees yield .541299916 and .501840276. The .039459640 difference leaves .000540360 to .04. Fixed Bar, Camera and the seven moving Head keys remain distinct.</p>
<p><b>W/M.</b> The named Hip trial furnishes no five ordered strokes or common mounted pin. Neutral .0144 per patch and .010182338 projected at 45° describe area only.</p>
<p><b>Support.</b> Before moving, register one Hip’s vertical foot, both half endpoints, owner and pressure footprint on the same Pan. Then verify the first departure and inverse. A positive loaded lift needs an independent contact mechanism.</p>
<aside>The ledger contains 300 body comparisons. Each side uses three constructions, five pitch settings and ten yaw settings including the eight actual survey angles. These are geometric trials. Selecting a Door does not command this motion.</aside>''')
page('floor','HERE and OVER ACROSS')
add('<p>FOUR occupies X 1…5 and Z −5…−1 or 1…5. The middle gap is ONE on each side. Each floor is at 0. Dashed profiles show 1.750 as an internal trial level. The two candidate enclosures reach 6.</p>'+fig)
add('''<p>The native Post passes through Seat ONE. Its base is three behind joint center. The drawn FOOTPRINTS are candidate surfaces. Independent B load and the RE-STEPPING mechanism’s own floor and ceiling remain unregistered.</p>
<aside>Eye → proposed FIFTH misses Glass by .041360 and .041000. Adding .04 vertically still leaves .001360 and .001000. No returning receiver is supplied by that arithmetic.</aside>''')
page('test','What survives BACK?')
add('''<p>On a010b4bb7, Common Diorama → Motor Cards → reciprocal NINE → Previous EIGHT → Return restored the invoking Motor Cards button. Tab reached Upper-left WEDGING on pointer, phone touch and keyboard. Measuring Diorama exposed the Closing Register and restored its own opener.</p>
<h2>From WITHIN</h2><p>All 36 survey visits returned selection, view, Standing and first touch. The direct mark check on each of eight Doors preserved the center, displaced the preview .10, withheld it, reversed the preview and restored the selected Door. No extra mark was authored.</p>
<p>ONE supplied the only opening. Two synthetic owners were refused TWO as FIRST. An eligible owner cancelled with FIRST intact and then confirmed TWO at [.12,−.08] with FIRST and TURN ZERO intact. A separate duplicate was refused.</p>
<h2>What remains open</h2><p>U13 civic 13 displays 14. The prepared 720° rise TWO is relative to its winding datum. No mounted maximum follows. Keep J at original P(n). Common FOUR zero and independent gaps 6.934183441 and 1.686090152 stand.</p>
<p>The 24 → 27 → 30 Ribbon section trials reverse in both senses. Separate Pan 24 stays separate. Footings conflict at segment zero. The aimed Needle meets the Inkwell but projects behind its start for FIFTH. Valve center hit leaves Collar −.490233987 away. Cloth inverse supplies no loaded transfer.</p>
<p>Use the EYE for Regarding. Letter I belongs to PINNING. The four SITUATION passes each way in the ledger are repeated source comparisons without a registered Door assignment.</p>
<aside>Bill Green XXV · 31 · review only · CR-293 OPEN · AT REST YELLOW · TURN ZERO</aside></section>''')
add('<script>const rows='+json.dumps(ledger[:8],default=lambda a:a.tolist())+';')
add(r'''
const by=id=>document.getElementById(id), historyStack=[]
let state={i:0,preview:false,held:false}
const vector=q=>q.map(n=>n.toFixed(6)).join('  ')
function show(){
 const r=rows[state.i]
 const p=state.preview?r.preview:r.mark
 Array.from(by('doors').children).forEach((b,i)=>b.setAttribute('aria-pressed',String(i===state.i)))
 by('read').textContent=[r.key+'   /   '+r.angle.toFixed(6)+'°   /   signed B',
 'FROM ONE     '+vector(r.signed[1]), 'TOWARD TWO   '+vector(r.signed[2]),
 'Door center  '+vector(r.mark), 'Proposal     '+vector(p)+(state.held?'   withheld':''),
 r.first?'Own FIRST available in the appliance. SECOND needs its receipt.':'Transported geometry only. Directed initializer missing.'].join('\n')
 by('back').disabled=!historyStack.length
}
function choose(i){historyStack.push(state);state={i,preview:false,held:false};show()}
rows.forEach((r,i)=>{let b=document.createElement('button');b.textContent=r.key.slice(-2);b.onclick=()=>choose(i);by('doors').append(b)})
by('opposite').onclick=()=>choose((state.i+4)%8)
by('preview').onclick=()=>{state.preview=true;state.held=false;show()}
by('hold').onclick=()=>{state.held=true;show()}
by('back').onclick=()=>{if(historyStack.length)state=historyStack.pop();show()}
show()
</script></html>''')
out.with_suffix('.html').write_text(''.join(doc))
