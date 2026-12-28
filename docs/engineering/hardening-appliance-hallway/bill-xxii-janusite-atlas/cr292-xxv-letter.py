"""From the compiled test source cut run python /path/to/this/file with MIX_ENV=test."""
import csv,json,subprocess,os,math,html,base64
from pathlib import Path
p=Path(__file__)
cut='fce9b7017697a32d69bd786f042534e0530b288c'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==cut
assert os.environ['MIX_ENV']=='test'
nav=p.with_name('cr292-xxv-nav.py').read_text().split('probe = r"""')[1].split('"""')[0]
nav=nav.replace('    nav = t.nav_regard','    IO.puts("ROW"<>Jason.encode!([owner,i,side,t.card,t.direction,t.square_office_binding]))\n    nav = t.nav_regard')
lines=subprocess.check_output(['mix','run','--no-start','--no-compile','-e',nav],text=True).splitlines()
rows=[json.loads(x[3:]) for x in lines if x.startswith('ROW')]
squares=json.load(open('priv/grounding/twentieth/lawful-relationings.json'))['squares']
def project(a):
    x,y,z=a
    return [x+3,z+5.02,.4-y]
def invert(b):
    x,y,z=b
    return [x-3,.4-z,y-5.02]
def delta(a,b): return [v-u for u,v in zip(a,b)]
def fmt(a): return '('+', '.join(f'{x:.6f}' for x in a)+')'
names=['ZERO · Originating Needle · Sacral PITTONING','ONE · Traversaling Seat','TWO · Projectioning Crossing','THREE · Working S-E-A-M','FOUR · HERE Square','FIVE · Purchasing Surfacing','SIX · Reliable AT REST · Framing','SEVEN · Particular Deformationing','EIGHT · Bow String','NINE · NINTH Flat and Perch']
registry={s['id']:s['boundary'][:4] for s in squares}
assert len(registry)==4 and len(rows)==80
seen={}
cards={}
ledger=[]
for owner,i,side,card,d,b in rows:
    key=i,side
    assert cards.setdefault(key,(card,d,b))==(card,d,b)
    seen.setdefault(key,[]).append(owner)
    assert {(r['from'],r['toward']) for r in b['relations']}=={(u,v) for u in registry for v in registry}
assert len(cards)==20 and all(x==['first','first','second','second'] for x in seen.values())
for i in range(10):
    for side in 'BA':
        card,d,b=cards[i,side]
        a,z=d['from'],d['toward']
        for k in ['from','toward']:
            assert math.dist(project(cards[i,'A'][1][k]),cards[i,'B'][1][k])<1e-12
        if i: assert math.dist(a,cards[i-1,side][1]['toward'])<1e-12
        assert abs(math.dist(a,z)-.6)<1e-12
        for r in b['relations']:
            u,v=r['from'],r['toward']
            expected=[[project(x) if side=='B' else x for x in pair] for pair in zip(registry[u],registry[v])]
            err=max(math.dist(pair[j],c[k]) for pair,c in zip(expected,r['corners']) for j,k in enumerate(['from','toward']))
            assert err<1e-12
            ledger.append(dict(cell=f'{i}/{side}/{u}/{v}',relation=u+' → '+v,inverse=v+' → '+u,clause='CR292 FOUR / '+names[i],cut=cut,
                source=b['source'],owner='synthetic first ×2 / second ×2',turn=0,phase='PRETEND',frame=side,card=card,
                predecessor=i-1 if i else 'entry',boundary=[i,i+1],units='native EX-TENT',direction=d,
                reciprocal=delta(z,a),expected=expected,observed=r['corners'],calculation='toward minus from, corresponding boundary index',
                max_endpoint_error=err,precision='float64 check <1e-12 only',producer='CardMotor.face',consumer='EncompassingCards.read',
                trigger='elected read',authority='XXV detached',guard='same owner, turn, revision, generation, source and line',refusal='stale/foreign rejected',
                mounting='nil',why='no installed mate furnished',requires='authorized measured receiver and replay by 28',effect=b['material_effect'],
                result='BANKED regarding / UNMOUNTED / screen per cell unassessed',evidence=p.name,accountable='31'))
with p.with_suffix('.csv').open('w') as f:
    writer=csv.DictWriter(f,ledger[0],lineterminator="\n")
    writer.writeheader()
    for row in ledger: writer.writerow({k:json.dumps(v,separators=(',',':')) if isinstance(v,(dict,list)) else v for k,v in row.items()})
print(len(ledger),max(x['max_endpoint_error'] for x in ledger),list(registry))
# Detached geometric controls, in native units.
E=[3,1.63,-3]
X=[3,2.4,-1]
M=[3,.4,-1]
T=[6,3.02,-2]
S=[6.75,3.02,-2]
G=[5.498361,1.63,-.955886]
def ray(t): return [v+t*w for v,w in zip(E,delta(E,X))]
for a in (E,X,M,T,S,G,ray(.9875)):
    assert math.dist(invert(project(a)),a)<1e-12
assert abs(math.dist(X,T)-3.222483514)<5e-10
assert abs(ray(.9875)[1]-2.4+.009625)<1e-12
extent=1.10*(1-1/math.sqrt(2))
svg=['''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 496" role="img" aria-labelledby="title">
<title id="title">Station 31 · Reciprocal views of the rail, Glass, Eye, Monitor and Table</title>
<rect width="920" height="496" fill="#102936"/>
<g font-family="sans-serif" fill="#ecf5f1" font-size="15">''']
def label(x,y,s): svg.append(f'<text x="{x}" y="{y}">{s}</text>')
label(24,31,'31    /    B FIRST      +X′ RIGHT      •      68 px / EX-TENT      •      Reciprocal PRETEND')
for j in (0,1):
    def pt(a): return (68+450*j+68*(a[0]-5),414-68*(-a[2] if j else a[1]))
    def line(u,v,c):
        x,y=pt(u)
        r,s=pt(v)
        svg.append(f'<path d="M{x} {y} L{r} {s}" stroke="{c}" stroke-width="2"/>')
    label(24+j*450,65,['PLAN    +Y′ up  /  A +Z','ELEVATION    −Z′ up  /  A +Y'][j])
    for k in range(6):
        line([5+k,0,0],[5+k,4.8,-4.8],'#24414c')
        line([5,k,-k],[10,k,-k],'#24414c')
    line(project(E),project(X),'#ffb86b')
    line(project(X),project(T),'#ef89ad')
    line(project(T),project(S),'#ef89ad')
    for k in range(10):
        d=cards[k,'B'][1]
        line(d['from'],d['toward'],'#65d6cf')
        for a in ([d['from']] if k<9 else [d['from'],d['toward']]):
            x,y=pt(a)
            svg.append(f'<circle cx="{x}" cy="{y}" r="4" fill="#65d6cf"/>')
    for a,name,dx,dy in [(E,'Eye',-41,17),(X,'X / M' if not j else 'X',-44,-11),(T,'T',-5,-13),(S,'S',8,16),(G,'FIVE',-15,-14)]+([(M,'M',-30,-3)] if j else []):
        x,y=pt(project(a))
        svg.append(f'<circle cx="{x}" cy="{y}" r="4" fill="#ffe1be"/>')
        label(x+dx,y+dy,name)
label(24,452,'Teal   0 → 10 rail     /     Amber   Eye → Cross     /     Rose   comparison only     /     S   Table receiver')
label(24,479,'Bill Green XXV   •   CR-292   •   TURN ZERO   •   fce9b7017   •   Glass section on sheet 2')
svg.append('</g></svg>')
fig=''.join(svg)
p.with_suffix('.svg').write_text(fig)
root='https://github.com/ih8scargo/public_situation_machine_turn_zero/'
base=root+'blob/'+cut+'/lib/public_situation_machine_turn_zero/architecture/'
doc=['''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>31 • Reciprocal Atlas</title>
<style>
body{background:#f2f0e7;color:#102936;font:16px/1.45 system-ui;margin:auto;max-width:980px;padding:3%}
section{background:white;padding:4%;margin:2em auto}a{color:#03615e}nav a{display:inline-block;padding:5px 10px}b,small{color:#12645f}
h1,h2{line-height:1.1}svg,img{width:100%}table{width:100%;border-collapse:collapse;font-size:.85em}td,th{padding:4px;border-bottom:1px solid #cededb;text-align:left}
tr:target,section:target h2{background:#ffdf99}.views{display:grid;grid-template-columns:repeat(3,1fr);gap:14px}figure{margin:0}body{overflow-wrap:anywhere}
@media(max-width:640px){.views{display:block}figure{margin:20px auto}body{font-size:14px}}
@page{size:A4;margin:14mm}@media print{section{break-before:page;margin:0;padding:0}section:first-of-type{break-before:auto}body{font-size:10pt;padding:0}tr,figure{break-inside:avoid}img{max-height:70mm;object-fit:contain}}
</style><section id="home"><b>CR-292　 /　 31　 /　 GENERAL GEOMETRY</b>
<h1>Regarding from the NINTH</h1>
<p>Bill Green XXV · Station 25 Atlas companion · AT REST YELLOW · TURN ZERO</p>
<nav><a href="#support">E–L · Support</a><a href="#trial">M–R · Letter I</a>''']
add=doc.append
for i in range(10): add(f'<a href="#n{i}">{i}</a>')
add(f'''</nav>{fig}<p>A–D · Read B first. Every A point (x,y,z) becomes B (x+3,z+5.02,.4−y). Recover A with (x′−3,.4−z′,y′−5.02). Omit translations for vectors. Ground A y=0 gives B z′=.4. DOWN UNDER by ONE adds +1 Z′. The seated Eye stays distinct from the sweeping Bar. Rail starts at the lower left dot of each run.</p>
<a href="{root}blob/a83f5f532ed71c135f54c2e1106e48e81ce440b9/docs/architecture/inspectioning/machine-atlas/cr290/README.md">Earlier Atlas A–G</a> · <a href="cr292-xxv-letter-return.md">Evidence &amp; limits</a> · <a href="cr292-xxv-letter.csv">Full operands CSV</a></section>
<section id="support"><a href="#home">↑ Whole view</a><h2>What supports the line?</h2>
<table><tr><th>Station / native units</th><th>B</th><th>A</th><th>Distance from X</th></tr>''')
for n,a in [('Seated Eye',E),('Near Glass .983',ray(.983)),('Far Glass .9875',ray(.9875)),('Cross X',X),('Monitor M',M),('Table structure',[6,3,-2]),('Finished T',T),('Receiver S',S),('Road FIVE',G)]:
    add(f'<tr><td>{n}</td><td>{fmt(project(a))}</td><td>{fmt(a)}</td><td>{math.dist(X,a):.9f}</td></tr>')
add(f'''</table><h3>E–F　 /　 Ordered section</h3>
Eye + t(0,2,−.77) in B reaches finite near and far Glass then X. Thickness .009. Far Z′ offset +.009625, .000375 short of the .01 reserve in magnitude. A level ray through Eye misses vertically. X sits at the Monitor edge, UV (.5,0). Far Monitor t=1.005 lies beyond this segment. The outgoing comparison X→T turns 102.736703°. At the far Glass the second line differs by (+.075,0,−.025125) and starts in opaque stock.
<p>Appointed unit 1.10(1−1/√2) = {extent!r}. On the candidate +Y′ axis take near face as 0, start −1, rear face +.009 in native units, then +1 beyond rear. A .04 cube has three independent .04 edges. Calibrate before mixing scales. Neither the seated Eye nor T is assigned to those trial endpoints. ONE + HALF gives 1.50 only along the same line at a shared joint. Perpendicular HALFs stay separate.</p>
<h3>G–H　 /　 Receiving guard</h3>Valve–Collar parallel gap −.490233987 along B (.773957,.633238,0), nearest finite distance 1.430028139. A parallel ray cannot bridge it. SIX (6,4.02,−2) → (6,2.02,−.6) returns exactly by reversal. Developed length 2.6513702592. No supported R62 PITON return.
<h3>I–L　 /　 Two purchases</h3>Retain the original P and locative E. Pointer to bore 3.220138013 is a different comparison. M→T {math.dist(M,T):.9f}. Table radius 1.5, bore .32, receiving face .25 × .25. Model fitted=false, installation=nil. The Door and Table still need a same-occurrence supported mate. At FIVE the signed approach goes −.507749939 → 0 at t=1, UV (.5,.5). This qualifies prospective preview only.</section>''')
add('''<section id="trial"><a href="#home">↑ Whole view</a><h2>One draft, two purchases</h2>
<p>M–R · Actual Chromium element captures, in sequence down each column. Synthetic FIRST TOUCH and /01 → /02 already prepared. Select NINTH, edit Garden Notes, save I, then open ROOMING measuring. Choose TWO and preview .04 downward on B.</p><div class="views">''')
directory=Path(os.environ['XXV_PRIVATE_TRIAL'])
for width,caption in [(390,'390×844 · touch B→A'),(800,'800² · touch A→B'),(1440,'1440×960 · pointer B→A')]:
    add(f'<figure><b>{caption}</b>')
    for key,title in [('perch','NINTH aperture'),('draft','I · draft'),('choice','TWO · Gallery')]:
        encoded=base64.b64encode((directory/f'{width}-{key}.png').read_bytes()).decode()
        add(f'<p>{title}</p><img alt="{title}" src="data:image/png;base64,{encoded}">')
    add('</figure>')
add('''</div><h3>Where the evidence stops</h3>
On B, .04 → .02 → .04 retained the same TERM. At .04 the COB read gives 3.358600686. The displayed draft digest matches I. Cage still names inscription-letter-1 (T). The retained first receipt and the second preview give no same-I transport through U13, Cage, Coil or a mounted Table.
<p>ONE refused the successor. Forward, reverse and downward changed Regarding. Amount 1 exceeded available projection and cleared COB output. Return restored Standing, encompassing context and aperture view. NINTH downward is +Z′ in B (−Y in A). TENTH is a boundary. TURN ONE and TWO remain withheld.</p></section>''')
for i,n in enumerate(names):
    add(f'<section id="n{i}"><a href="#home">↑ Whole view</a>　 /　 N　 /　 {i+1:02} of 10<h2>{n}</h2><b>Boundary {i} → {i+1}　 /　 {i*.6:.2f} → {(i+1)*.6:.2f} native EX-TENT</b>')
    for side in 'BA':
        card,d,b=cards[i,side]
        a,z=d['from'],d['toward']
        add(f'<p><b>{side} · {card}</b><br>{fmt(a)} → {fmt(z)}<br>Δ {fmt(delta(a,z))}　 inverse {fmt(delta(z,a))}</p>')
    add('''<p>TURN ZERO · synthetic first and second owners. Elect the current face to regard. Next retains traversaling purchase through NINE, then refuses. Inverse geometry exchanges endpoints only. Stale or foreign reads fail. No material step. B and A each return four ordered corners per pair. Lengths below are first-corner distances. Full precision in CSV.</p>
<table><tr><th>FROM</th><th>TOWARD</th><th>B</th><th>A</th><th>Inverse</th></tr>''')
    group=ledger[32*i:32*i+32]
    for k,r in enumerate(group[:16]):
        u,v=r['relation'].split(' → ')
        inv=next(l for l,x in enumerate(group[:16]) if x['relation']==r['inverse'])
        other=next(x for x in group[16:] if x['relation']==r['relation'])
        add(f'<tr id="c{i}-{k}"><td>{k+1}　{u}</td><td>{v}</td><td>{r["observed"][0]["extent"]:.6f}</td><td>{other["observed"][0]["extent"]:.6f}</td><td><a href="#c{i}-{inv}">{inv+1}</a></td></tr>')
    add(f'''</table><p><a href="{base}encompassing_cards.ex">EncompassingCards.read</a> · <a href="{base}card_motor.ex">CardMotor</a> · <a href="#n{(i+1)%10}">Browse next sheet</a></p><small>Bill Green XXV · Station 31 · {cut}</small></section>''')
p.with_suffix('.html').write_text(''.join(doc)+'</html>')
