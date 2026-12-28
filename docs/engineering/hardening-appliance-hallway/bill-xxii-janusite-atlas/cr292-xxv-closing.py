"""Station 31. Run at df435de84, compiled MIX_ENV=test with NumPy and the adjacent sealed probes."""
from pathlib import Path
out=Path(__file__)
src=out.with_name('cr292-xxv-seat.py').read_text().replace('c68ef19fe1fbf84aa031ea7b75e238ba33d7cfb5','df435de849e13ad25c157e3036e46a9eb4acf018')
exec(src.rsplit("with out.with_suffix('.csv')",1)[0])
assert len(ledger)==177
ledger=[]
survey="""
alias PublicSituationMachineTurnZero.Architecture.{CardThreshold,AtRestCornering,HelicalNext}
doors=for i <- 1..8 do
 r=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
 Map.take(r,[:pivot,:signed_axis,:degrees,:inverse_degrees,:first,:threshold,:post_pivot_residual,:post_inverse_residual])
end
s=HelicalNext.reference().stations
17=length(s)
IO.puts(Jason.encode!([doors,AtRestCornering.water_table("A"),Enum.max_by(s,&Enum.at(&1.point,1)).point]))
"""
rotations,table,top=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',survey],text=True).splitlines()[-1])
top=v(top)
close(top,[4.5,1,-3])
close(B(top),[7.5,2.02,-.6])
close(table['thickness'],.04)
G=seat-up
F=v([3,1.75,0])
close(B(F),[6,5.02,-1.35])
J=read(atlas+'/third/joints-witness')
post=v(world['fixed']['post'])
close(post,J['post'])
frames=[v(row['points']) for row in world['groundward']['references'][:2]]
close(frames[0][[3,2]],frames[1][[0,1]])
# Four sides of the proposed common vertical face, with both source addresses.
join=v([frames[0][3],frames[0][2],frames[0][2]+6*up,frames[0][3]+6*up])
for i,key in enumerate(['H4/N1','H3/N2','H3+/N2+','H4+/N1+']):
    save('joint edge',key,'source-world groundward + detached six high',v([join[i],join[(i+1)%4]]),normal=normal(join))
for k,face in zip(['HERE','NEXT'],frames):
    for i,p in enumerate(face,1):
        save('candidate Post',k+str(i),'groundward references',v([p,p+6*up]),rise=p+1.75*up,rise_B=B(p+1.75*up))
        save('ceiling edge',k+str(i),'groundward references',v([p,face[i%4]])+1.75*up)
for i,r in enumerate(rotations):
    close(r['pivot'],seat)
    close(r['signed_axis'],up)
    close(r['post_inverse_residual'],0)
    angle=r['degrees']
    inv=r['inverse_degrees']
    close(yaw(post,angle),post)
    close(yaw(v([rotations[0]['first']]),angle)[0],r['first'])
    # Displace from the first to the threshold in the parent frame.
    local=v(rotations[0]['threshold'])-rotations[0]['first']
    shift=yaw(v([seat+local]),angle)[0]-seat
    close(v(r['first'])+shift,r['threshold'])
    for key,q in [('fixed',post),('HERE',frames[0]),('NEXT',frames[1]),('join',join)]:
        moved=yaw(q,angle)+shift
        back=yaw(A(B(moved))-shift,inv)
        close(back,q)
        wrong=yaw(A(B(moved)),inv)-shift
        save('inverse '+key,doors[i]['id'],'CardThreshold.gallery_rotation + first-to-threshold trial',moved,start=q,angle=angle,offset=shift,back=back,wrong=wrong,delta=length(wrong[0]-q[0]))
    print('inverse',i+1,angle,length(wrong[0]-q[0]))
for side,q in patch.items():
    for angle in [-45,-.001,0,.001,45]:
        moved=pitch(q,angle)
        opposite=-math.radians(angle)
        c,s=math.cos(opposite),math.sin(opposite)
        alt=v([[1,0,0],[0,c,s],[0,-s,c]])
        close((q-P)@alt.T+P,moved)
        signed=(B(moved)-B(q))@v([0,0,-1])
        close(signed,moved[:,1]-1.1)
        close(pitch(A(B(moved)),-angle),q)
        save('lift',side+str(angle),'AtRestSeatContact + sign conversion',moved,start=q,angle=angle,gap=signed,normal=normal(B(moved)))
lower=v([[2.2,1.75,-1.034],[3.8,1.75,-1.034],[3.8,1.75,-1.025],[2.2,1.75,-1.025]])
for k,face in [('CAP',cap),('Glass',lower),('inclined',inc)]:
    for side,q in patch.items():
        for i,p in enumerate(q,1):
            result=ray(top,p-top,face)
            np.testing.assert_allclose(result,ray(B(top),B(p)-B(top),B(face)),atol=3e-11,rtol=0)
            assert result[0]>1
            save('U13 '+k,side+str(i),'AtRestSeatContact lower_corner_trials',p,start=top,tuvMiss=result)
    a=v([row['tuvMiss'] for row in ledger if row['kind']=='U13 '+k])
    print('lower',k,a.min(0),a.max(0))
def angle_between(a,b):
    return math.degrees(math.atan2(length(np.cross(a,b)),a@b))
def closest(p,q):
    a,b=q
    t=(p-a)@(b-a)/((b-a)@(b-a))
    return t,a+np.clip(t,0,1)*(b-a)
needles=[]
for mode in ['retained','aimed']:
    q=v(J['needle'][mode])
    close(length(q[1]-q[0]),.35)
    for name,target in [('Inkwell',J['needle']['inkwell']),('FIFTH',F),('U13',top),('Eye',H),('held',w['hands']['grip to held Needle']['target'])]:
        p=v(target)
        t,near=closest(p,q)
        tb,nb=closest(B(p),B(q))
        close(near,A(nb))
        close(t,tb)
        needles.append((mode,name,t,length(near-p),length(near-p)-.015))
        save('Needle',mode+' '+name,'joints-witness/needle',q,t=t,near=near,target=p,delta=length(near-p))
    print('needle',needles[-5:])
def eye_trial(key,e,target):
    for depth in [-1.034,-1.025,-1]:
        t=(depth-e[2])/(target[2]-e[2])
        hit=e+t*(target-e)
        close(B(target)+(1-t)*(B(e)-B(target)),B(hit))
        save('Eye line',key+str(depth),'archived Eye to trial',hit,start=e,target=target,t=t,delta=hit[1]-1.75)
eye_trial('neutral',H,F)
neck=v(L['neck'])
for a in [-30,30]:
    e=spin(v([H]),neck,up,a)[0]
    close(spin(v([e]),neck,up,-a)[0],H)
    eye_trial('yaw '+str(a),e,F)
    print('Head',a,e,angle_between(yaw(v([seat+[0,0,1]]),a)[0]-seat,F-e))
for k,p in [('Eye',H),('Cross',[3,2.4,-1]),('joint',F),('U13',top)]:
    origin=v(light['origin'])
    beam=v(light['direction'])
    t=(p-origin)@beam
    near=origin+max(0,t)*beam
    save('Light',k,'AtRestScene fixed projectioning-light',near,start=origin,target=p,t=t,delta=length(near-p))
    print('Light to',k,t,length(near-p),angle_between(beam,p-origin))
for row in [H,F]:
    t,p=closest(row,v([H,F]))
    close(p,row)
for label,p in [('U13',top),('Bar tip',H+[0,0,1.3])]:
    t,q=closest(p,v([H,F]))
    print('ray miss',label,t,length(q-p))
    save('trial',label,'direct Eye–joint comparison',p,t=t,near=q,delta=length(q-p))
for i,q in enumerate([cap,lower]):
    for j,p in enumerate(q):
        save('equal elevation',str(i)+'/'+str(j),'source-world',p,target=F,delta=length(p-F))
print('joint ranges',[length(p-F) for p in [*cap,*lower,v(squares[1]['center'])]])
print('one',1.10*(1-1/math.sqrt(2)),table['upper']['plane'],table['lower']['plane'])
with out.with_suffix('.csv').open('w') as file:
    wr=csv.DictWriter(file,dict.fromkeys(k for row in ledger for k in row),lineterminator='\n')
    wr.writeheader()
    for row in ledger:wr.writerow({k:encode(x) for k,x in row.items()})
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 578" role="img"><title>Candidate CUBICAL frames with fixed Post, proposed FIFTH and the Eye miss</title><rect width="960" height="578" fill="#102e3a"/><g font-family="sans-serif" font-size="16" fill="#fff5dd">''']
def txt(x,y,msg,c='#fff5dd'):
    svg.append(f'<text x="{x}" y="{y}" fill="{c}">{msg}</text>')
def line(q,c,w=2,dash='none'):
    pts=' '.join('%g,%g'%tuple(p) for p in q)
    svg.append(f'<polyline points="{pts}" stroke="{c}" stroke-width="{w}" fill="none" stroke-dasharray="{dash}"/>')
def dot(q,c):
    svg.append(f'<circle cx="{q[0]}" cy="{q[1]}" r="5" fill="{c}"/>')
gold='#ffd373'
blue='#78e0d4'
red='#ff967c'
def plan(p):return [52+35*p[0],294-35*p[2]]
def ob(p):
    x,y,z=p
    return [520+27*x+18*z,271-27*y-8*z]
txt(32,39,'01    /    Plan    +X →   +Z ↑')
txt(338,39,'02    /    Oblique    •    two candidate CUBICAL frames')
for name,q,c in zip(['HERE','NEXT'],frames,[blue,'#a3b5dc']):
    line([plan(p) for p in [*q,q[0]]],c)
    for h in [0,6]:
        line([ob(p+up*h) for p in [*q,q[0]]],c)
    for p in q:line([ob(p),ob(p+up*6)],c)
    txt(70,480 if name=='HERE' else 118,name,c)
line([ob(p) for p in [*join,join[0]]],gold,3)
for q in frames:line([ob(p+up*1.75) for p in [*q,q[0]]],gold,1,'5 4')
for i in range(9):line([(271,84+52.5*i),(286 if i%2==0 else 278,84+52.5*i)],gold)
for f in [plan,ob]:
    line([f(p) for p in post],red,4)
    dot(f(H),red)
    dot(f(F),gold)
txt(171,401,'Post',red)
txt(170,282,'FIFTH',gold)
txt(47,542,'8 × 1.50    /    4 × 3    /    2 × 6')
txt(817,110,'Post',red)
txt(817,137,'Joint',gold)
txt(337,359,'03    /    Eye to joint    •    elevation with vertical exaggeration')
def profile(z,h):return [377+174*(z+3),484-590*(h-1.63)]
line([profile(-3,1.75),profile(0,1.75)],gold)
line([profile(-3,1.63),profile(0,1.75)],blue,3)
for z in [-1.034,-1.025,-1]:
    line([profile(z,1.63+.04*(z+3)),profile(z,1.75)],red,2)
dot(profile(-3,1.63),blue)
dot(profile(0,1.75),gold)
txt(376,508,'Eye   1.630',blue)
txt(635,473,'Glass shortfall',red)
txt(635,496,'.041360 / .041000',red)
txt(785,399,'FIFTH   1.750',gold)
txt(373,548,'A +Z →    +Y ↑       /       B +Y′ →    −Z′ ↑')
svg.append('</g></svg>')
fig=''.join(svg)
out.with_suffix('.svg').write_text(fig)
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><title>31 · CR-292 Closing Return</title><style>
@page{size:A4;margin:15mm}body{font:15px/1.43 system-ui;color:#163847;margin:auto;max-width:940px}
section{break-before:page;padding:1em}section:first-child{break-before:auto}h1{font-size:30px;line-height:1.15;margin:14px 0}
b,a{color:#08655e}table{width:100%;font:13px/1.45 monospace;border-collapse:collapse}td,th{text-align:left;padding:5px}tr:nth-child(even),th{background:#e4f2ef}svg{display:block;width:100%}nav{display:flex;gap:17px;flex-wrap:wrap}aside{padding:12px;background:#fff0d6}div{overflow:auto}@media print{section{padding:0}div{overflow:visible}}
</style><section id="home"><b>31　/　BILL GREEN XXV　 /　 CR-292 CLOSED　 /　 df435de84</b>
<h1>What returns to the same place?</h1><nav><a href="#post">Post identity</a><a href="#lift">First lift</a><a href="#light">Light and Needle</a><a href="#controls">Ordinary Return</a></nav>
<p>HERE and NEXT each occupy six units in plan depth. Their proposed common face is gold. The fixed native Post stands three units behind it. The proposed ceiling lies inside each frame at Y 1.750.</p>''',fig]
add=doc.append
def page(k,title):
    add(f'</section><section id="{k}"><a href="#home">31　 /　 TOWARD HERE</a><h1>{title}</h1>')
def tab(head,items):
    add('<div><table><tr>'+''.join('<th>'+k+'</th>' for k in head.split('|'))+'</tr>')
    for row in items:add('<tr>'+''.join(f'<td>{x:.8f}</td>' if isinstance(x,float) else f'<td>{x}</td>' for x in row)+'</tr>')
    add('</table></div>')
add('''<p>Plan uses 35 px per EX-TENT. Proposed FIFTH A (3,1.750,0) charts to B (6,5.020,−1.350). Common floor center is A (3,0,0). The Eye remains at (3,1.63,−3).</p><aside>The direct comparison falls below both Glass edges. A valid inverse of the calculation supplies no fitted Light return.</aside>''')
page('post','One axis • eight parent rotations')
add('''<p>Keep each ordered source ID. Native HERE starts at X 0, Z −6 and runs +X then +Z. NEXT starts at X 0, Z 0 with the same winding. From each ground corner the trial rises +1.750 along A +Y, B −Z′. The four sides of the common face run bottom, right, top, left. H4/N1 and H3/N2 coincide in position but retain distinct parent records.</p>''')
tab('Door|Signed yaw °|Correct inverse error|Wrong order error',[(r['key'],r['angle'],float(abs(r['back']-r['start']).max()),r['delta']) for r in ledger if r['kind']=='inverse join'])
add('''<h2>Undo local displacement first</h2><p>Let S = (3,1,−3), D be surveyed yaw about UP and l the /01 first-to-threshold vector. The trial point is S + D(p−S) + D l. Recover p by undoing chart C, removing D l, then reversing yaw around S. The adverse inverse removes D l after reversing yaw. ONE has zero yaw and cannot distinguish the orders.</p>
<p>Rotation alone fixes the Post endpoints (3,0,−3) and (3,6,−3). Applying the offset to a test copy does not move native stock. Every surveyed first reaches its threshold with this construction. Each Door still needs its own receipt. The separate Ground-first and Bellows-first axes remain 5.010338691 apart.</p>
<aside>The same transform rule works for eight addresses. A single mounted Horse Stanchion serving all eight remains unproved.</aside>''')
page('lift','One motion • opposite pitch labels')
add('''<p>Active right-hand pitch α about Sacral +X uses the Y,Z block [[cos α, −sin α], [sin α, cos α]]. A forward offset d acquires height −d sin α. Call lift-positive pitch β = −α. This reconciles the 26 labels with 28 and 31. In B use the same physical turn conjugated by C and measure along −Z′.</p>''')
tab('28/31 α°|26 β°|Rear gap|Front gap|Plan area each',[(a,-a,-.025*math.sin(math.radians(a)),-.145*math.sin(math.radians(a)),.0144*math.cos(math.radians(a))) for a in [-45,-.001,0,.001,45]])
add('''<p>For both sides the source order runs rear low X → rear high X → front high X → front low X. Winding points down. The neutral .0288 combined area has no measured pressure. At α = −45°, YT rises .042975731 above XT while both rigid trial patches lift clear. The contrary sign cuts stock. Invert by −α around the same P. The five W/M stroke endpoints and supported pin remain NIL.</p>
<h2>U13 to the eight lower corners</h2>
<p>Stable 13 displays 14. The highest of 17 prepared stations is index 16 at 720°, B (7.5,2.02,−.6), two above the winding datum. Each target corner is at t=1.</p>''')
tab('Face|Min t|Max t|Minimum finite miss',[(kind,*[float(f(a[:,0])) for f in [min,max]],float(min(a[:,3]))) for kind in ['CAP','Glass','inclined'] for a in [v([r['tuvMiss'] for r in ledger if r['kind']=='U13 '+kind])]])
add('''<p>CAP and lower Glass miss all eight extended lines. Inclined FOUR has eight rectangle hits beyond the segment. Its center remains 2.0875 from the proposed joint. CAP distances are 3.358288–3.417967 and Glass corner distances 1.300240–1.307347.</p><aside>Winding height is measured from its own start. Mounted maximum, phase and independent B load remain open.</aside>''')
page('light','What reaches the finite target?')
add('''<p>The Eye-to-joint trial rises .120 over THREE. At Z −1 it reaches 1.710. At the Bar tip depth the shortfall to the direct ray from the fixed level Bar is .052. The prepared U13 maximum is 1.626930 from the nearest point of this finite Eye segment.</p>
<p>Neck yaw ±30° moves the common Eye to X 3 ± .0275 and Z −3.007369. Each Head direction differs by 30.601083° from the new joint bearing. The fixed Bar and Camera do not follow. The registered Light starts at (3,3.63,−1). Its forward ray misses the trial joint by 1.592215 and the Eye lies behind the source plane. No receiving origin is registered for a physical reverse ray.</p>
<h2>Quilling Needle • length .350, radius .015</h2>''')
tab('Course|Target|Line t|Segment gap|Gap less radius',needles)
add('''<p>The aimed comparison meets the Inkwell point along the shaft. The negative last entry means the target point lies inside the comparison radius. It supplies no mouth clearance. Retained direction leaves .040901699 outside the radius. The two FIFTH projections clamp to opposite ends.</p>
<p>Water Table lower and upper Y 2.98 and 3.02 exceed the 1.750 level by 1.23 and 1.27. The proposed joint is √13 away from Table center in plan, beyond the 1.50 rim. Appointed ONE = 1.10(1−1/√2) = .322182541.</p><aside>The first missing operand is a directed receiver on the same owner’s measured support, with a known face and finite return path.</aside>''')
page('controls','What the Human can do')
add('''<p>Closing reference df435de849e13ad25c157e3036e46a9eb4acf018. Three isolated Chromium profiles used pointer at 1440 × 900, touch at 390 × 844 and keyboard at 900 × 900. Inputs and layouts do not identify owners.</p>
<h2>Two Return routes</h2>
<p><b>Measuring Diorama.</b> From NINTH choose TWO, FIVE or NINE. Open Registered Body, then Seat contact Squares, Fifth Point and U13. Return restored the opener in each layout.</p>
<p><b>Common Diorama.</b> Registered architecture → Recursive framing → Common Diorama → Motor Cards. Read 9 A → 9 B → 9 A, step to 8 and Return. Sampled standing, selection, native state and view recovered. All three ended on BODY. Tab moved to a framing-corner button. Restore focus to the invoking Cards control on this route.</p>
<h2>What remains withheld</h2>
<p>FIVE and ONE retained their centers on Withhold. Back recovered standing and view, with a new context generation. ONE preview closed without receipt. Seven other Doors refused. Synthetic tests rejected TWO as FIRST. A qualifying owner took ONE then TWO at [.12,−.08].</p>
<p>Keep J pinned at original P(n). Common FOUR zero, contrary gaps 6.934183441 and 1.686090152. Ribbon 24–27–30 turns reverse. Footing contact conflicts at segment zero. Valve reaches center while Collar remains −.490233987 away. No loaded Cloth or 27→28 support.</p>
<aside>Human closure applies to CR-292. CR-293 remains unopened. AT REST YELLOW · TURN ZERO.</aside></section></html>''')
out.with_suffix('.html').write_text(''.join(doc))
