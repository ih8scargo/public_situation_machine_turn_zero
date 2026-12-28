"""Run with MIX_ENV=test from compiled 4008d213b. Capture directory in XXV_PRIVATE_TRIAL."""
import csv,json,subprocess,os,math,base64
from pathlib import Path
p=Path(__file__)
cut='4008d213b8dcc57dc8b7f6db80160fa9c246a64d'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==cut
assert os.environ['MIX_ENV']=='test'
probe="""
alias PublicSituationMachineTurnZero.Architecture.{ProjectioningLaw,ProjectioningLawU13,ProjectioningManifold,CardRelationings,CardMotor,TransverseCircuit,FurnishingSurface,AtRestFiveStations,AtRestCenterRegarding,HelicalNext,AtRestReadiness}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2, scale: 2]
t=ProjectioningLaw.read(%{opened_yt_toward_yt: false})
nil=t.extent_correspondence.ordered_signed_measure
nil=t.u13.maximum_projectioning_height
nil=t.u13.nesting_mount
nil=t.u13.actual_return.finite_line
{:error,[_|_]}=ProjectioningLaw.require_integrated(t)
ref=HelicalNext.reference()
road=FurnishingSurface.ordinary_proposal(CardMotor.initial()) |> FurnishingSurface.road_registration()
[o|_]=road["path"]
face=TransverseCircuit.longhouse_wall().face["corners"]
m=Enum.reduce(face,[0,0,0],&add/2) |> scale(0.25)
charts=Map.new(~w(B A),fn s ->
  sign=&CardRelationings.point(&1,s)
  {:ok,w}=ProjectioningLawU13.project_workshop(t.u13,s)
  z=t.u13.charts[s]
  f=AtRestFiveStations.prospective_framing(s)
  g=AtRestFiveStations.gauge(s,AtRestReadiness.framing(s),ref,AtRestCenterRegarding.caging_return(ref,s))
  h=HelicalNext.regarding(ref,s)
  wall=Enum.map(face,sign)
  tests=for k <- [0.99999999,1.0,1.00000001] do
    a=sign.(o)
    b=sign.(add(o,scale(sub(m,o),k)))
    for {x,y} <- [{a,b},{b,a}], do: ProjectioningManifold.finite_incidence(wall,x,sub(y,x))
  end
  [start,_]=w.approach
  trial=for d <- [2.99999999,3.0,3.00000001] do
    ProjectioningManifold.finite_incidence(w.aperture,start,scale(z.zeroeth.direction,d))
  end
  miss=ProjectioningManifold.finite_incidence(w.aperture,start,add(sub(w.center,start),[1.21,0,0]))
  false=miss.inside
  bar=CardMotor.originating_bar(CardMotor.initial(),s,nil).bar
  {s,%{bar: Map.take(bar,[:working,:endpoints,:center]),trial: trial,miss: miss,w: w,z: Map.take(z,[:center,:tines,:zeroeth,:enclosure]),f: f,g: Map.take(g,[:comparisons,:sample_42,:center,:axis,:first_missing]),h: Enum.map(h.stations,&Map.take(&1,[:index,:sample,:degrees,:point])),tests: tests}}
end)
IO.puts(Jason.encode!(%{charts: charts,letters: t.catalogue.letters}))
"""
data=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',probe],text=True).splitlines()[-1])
B,A=[data['charts'][s] for s in 'BA']
def point(a): return [3+a[0],5.02+a[2],.4-a[1]]
def inv(b): return [b[0]-3,.4-b[2],b[1]-5.02]
def same(a,b): assert math.dist(a,b)<1e-12,(a,b)
def fmt(v): return ' '.join(f'{x:.6f}' for x in v)
def diff(a,b): return [x-y for x,y in zip(a,b)]
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def angle(v,n): return math.degrees(math.acos(dot(v,n)/math.sqrt(dot(v,v))))
for key in ['aperture','approach']:
    for a,b in zip(A['w'][key],B['w'][key]):
        same(point(a),b)
        same(a,inv(b))
for x in B,A:
    w=x['w']
    for k,t in [('forward',.6),('reverse',.4)]:
        assert w[k]['inside'] and abs(w[k]['parameter']-t)<1e-12
        same(w[k]['point'],w['center'])
    assert w['forward']['signed']*w['reverse']['signed']<0
    for j,(a,b) in enumerate(x['tests']):
        assert a['inside'] and b['inside'] and abs(a['parameter']+b['parameter']-1)<1e-12
        same(a['point'],b['point'])
        if j!=1: assert (a['parameter']>1)==(j==0)
    for r in x['g']['comparisons']: same(r['aligned_reference'],r['inverse'])
    assert len(x['h'])==17
    for j,r in enumerate(x['h']):
        assert r['degrees']==45*j
        same(r['point']['a'],r['point']['inverse'])
for a,b in zip(A['h'],B['h']): same(point(a['point']['regarded']),b['point']['regarded'])
for kind in ('working','registered'):
    def ends(x):
        bar=x['bar']
        return bar['working']['endpoints'] if kind=='working' else bar['endpoints']
    for a,b in zip(ends(A),ends(B)):
        same(a,inv(b))
        same(b,point(a))
    for x in B,A:
        start,end=ends(x)
        assert abs(math.dist(start,end)-2.4)<1e-12
        mid=[(a+b)/2 for a,b in zip(start,end)]
        print(kind,mid,math.dist(mid,x['bar']['center']))
        assert abs(math.dist(mid,x['bar']['center'])-(1.3 if kind=='working' else 0))<1e-12
rows=[]
assert len(data['letters'])==25
for i,(g,r) in enumerate(zip('THEPUBLICSITUATIONMACHINE',data['letters']),1):
    assert r['index']==i and r['glyph']==g and r['id']==f'inscription-letter-{i}'
    same(r['interval'],[(i-1)/25,i/25])
    s=i-.5
    b=s+.5
    assert b-.5==s and 26-(26-b)==b
    rows.append(dict(stable_id=r['id'],glyph=g,civic=i,display=i+1,leading_label=i,trailing_label=i+1,
        s0=i-1,s1=i,s_mid=s,bar_entry=b-.5,bar_exit=b+.5,bar_mid=b,opposed_entry=26.5-b,opposed_exit=25.5-b,
        delta_normalized=b/26-s/25,ordered_signed_measure='nil',support='unmounted',status='native civic / trial unit Bar',cut=cut))
with p.with_suffix('.csv').open('w') as f:
    writer=csv.DictWriter(f,rows[0],lineterminator='\n')
    writer.writeheader()
    writer.writerows(rows)
# Signed section in local Bar coordinates. Opposed coordinate is an explicit trial.
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 940 456" role="img">
<title>U13 · equal-unit trial and independent Workshop receiver · Bill Green XXV</title>
<rect width="940" height="456" fill="#102a38"/><g font-family="sans-serif" font-size="15" fill="#f5f1df">''']
def label(x,y,t,c='#f5f1df'):
    svg.append(f'<text x="{x}" y="{y}" fill="{c}">{t}</text>')
def rect(x,y,w,h,c):
    svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}"/>')
label(28,32,'31   /   B FIRST      •      U13 CENTER      /      Equal-unit trial      /      32 px per EX-TENT')
for k,v in enumerate(['0','13','26']): label(46+k*416,68,v)
rect(54,78,832,4,'#ffc575')
for i in range(27): rect(54+32*i,73,1,14,'#ffc575')
rect(54,96,832,44,'#ffc575')
for i,r in enumerate(rows):
    x=70+i*32
    rect(x,96,31,44,'#8ee0d5' if i==12 else '#1d4759')
    label(x+9,123,r['glyph'],'#102a38' if i==12 else '#ffffff')
    label(x+6,161,i+2)
label(32,188,'Display labels above   /   B and A carry the same directed parameter. Read right to left for Return.')
label(32,214,'½ at each end    •    U occupies 12.5 → 13.5    •    Support unset    •    Opposed station 26 − b')
label(32,252,'Workshop B    /    +X′ right, −Z′ up    /    60 px per unit')
rect(86,273,144,144,'#8ee0d5')
rect(89,276,138,138,'#102a38')
rect(122,309,72,72,'#335567')
rect(154,341,8,8,'#ffc575')
label(257,292,'Tines 16.8 and 19.2   /   Y′ = 5.02   /   enclosure side 1.2')
label(257,322,'CENTER (18, 5.02, −2.6)   /   +Y′ toward viewer by axis convention')
label(257,352,'Entry → CENTER → beyond     t = .6    /    reverse .4')
label(257,382,'This finite section has no registered Bar mount.')
label(257,418,'Bill Green XXV    /    4008d213b    /    TURN ZERO    /    YELLOW')
svg.append('</g></svg>')
fig=''.join(svg)
p.with_suffix('.svg').write_text(fig)
q=Path(os.environ['XXV_PRIVATE_TRIAL'])
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><title>31 / U13 Center</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>body{font:16px/1.4 system-ui;max-width:940px;margin:auto;padding:3%;color:#102a38}
a,b{color:#075e60}section{margin-bottom:3em}svg{width:100%}img{max-width:100%;max-height:112px}
td,th{padding:4px 7px;border-bottom:1px solid #accaca;text-align:left}table{width:100%;font-size:85%}
tr:target,.u{background:#ffda91}h2{border-top:3px solid teal;padding-top:12px}.wide{overflow:auto}
@page{size:A4;margin:14mm}@media print{section{break-before:page}body{font-size:10pt}.wide{overflow:visible}tr{break-inside:avoid}}</style>
<section id="home"><b>CR-292　 /　 STATION 31　 /　 A–R COMPANION　 /　 TURN ZERO</b>
<h1>U13 • The two HALFs</h1>
<p><a href="#ids">25 occurrences</a>　 <a href="#limit">Finite limits</a>　 <a href="#rise">U and Gauge</a>　 <a href="#coil">Coil</a>　 <a href="cr292-xxv-letter.html">Prior Atlas</a></p>''',fig]
add=doc.append
def page(key,title):
    add(f'</section><section id="{key}"><a href="#home">↑ Station 31</a><h2>{title}</h2>')
def table(headers,items):
    add('<div class="wide"><table><tr>'+''.join('<th>'+k+'</th>' for k in headers.split('|'))+'</tr>')
    for row in items:
        add(('<tr class="u">' if row[0]=='U13' else '<tr>')+''.join(f'<td>{v}</td>' for v in row)+'</tr>')
    add('</table></div>')
add('''<p>Equal positive unit and common line assumed. Write b = s + .5 from the leading Bar end. Return by s = b − .5. The two halves follow uniquely from equal scale and the appointed center. Center alone permits b = 13 + k(s − 12.5). For k = 26/25 both margins vanish. That rival retains .50 while losing the reserved unit.</p>
<p>B = (x+3,z+5.02,.4−y). A = (x′−3,.4−z′,y′−5.02). A change of chart preserves order. An opposed read uses 26−b. No A or B origin for the installed Bar has been supplied.</p>
<b>Bill Green XXV　 /　 AT REST YELLOW　 /　 CR-292 OPEN</b>''')
add('<h3>Native controls • CardMotor.initial</h3>')
table('Bar|B ordered endpoints|A ordered endpoints|Length',[[name,' → '.join(fmt(v) for v in b),' → '.join(fmt(v) for v in a),round(math.dist(*a),6)] for name,b,a in [('Working',B['bar']['working']['endpoints'],A['bar']['working']['endpoints']),('Registered',B['bar']['endpoints'],A['bar']['endpoints'])]])
add('<p>Both run along +X. Return exchanges endpoints. The working midpoint differs from the registered center by +1.3 Z′ in B and −1.3 Y in A. Neither line supplies the ordered 26 section bounds. The Workshop center is a third reference.</p>')
page('ids','I · Native occurrences and conditional bounds')
table('Civic|Stable ID|Display|s interval|Bar b|Opposed read|Δ fraction',[
    [r['glyph']+str(r['civic']),r['stable_id'],r['display'],f"{r['s0']} → {r['s1']}",f"{r['bar_entry']} → {r['bar_exit']}",f"{r['opposed_entry']} → {r['opposed_exit']}",f"{r['delta_normalized']:+.6f}"] for r in rows])
add('''<p>Δ = b midpoint / 26 − s midpoint / 25. Only U13 agrees under both normalizations. Labels i and i+1 can name the leading and trailing boundaries in a one-based convention. The selector displays i+1 but submits the original letter ID. The handler selects an occurrence. No boundary event follows.</p>''')
page('limit','E–I · What reaches a face?')
for s,x in [('B',B),('A',A)]:
    w=x['w']
    a,b,c=[v['parameter'] for v in x['trial']]
    assert a>1 and abs(b-1)<1e-12 and c<1
    add(f'''<p><b>{s} · Workshop</b> {fmt(w['approach'][0])} → {fmt(w['center'])} → {fmt(w['approach'][1])}. Fixed direction {fmt(x['z']['zeroeth']['direction'])}. At lengths 3−10⁻⁸, 3 and 3+10⁻⁸ the plane parameters are {a:.12f}, {b:.12f}, {c:.12f}. Change aim by +1.21 X at the same depth and UV becomes {fmt(x['miss']['uv'])}, outside the face.</p>''')
add('''<p>Closed trial segment 0 ≤ t ≤ 1. Before contact the segment falls short. Equality is terminal. Beyond contact the plane lies inside the trip. Strict face clearance still applies. Neither the 3-unit approach nor the 5-unit crossing sets the Bar limit.</p>''')
table('Filed Wall / k|Chart|Forward t|Reverse t|strict open both',[[k,s,pair[0]['parameter'],pair[1]['parameter'],all(0<v['parameter']<1 for v in pair)] for j,k in enumerate(['1−10⁻⁸','1','1+10⁻⁸']) for s,x in [('B',B),('A',A)] for pair in [x['tests'][j]]])
add('''<p>Native /01 origin O and ordered Wall midpoint M. Test O + k(M−O) and reverse. At equality A rounds inside both ways while B lands at the endpoints. The physical construction is identical. Preserve endpoint identity before applying a strict open test.</p><h3>Ordinary /02 Gallery · signed bearing 0°</h3>''')
table('Input EX-TENT|B and A · 3 surfaces',[['.273511885','accepted'],['.2735118856906871','accepted · zero remaining'],['.2735118856906872','refused'],['.273511886 · displayed maximum','refused']])
add('<p>Road capacity bounds interpolation. The display rounds upward. This endpoint is independent of the unmounted Bar.</p>')
page('rise','H–L · UP OVER from the fixed Camera')
rr=[]
for a,b in zip(A['f']['rows'],B['f']['rows']):
    same(point(a['native']),b['native'])
    h=a['ordinate']
    u=.5+(h-1.405)/10
    assert abs(.4-h-b['ordinate'])<1e-12 and abs(1.405+10*(u-.5)-h)<1e-12
    rr.append([a['station'],3*(a['station']-24),h,round(b['ordinate'],3),round(u,2),fmt(b['native'])])
table('Station|Gauge|A Y|B Z′|Trial u|Native B',rr)
add('<p>u = .50 + (h−1.405)/10. Invert h = 1.405 + 10(u−.50). Each .10 rise decreases B Z′ by .10. Two .20 spans make .40. The .04 normalized span is dimensionless. Native B stays at −3.2.</p>')
targets=[]
for s,x,cam,n in [('B',B,[9,3.02,-5.6],[0,0,1]),('A',A,[6,6,-2],[0,-1,0])]:
    g=x['g']['comparisons'][1]
    for name,pos in [('structure',point([6,3,-2]) if s=='B' else [6,3,-2]),('finish',x['g']['center']),('raised 26',g['raised_traversal']),('Gauge 6',g['raised_gauge']),('U13',x['w']['center'])]+[(t['office'],[sum(v)/2 for v in zip(*t['endpoints'])]) for t in x['z']['tines']]:
        v=diff(pos,cam)
        targets.append([s,name,fmt(pos),round(math.sqrt(dot(v,v)),6),round(angle(v,n),6)])
table('Chart|Aim|Point|Range|Off down °',targets)
add(f'''<p>Camera B (9,3.02,−5.6), A (6,6,−2). Straight down meets finish before structure. The other aims compare coordinates only. Field of view, occlusion and a shared Workshop mount remain unverified. Seated Eye, EYE BAR and Light stay independent.</p>
<p>Rotate 180° then lift 90°. Station 26 B aligned and recovered {fmt(B['g']['comparisons'][1]['inverse'])}. Coil sample 42 B {fmt(B['g']['sample_42']['point'])}. Bearing residual {B['g']['sample_42']['bearing_residual']:.3g}, radial gap .20 to Gauge. {B['g']['first_missing']}</p>''')
page('coil','M–R · Same bearing, different height')
table('Station|Degrees|Native sample|A Y|B Z′|Winding elapsed',[[j,r['degrees'],r['sample'],round(r['point']['a'][1],5),round(r['point']['regarded'][2],5),j/8] for j,r in enumerate(B['h'])])
add('<p>96 samples per winding. Read 12 samples per 45° interval. Inverse read recovers every A point. No installed dial or acquisition inferred.</p><h3>NINTH · actual selector crops B then A</h3>')
for width,label in [(390,'390×844 touch'),(800,'800² touch'),(1440,'1440×960 pointer')]:
    add(f'<p>{label}　')
    for tag in 'BA':
        enc=base64.b64encode((q/f'{width}-{tag}.png').read_bytes()).decode()
        add(f'<img style="width:24%" alt="{tag} U13 displayed 14" src="data:image/png;base64,{enc}">　')
    add('</p>')
add('<a href="cr292-xxv-u13-return.md">Return and replay</a> · <a href="cr292-xxv-u13.csv">Occurrence ledger</a></section></html>')
p.with_suffix('.html').write_text(''.join(doc))
