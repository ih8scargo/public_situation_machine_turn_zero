"""From compiled 6bfeb02a dev checkout with NumPy. No owner data or database events."""
import numpy as np,math,csv,json,subprocess
from pathlib import Path
f=Path(__file__)
def run(*args):return subprocess.check_output(args,text=True).strip()
assert run('git','rev-parse','HEAD')=='6bfeb02a634d11b0359e7766bf880ada8ff31512'
code="""
alias PublicSituationMachineTurnZero.Architecture.{AtRestAgar,AtRestGoldRing,AtRestWobblingSquare,Computatorium,AtRestRoomingSequence}
folds=for t <- [0,0.5,1,0.5,0] do
  for p <- [[0.0375,-0.020,0],[0.075,-0.025+t*(0.025-0.075*7/23),0]] do
    for s <- [-1,0,1], do: AtRestWobblingSquare.fold_image(p,"A",s).local.folded_point
  end
end
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
IO.puts Jason.encode!([AtRestAgar.read("B"),AtRestAgar.read("A"),AtRestGoldRing.scissoring(),folds,Computatorium.registration().inscriptions])
"""
b,a,g,folds,ins=json.loads(run('mix','run','--no-start','--no-compile','-e',code).splitlines()[-1])
v=np.array
norm=np.linalg.norm
def check(x,y):np.testing.assert_allclose(x,y,atol=1e-12,rtol=0)
def rot(axis,deg):
    x,y,z=axis
    K=v([[0,-z,y],[z,0,-x],[-y,x,0]])
    t=np.deg2rad(deg)
    return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
d=b['detent']
check(d['return_a'],d['original_a'][0])
check(d['normal'],[0,1,0])
check(d['ordered_comparison']['inverse'],d['return_a'])
for k in ['original_a','turned_a','original_b','turned_terminal','center']:check(A(d[k]),a['detent'][k])
for k in ['original_a','turned_a']:
    check(norm(v(d[k])-d['center'],axis=1),np.sqrt(18))
check(v(d['turned_a']).mean(0),d['center'])
print('B',d['center'],d['turned_a'][0],d['turned_terminal'],d['ordered_comparison']['wrong_order_residual'])
print('perpendiculars',a['perpendiculars'])
def read(p):return json.loads(Path(p+'.json').read_text())
source=read('docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources')
gauge=source['gauge']
assert gauge['particular']['mountTransform'] is None
x,z,y=v(gauge['fixed']['basis'])
C=v(gauge['fixed']['center'])
assert source['table']['boreRadius']==.32
def radial(i):
    _,s,c=next(r for r in gauge['references'] if r['bearing']==6)['points'][i]
    return c*x+s*z
marks=v([radial(0),radial(6)])
deg=g['samples'][1]['degrees']
check(rot(y,deg)@marks[0],marks[1])
R=rot(x,deg)
T=rot(z,deg)
joint=rot((x+z)/np.sqrt(2),deg*np.sqrt(2))
axes=[]
for name,M in [('hold',np.eye(3)),('X',R),('minus Z',T),('X then minus Z',T@R),('minus Z then X',R@T),('simultaneous',joint)]:
    trial=marks@M.T+C
    check((trial-C)@M,marks)
    axes.append([name,trial.tolist(),(trial[:,1]-3).tolist()])
    print(name,np.round(trial[:,1]-3,9))
print('order delta',norm(marks@((T@R)-(R@T)).T,axis=1))
print('wrong reverse',norm(marks@(T@R).T@(R@T)-marks,axis=1))
L,S,H=v(a['body']['triangle'])
print('skew',H-L,a['trial_hip_axes']['separation'])
check((H-L)@np.cross(x,y),a['trial_hip_axes']['separation'])
for origin,M in [(L,R),(H,rot(y,deg))]:
    new=(v([L,S,H])-origin)@M.T+origin
    print('hip only',np.round(new-[L,S,H],9))
    check((new-origin)@M+origin,[L,S,H])
refs={r['id']:v(r['points']) for r in ins}
p=refs['xt-toward-yt'][1]
q=refs['yt-toward-yt'][0]
print('terminal',q-p,norm(q-p),norm((q-p)[[0,2]]))
P=v([.0375,-.020])
Q=lambda t:v([.075,-.025+t*(.025-.075*7/23)])
F=v([[37.,14.],[0,-27.]])
flat=lambda p:F@p+[406,120]
fold=lambda p:v([[37,14,0],[0,-27,-140]])@p+[304,174]
angle=lambda p:math.degrees(math.atan2(-p[1],p[0]))
limit=flat(Q(.5))[1]
steps=[0,.5,1,.5,0]
rows=[]
last=flat(Q(0))
clipped=last.copy()
rounded=np.round(last,2)
for i,t in enumerate(steps):
    h=Q(t)
    target=flat(h)
    seen=target.copy()
    if target[1]<limit:seen=flat(Q(.5))
    delta=target-last
    clipped+=delta
    if clipped[1]<limit:clipped=flat(Q(.5))
    rounded=np.round(rounded+delta,2)
    last=target
    rem=np.linalg.solve(F,target-seen)
    fp,fh=folds[i]
    check(v(fp[1])[:2]-2,P)
    check(v(fh[1])[:2]-2,h)
    check(norm(v(fp[2])-fh[2]),norm(P-h))
    assert np.linalg.det(v([P,h]))>0
    row=dict(t=t,head=h.tolist(),tail=P.tolist(),bisector=(angle(P)+angle(h))/2,center=angle(h)-angle(P),through=angle(h-P)-angle(P),native=norm(h-P),depth_gap=math.hypot(norm(h-P),.005),flat=norm(F@(h-P)),fold_minus=norm(fold(fp[0])-fold(fh[0])),fold_plus=norm(fold(fp[2])-fold(fh[2])),target=target.tolist(),visible=seen.tolist(),remainder=rem.tolist(),clipped_drift=norm(clipped-target),rounded_drift=norm(rounded-target),edge_delta=.15*(P[1]/P[0]-h[1]/h[0]),eye_tail=(P/.390).tolist(),eye_head=(h/.395).tolist(),joint=None)
    rows.append(row)
    print('aim',*[round(row[k],9) for k in ['t','bisector','center','through','native','flat','fold_plus','fold_minus','clipped_drift','rounded_drift']])
check(rows[2]['bisector'],deg)
check(rows[0]['target'],rows[4]['target'])
print('op',norm(F@P),'edge',limit,rows[2]['remainder'])
with f.with_suffix('.csv').open('w') as out:
    w=csv.DictWriter(out,rows[0].keys(),lineterminator='\n')
    w.writeheader()
    w.writerows(rows)
check(rows[2]['remainder'],[0,.025/2-.075*7/46])
print('clipped reverse',rows[-1]['clipped_drift'])
# Distinct points at increasing depth. Equal planar projection only at the axes' common origin.
for r in rows:
    h=v(r['head'])
    assert h[0]>P[0] and r['depth_gap']>.005
    check(np.linalg.solve(F,v(r['target'])-[406,120]),h)
    check(np.linalg.solve(F,v(r['visible'])-[406,120])+r['remainder'],h)
    assert abs(np.linalg.det(v([r['eye_tail'],r['eye_head']])))>1e-9
    for depth in (12.5/25,13/26):check(depth,.5)
# Edge-on orthographic along +X erases the first axis. Keep the previous signed bearing.
def bearing(M,p,last):
    if abs(np.linalg.det(M))<1e-12:return last
    return angle(np.linalg.solve(M,M@p))
check(bearing(v([[0,0],[0,1]]),Q(1),angle(Q(.5))),angle(Q(.5)))
for M in [F,2*F,v([[37,0],[0,-27]])]:
    print('view',norm(M@(Q(0)-P)),norm(M@(Q(1)-P)))
# Two fixed lines intersecting one rim sample do not define two installed degrees of freedom.
# ±.02 stock slab, .32 bore, 1.5 rim. A small negative drop lies inside the fixed slab.
probe=C+rot(z,1.5)@(x+.02*y)
print('1.5-degree radius ONE',probe)
assert 2.98<probe[1]<3.02 and .32<norm((probe-C)[[0,2]])<1.5
print('hip vertical drops',.08+(rot(x,deg)@(H-L)-(H-L))[1])
ink,teal,orange,pink,gray='#173651','#00736c','#b9470c','#ae2359','#688297'
def plate():
    svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1100 684" style="font:16px sans-serif;fill:#173651"><rect width="1100" height="684" fill="#fff"/>']
    def label(x,y,s,c=ink,size=16):
        svg.append(f'<text x="{x}" y="{y}" fill="{c}" font-size="{size}">{s}</text>')
    def dot(p,c,r=4):
        svg.append(f'<circle cx="{p[0]}" cy="{p[1]}" r="{r}" fill="{c}"/>')
    def line(p,q,c=gray,w=1.6):
        svg.append(f'<path d="M{p[0]} {p[1]} L{q[0]} {q[1]}" stroke="{c}" stroke-width="{w}"/>')
    label(20,28,'31   /   PRE-REFERENCING     •     Garden Notes    /    AT REST     •     6bfeb02a',teal,18)
    label(20,64,'Does the advancing HEAD meet the held TAIL?',ink,26)
    label(20,93,'Detached test     •     O is the local origin. P stays at .390, Q at .395. No registered File angle or common pin.')
    for col,r in enumerate(rows[:3]):
        k=201+300*col
        h=v(r['head'])
        svg.append(f'<rect x="{k-22}" y="112" width="288" height="467" fill="#eff5f7"/>')
        label(k,140,['+   /   Entry','I   /   Half step','X ?   /   Limit'][col],ink,21)
        label(k,166,'Bisector %.6f°'%r['bisector'],teal)
        for j,(p1,p2) in enumerate([(P,h),(P/.390,h/.395),(P,h)]):
            o=v([k+11,207+102*j])
            def end(p):
                if j==0:return o+v([p[0],-p[1]])*2720
                if j==1:return o+v([p[0],-p[1]])*1060
                return o+v([p[0],-p[1]])*v([2720,0])+[0,(-p[1]-.02)*7800]
            if j==2:
                p=end(p1);q2=end(p2)
                q2[1]=o[1]+39
                line(o,p,teal,3)
                line(o+[0,39],q2,orange,3)
                line(o,o+[0,39],pink)
                label(k+13,o[1]+25,'Δ .005',pink)
                label(k,480,'Plan gap %.9f'%r['native'])
            else:
                p=end(p1);q2=end(p2)
                line(o,p,teal,3);line(o,q2,orange,3)
                dot(o,ink)
            dot(p,teal);dot(q2,orange)
            label(p[0]-10,p[1]+19,'P',teal)
            label(q2[0]+6,q2[1],'Q',orange)
        label(k,505,'Flat %.6f px'%r['flat'])
        label(k,530,'Fold + %.6f px'%r['fold_plus'])
        label(k,556,'Return %.6f°'%(r['center']*-1),teal)
    for j,(name,units) in enumerate([('PLAN','Along →   −Across ↓'),('EYE TRIAL','unit focal length'),('DEPTH','vertical ×2.87'),('B RETURN','reverse bearing')]):
        label(20,220+100*j,name,ink)
        label(20,243+100*j,units,gray,14)
    label(20,610,'No interior X. The rays share projected O only. Their two origins stay .005 apart in this trial.',pink,18)
    label(20,639,'B-first   /   carried LL (3, 5.02, .4) → (4.376412, 5.02, 1.319689) → same LL. Wrong inverse misses .390181.')
    label(20,665,'TABLE   /   X then −Z versus −Z then X moves the second mark by .226967. Reverse the actual order to return.')
    return ''.join(svg)+'</svg>'
svg=plate()
f.with_suffix('.svg').write_text(svg)
html="""<!doctype html><meta charset=utf-8><title>Station 31 • PRE-REFERENCING</title><style>
body{max-width:1100px;margin:auto;font:16px/1.5 system-ui;color:#173651}svg{width:100%}button{font:inherit;padding:6px 13px;border:1px solid #00736c;color:#005e59;background:white;cursor:pointer}button:hover,button:focus{background:#d3ecea}output{display:block;padding:12px;background:#e9f5f1}table{border-collapse:collapse;width:100%}th,td{border-bottom:1px solid #c3dada;text-align:left;padding:6px}h2{color:#00736c}
@page{size:A4 landscape;margin:11mm}@media print{body{font:14px/1.25 system-ui}td,th{padding:4px}section{break-before:page}button{display:none}svg{max-height:182mm}}
</style>"""+svg+"""<section><h2>Follow the intended point through the limit</h2>
<p>PRETEND only • each button selects one recorded reference. The trial boundary is y ≥ 120.645652 on the Q track. Keep the intended address on the return stroke.</p>
<button onclick="aim(0)">Entry</button> <button onclick="aim(1)">½ out</button> <button onclick="aim(2)">Limit</button> <button onclick="aim(3)">½ back</button> <button onclick="aim(4)">Withhold / BACK</button>
<output aria-live="polite"></output><table><tr><th>t</th><th>Q Across</th><th>About O</th><th>Through P</th><th>3D tip gap</th><th>Clipped drift px</th><th>Rounded drift px</th></tr>"""
for r in rows:
    html+=f"""<tr><td>{r['t']}</td><td>{r['head'][1]:.9f}</td><td>{r['center']:+.6f}°</td><td>{r['through']:+.6f}°</td><td>{r['depth_gap']:.9f}</td><td>{r['clipped_drift']:.9f}</td><td>{r['rounded_drift']:.9f}</td></tr>"""
html+='''</table><h2>Gauge trial • heights relative to center</h2><table><tr><th>Order</th><th>Mark 0</th><th>Mark 6</th><th>Inverse</th></tr>'''
for name,positions,heights in axes:
    html+=f'<tr><td>{name}</td><td>{heights[0]:+.9f}</td><td>{heights[1]:+.9f}</td><td>within 10⁻¹²</td></tr>'
html+='''</table><p>Table center lies in the .32 bore. Both pivot axes are hypothetical. The mounted degree of freedom remains unknown. No material operation, sound or transfer.</p></section><script>const data='''+json.dumps(rows)+'''
function aim(i){const r=data[i],fmt=x=>x.map(v=>v.toFixed(9)).join(", ")
document.querySelector("output").textContent="Step "+(i+1)+" of 5   •   intended px ("+fmt(r.target)+")   •   visible px ("+fmt(r.visible)+")   •   local remainder ("+fmt(r.remainder)+")   •   "+(i===2?"EDGE ONLY. Return toward ½.":i===4?"Original recovered.":"Reference retained.")}
aim(0)</script>'''
f.with_suffix('.html').write_text(html)
# Optional equality check against signed traces emitted by --depth and --depth --square.
import sys
bank={r['id']:json.loads(r['trace']) for r in csv.DictReader(f.with_name('cr293-xxv-joins.csv').open()) if r['group']=='depth'}
for path in sys.argv[1:]:
    live=[json.loads(l[6:]) for l in Path(path).read_text().splitlines() if l.startswith("DEPTH ")]
    assert live and len(live)%64==0
    for i in range(0,len(live),64):
        batch=live[i:i+64]
        assert set(r['id'] for r in batch)==set(bank)
        for j,row in enumerate(batch):assert row==bank[row['id']][j%8]
        print('64 identical signed depth records')
