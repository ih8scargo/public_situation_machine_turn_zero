"""Run from compiled 81cf3271 checkout with MIX_ENV=test, numpy. No owner data."""
from pathlib import Path
import subprocess,os,json,csv,math
import numpy as np
f=Path(__file__)
assert os.environ["MIX_ENV"]=="test" and subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()=="81cf3271c66c95041a1684bcfe4227c0a6ceaaf2"
code="""
alias PublicSituationMachineTurnZero.Architecture.{AtRestQuadrangling,AtRestReadiness,HelicalNext,Computatorium,TraversalingPurchase,AtRestWobblingSquare,AtRestStanchion,AtRestRoomingSequence,CardThreshold}
r=HelicalNext.reference()
j=AtRestRoomingSequence.source_joins()
true=Enum.all?(j.rows,&is_nil(&1.raw_value))
doors=for i <- 1..8,do: CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i)).degrees
IO.puts Jason.encode!([AtRestQuadrangling.comparison("A"),AtRestReadiness.framing("A"),Enum.take(r.stations,2),Computatorium.registration().inscriptions,TraversalingPurchase.medium()["sacral"],AtRestWobblingSquare.particularizing_detent("A"),AtRestStanchion.reference_line("A"),doors])
"""
q,frame,arc,ins,S,w,horse,angles=json.loads(subprocess.check_output(["mix","run","--no-start","--no-compile","-e",code],text=True).splitlines()[-1])
v=np.array
norm=np.linalg.norm
def check(a,b):np.testing.assert_allclose(a,b,rtol=0,atol=1e-12)
def R(deg):
    c,s=np.cos(np.deg2rad(deg)),np.sin(np.deg2rad(deg))
    return v([[c,0,s],[0,1,0],[-s,0,c]])
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def inv(p):return (p-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
C=v([3.,3.6,-3])
def yaw(p,t):return C+(v(p)-C)@R(t).T
m={x['id']:v(x['points']) for x in ins}
G,T=v(horse)
P=m['xt-toward-yt'][1]
Y=m['yt-toward-yt'][0]
D=v(q['flat'])
L,E,U,K=D
check((L+U)/2,q['center'])
check((E+K)/2,q['center'])
stations=v([p['point'] for p in frame['points']])
check(stations,[yaw(stations[0],11.25*i) for i in range(5)])
check(norm(stations-C,axis=1),1.3)
check(stations[:,1],3.6)
check(v(w['local_inverse'])[::-1],w['local'])
body={r['id']:v(json.loads(r['current_A'])) for r in csv.DictReader(f.with_name('cr292-xxv-body.csv').open()) if r['current_A'].startswith('[')}
X,Z=body['Lhip'],body['Rhip']
tri=v([X,S,Z])
cross=np.cross(v(S)-X,Z-X)
print('triangle',cross/norm(cross),norm(cross)/2,norm(X-Z))
print('fixed hips',norm(yaw(tri,11.25)-tri,axis=1))
for side in 'LR':
    foot=v([body[side+'ankle'],body[side+'toe']])
    print('foot',side,foot,foot[:,1].min()-.037)
print('P to Y',Y-P,norm(Y-P),'wrong',norm(yaw(L,11.25)-L),yaw(L,11.25))
print('coil',v(arc[1]['point'])-yaw(arc[0]['point'],45))
print('wobble',w['fold_degrees'],w['local_folded'][0])
file_id='garden/garden-notes'
revision='sha256:08a3396a1ba0c65ee17471b4abab4b8bc11e75e2be19b4057a8a7b3a63887bf2'
def mark(key,n):
    if key!=(file_id,revision) or n not in (0,1):return None
    return stations[n]
def recover(p):
    return next(((file_id,revision,n+24) for n in (0,1) if norm(stations[n]-p)<1e-12),None)
assert mark(('foreign',revision),1) is None and recover(stations[2]) is None
rows=[]
for n in [0,1,0]:
    p=mark((file_id,revision),n)
    assert recover(p)==(file_id,revision,n+24)
    for label,points in [('Pointer',[p]),('A',[L,U]),('B',[K,E]),('unit',m['xt-to-xt']),('outlet',[P,Y]),('hips',tri)]:
        native=v(points)
        t=11.25*n if label!='Pointer' else 0
        moved=yaw(native,t)
        back=yaw(inv(B(moved)),-t)
        check(back,native)
        rows.append([label,24+n,11.25*n,native.tolist(),moved.tolist(),B(moved).tolist(),back.tolist(),None])
for i,a in enumerate(angles):
    y=yaw(Y,a)
    check(yaw(y,-a),Y)
    rows.append(['/0'+str(i+1)+' survey',None,a,Y.tolist(),y.tolist(),B(y).tolist(),yaw(y,-a).tolist(),None])
with f.with_suffix('.csv').open('w') as o:
    writer=csv.writer(o,lineterminator='\n')
    writer.writerow(['comparison','station','degrees','source','A','B','inverse','mounted'])
    writer.writerows(rows)
def read(path):return json.loads(Path(path+'.json').read_text())
world=read('docs/architecture/inspectioning/machine-atlas/source-world')
cob=read('priv/grounding/eighteenth/civic-registration')['registration']['cob']['point']
check(read('priv/at_rest/ribbon_comparison')['two']['centerOfFront'],Y)
print('cob',cob)
navy,teal,gold,gray,red='#163451','#00796f','#c75416','#8498ab','#ac2650'
def plate(n):
    a=11.25*n
    s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1080 588" style="font:15px sans-serif;fill:#163451"><rect width="1080" height="588" fill="white"/>']
    for i,(name,u,b,scale) in enumerate([('PLAN   X →   −Z ↑',[1,0,0],[0,0,-1],35),('ELEVATION   X →   Y ↑',[1,0,0],[0,1,0],27),('LONGITUDINAL   Z →   Y ↑',[0,0,1],[0,1,0],27),('OBLIQUE   /   +Y up',[.8,0,-.6],[-.24,.9165,-.32],23)]):
        x=540*(i%2);y=294*(i//2)
        s.append(f'<rect x="{x+3}" y="{y+3}" width="534" height="288" fill="#f4f8fa"/><text x="{x+17}" y="{y+26}" font-weight="bold">{name}</text>')
        def xy(p):
            d=v(p)-(G if i==0 else C+[0,.45,0])
            return x+270+scale*(u@d),y+159-scale*(b@d)
        def line(ps,c=navy,w=2,dash=''):
            pts=' '.join('%.2f,%.2f'%xy(p) for p in ps)
            s.append(f'<polyline points="{pts}" fill="none" stroke="{c}" stroke-width="{w}" stroke-dasharray="{dash or "none"}"/>')
        def dot(p,k,c,dx=7,dy=-6):
            h,j=xy(p)
            s.append(f'<circle cx="{h}" cy="{j}" r="4" fill="{c}"/><text x="{h+dx}" y="{j+dy}" fill="{c}" stroke="white" stroke-width="3" paint-order="stroke">{k}</text>')
        def ring(x1,x2,z1,z2,h,c,style=''):
            line([[x1,h,z1],[x2,h,z1],[x2,h,z2],[x1,h,z2],[x1,h,z1]],c,1.5,style)
        for h in (0,6):ring(1.5,7.5,-5.5,.5,h,gray)
        for xx in (1.5,7.5):
            for zz in (-5.5,.5):line([[xx,0,zz],[xx,6,zz]],gray,1)
        if i==0:
            for r in [2,2.5,3]:ring(3-r,3+r,-3-r,-3+r,0,teal,'5 4')
        for k in ('seat','monitor','glass'):
            (l,h,z),(r,t,j)=world['stock']['cb:'+k]['bounds']
            for zz in [z,j]:line([[l,h,zz],[r,h,zz],[r,t,zz],[l,t,zz],[l,h,zz]],teal,1.6)
        for side in 'LR':
            for group in [('hip','knee','ankle','toe'),('shoulder','elbow','wrist','fingers')]:
                line([body[side+part] for part in group],navy,2.4)
            line([body[side+'hip'],body[side+'shoulder'],body['head']],navy,2)
        line([X,S,Z,X],red,3)
        line([G,P],gray,1,'3 4')
        line(horse,navy,4)
        line([P,Y],red,1.5,'3 6')
        line(m['yt-toward-yt'],teal)
        line(stations,navy,2)
        line([L,U],navy)
        line([K,E],gray,1,'4 3')
        line(yaw([L,U],a),gold,2,'6 3')
        line(yaw(m['yt-toward-yt'],a),gold,2,'5 3')
        dot(P,'P',red,10,16)
        dot(Y,'Ribbon',teal,12,15)
        dot(cob,'COB',navy,9,17)
        dot(stations[n],'File '+str(24+n),gold,-66,-8)
        if i==0:
            dot(L,'LL',navy,-29,0)
            dot(yaw(L,a),'LL′',gold,6,17)
        if i==2:dot(S,'Sacral',red,-65,5)
    return ''.join(s)+'</svg>'
f.with_suffix('.svg').write_text(plate(1))
html="""<!doctype html><meta charset=utf-8><title>Station 31 • Agar</title><style>
body{max-width:1080px;margin:1em auto;color:#163451;font:16px/1.4 system-ui}button{font:inherit;padding:.35em .9em}header{color:#00796f;letter-spacing:2px}h2{margin:6px 0}b{color:#b04415}svg{width:100%}p{margin:6px 0}
@page{size:A4 landscape;margin:9mm}@media print{button{display:none}svg{max-height:136mm}body{margin:0;font-size:14px}}
</style><header>31   /   AT REST   •   GARDEN NOTES   /   PRETEND   •   81cf3271</header>
<h2>Where does YT issue?</h2>
<button onclick="step(0)">Before • 24</button> <button onclick="step(1)">Next comparison • 25</button> <button onclick="step(0)">BACK • 24</button>
<output aria-live="polite"></output>"""
for n in range(2):html+=f'<div hidden>{plate(n)}</div>'
html+='''<p>Navy retains the origin. <b>Orange shows a reversible comparison.</b> Gray outlines the fixed SIX. Dashed squares show centered FOUR, FIVE and SIX. The red gap from P to Ribbon spans 6.934183441. No supported apex or mount.</p>
<p>Garden Notes → revision 08a3396a → preview. The File marker uses a proposed lookup on framing 24 and 25. Gallery Next changes Regard only. No File angle or XT actuation is installed.</p>
<script>function step(n){document.querySelectorAll('div').forEach((e,i)=>e.hidden=n!==i);document.querySelector('output').textContent=n?'  +11.25° • lower left (1.428610, 2.4, −.648249)':'  0° • lower left (1, 2.4, −1)' }step(0)</script>'''
f.with_suffix('.html').write_text(html)
for side in 'LR':
    h=body[side+'hip']
    center=body[side+'seat']
    edge=.06-abs((yaw(h,11.25)-center)[[0,2]])
    print('patch',side,center,edge)
print('turned Y',yaw(Y,11.25),'wrong order',norm(yaw(Y,11.25)-Y))
print('depth receipt',len(rows))
rot=v([[1,0,0],[0,0,-1],[0,1,0]])
monitor=v([3.,2.4,-1.01])
for p in [T,G,S,L,U]:
    one=monitor+rot@(p-T)
    two=stations[0]+rot@(one-G)
    check(T+rot.T@(G+rot.T@(two-stations[0])-monitor),p)
    if p is T:print('Seat after both controls',two)
