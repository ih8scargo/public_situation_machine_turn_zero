"""Run from the compiled pinned checkout, MIX_ENV=test with NumPy."""
from pathlib import Path
import json,csv,os,subprocess,math,base64
import numpy as np
out=Path(__file__)
cut='ce71f06ba6bffe545345e290ab23e7511635d4bc'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==cut and os.environ['MIX_ENV']=='test'
probe="""
alias PublicSituationMachineTurnZero.Architecture.{AtRestScene,AtRestConjoint,BoundedStageOne,HelicalNext,InauguralComingAboard,CardMotor,ResponsiveApproach,CardRelationings,NinthPerch,EmbodiedRegarding,AtRestRoomingSurvey,CardThreshold,TraversalingPurchase}
door=InauguralComingAboard.prepared()
[one,two]=InauguralComingAboard.pockets(door)
pose=ResponsiveApproach.initial()
for _session <- 1..2 do
  within=for {op,params} <- [{"inaugural_seat",%{}},{"inaugural_within",%{"direction"=>1}},{"inaugural_rooming",%{"door"=>door}}], reduce: CardMotor.initial() do
    cards ->
      {:ok,next}=CardMotor.command(cards,:ft,op,Map.put(params,"holding","personal"))
      next
  end
  [first,second]=for r <- [one,two] do
    {:ok,p}=InauguralComingAboard.prospect(door,r["key"],[0,0],pose)
    {:error,_}=InauguralComingAboard.confirm(within,Map.put(p,"doorSource","substitute"))
    direct=InauguralComingAboard.confirm(within,p)
    dispatched=CardMotor.command(within,:ft,"inaugural_confirm",%{"holding"=>"personal","lock"=>p})
    IO.inspect({r["ordinal"],elem(direct,0),elem(dispatched,0)})
    dispatched
  end
  {:ok,f}=first
  IO.inspect({:second_as_first,elem(second,0)})
  {:ok,auth}=CardMotor.command(f,:ft,"ordinary_text",%{"text"=>"I","turn"=>"0"})
  c=InauguralComingAboard.successor_candidate(auth)
  {:ok,l}=InauguralComingAboard.successor_prospect(auth,Map.merge(c,%{"address"=>[0,0],"placement"=>"from-within"}))
  req=%{"holding"=>"personal","face"=>"A","lock"=>l,"expected_sequence"=>auth["sequence"]}
  for bad <- [%{req|"holding"=>"work"},%{req|"expected_sequence"=>auth["sequence"]-1},put_in(req,["lock","predecessor","occasion"],0)] do
    {:error,_}=CardMotor.command(auth,:ft,"inaugural_successor",bad)
  end
  {:ok,n}=CardMotor.command(auth,:ft,"inaugural_successor",req)
  true=n["pocket"]["key"]==two["key"] and c["predecessor"]["pocket"]==one["key"]
end
body=Map.new(~w(B A),fn side ->
 r=EmbodiedRegarding.read(0,pose.seated_plane,nil,side)
 {side,Map.take(r,~w(seat sacral hips eye hipRegistration axis))}
end)
rooms=for i <- 1..8 do
 r=AtRestRoomingSurvey.read(CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i)))
 nil=r.repinning.originating_pin
 nil=r.pair.support
 true=is_nil(r.opening)==(i!=1)
 for s <- ~w(B A) do
  nil=r.repinning.prepared[s].owning_occurrence
  true=r.repinning.prepared[s].residual==0
 end
 r.repinning.prepared["B"]
end
native=CardRelationings.source()["piece"]
pts=for k <- ~w(lower upper), segment <- native[k], p <- segment do
 b=CardRelationings.point(p,"B")
 [p,b,CardRelationings.native_point(b,"B")]
end
scene=AtRestScene.read()
sources=Map.new(scene.things,&{&1.id,&1})
cards=CardMotor.initial()
context=BoundedStageOne.context("fixture",scene.geometry_revision,"disposable signed Groundward Holding",%{turn: 0},cards)
bodies=Map.new(~w(B A),fn s ->
 read=AtRestConjoint.read(cards,sources,s,%{folder: nil,file: nil},HelicalNext.reference(),context)
 b=read.tupleship.gallery_handle.bodies
 nil=b.supported_world_join
 nil=b.b.mounted_pose
 {s,%{a: b.a.landmarks,local: b.a.local_landmarks,b: b.b.presented_landmarks}}
end)
alias PublicSituationMachineTurnZero.Workshop.HeadRegard
alias PublicSituationMachineTurnZero.Architecture.AtRestTableGauge
heads=HeadRegard.read(HeadRegard.initial()).sides |> Enum.map(&Map.take(&1,[:chart,:pivot,:eye,:signed_direction,:incidence]))
gauges=for s <- ~w(B A), do: AtRestTableGauge.station_reference(body[s]["sacral"],s)
IO.puts(Jason.encode!(%{course: AtRestTableGauge.finite_station_course(AtRestTableGauge.gauge().section,"B"),heads: heads,gauges: gauges,bodies: bodies,pts: pts,body: body,rooms: rooms,ninth: NinthPerch.read().readable}))
""".replace('i!=1','i != 1')
lines=subprocess.check_output(['mix','run','--no-start','--no-compile','-e',probe],text=True).splitlines()
native=json.loads(lines[-1])
print(native["course"])
root=Path('docs/architecture/inspectioning')
witness=root/'machine-atlas/third/human/body-witness.json'
w=json.loads(witness.read_text())
L=w['landmarks']
Q=w['reciprocalLandmarks']
live=native['bodies']['A']['a']
print('changes',{k:live[k] for k,v in L.items() if math.dist(v,live[k])>1e-12})
# Preserve the earlier closed checks without writing a new copy of their outputs.
previous=out.with_name('cr292-xxv-j.py').read_text()
previous=previous.split("q=Path(os.environ")[0]
previous=previous[:previous.index("with p.with_suffix('.csv')")]+previous[previous.index("for j,(s,theta,ax,path,ray)"):]
exec(previous.replace('0e1cdd6d07a080b0d5f77349787815ebf3403ed9',cut),{'__file__':str(out)})
# Station 25 occurrence IDs and source registration flags, in their own order.
act=json.loads(r'''[["WORLD",true,"Shared signed chart"],["OWNERS",true,"Two Tuple Ships"],["GROUND",true,"Groundward Square ONE down"],["ALCOVE",false,"Quiet Alcove ZERO and CUBICAL Sitting-In"],["COB-UP",true,"COB UP ONE at Table"],["EYE-BAR",true,"Fixed Eye and independent Eye Bar"],["LIGHT",true,"Independent Light direction"],["GLASS",false,"Two appointed ONES and .04 CUBICAL"],["INCIDENCE",true,"Eye-to-Cross far Glass"],["HELD",true,"Held CENTER and folded TWO"],["POINTING-BAR",false,"Human ONE plus Machine HALF"],["VALVE",true,"Wrist–Valve–Collar and four Cloth points"],["SIX",true,"Reliable Framing reference"],["STEP",true,"One-way protected RE-STEP"],["LETTER-I",true,"Prepared I16 / I27 Tail office"],["JOINED-I",false,"Same Letter I and the supported Table COB"],["CAGE",true,"Voicing Boxing + ordered CUBICAL cages"],["UPPER-SEAM",true,"Installed upper Stringing continuation"],["ROAD",true,"Retained String and changed Road Material"],["TABLE",true,"Circular Table and little .25×.25 receiver"],["ROOMING",true,"Alternate Door qualification"],["SQUARES",true,"FOUR × FOUR directed Square reads"],["CARD-RAIL",true,"TEN native .60 Rail intervals"],["COB-RAIL",false,"Native Rail vs COB's alternate SIX"],["TENTH",true,"Independent AT TENTH source"],["TURN",true,"APPROACH through TURN ZERO/ONE/TWO"],["GALLERY",true,"Authored extent and visible COB output"],["RETURNS",true,"Independent Return events"],["SOUNDING",true,"Operative signed SOUNDING"]]''')
assert len(act)==29 and sum(r[1] for r in act)==24
assert {x[0] for x in act if not x[1]}=={'ALCOVE','GLASS','POINTING-BAR','JOINED-I','COB-RAIL'}
R=np.array([[1,0,0],[0,0,1],[0,-1,0]],float)
O=np.array([3,5.02,.4])
seat=np.array([3,1,-3])
Y=np.diag([-1,1,-1])
def B(x):return np.asarray(x)@R.T+O
def A(x):return (np.asarray(x)-O)@R
def opp(x):return (np.asarray(x)-seat)@Y+seat
def close(x,y):np.testing.assert_allclose(x,y,rtol=0,atol=1e-12)
def fmt(x):return ' '.join(f'{a:.5f}' for a in x)
close(np.linalg.det(R),1)
assert len(L)==len(Q)==29 and set(L)==set(Q) and set(live)-set(L)=={'seat','sacral'}
assert len(set(tuple(x) for x in L.values()))==29
assert not set(L).intersection(row[0] for row in act)
for e in native['pts']:
    close(B(e[0]),e[1])
    close(e[2],e[0])
points=[x[0] for x in native['pts']]
assert len(points)==30 and len(set(map(tuple,points)))==20
motor=json.loads((root/'one-working-machine/motor-witness.json').read_text())['composition']['points']
assert len(motor)==8
chart=native['bodies']['B']
links={'eye':['EYE-BAR','INCIDENCE'],'Lwrist':['VALVE'],'Rwrist':['VALVE']}
rows=[]
for k in list(L)+['seat','sacral']:
    src=L.get(k)
    current=np.array(live[k])
    signed=chart['a'][k]
    close(B(current),signed)
    close(A(signed),current)
    close(current-seat,chart['local'][k])
    close(Y@(current-seat),chart['b'][k])
    close(Y@chart['b'][k]+seat,current)
    if src is not None:
        close(opp(src),Q[k])
        close(opp(Q[k]),src)
    residual=math.dist(current,src) if src else None
    item=dict(id=k,source=str(witness)+'#/landmarks/'+k if src else 'TraversalingPurchase.medium/'+k,
        archived_A=src,archived_opposed=Q.get(k),archived_signed_B=B(src) if src else None,
        current_A=current,current_signed_B=signed,inverse_A=A(signed),current_opposed_local=chart['b'][k],
        shift_A=current-src if src else None,shift_extent=residual,
        segments=[t[0] for t in w['segments'] if k in t[1:3]],
        endpoint_instances=[i for i,x in enumerate(points) if src==x],
        motor_indices=[i for i,x in enumerate(motor) if src==x],
        review_topics_only=links.get(k,[]),authorized_row_join=None,
        activation='NINTH / Conjoint / TupleShip / Gallery survey',owner='disposable FT / reference only',
        holding='detached',term=None,turn=0,phase='AT REST',unit='native EX-TENT',
        producer='AtRestGalleryHandle.body_model',consumer='at-rest-tupleship.js / presentation',
        mounted_pose=None,required='same-owner surveyed transform, ordered finite receiver and load evidence',
        independent_B_measurement=None,cut=cut)
    rows.append(item)
assert {r['id'] for r in rows if (r['shift_extent'] or 0)>1e-12}=={'Lhip','Rhip'}
print('exact',sum(bool(r['endpoint_instances']) for r in rows),'near',sum(any(math.dist(x,y)<1e-12 for x in points) for y in L.values()),'motor',[(r['id'],r['motor_indices']) for r in rows if r['motor_indices']])
print('hip shifts',[r['shift_extent'] for r in rows if r['id'] in ('Lhip','Rhip')])
assert len(w['segments'])==15
with out.with_suffix('.csv').open('w') as file:
    writer=csv.DictWriter(file,rows[0],lineterminator='\n')
    writer.writeheader()
    for row in rows:writer.writerow({k:('nil' if v is None else json.dumps(v.tolist() if isinstance(v,np.ndarray) else v) if isinstance(v,(list,np.ndarray)) else v) for k,v in row.items()})
# The proxy chain, the 8-point composition and the named witness have different domains.
composition=json.loads((root/'one-working-machine/composition.json').read_text())
human=next(t for t in composition['things'] if t['id']=='human')['paths'][0]
close(human,[live[k] for k in ['seat','sacral','neck','head','eye']])
assert len(lines)==7 and lines.count('{:second_as_first, :ok}')==2
assert len(native['rooms'])==8
for room in native['rooms']:
    close(room['circuit'][2],[8,.02,-2])
    close(room['inverse'],room['circuit'][::-1])
assert native['course']['station_binding'] is None
for h in native['heads']:
    if h['chart']=='B':
        close(h['pivot'],B(Q['neck']))
        close(h['signed_direction'],-np.array(native['body']['B']['eye']['direction']))
        assert not h['incidence']['forward']
    assert not h['incidence']['inside']
world=json.loads((root/'machine-atlas/source-world.json').read_text())['stock']
t=json.loads((root/'one-working-machine/fountain-geometry-sources.json').read_text())['table']
receiver=t['receiver']
assert receiver['support']['supported'] and not receiver['support']['fitted'] and receiver['support']['installedMount'] is None
assert json.load(open('priv/grounding/twentieth/twentieth-c-relationings.json'))['seam']['tenthCorner'] is None
faces={'Table .25':np.asarray(receiver['path'][:4]),'NINTH':np.asarray(native['ninth']['corners'])}
for label,name in [('Seat-back','cb:seat-back'),('Glass','cb:glass')]:
    (l,b,z),(r,u,Z)=world[name]['bounds']
    for suffix,depth in [('near',z),('far',Z)]:
        faces[label+' '+suffix]=np.array([[l,b,depth],[r,b,depth],[r,u,depth],[l,u,depth]])
def normal(f):
    n=np.cross(f[1]-f[0],f[3]-f[0])
    return n/np.linalg.norm(n)
for name,f in faces.items():
    close(A(B(f)),f)
    close(normal(B(f)),R@normal(f))
    close(normal(B(f[::-1])),-normal(B(f)))
    assert np.dot(normal(f),normal(f[::-1]))<0
E=np.array(L['eye'])
X=np.array([3,2.4,-1])
T=np.array(t['surface'])
def ray(origin,target):
    f=faces['Glass far']
    d=target-origin
    t=(f[0,2]-origin[2])/d[2]
    hit=origin+t*d
    uv=(hit[:2]-f[0,:2])/(f[2,:2]-f[0,:2])
    return t,hit,uv
a,hit,uv=ray(E,X)
c,back,_=ray(X,E)
close(back,hit)
close(a+c,1)
close(B(hit),[6,3.995,-1.990375])
close(np.linalg.norm(ray(X,T)[1]-hit),.07909655886952328)
assert round(np.linalg.norm(X-T),9)==3.222483514
assert ray(E,E+[0,0,2])[2][1]<0
assert ray(E,hit)[0]==1
shifted=ray(E,X+[.005,0,0])[1]
close(shifted-hit,[.0049375,0,0])
for h,k in zip(native['course']['forward']['hits'],native['course']['reciprocal']['hits']):
    close(h['point'],k['point'])
    close(h['parameter']+k['parameter'],1)
    close(h['signed'],-k['signed'])
    assert h['inside'] and k['inside']
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 506" role="img"><title>Station 31 • historical body, signed chart and opposing heading</title><rect width="960" height="506" fill="#102934"/><g font-family="sans-serif" font-size="15" fill="#f7f2dc">''']
def label(x,y,msg):
    svg.append(f'<text x="{x}" y="{y}">{msg}</text>')
label(24,33,'31   /   BODY MODEL     •     200 px per World extent     •     side elevations, positive horizontal axis to right')
for j,(name,model) in enumerate([('A    +Z, +Y up',L),('Signed B    +Y′, −Z′ up',live),('Reciprocal    +Z, +Y up',Q)]):
    x=158+320*j
    label(x-111,74,name)
    def xy(v):
        if j==1:
            _,z,y=B(v)-B(seat)
            return x+200*z,250+200*y
        return x+200*(v[2]+3),250-200*(v[1]-1)
    for _,u,v,_ in w['segments']:
        a,b=xy(model[u]);c,d=xy(model[v])
        svg.append(f'<path d="M{a} {b}L{c} {d}" stroke="#76cabb" stroke-width="3"/>')
    for k,v in model.items():
        a,b=xy(v)
        color='#fcaa77' if k in ['Lhip','Rhip','neck','eye'] else '#f7f2dc'
        svg.append(f'<circle cx="{a}" cy="{b}" r="3.4" fill="{color}"/>')
    sign=-1 if j==2 else 1
    svg.append(f'<path d="M{x} 124h{sign*76}l{-sign*8} -5m{sign*8} 5l{-sign*8} 5" stroke="#fcaa77" fill="none" stroke-width="2"/>')
    label(x-104,463,['29 archived IDs','31 current Gallery IDs','29 stored reciprocal IDs'][j])
label(24,491,'Bill Green XXV   /   ce71f06ba   /   TURN ZERO   /   Paired points can overlap in side view. Arrows show heading.')
svg.append('</g></svg>')
fig=''.join(svg)
out.with_suffix('.svg').write_text(fig)
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><title>Station 31 • The 29 landmarks</title>
<meta name="viewport" content="width=device-width,initial-scale=1"><style>
body{font:16px/1.45 system-ui;max-width:960px;margin:auto;padding:3%;color:#102934}a,b{color:#11665f}
h2{border-top:3px solid teal;padding-top:10px}section{margin-bottom:3em}svg,img{width:100%}
table{width:100%;border-collapse:collapse;font-size:83%}th,td{padding:3px;text-align:left;border-bottom:1px solid #c6d8d6}
.hot{background:#ffdf9f}.two{display:grid;grid-template-columns:1fr 1fr;gap:12px}
@media(max-width:640px){.two{display:block}body{overflow-wrap:anywhere}div.scroll{overflow:auto}}
@page{size:A4;margin:14mm}@media print{body{padding:0;font-size:10pt}section{break-before:page}tr,img{break-inside:avoid}}
</style><section id="home"><b>CR-292　 /　 31　 /　 A–R CONTINUATION　 /　 B FIRST</b>
<h1>The 29 named landmarks</h1>
<p><a href="#list">Coordinates</a>　<a href="#joins">Occurrence crosswalk</a>　<a href="#faces">Receiving faces</a>　<a href="#controls">Ordinary reads</a>　<a href="cr292-xxv-j.html">Earlier J sheets</a></p>''',fig]
add=doc.append
def page(k,title):
    add(f'</section><section id="{k}"><a href="#home">↑ Station 31</a><h2>{title}</h2>')
def table(headers,items):
    add('<div class="scroll"><table><tr>'+''.join('<th>'+k+'</th>' for k in headers.split('|'))+'</tr>')
    for row in items:
        add(('<tr class="hot">' if row[0] in ['Lhip','Rhip','seat','sacral'] else '<tr>')+''.join(f'<td>{v}</td>' for v in row)+'</tr>')
    add('</table></div>')
add('''<h3>Two different meanings of B</h3>
<p>To express a fixed A point in chart B, take (x+3,z+5.02,.4−y). Restore (X−3,.4−Z,Y−5.02). For vectors omit translation. To face the opposite way at the same Seat, take (6−x,y,−6−z) in A. Apply that half-turn twice to recover the original.</p>
<p>Example · archived neck (3,1.5,−3.055). Its signed B point is (6,1.965,−1.1). Its opposed position expressed in B is (6,2.075,−1.1). The two differ by .110 along Y′. The central Eye stays put under opposition, while its direction reverses.</p>
<b>Archival synthetic comparison · provisional dimensions · no loaded mount</b>''')
page('list','C–D · B first, then back to each named point')
table('ID|Current B|Current A|Historical opposed in A',[[r['id'],fmt(r['current_signed_B']),fmt(r['current_A']),fmt(r['archived_opposed']) if r['archived_opposed'] else 'added in Gallery'] for r in rows])
add('''<p>Five decimals for display only. The ledger preserves full input values and source IDs. Lhip and Rhip shift by .033912433 each. Lseat and Rseat are retained historical points. Lowercase seat and sacral are separate additions.</p>''')
page('joins','A–R · Two inventories with 29 entries')
add('''<p>Station 25 sampled occurrences at 87f1b64ca. The right column lists review topics, never a grant of identity. No stable point key ties any of the 29 rows to exactly one body landmark.</p>''')
topics={'WORLD':'all · coordinate map','OWNERS':'two presentations','GROUND':'seat added separately','EYE-BAR':'eye, neck · independent axis','INCIDENCE':'eye · changed direction','VALVE':'Lwrist, Rwrist · contact held','SOUNDING':'mouth, Lear, Rear · no Bell grant'}
table('Row|Clause|Source|Body comparison',[[k,c,'registered' if flag else 'join nil',topics.get(k,'unassigned')] for k,flag,c in act])
add('''<p>Different denominators · 24 source-registered and five missing source joins, 12 executive samples, 320 read-only Card cells. The five missing joins do not supply five missing anatomical points.</p>''')
page('faces','E–L · Start at the receiving material')
table('Reference|Four corners B in order|Normal B',[[name,'<br>'.join(fmt(x) for x in B(f)),fmt(normal(B(f)))] for name,f in faces.items()])
add('''<p>Seat-back and Glass rows use a common increasing X then Y winding from native bounds. Lower and higher Z faces share this measuring normal. Reverse the near face for outward winding. Table and NINTH retain their source order. Swapping corner order negates the normal even with identical bounds.</p>
<p>Table B (9,3.02,−2.62) finished, (9,3.02,−2.60) structural. Radius 1.50, bore .32. Little receiver center (9.75,3.02,−2.62). Supported model, fitted false, installed nil. FOUR TENTH corners remain unregistered. NINTH supplies its own rectangle.</p>
<p>Along the Gauge section the Seat-back faces occur at t=.183673469 and .306122449. Return meets them in opposite order at .693877551 and .816326531. The section crosses both, station binding stays nil.</p>
<p>Eye → Cross intersects far Glass at B (6,3.995,−1.990375), t=.9875, reverse .0125. Move the target +.005 X and the hit moves +.0049375 X. The level ray misses below. Cross → finished Table turns 102.736703° and differs at far Glass by .079096559. No straight transfer follows.</p>''')
page('controls','Q–R · The current B presentation')
for width in [1440,900,390]:
    data=base64.b64encode((Path(os.environ['XXV_PRIVATE_TRIAL'])/f'{width}-body.png').read_bytes()).decode()
    add(f'<p><b>{width} px · '+('pointer' if width==1440 else 'touch')+f'</b>　 /　 NINTH · Conjoint · B · surveyed Door FIVE</p><img alt="Gallery body elevation" src="data:image/png;base64,{data}">')
add('''<p>Chromium captures. Return restored Standing, encompassing context and aperture view in this Gallery test. In the separate eight-Door survey, focus landed on Regard ROOMING. A prospect carried no token or receipt.</p>
<a href="cr292-xxv-body.csv">Point ledger</a> · <a href="cr292-xxv-body-return.md">Signed Return</a> · Bill Green XXV</section></html>''')
out.with_suffix('.html').write_text(''.join(doc))
