"""Compiled dev checkout 7a75a51b, NumPy. Read only, no saved profile."""
import json,csv,subprocess,math
import numpy as np
from pathlib import Path
f=Path(__file__)
def run(*a):return subprocess.check_output(a,text=True).strip()
assert run('git','rev-parse','HEAD')=='7a75a51ba978f007bf4d8af00d4d7f5c4b7d02b3'
code="""
alias PublicSituationMachineTurnZero.Architecture.{AtRestAgar,AtRestRoomingSequence,EmbodiedRegarding,Computatorium,CardThreshold,TraversalingPurchase}
rooms=for i <- 1..8 do
 r=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
 [r.door,r.regarding.eye,r.regarding.toward,r.bearing,r.own_aperture.table_camera["A"].aimed.render.origin,r.own_aperture.table_camera["A"].aimed.render.target,r.degrees,r.own_aperture.charts["A"].four]
end
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
wall=PublicSituationMachineTurnZero.Architecture.AtRestBendingableOne.fold("A",0).numbered_wall
IO.puts Jason.encode!([AtRestAgar.read("A"),AtRestAgar.read("B"),EmbodiedRegarding.read(0,"monitorPlane",nil,"A")["eyeBar"],rooms,Computatorium.registration().inscriptions,TraversalingPurchase.medium()["sacral"],TraversalingPurchase.medium()["soundCup"],wall])
"""
a,b,bar,rooms,ins,sacral,cup,wall=json.loads(run('mix','run','--no-start','--no-compile','-e',code).splitlines()[-1])
v=np.array
norm=np.linalg.norm
def unit(z):return z/norm(z)
def angle(x,y):return math.degrees(math.acos(np.clip(unit(x)@unit(y),-1,1)))
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
def check(x,y):np.testing.assert_allclose(x,y,atol=1e-11,rtol=0)
def read(p):return json.loads(Path(p+'.json').read_text())
world=read('docs/architecture/inspectioning/machine-atlas/source-world')
stock={k[3:]:v(d['bounds']) for k,d in world['stock'].items()}
data=[]
def save(name,p,**d):
    p=v(p)
    check(A(B(p)),p)
    data.append(dict(name=name,points=p,B=B(p),back=A(B(p))[::-1],**d))
def sections(o,t):
    hits=[]
    for key,(lo,hi) in stock.items():
        l,r=0.,1.
        for x,u,m,M in zip(o,t-o,lo,hi):
            if abs(u)<1e-12:
                if not m<=x<=M:r=-1
            else:
                i,j=sorted([(m-x)/u,(M-x)/u])
                l,r=max(l,i),min(r,j)
        if l<=r+1e-12:hits.append((l*norm(t-o),key,r*norm(t-o)))
    return sorted(hits)
G,T=v(a['horse'])
X,S,Y=v(a['body']['triangle'])
check(S,sacral)
check(B([X,S,Y]),b['body']['triangle'])
E=v(bar['origin'])
M=v(a['monitor']).mean(0)
N=v([0.,0.,-1.])
check(M,[3,2.4,-1])
patch=next(r for r in read('priv/grounding/twentieth/lawful-relationings')['squares'] if r['id']=='constitutional:HERE')
base=v(patch['boundary'][0])
u,w,n=[v(patch[k]) for k in ('u','v','normal')]
vertex=v(wall['direct_crossing']['point'])
check(vertex,base+u+3*w)
V=vertex
C=v(rooms[0][4])
beta=math.degrees(math.atan2(1,2))
alpha=40.
def az(d):return math.degrees(math.atan2(d[0],d[2]))
def el(d):return math.degrees(math.atan2(d[1],norm(d[[0,2]])))
def ray(h,p=0):
    h,p=np.deg2rad([h,p])
    return v([np.sin(h)*np.cos(p),np.sin(p),np.cos(h)*np.cos(p)])
def signed(angle):return (angle+180)%360-180
def nearest(o,t,c):
    d=t-o
    return o+np.clip((c-o)@d/(d@d),0,1)*d
def trace(label,o,t):
    d=unit(t-o);reach=norm(t-o)
    k=(base-o)@n/(d@n) if abs(d@n)>1e-11 else None
    h=o+d*k if k!=None else None
    uv=[(h-base)@u,(h-base)@w] if k!=None else None
    near=nearest(o,t,V)
    hit=sections(o,t)
    check(o+d*reach,t)
    check(t-d*reach,o)
    check(B(A(B([o,t]))),B([o,t]))
    save(label,[o,t],bearing=az(d),pitch=el(d),direction=d,length=reach,wallDepth=k,wallUV=uv,miss=near-V,gap=norm(near-V),stock=hit,receiver=None)
    print(label,'h,p',round(az(d),8),round(el(d),8),'length',round(reach,8),'wall',round(k,7) if k!=None else None,np.round(uv,6) if uv else None,'miss',round(norm(near-V),8),[(x[1],round(x[0],7)) for x in hit])
    return data[-1]
sights=list(r for r in csv.DictReader(f.with_name('cr293-xxv-glass.csv').open()) if r['name'].startswith('ROOMING/'))
assert len(sights)==16
for j,(_,e,t,_,c,q,_,aperture) in enumerate(rooms):
    print("aperture",j+1,norm(v(aperture[0])-aperture[1]),norm(v(aperture[0])-aperture[3]))
    for i,path in enumerate(([e,t],[c,q])):
        r=sights[j*2+i]
        check(json.loads(r['points']),path)
        check(norm(nearest(*v(path),V)-V),float(r['gap']))
assert az(v(rooms[1][3]))<beta<alpha<az(v(rooms[0][3]))
head=ray(beta)
for title,o in [('Eye',E),('Table',C)]:
    direct=trace(title+' target',o,V)
    print('delta beta',signed(az(V-o)-beta))
    for h,label in [(beta,'beta'),(az(V-o),'plan only')]:
        trace(title+' '+label,o,o+ray(h)*norm(V-o))
    trace(title+' inverse',V,o)
for h in [alpha,beta,55]:
    t=E+ray(h)*3
    trace('range 3 '+str(h),E,t)
    for z in [-1.034,-1.025,-1.01]:
        p=E+ray(h)*(z-E[2])/ray(h)[2]
        save('plane '+str(z)+' at '+str(h),[E,p])
trace('beta to /01 Door plane',E,v([5.254423581253059,1.63,1.5088471625061173]))
check(E+head*(1.99/head[2]),[3.995,1.63,-1.01])
plane_hit=E+unit(V-E)*1.99/unit(V-E)[2]
print('monitor beyond V',plane_hit,norm(plane_hit-V))
post=G+[0,6,0]
cross=G+[0,((base-G)@n)/n[1],0]
for name,p in [('Sacral',S),('Horse',cross),('Seat',T),('Ground',G),('Post',post)]:
    trace('corner to '+name,V,p)
d=unit(S-V)
h=V+d*((1-V[1])/d[1])
print('via S at seat',h,h-T)
trace('V via S extended',V,h)
print('post nearest along VS',norm(nearest(V,S,G+[0,1.1,0])-(G+[0,1.1,0])))
trace('Sacral to Seat',S,T)
trace('Seat to G',T,G)
trace('Post',G,post)
for i,(x,z) in enumerate([(1,-1),(5,-1),(5,-5),(1,-5)]):
    p=v([x,0,z])
    save('rise '+str(i+1),[p,p+[0,1.75,0]],direction=[0,1,0])
    check(p+[0,1.75,0]-[0,1.75,0],p)
for h in [alpha,beta,55]:
    for j,y in enumerate([0,1,1.75,6]):
        p=G+[0,y,0]
        save('parallel comparison '+str(h)+' at '+str(y),[p,p+ray(h)],direction=ray(h))
trace('V beyond Eye',V,E+.8*unit(E-V))
plan=lambda p:v(p)[[0,2]]
r=plan(S-V)
k=np.clip((plan(G-V)@r)/(r@r),0,1)
foot=V+k*(S-V)
print('closest Post',foot,norm(plan(foot-G)))
save('shortest from VS to Post',[foot,[3,foot[1],-3]],gap=norm(plan(foot-G)))
for j in range(4):
    origin=v([[1,0,-1],[5,0,-1],[5,0,-5],[1,0,-5]][j])
    pts=v([origin,origin+[0,1.75,0],origin+[0,1.75,0]+head])
    check(pts[-1]-head-[0,1.75,0],origin)
    save('parallel beta at rise '+str(j+1),pts)
letters=read('priv/grounding/eighteenth/civic-registration')['registration']['inscription']['letters']
samples=letters[0]['samples']
assert len(samples)==9 and letters[0]['letter']=='T' and letters[12]['letter']=='U'
tangents=v([p['tangent'] for p in samples])
toes=v([p['point'] for p in samples])
extent=np.rad2deg(np.arctan2(tangents[:,2],tangents[:,0]))
print('T samples',extent,'U',letters[12]['samples'][4]['point'])
check(letters[12]['samples'][4]['purchase'],12.5)
# Explicit rehearsal isometry, anchored to local zero; no world translation supplied.
basis=v([head,[0,1,0],np.cross(head,[0,1,0])])
check(basis@basis.T,np.eye(3))
check(toes@basis@basis.T,toes)
for i,(p,t) in enumerate(zip(toes,tangents)):
    print('T',i,az(t@basis))
    data.append(dict(name="local T comparison "+str(i),points=[p,p+t],direction=t,bearing=az(t@basis),localAngle=extent[i],back=[p+t,p]))
for label,points in [('Glass outward return',[E,E+head*(1.99/head[2])]),('reverse legs',[V,S,T,G])]:
    check(B(A(B(points))),B(points))
    save(label,points)
with f.with_suffix('.csv').open('w') as out:
    wr=csv.DictWriter(out,dict.fromkeys(k for row in data for k in row),lineterminator='\n')
    wr.writeheader()
    for row in data:wr.writerow({k:json.dumps(z,default=lambda x:x.tolist()) if k!='name' else z for k,z in row.items()})
for r in sights:r['points']=v(json.loads(r['points']))
ink,teal,red,blue,gray='#153148','#00766d','#be4423','#405bb2','#718597'
def plate(split,stage):
    s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 752" style="font:16px sans-serif;fill:#153148"><rect width="1140" height="752" fill="white"/>']
    def label(pt,word,color=ink,size=16):
        x,y=pt
        s.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}" stroke="white" stroke-width="3" paint-order="stroke">{word}</text>')
    def dot(pt,color,r=4):
        x,y=pt
        s.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')
    def line(path,c=gray,width=1,dash='none'):
        pts=' '.join('%.3f,%.3f'%tuple(pt) for pt in path)
        s.append(f'<polyline points="{pts}" stroke="{c}" stroke-width="{width}" stroke-dasharray="{dash}" fill="none"/>')
    def rect(x,y,w,h,c):
        s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}"/>')
    def title(word):label((20,31),'31    /    CR-293     •     7a75a51b     /     '+word,teal,19)
    if split is not None:
        title('SIGNED PLAN     •     A  +X right, −Z up     /     B  +X′ right, −Y′ up')
        label((20,65),'β = 26.565051°   •   detached HEAD',ink,26)
        plan=lambda p:v([315+56*(p[0]-3),370+56*(p[2]+3)])
        def grid(i,j):return plan(base+i*u+j*w)
        for i in range(5):
            line([grid(i,0),grid(i,4)])
            line([grid(0,i),grid(4,i)])
        for i in range(4):
            for j in range(4):
                m=wall['labels'][f'square/{i}/{j}']['upper_left']
                label(grid(i+.36,j+.56),m,gray,14)
        for r in sights[::-1]:
            o,t=map(plan,r['points'])
            color=teal if 'Eye' in r['name'] else blue
            e=unit(t-o);side=v([-e[1],e[0]])
            if split:
                for off in (-2,2):
                    for l,h in [(o,o+.53*(t-o)-6*e),(o+.53*(t-o)+6*e,t)]:
                        line([l+off*side,h+off*side],color,1.2)
            else:line([o,t],color,1.8)
            dot(t,color,3)
            label(t+e*14-[8,-4],r['name'][8:10],color,13)
        for pt,txt,col in [(G,'Horse / Eye',teal),(rooms[0][4],'Table',blue),(vertex,'1,3',red)]:
            dot(plan(pt),col)
            label(plan(pt)+[6,-6],txt,col)
        label((20,668),'4 display units apart • 12-unit mid-ray break' if split else 'Exact centerlines • zero gap',ink,18)
        label((20,696),'Each pair copies one ray. The break has no physical width.')
        label((20,722),'16 labels count from upper left. Addresses use column and row.')
        label((635,76),'Filed corner   /   u right, v up',ink,20)
        for i in range(3):
            line([(654+i*89,107),(654+i*89,285)])
            line([(654,107+i*89),(832,107+i*89)])
        for i,j,k in [(0,0,1),(1,0,2),(0,1,5),(1,1,6)]:label((690+i*89,158+j*89),k)
        dot((743,196),red,6)
        label((844,146),'vertex/1/3',red,18)
        label((844,174),'A (2, 2.26304, −1.22914)')
        label((844,210),'5 → 6 → 2   •   prepared')
        label((844,240),'No signed hole or hinge.')
        label((630,329),'Eye to vertex   /   depth versus height',ink,20)
        def side(distance,height):return v([650+161*distance,569-162*(height-1.4)])
        r=norm(planar(V-E))
        eye=side(0,E[1]);corner=side(r,V[1])
        line([eye,side(r,E[1])],gray,2,'5 5')
        line([eye,corner],teal,3)
        line([corner,side(r,E[1])],red,1.5)
        line([corner,side(norm(planar(plane_hit-E)),plane_hit[1])],blue,2,'5 3')
        dot(corner,red);dot(eye,ink)
        label(eye+[-6,24],'Eye')
        label(corner+[-72,-15],'V')
        label(corner+[7,55],'.633044',red)
        label((689,413),'+17.290131°',teal)
        label((633,598),'Monitor begins .263574 beyond V along this ray.')
        label((633,633),'Table requires −79.091939° heading and −42.532002° pitch.')
        label((633,664),'Gray • α 40°   /   Orange • β   /   Red • corner test')
        label((633,695),'Magenta • sample tangent in a trial frame only.', '#a31979')
        label((633,725),'No Wheel registration, supported aperture or physical pin.')
        line([plan(E),plan(V)],red,2,'5 3')
        for h,col in [(alpha,gray),(beta,'#d1660d')]:
            end=plan(E+ray(h)*3)
            line([plan(E),end],col,3)
            dot(end,col)
            label(end+[3,19],'α' if h==alpha else 'β',col)
        if stage>=0:
            pt=plan(E+ray(az(tangents[stage]@basis))*3)
            line([plan(E),pt],'#a31979',2,'4 3')
            dot(pt,'#a31979')
        label((30,109),'Original rays remain at the same coordinates.',gray)
        label((30,135),'B • carry the vectors by (+X′, −Z′, +Y′).',gray)
    return ''.join(s)+'</svg>'
def planar(d):return d[[0,2]]
f.with_suffix('.svg').write_text(plate(True,8))
page="""<!doctype html><meta charset=utf-8><title>31 • FIRST PINNING</title>
<style>body{max-width:1120px;margin:1em auto;font:16px/1.4 system-ui;color:#153148}button{font:inherit;border:1px solid #407786;padding:6px 12px;color:#153148;background:white;margin:2px}button:enabled:hover{background:#ddf4f1}button:disabled{opacity:.4}output{display:block;padding:10px;background:#e9f5f1;margin:6px 0}h2{color:#00766d}svg{width:100%}td,th{padding:6px;border-bottom:1px solid #c3dada;text-align:left}table{width:100%;border-collapse:collapse}
@page{size:A4 landscape;margin:10mm}@media print{section{break-before:page}button{display:none}svg{max-height:163mm}body{font-size:15px;margin:0}}</style>
<nav><button onclick="toggle()">Split / zero gap</button><button onclick="step('pause')">Pause α</button><button onclick="step('resume')">Resume to β</button><button onclick="step('issue')">Begin Issuing</button><button onclick="step('partial')">Partial</button><button onclick="step('complete')">Complete T</button><button onclick="step('reverse')">Reverse</button><button onclick="step('back')">Withhold / BACK</button></nav>
<output aria-live="polite"></output><main></main>
<section><h2>31   /   Reverse from vertex/1/3</h2>
<p>Garden Notes • revision 08a3396a • detached comparison on 7a75a51b. +Z zero, +X positive. The File has no registered angle. The original FIRST TOUCH was unmeasured on the eligible fixture.</p>
<table><tr><th>Directed segment</th><th>Heading</th><th>Pitch</th><th>Length</th><th>First stock contact</th></tr>"""
for row in data:
    if row['name'] not in ['Eye target','Table target','corner to Sacral','corner to Seat','corner to Ground','V beyond Eye','Sacral to Seat','Seat to G','beta to /01 Door plane']:continue
    hits=row['stock']
    hit=('%s at %.6f'%(hits[0][1],hits[0][0])) if hits else 'None in segment'
    h='vertical' if abs(row['pitch'])==90 else f"{row['bearing']:+.6f}°"
    page+=f"""<tr><td>{row['name']}</td><td>{h}</td><td>{row['pitch']:+.6f}°</td><td>{row['length']:.6f}</td><td>{hit}</td></tr>"""
page+='''</table><h2>Rehearsal boundary</h2>
<p>The Eye line touches V before Monitor. Reversing to Eye misses Sacral. Continuing beyond Eye meets Seat-back. A separate leg from V to Sacral ends on Pan and misses the Post axis by .079990 at closest approach. Turning toward Seat would enter Pan immediately.</p>
<p>At β the horizontal Eye ray cuts square/2/1 before reaching opaque Monitor stock. The mounted opening is unknown. The plan draws bearings from the Eye projection. The Ribbon's position on that plan is unknown.</p>
<p>Original T • sampled tangents turn +10° in local XZ. A trial rotation sends local +X to β and keeps +Y up, so the displayed heading decreases 10°. No actual Toe or U13 transfer is implied. Restore reads the original samples.</p></section>'''
plates=[[plate(s,i) for i in [-1,0,4,8]] for s in [True,False]]
page+='<script>const plates='+json.dumps(plates)+''';
const beta=Math.atan2(1,2)*180/Math.PI
const record=Object.freeze({file:'garden-notes',rev:'08a3396a1ba0c65ee17471b4abab4b8bc11e75e2be19b4057a8a7b3a63887bf2',holding:'synthetic FT',occasion:1,bearing:beta})
let split=0, stage=0, paused=false, pin=null, audit=null
function draw(msg){
 document.querySelector('main').innerHTML=plates[split][stage]
 document.querySelector('output').textContent='PRETEND • '+msg+'   /   '+(pin?'HEAD '+pin.bearing.toFixed(9)+'° • T sample '+[0,0,4,8][stage]+'/8':paused?'α 40° • no pin':'β '+beta.toFixed(9)+'° • no active pin')+(audit?'   /   retained β '+audit.bearing.toFixed(9)+'°':'')
}
function toggle(){split=1-split;draw("Display only")}
function step(action,r=record){
 if(Object.keys(record).some(k=>r[k]!==record[k]))return draw('Refused changed source')
 if(action==='back'){stage=0;pin=null;paused=false;return draw('View restored')}
 if(action==='pause'&&!pin){paused=true;return draw('Regarding free')}
 if(action==='resume'&&!pin){paused=false;return draw('Regarding free')}
 if(action==='issue'&&!paused&&!pin&&!audit){audit=pin=record;stage=1;return draw('HEAD frozen before pivot')}
 if(action==='partial'&&stage===1){stage=2;return draw('Half sample • 21.565051°')}
 if(action==='complete'&&stage===2){stage=3;return draw('Complete source T • 16.565051°')}
 if(action==='reverse'&&stage>1){stage--;return draw('Undo one step')}
 draw('Refused • original retained')
}
draw('Ready • original comparison')
</script>'''
f.with_suffix('.html').write_text(page)
