"""Run from compiled 6d966a38 checkout. Read inherited ledger, write only Water witnesses."""
from pathlib import Path
import json,subprocess,csv
f=Path(__file__)
pin=f.with_name('cr293-xxv-pin.py').read_text().replace('7a75a51ba978f007bf4d8af00d4d7f5c4b7d02b3','6d966a380cd0297d695789726d91eedf6d069deb')
exec(pin[:pin.index("with f.with_suffix('.csv')")])
exec(pin[pin.index('for r in sights:r'):pin.index("f.with_suffix('.svg')")].replace('7a75a51b','6d966a38'))
code="""alias PublicSituationMachineTurnZero.Architecture.{AtRestCornering,AtRestBodilySection,ResponsiveApproach,Computatorium,FurnishingSurface,ProjectioningManifold,TraversalingPurchase,CardThreshold}
IO.puts Jason.encode!([AtRestCornering.water_table("A"),AtRestBodilySection.read(),ResponsiveApproach.source()["pointer"],Computatorium.reference().bar,FurnishingSurface.fifth_projection("A"),ProjectioningManifold.reliable()["monitor"],TraversalingPurchase.medium(),CardThreshold.source()["seam"]["throat"],Computatorium.registration().optics,PublicSituationMachineTurnZero.Architecture.NinthPerch.read().optics.aimed_light,PublicSituationMachineTurnZero.Architecture.VolumetricStanding.registration()["landinging"]["bounds"]])"""
water,body0,pointer,handle,five,screen,medium,throat,optics,light,bounds=json.loads(run('mix','run','--no-start','--no-compile','-e',code).splitlines()[-1])
O,D,H,Q=map(v,[water['structural'],water['finished'],body0['cob'],five['point']])
check(O+[0,1,0],H)
for side in ['upper','lower']:
    for part,radius in [('rim',1.5),('bore',.32)]:
        path=v(water[side][part])
        check(path[0],path[-1])
        check(norm((path-O)[:,[0,2]],axis=1),radius)
        check(path[:,1],3.02 if side=='upper' else 2.98)
        save(side+' '+part,path)
assert water['contact'] is None
save('comparison axis',[O-[0,.02,0],O,D,H],mount=None)
civic=read('priv/grounding/eighteenth/civic-registration')['registration']['cob']
K=v(civic['point'])
radius=norm(v(civic['paths'][0][0])-K)
check(radius,.19)
for path in civic['paths']:
    assert max(norm(v(path)-K,axis=1))<=radius+1e-10
rec=read('priv/grounding/nineteenth-registration')
L=v(rec['landing']['center'])
R=L.copy();R[2]=2*rec['landing']['receivingSeam']-L[2]
U,W=map(v,rec['seats'].values()) if list(rec['seats'])==['A','B'] else (v(rec['seats']['A']),v(rec['seats']['B']))
check(U,T);check(W-U,R-L)
save('reciprocal centers only',[L,R],material=rec['material'])
save('SIX bounds',bounds)
for label,p,q in [('civic globe',K,K),('axis key trial',H,H),('level trial',U,W),('alongside refusal',W,R)]:
    minimum=min(p[1],q[1])-radius
    limit=(p[1]-radius)/(p[1]-q[1]) if minimum<=0 else None
    save(label,[p,q],clearance=minimum,excludedLimit=limit,receiver=None)
    print(label,minimum,limit)
check((W[1]-radius)/(W[1]-R[1]),.81)
J=v(handle).mean(0);up=J+[0,1,0]
for sign in [1,-1]:trace('branch '+str(sign),up,up+[0,0,sign])
body={r['id']:v(json.loads(r['current_A'])) for r in csv.DictReader(f.with_name('cr292-xxv-body.csv').open()) if r['current_A'].startswith('[')}
for side,hip in [('L',X),('R',Y)]:
    knee,ankle,toe=[body[side+k] for k in ('knee','ankle','toe')]
    save(side+' lower',[hip,knee,ankle,toe],lengths=[norm(knee-hip),norm(ankle-knee)])
    print(side,hip,knee,ankle,toe,norm(knee-hip),norm(ankle-knee))
    for angle0 in [-9,0,9]:
        e,j,p=[body[side+k] for k in ('elbow','wrist','fingers')]
        axis=unit(np.cross(j-e,p-j))
        def rotate(d,t):
            z=np.deg2rad(t)
            return d*np.cos(z)+np.cross(axis,d)*np.sin(z)+axis*(axis@d)*(1-np.cos(z))
        trial=j+rotate(p-j,angle0)
        check(j+rotate(trial-j,-angle0),p)
        save(side+' hand '+str(angle0),[j,trial],gap=norm(trial-D),signed=trial-D,stock=sections(j,trial))
        print('hand',side,angle0,trial,norm(trial-D),sections(j,trial))
near,far=[v(body0['pointing'][k][1]) for k in ['outComparison','reciprocalComparison']]
lo,hi=stock['glass']
for name,target in [('FIVE',Q),('Glass near',np.clip(D,lo,hi)),('out HALF',near),('reciprocal HALF',far),('AR08',v(pointer['point'])),('civic',K)]:
    trace('D to '+name,D,target)
    print(name,target-D,norm(target-D))
for name,t in [('near',near),('far',far)]:trace(name,M,t)
for name,o in [('ground',G),('Eye',E),('finished',D)]:
    h=az(Q-o)
    target=o+ray(h,45)*norm(planar(Q-o))*2**.5
    trace(name+' 45',o,target)
    print(name,'45 aim residual',target-Q,'D gap',norm(nearest(o,target,D)-D))
    trace(name+' direct',o,Q)
trace('independent light',v(light['from']),v(light['toward']))
trace('Seat center',T,M)
trace('Eye center',E,M)
trace('Sacral turn',M,S)
for z in [lo[2],hi[2]]:
    reflected=S.copy();reflected[2]=2*z-S[2]
    q=E+(reflected-E)*(z-E[2])/(reflected-E)[2]
    save('mirror '+str(z),[E,q,S],shortfall=lo[1]-q[1])
    print('mirror',q,lo[1]-q[1])
print('Glass',lo,hi)
for side0 in [1,-1]:
    offsets=np.cumsum([0,.02,.02,-.02,-.02])*side0
    steps=M+offsets[:,None]*N
    check(steps[0],steps[-1]);check(sum(abs(np.diff(offsets))),.08)
    check(B(A(B(steps))),B(steps))
    save('finish control '+str(side0),steps)
# bbe148ad: retain each signed reading and its distinct ownership.
probe="""alias PublicSituationMachineTurnZero.Architecture.{AtRestWobblingSquare,AtRestScene,AtRestTupleship,CardMotor,CardRelationings}
alias PublicSituationMachineTurnZero.Workshop.JanusiteInheritance
j=JanusiteInheritance.model(JanusiteInheritance.new())
rows=for c <- ~w(A B) do
 arms=AtRestTupleship.ribbon_sections(c)
 folds=for k <- [-1,0,1], do: AtRestWobblingSquare.fold_image([0,0,0],c,k)
 cards=for i <- 0..9, do: CardMotor.nav_regard(i,c)
 [folds,cards,arms]
end
IO.puts Jason.encode!([rows,AtRestScene.projectioning_crossing().registration,j.cob_course.points,CardRelationings.source()["squares"],PublicSituationMachineTurnZero.Architecture.VolumetricStanding.registration()["crossing"],PublicSituationMachineTurnZero.Architecture.AtRestRoomingSequence.marks("A").catalogue_tail,PublicSituationMachineTurnZero.Architecture.AtRestGoldRing.pre_reference("A")])"""
owners,cross,rail,patches,projection,tail,detent=json.loads(run('mix','run','--no-start','--no-compile','-e',probe).splitlines()[-1])
print('cross',projection,'tail',tail)
save('workshop line',rail,receiver=None)
for j,(folds,cards,strips) in enumerate(owners):
    chart='AB'[j]
    native=lambda pts:A(pts) if j else v(pts)
    for frame in folds:
        mark=frame['reference_marks'][0]
        check(mark['original'],mark['inverse'])
        check(native(frame['center']),base+2*u+2*w)
        save(chart+' fold '+str(frame['sense']),native(frame['after']),angle=frame['angle_degrees'],owner=chart)
        tip=native(mark['image']);center=native(frame['center'])
        print(chart,'tip',frame['sense'],tip,'normal',(tip-center)@n,'tip-D',tip-D)
        trace(chart+' spoke '+str(frame['sense']),center,tip)
        trace(chart+' moving '+str(frame['sense']),native(mark['original']),tip) if frame['sense'] else None
    for row in cards:
        assert row['cob_course'] is None
        p,q=native(row['path'])
        save(row['card'],[p,q],owner=chart,interval=row['interval'],permanent=row['permanent_stock_length'],receiver=None,course=row['cob_course'],delta=p-v(rail[-1]))
    save(chart+' tuple centers',native([r['center'] for r in strips]),owner=chart)
    print('rail to first',chart,native(cards[0]['path'])[0]-rail[-1])
    print('card last to rail',chart,native(cards[-1]['path'])[-1]-rail[0])
    check(native([r['center'] for r in strips]),[r['center'] for r in owners[0][2]])
axis=unit(v([1.,-1.,0]))
def rotate0(p,deg):
    pivot=v([0,4,0]);d=p-pivot;z=np.deg2rad(deg)
    return pivot+d*np.cos(z)+np.cross(axis,d)*np.sin(z)+axis*(axis@d)*(1-np.cos(z))
def resolve(p):return base+p[0]*u+p[1]*w+p[2]*n
deg=owners[0][0][-1]['angle_degrees']
for x in range(4):
    for y in range(4):
        corners=v([[x,y,0],[x+1,y,0],[x+1,y+1,0],[x,y+1,0]])
        moved=[]
        for p in corners:
            trial=deg if sum(p)>4 else 0
            q=rotate0(p,trial)
            check(rotate0(q,-trial),p)
            moved.append(resolve(q))
        label=wall['labels'][f'square/{x}/{y}']['upper_left']
        save('square/'+str(x)+'/'+str(y),moved,address=label,local=corners,cardAdmission=None,receiver=None)
check(rotate0(v([4,4,0]),deg),owners[0][0][2]['local']['after'][2])
print('basis',n,'detent',detent['tail'],detent['folded_tail'])
for name,p in [('I catalogue',tail['point']),('X cross',projection['localA']),('Toe U13',letters[12]['samples'][4]['point']),('assembly tail',owners[0][2][-1]['center'])]:
    p=v(p)
    for face in patches[1:3]:
        vec=p-face['center']
        local=v([vec@face[k] for k in ['u','v','normal']])
        print(name,face['id'],local)
        save(name+' / '+face['id'],[face['center'],p],local=local,receiver=None)
for y in [2.98,3,3.02]:
    for o in [G,E]:
        for d in [ray(az(Q-o),45),unit(Q-o)]:
            t=(y-o[1])/d[1];p=o+t*d
            gap=norm(planar(p-D))
            save('Table intercept',[o,p],gap=gap,direction=d)
            print('Table section',y,o[1],el(d),gap)
with f.with_suffix('.csv').open('w') as out:
    wr=csv.DictWriter(out,dict.fromkeys(k for row in data for k in row),lineterminator='\n')
    wr.writeheader()
    for row in data:wr.writerow({k:json.dumps(z,default=lambda x:x.tolist()) if k!='name' else z for k,z in row.items()})
def section(sense):
    f0=owners[0][0][1+sense]
    p=v(f0['reference_marks'][0]['image'])
    c=v(f0['center'])
    start=(lo[2]-c[2])/(p[2]-c[2])
    hit=c+start*(p-c)
    assert lo[0]<hit[0]<hi[0] and lo[1]<hit[1]<hi[1]
    print('incidence',sense,hit,norm(p-hit),norm(p-D))
    s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 752" style="font:16px sans-serif;fill:#153148"><rect width="1140" height="752" fill="white"/>']
    def txt(x,y,t,col=ink,z=16):s.append(f'<text x="{x}" y="{y}" fill="{col}" font-size="{z}">{t}</text>')
    def line(a,b,color=gray,width=1):s.append(f'<path d="M{a[0]} {a[1]} L{b[0]} {b[1]}" stroke="{color}" stroke-width="{width}"/>')
    def dot(pt,col=red,r=5):s.append(f'<circle cx="{pt[0]}" cy="{pt[1]}" r="{r}" fill="{col}"/>')
    txt(24,34,'31   /   FOLDED SQUARE THROUGH FIVE     •     6d966a38     /     EX-TENT',teal,21)
    txt(24,74,'01   Fixed crease and moving tip',ink,20)
    xy=lambda a,b:(36+56*a,330-56*b)
    for i in range(5):
        line(xy(i,0),xy(i,4));line(xy(0,i),xy(4,i))
    for i in range(4):
        for j in range(4):txt(*xy(i+.11,j+.72),wall['labels'][f'square/{i}/{j}']['upper_left'],gray,12)
    line(xy(0,4),xy(4,0),teal,3)
    for a0,b0 in [(1,3)]:
        for i in range(4):
            z=np.pi*i/2
            delta=lambda a:xy(a0+.31*np.cos(a),b0+.31*np.sin(a))
            line(delta(z),delta(z+np.pi/2),blue,2)
    q=xy(2+(p-c)@u,2+(p-c)@w)
    line(xy(2,2),q,red,2);dot(q);dot(xy(2,2),teal)
    for i,t in enumerate(['A  +u right / +v up','B  same signed chart',f'{f0["angle_degrees"]:+.6f}° fold',f'{(p-c)@n:+.6f} depth','√2 center to tip','Blue diamond trial','No cut granted']):txt(282,129+i*31,t)
    txt(492,74,'02   Glass section   /   +Z right, +Y up',ink,20)
    for z0,z1,y0,y1,col in [(-1.034,-1.025,1.75,3.05,'#9ddbd3'),(-1.01,-.99,1.5,3.3,'#aec2d0')]:
        x0=520+(z0+1.06)*4580
        s.append(f'<rect x="{x0}" y="107" width="{(z1-z0)*4580}" height="186" fill="{col}"/>')
    section0=lambda t:(520+(t[2]+1.06)*4580,286-(t[1]-2.34)*1450)
    a0=c+(p-c)*((-1.06-c[2])/(p[2]-c[2]))
    line(section0(a0),section0(p),red,3);dot(section0(hit));dot(section0(p))
    txt(525,318,'From center');txt(675,318,'Glass');txt(777,318,'Monitor');txt(942,318,'Tip')
    txt(492,350,f'First Glass at {norm(hit-c):.6f}  •  tip beyond near face by {p[2]-lo[2]:+.6f} Z')
    txt(24,389,'03   Water Table   /   axial section',ink,20)
    for x0 in [36,348]:
        s.append(f'<rect x="{x0}" y="496" width="202" height="9" fill="#68829b"/>')
    line((293,415),(293,543),teal,2);dot((293,496))
    txt(38,443,'+Y normal',teal);txt(315,438,'COB trial  Y 4.000')
    txt(315,477,'D  3.020');txt(315,531,'Lower  2.980')
    txt(36,567,'Rim ±1.500   /   bore ±.320   /   axis in void')
    txt(36,600,'Structural Y 3.000  •  installed tip NIL',red)
    txt(36,638,'G at 45° toward FIVE passes outside bore.')
    txt(36,671,'Lower face radial miss +.113124 EX-TENT')
    txt(36,705,'Wall floor transfer remains open.',teal)
    txt(597,389,'04   Whole globe   /   radius .190 trial',ink,20)
    line((612,633),(1098,633),ink,2)
    for x0 in [673,953]:
        dot((x0,467),teal,31.54);dot((x0,467),'white',3)
    line((673,467),(953,467),teal,2);line((953,499),(953,601),red,2)
    line((918,601),(988,601),red,2)
    txt(614,425,'HERE');txt(911,425,'Reflected seat')
    txt(606,541,'Level trial +.810');txt(606,578,'Excluded limit t = .810',red)
    txt(612,660,'Ground   /   never advance to contact')
    txt(612,703,'No supported next Landinging. Retain HERE.',teal)
    return ''.join(s)+'</svg>'
drawings=[section(k) for k in [-1,0,1]]
plans=[plate(k,-1).replace('Magenta • sample tangent in a trial frame only.','See fold and limiting depth on the companion section.') for k in (False,True)]
import re
def inside(svg):return svg.split('>',1)[1][:-6]
f.with_suffix('.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 1504" style="font:16px sans-serif;fill:#153148">'+inside(drawings[2])+'<g transform="translate(0 752)">'+inside(plans[1])+'</g></svg>')
page="""<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width, initial-scale=1"><title>31 • Water Table and folded Square</title>
<style>body{font:16px/1.5 system-ui;color:#153148;margin:1em auto;max-width:1120px}button{font:inherit;padding:5px 10px;background:white;border:1px solid teal;color:#153148;margin:3px}button:hover{background:#d4efed}output{display:block;padding:12px;background:#e4f4f0}svg{width:100%}nav{position:sticky;top:0;background:white} @page{size:A4 landscape;margin:10mm}@media print{nav,h2,p,output{display:none}body{margin:0}aside{break-before:page}svg{max-height:180mm}}</style>
<h2>31   /   Closure TOWARD HERE</h2><p>Detached comparison • owner A and signed B • no material commands. Take hold to try the three fold readings. SQUEEZE selects a course for inspection only.</p>
<nav></nav><output aria-live=polite></output><main></main><aside></aside><script>const drawings="""+json.dumps(drawings)+',plans='+json.dumps(plans)+""";
let held=false,k=0,split=1,selection='',initial='Idle HERE • no directed HEAD'
function draw(msg){
 document.querySelector('output').textContent=msg
 document.querySelector('main').innerHTML=drawings[k+1]
 document.querySelector('aside').innerHTML=plans[split]
}
function action(t){
 if(t==='Zero gap / split'){split=1-split;return draw('Survey display only')}
 if(['BACK','Withhold','Release'].includes(t)){held=false;k=0;selection='';return draw(initial)}
 if(t==='Hold'){held=true;return draw('Held • no Issuing')}
 if(t==='Regard'||t==='Pause')return draw(t+' • no pin')
 if(!held||selection)return draw('Refused • require hold and no prior choice')
 if(t.startsWith('SQUEEZE')){selection=t;return draw(t+' • course withheld, no mounted receiver • HERE retained')}
 k=Number(t);draw('PRETEND fold '+k+' • shared center fixed • first obstruction Glass')
}
for(let t of ['Regard','Pause','Hold','-1','0','+1','SQUEEZE HERE','SQUEEZE OVER ACROSS','Release','Withhold','BACK','Zero gap / split']){
 let b=document.createElement('button');b.textContent=t;b.onclick=()=>action(t);document.querySelector('nav').append(b)}
draw(initial)</script></html>"""
f.with_suffix('.html').write_text(page)
