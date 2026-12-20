"""From repository root, Python 3 + NumPy. Regenerate the signed register and offline views."""
import json, math
from pathlib import Path
from subprocess import check_output
from itertools import groupby,product
import numpy as np
p=Path(__file__).resolve().relative_to(Path.cwd()).with_suffix('')
native='308797dcc710d8fc67f826a3ec72331436018f93'
candidate='0473c4b450f943c3791a15ba793ce7d572a9fd3c'
prior='f8b37e6742d70684e1fa01ad50d442b0f526cd8f'
def get(rev,path):
    return check_output(['git','show',rev+':'+str(path)])
files={}
def source(path):
    data=get(native,path)
    assert data==get(candidate,path)
    files[path]=check_output(['git','rev-parse',native+':'+path],text=True).strip()
    return json.loads(data)
def old(name):
    return json.loads(get(prior,p.parent/(name+'.json')))
def eq(a,b):
    np.testing.assert_allclose(a,b,atol=1e-10,rtol=0)
A=lambda a:np.asarray(a,float)
op=source('docs/architecture/inspectioning/one-working-machine/operating-witness.json')
world=source('docs/architecture/inspectioning/machine-atlas/source-world.json')
civic=source('priv/grounding/eighteenth/civic-registration.json')
law=source('priv/grounding/twentieth/lawful-relationings.json')
slide,xxv,ring=map(old,['slide-xxvi','closure-xxv','ring-xxvi'])
S=A(civic['registration']['eye'])
G=A(op['datum']['axleFoot'])
P,W=A(slide['rays']['pitton'])[::-1]
lo,hi=A(world['stock']['cb:seat']['bounds'])
coil=A(op['assembly']['coil'])
x,y,z=np.eye(3)
eq(S,G+1.63*y)
eq((hi+lo)/2,G+1.07*y)
eq(hi-lo,[.7,.06,.7])
eq(A(slide['faces']['fold'])[:,1],np.full(4,hi[1]))
eq(P[1],hi[1])
eq(coil[96],slide['stations'][0])
def helix(i):
    a=i*math.pi/48
    return G+1.5*(x*math.cos(a)+z*math.sin(a))-i*y/96
eq(coil,[helix(i) for i in range(145)])
def clip(a,b):
    # Keep the limiting planes even when the finite intervals do not overlap.
    start,end=0.,1.
    first,last=['origin'],['target']
    for j,k in enumerate('XYZ'):
        d=b[j]-a[j]
        if abs(d)<1e-12:
            assert lo[j]<=a[j]<=hi[j]
            continue
        (t,f),(s,g)=sorted([((lo[j]-a[j])/d,'-'+k),((hi[j]-a[j])/d,'+'+k)])
        if t>start+1e-12:start,first=t,[f]
        elif abs(t-start)<=1e-12:first.append(f)
        if s<end-1e-12:end,last=s,[g]
        elif abs(s-end)<=1e-12:last.append(g)
    return dict(limits=[start,end],faces=[first,last],points=[a+v*(b-a) for v in (start,end)],
                hit=bool(end>start),signedSpan=(end-start)*np.linalg.norm(b-a))
def margin(q):
    top=S+(q-S)*((hi[1]-S[1])/(q[1]-S[1]))
    return .35-max(abs((top-G)[[0,2]]))
def solve(i,control):
    q=coil[i]
    f,r=clip(S,q),clip(q,S)
    eq(f['limits'],1-A(r['limits'][::-1]))
    eq(f['points'],r['points'][::-1])
    assert f['faces']==r['faces'][::-1] and f['faces'][0]==['+Y']
    assert f['hit']==r['hit']==bool(margin(q)>0)
    assert control['index']==i and f['hit']==(control['seat'] is not None)
    eq(q,control['Q'])
    if f['hit']:eq(f['limits'],control['seat'])
    eq(f['points'][0],control['cuts']['lower']['point'])
    eq(f['limits'][0],control['cuts']['lower']['t'])
    assert control['cuts']['lower']['margin']>0
    return dict(index=i,Q=q,direction=q-S,out=f,back=r,topMargin=margin(q))
def identity(row):
    return (row['holding'],row['revision'],row['index'],row['height'],row['sense'])
pairs=[]
for i in range(49):
    a,b=[solve(i+96*k,c) for k,c in enumerate(xxv['pairs'][i])]
    eq(a['Q']-b['Q'],y)
    assert b['out']['hit'] and b['out']['faces'][1]==['-Y']
    assert not np.allclose(a['direction']/np.linalg.norm(a['direction']),b['direction']/np.linalg.norm(b['direction']))
    pairs.append(dict(i=i,degrees=i*3.75,upper=a,lower=b))
def runs(key):
    result=[]
    for val,group in groupby(pairs,key):
        rows=list(group)
        result.append([rows[0]['i'],rows[-1]['i'],val])
    return result
groups=runs(lambda row:row['upper']['out']['hit'])
faces=runs(lambda row:row['upper']['out']['faces'][1])
assert groups==[[0,10,False],[11,13,True],[14,32,False],[33,41,True],[42,48,False]]
def chord(t):
    i=min(47,int(t))
    return coil[i]+(t-i)*(coil[i+1]-coil[i])
def root(func,left):
    a,b=left,left+1
    for _ in range(55):
        m=(a+b)/2
        if (margin(func(a))>0)==(margin(func(m))>0):a=m
        else:b=m
    t=(a+b)/2
    eq(margin(func(t)),0.)
    return dict(index=t,degrees=t*3.75,Q=func(t),top=clip(S,func(t))['points'][0])
roots=[]
for _,i,_ in groups[:-1]:
    roots.append(dict(bracket=[i,i+1],smooth=root(helix,i),linear=root(chord,i)))
# Native coordinates, including both owner charts. Screen projections are generated separately.
rooms={}
for name,room in ring['rooms'].items():
    m,scale=A(room['basis']),room['scale']
    B=A(law['chart']['basis'])
    for side in 'AB':
        def place(q):
            v=q if side=='A' else (q-W)@B+law['chart']['table']
            return room['G']+(v-G)@m*scale
        def restore(q):
            v=G+(q-room['G'])@m.T/scale
            return v if side=='A' else (v-law['chart']['table'])@B.T+W
        local=[]
        for row in pairs:
            for level in ('upper','lower'):
                a=row[level]
                endpoints=place(A([S,a['Q']]))
                eq(restore(endpoints),[S,a['Q']])
                cuts=place(A(a['out']['points']))
                eq(cuts,[endpoints[0]+t*(endpoints[1]-endpoints[0]) for t in a['out']['limits']])
                key=dict(holding=room['phase']['holding'],revision=room['phase']['file']['revision'],
                         index=a['index'],height=a['Q'][1],sense='S to Q')
                for field,bad in [('holding','foreign'),('index',row['lower' if level=='upper' else 'upper']['index']),
                                  ('revision','stale'),('sense','Q to S'),('height',a['Q'][1]+1)]:
                    assert identity(key)!=identity({**key,field:bad})
                local.append(dict(key=key,Q=endpoints[1],limitsMetres=cuts))
        rooms[name+side]=dict(phase=room['phase'],receiver=room['receiver'],eye=place(S),courses=local)
closure='3f9ed72eb7eda931fe7e1b36694527431d3768f5'
witness=json.loads(get(closure,p.parent/'twelve-xxv.json'))
assert len(pairs)==len(witness['pairs'])==49
for row,pair in zip(pairs,witness['pairs']):
    for k,w in zip(('upper','lower'),pair):
        a=row[k]
        eq(a['topMargin'],w['topMargin'])
        assert a['index']==w['index']
        for sense in ['out','back']:
            cut=a[sense]
            assert cut['hit']==(w[sense] is not None)
            if cut['hit']:
                eq(cut['limits'],w[sense]['t'])
                eq(cut['points'],w[sense]['points'])
                assert cut['faces']==w[sense]['faces']
        assert max(S[2],a['Q'][2])<=W[2]-.5+1e-12
        assert min(S[2],a['Q'][2])>P[2]
        assert np.linalg.norm(a['out']['points'][0]-P)>.17499
        eq(a['topMargin'],.35-.795*max(abs(math.cos(a['index']*math.pi/48)),
                                       abs(math.sin(a['index']*math.pi/48)))/(1.63+a['index']/96))
for i,t in enumerate(roots):
    eq(t['smooth']['index'],witness['roots'][i]['u'])
    eq(t['linear']['index'],witness['roots'][i]['chordIndex'])
for i in (12,36):
    assert pairs[i]['upper']['out']['hit'] and pairs[i]['lower']['out']['hit']
    assert pairs[i]['upper']['out']['limits'][0]>pairs[i]['lower']['out']['limits'][1]
assert pairs[36]['upper']['out']['faces']==pairs[36]['lower']['out']['faces']
# Keep mapped Framing and its finite platforms separate from the placed coil.
assembly=op['assembly']
eq([assembly['eighth'],assembly['quarter']],[12,24])
pads=[]
for i,t in enumerate(assembly['transitions']):
    eq(t['displacement'],[y+z,y-x][i])
    for j in t['footingStations']:
        foot=next(f for f in assembly['footings'] if f['station']==j)
        pad=A(foot['platform'][:4])
        eq(pad.mean(0),foot['contact'])
        eq(np.linalg.norm(pad[1]-pad[0]),.25)
        d=A(foot['contact'])-coil[j]
        assert np.linalg.norm(d)>1
        # Whole pad lies beyond every paired segment in +Z.
        gap=pad[:,2].min()-coil[:,2].max()
        assert gap>0
        pads.append(dict(index=j,parent=t['predecessor'],delta=d,minimumZGap=gap))
print('pad gaps', [a['minimumZGap'] for a in pads])
data=dict(closure=closure,pads=pads,native=native,candidate=candidate,prior=prior,files=files,S=S,G=G,P=P,W=W,seat=[lo,hi],
          groups=groups,upperExitLimits=faces,transitions=roots,pairs=pairs,rooms=rooms,electedOccurrence=None)
p.with_suffix('.json').write_text(json.dumps(data,default=lambda a:a.tolist(),allow_nan=False,indent=1)+'\n')
print(groups,faces)
print([(r['smooth']['index'],r['linear']['index']) for r in roots])
for i in (0,10,11,12,13,14,32,33,36,41,42,48):
    a=pairs[i]['upper']
    print(i,round(a['topMargin'],8),a['out']['faces'][1],np.round(a['out']['limits'],8))

# Render orthographic views from native points. Nothing in the readback changes the rays.
from html import escape
ink='#152f45';paper='#fcfaf4';teal='#007363';blue='#3159bc';rust='#b54123';gray='#687988';light='#cfdbde'
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="800" height="3320" viewBox="0 0 800 3320">',
     '<title>Two winding levels at the Seat · all 49 pairs</title>',
     f'<rect width="800" height="3320" fill="{paper}"/>']
def txt(i,j,s,c=ink,size=19,anchor='start',weight=400):
    svg.append(f'<text x="{i}" y="{j}" font-family="DejaVu Sans" font-size="{size}" fill="{c}" text-anchor="{anchor}" font-weight="{weight}">{escape(s)}</text>')
def path(pts,c=ink,w=1.6,dash='',fill='none'):
    coords=' '.join(f'{a:.3f},{b:.3f}' for a,b in pts)
    svg.append(f'<polyline points="{coords}" stroke="{c}" fill="{fill}" stroke-width="{w}" stroke-linejoin="round" stroke-dasharray="{dash or "none"}"/>')
def dot(a,c,r=4):
    svg.append(f'<circle cx="{a[0]:.3f}" cy="{a[1]:.3f}" r="{r}" fill="{c}" stroke="{paper}" stroke-width="1"/>')
def title(j,s):
    path([[34,j-37],[766,j-37]],light)
    txt(34,j,s,ink,25,weight=700)
def project(i,j,k,u,v):
    return lambda a:A([i,j])+k*(A(a)-G)@A([u,-v]).T
def box(view,bounds,c):
    for bits in product((0,1),repeat=3):
        q=np.where(bits,*bounds)
        for i,b in enumerate(bits):
            if b:continue
            t=q.copy()
            t[i]=bounds[0][i]
            path(view([q,t]),c,1.25)
def color(a):
    return teal if a['out']['hit'] else rust
edges=[i for t in roots for i in t['bracket']]
def start(i):svg.append(f'<g class="pair p{i}" data-index="{i}">')
def end():svg.append('</g>')
def courses(view,plan=False):
    for i in edges:
        for k in (['upper'] if plan else ['upper','lower']):
            a=pairs[i][k]
            path(view([S,a['Q']]),color(a) if k=='upper' else blue,1.2,'5 4' if k=='lower' else '')
    for i,row in enumerate(pairs):
        start(i)
        for k in (['upper'] if plan else ['upper','lower']):
            a=row[k]
            c=color(a) if k=='upper' else blue
            if plan:dot(view(a['Q']),blue,7)
            dot(view(a['Q']),c,4.6 if plan else 3.4)
        end()
    dot(view(S),ink,5)
txt(34,46,'BILL GREEN XXVI     /     XXXVI     /     CR–126',teal,18,weight=700)
txt(34,103,'One plan, two heights',ink,46,weight=700)
txt(34,141,'49 paired Seat tests from the same Eye S   ·   EX-TENTS',gray,22)
for i,c,s in [(35,teal,'12 upper hits'),(270,rust,'37 upper misses'),(552,blue,'49 lower hits')]:
    dot([i+6,185],c,7)
    txt(i+23,192,s,c,20,weight=700)
title(265,'01    Plan     /     +X right, +Z up')
plan=project(400,663,201,x,z)
path(plan([G-1.65*x,G+1.65*x]),light)
path(plan([G-.35*z,G+1.65*z]),light)
box(plan,[lo,hi],ink)
courses(plan,True)
for i in [0,5,10,12,14,19,24,29,32,36,41,44,48]:
    a=pairs[i]['upper']
    q=plan(G+(a['Q']-G)*1.124)
    txt(q[0],q[1]+6,str(i),color(a),17,'middle',700)
dot(plan(P),rust,4)
txt(412,688,'S / G',ink,17)
txt(412,713,'P',rust,17)
txt(40,737,'R 1.50',ink,19,weight=700)
txt(760,737,'Seat  .70 × .70',ink,18,'end')
for i,(a,b,h) in enumerate(groups):
    c=teal if h else rust
    u=38+148*i
    path([[u,785],[u+130,785]],c,6)
    txt(u+65,818,f'{a}–{b}',ink,20,'middle',700)
    txt(u+65,846,f'{b-a+1}  '+('hit' if h else 'miss'),c,18,'middle')
txt(34,888,'Upper i   /   lower i + 96     •     Rays bound each change.',gray,20)
title(966,'02    Elevation     /     +X right, +Y up')
elev=project(400,1274,166,x,y)
for j in [0,-.5,-1,-1.5]:
    a,b=elev(G+y*j)
    path([[117,b],[684,b]],light)
    txt(102,b+6,f'{j:g}',gray,16,'end')
box(elev,[lo,hi],ink)
courses(elev)
txt(419,1010,'S   1.63',ink,18,weight=700)
txt(472,1096,'1.10 / 1.04',ink,17)
txt(673,1262,'0',rust,17)
txt(673,1431,'96',blue,17)
txt(125,1384,'48',rust,17,'end')
txt(125,1548,'144',blue,17,'end')
txt(400,1573,'One winding lower   •   ΔY = −1   •   slope changes',ink,20,'middle')
title(1649,'03    Seat top     /     plan at Y = 1.10')
v=project(400,1980,621,x,z)
box(v,[lo,hi],ink)
for i,row in enumerate(pairs):
    start(i)
    for k in ['upper','lower']:
        a=row[k]
        pt=v(a['out']['points'][0])
        dot(pt,color(a) if k=='upper' else blue,4.4)
    end()
txt(400,1701,'+Z',ink,18,'middle',700)
txt(164,2014,'−X',ink,17,'end')
txt(635,2014,'+X',ink,17)
txt(400,2040,'Upper exits, in index order',ink,19,'middle',700)
txt(400,2074,'11   +X      12   +X / +Z      13   +Z',teal,17,'middle')
txt(400,2106,'33–34   +Z      35–38   −Y',teal,17,'middle')
txt(400,2138,'39–41   −X',teal,17,'middle')
txt(400,2174,'All lower exits   −Y',blue,17,'middle',700)
title(2280,'04    Oblique     /     fixed Chair and Monitor')
U=(x-.56*z)/np.linalg.norm(x-.56*z)
V=.35*(.56*x+z)/np.linalg.norm(.56*x+z)+np.sqrt(1-.35**2)*y
ob=project(228,2656,86,U,V)
for key in ['cb:seat','cb:seat-back','cb:monitor','cb:square-axle']:
    box(ob,A(world['stock'][key]['bounds']),gray)
courses(ob)
path(ob([P,W]),rust,2)
for point in [P,W]:dot(ob(point),rust,4)
txt(461,2363,'S   (3, 1.63, −3)',ink,19,weight=700)
txt(461,2402,'G   (3, 0, −3)',ink)
txt(461,2441,'P   (3, 1.10, −3.175)',rust)
txt(461,2480,'W  (3, 2.40, −1)',rust)
txt(461,2545,'P → W in red',rust)
txt(461,2584,'Seat depth  .70',ink)
txt(461,2623,'Thickness  .06',ink)
title(2852,'05    Passaging test     /     +X right, +Z up')
detail=project(388,3350,208,x,z)
for offset,caption,c in [(2,'SEVEN   z = −1',ink),(1.5,'Nearest approach   z = −1.5',rust)]:
    path(detail([G-1.6*x+offset*z,G+1.74*x+offset*z]),c,1.4,'4 4')
    txt(42,3350-offset*208-10,caption,c,17)
path(detail(coil[13:36]),blue,2)
dot(detail(coil[24]),blue,5)
for f in assembly['footings']:
    a=A(f['platform'][:4])
    path(detail(np.vstack([a,a[0]])),teal,2,'','#c3e6db')
    pt=detail(f['contact'])
    txt(pt[0],pt[1]+6,str(f['station']),ink,16,'middle',700)
txt(34,3174,'Closest pad edge   /   36 sits .065330 beyond the coil in Z.',ink,20)
txt(34,3210,'Only plan is shown here. Height and sample identity stay separate.',gray,18)
txt(34,3275,'Bounding boxes only    /    AT REST YELLOW',teal,21,weight=700)
svg.append('</svg>')
plate='\n'.join(svg)
p.with_suffix('.svg').write_text(plate+'\n')

# Offline inspector. Preserve world axes in every selection. No network, storage or TURN.
import string
doc=string.Template("""<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>CR-126 · Paired Seat courses</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#e8edea;color:#152f45;font:16px/1.45 system-ui}
main{display:grid;grid-template-columns:minmax(340px,420px) minmax(0,790px);justify-content:center;align-items:start;gap:22px;padding:18px}
aside{position:sticky;top:12px;background:#fcfaf4;padding:20px;border-radius:12px}
h1{font-size:25px;line-height:1.15;margin:8px 0}small{font-size:13px;font-weight:bold;color:#007363}
nav{display:flex;align-items:center;gap:6px;margin:12px 0}
button,select{min-height:42px;font:inherit;color:inherit;border:1px solid #9caaa9;border-radius:7px;background:white;padding:6px;cursor:pointer}
input{width:100%;accent-color:#007363}button{flex:1}button:disabled{opacity:.4}button:hover:enabled{background:#e3efed}
section{border-top:1px solid #ced8d6;padding:9px 0;font-size:14px}b{font-size:16px}
code{display:block;font:13px/1.6 monospace;font-variant-numeric:tabular-nums;overflow-wrap:anywhere}
svg{display:block;width:100%;height:auto}.pair{cursor:pointer}.pair:hover circle,.chosen circle{stroke:#102737;stroke-width:3}
p{font-size:14px;margin:6px 0}#grid{display:grid;grid-template-columns:repeat(2,1fr);gap:4px;margin:10px 0}
#grid button{font-size:13px}#grid button[aria-pressed=true]{color:white;background:#152f45}
@media(max-width:850px){main{display:block;padding:8px}aside{position:static;padding:14px;margin-bottom:10px}}
@media(max-height:740px){aside{position:static}}</style>
<main><aside><small>XXVI &nbsp; / &nbsp; CR–126 &nbsp; / &nbsp; PRETEND</small><h1>Trace a pair</h1>
<p>Choose a placed index or a point on the plate. Both levels stay in the same view.</p>
<nav><button id="prev" aria-label="Previous pair">−</button><select id="pick" aria-label="Upper and lower indices"></select><button id="next" aria-label="Next pair">+</button><button id="home">0 / 96</button></nav>
<input type="range" id="slider" aria-label="Upper sample" min="0" max="48" value="0">
<div id="grid"></div>
<label><input style="width:auto" type="checkbox" id="back"> Return from Q to S</label>
<div aria-live="polite" id="read"></div>
<p>Coordinates are world X, Y, Z in EX-TENTS. A negative top margin means the ray misses. A tied exit names both faces.</p>
<small>SEAT BOUNDS ONLY &nbsp; / &nbsp; AT REST YELLOW</small></aside>
<article>$plate</article></main>
<script>
const rows=$rows, views=$views, S=$eye, el=id=>document.getElementById(id)
const pick=el('pick'),slider=el('slider'),back=el('back'),fmt=n=>n.toFixed(6)
const point=q=>q.map(n=>n.toFixed(4)).join('  ')
rows.forEach(r=>pick.add(new Option(r.i+' / '+r.lower.index,r.i)))
for(const i of $edges){
 const btn=document.createElement('button')
 btn.textContent=i+' / '+(i+96)+'  '+(rows[i].upper.out.hit?'HIT':'MISS')
 btn.dataset.i=i;btn.onclick=()=>select(i);el('grid').appendChild(btn)
}
function describe(a){
 const cut=back.checked?a.back:a.out, faces=cut.faces.map(f=>f.join(' & ')), text=cut.hit?'HIT':'MISS'
 const interval=cut.hit?faces[0]+' '+fmt(cut.limits[0])+' → '+faces[1]+' '+fmt(cut.limits[1]):'No interval · '+a.out.faces[1].join(' & ')+' limit before top from S'
 return '<section><b style="color:'+(cut.hit?'#007363':'#b54123')+'">Placed '+a.index+'  ·  '+text+'</b><code>Q  '+point(a.Q)+'</code>'+interval+'<code>Top margin '+fmt(a.topMargin)+'</code>'+(cut.hit?'<code>In  '+point(cut.points[0])+'<br>Out '+point(cut.points[1])+'</code>':'')+'</section>'
}
function select(i){
 const r=rows[i];pick.value=slider.value=i
 el('prev').disabled=i===0;el('next').disabled=i===48
 document.querySelectorAll('#grid button').forEach(b=>b.setAttribute('aria-pressed',+b.dataset.i===i))
 el('read').innerHTML='<p><b>'+r.degrees+'° · '+(back.checked?'Q → S':'S → Q')+'</b></p>'+describe(r.upper)+describe(r.lower)
 document.querySelectorAll('.pair').forEach(g=>g.classList.toggle('chosen',+g.dataset.index===i))
 document.querySelectorAll('.overlay').forEach(g=>g.remove())
 const drawing=document.querySelector('svg')
 for(const name of ['plan','elevation','oblique']){
  for(const [idx,c] of [[0,'#152f45'],[1,'#3159bc']]){
   if(name==='plan'&&idx===1)continue
   const [a,b]=views[i][name][idx]
   const line=document.createElementNS(drawing.namespaceURI,'line')
   for(const [key,value] of Object.entries({x1:a[0],y1:a[1],x2:b[0],y2:b[1],stroke:c,'stroke-width':3,'pointer-events':'none',class:'overlay'}))line.setAttribute(key,value)
   drawing.appendChild(line)
  }
 }
}
document.querySelectorAll('.pair').forEach(g=>g.onclick=()=>select(+g.dataset.index))
el('prev').onclick=()=>select(+pick.value-1);el('next').onclick=()=>select(+pick.value+1)
el('home').onclick=()=>{back.checked=false;select(0)}
slider.oninput=()=>select(+slider.value);pick.onchange=back.onchange=()=>select(+pick.value);select(0)
</script></html>""")
views=[{k:[projector([S,r[tag]['Q']]).round(3).tolist() for tag in ('upper','lower')]
        for k,projector in [('plan',plan),('elevation',elev),('oblique',ob)]} for r in pairs]
p.with_suffix('.html').write_text(doc.substitute(plate=plate,edges=edges,views=json.dumps(views),
    rows=json.dumps(pairs,default=lambda a:a.tolist()),eye=json.dumps(S.tolist()))+'\n')
