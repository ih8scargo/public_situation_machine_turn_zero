"""From ba8366d1 pass five capture stdout paths for a b c --ordinary --openings."""
import sys,json,csv,subprocess,math
from pathlib import Path
from math import dist,hypot,sqrt
code="""alias PublicSituationMachineTurnZero.Architecture.{CardThreshold,Computatorium,ResponsiveApproach,AtRestConjoint,AtRestScene,CardMotor,BoundedStageOne,HelicalNext,AtRestRoomingSequence,AtRestRoomingSurvey}
world=Computatorium.native_world()
scene=AtRestScene.read()
sources=Map.new(scene.things,&{&1.id,&1})
cards=CardMotor.initial()
context=BoundedStageOne.context("fixture",scene.geometry_revision,"disposable signed Groundward Holding",%{turn: 0},cards)
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
for i <- 0..9, s <- ~w(A B), do: nil=CardMotor.nav_regard(i,s).cob_course

read=AtRestConjoint.read(cards,sources,"A",%{folder: nil,file: nil},HelicalNext.reference(),context)
b=read.tupleship.gallery_handle.bodies
nil=b.supported_world_join
nil=b.b.mounted_pose
rows=for door <- ResponsiveApproach.source()["doors"] do
 g=CardThreshold.gallery_rotation(door["id"])
 s=AtRestRoomingSurvey.read(g)
 nil=s.pair.support
 [door["id"],door["points"],door["bearing"],Enum.map(g.pockets,&Map.take(&1,[:footprint,:center,:basis])),g.selected_plan.cut.point,g.degrees,s.native_receivers]
end
IO.puts Jason.encode!([Map.take(world,~w(eight six fixed)),Computatorium.optics().invariant_camera,b.a.local_landmarks,b.b.presented_landmarks,rows])"""
build='ba8366d145a20feb4776ec14920b58aa657522e7'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==build
w,cam,a,b,doors=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',code],text=True).splitlines()[-1])
def plus(p,v,t=1):return [x+t*y for x,y in zip(p,v)]
def sub(p,q):return plus(p,q,-1)
def dot(v,r):return sum(x*y for x,y in zip(v,r))
def unit(v):return [x/hypot(*v) for x in v]
def middle(p,q):return plus(p,sub(q,p),.5)
def B(p):return [p[0]+3,p[2]+5.02,.4-p[1]]
def A(p):return [p[0]-3,.4-p[2],p[1]-5.02]
def read(path,prefix=''):
    return [json.loads(l[len(prefix):]) for l in Path(path).read_text().splitlines() if l.startswith(prefix+'{')]
runs=[read(p,'ROW') for p in sys.argv[1:4]]
ordinary,openings=map(read,sys.argv[4:])
assert len(ordinary)==len(openings)==3
assert all(x['build']==build and x['returned'] and not x['turn'] for x in ordinary)
assert all(x['build']==build and x['unsupportedDoors']==7 and x['receipt']==None for x in openings)
for run in runs:
    assert len(run)==17 and run[0]['poses']==run[8]['poses']==run[16]['poses']
    assert len(set(r['mark'] for r in run))==1
    for i,r in enumerate(run):
        assert r['poses'][0]==r['poses'][3]==r['back'] and r['build']==build
        assert r['poses']==run[16-i]['poses']
        assert ('at-rest-rooming-route-elect' in r['controls'])==r['id'].endswith('01')
def diff(m):
    s=m['sacral']
    x,y=[m[k] for k in ('Lhip','Rhip')]
    mid=middle(x,y)
    delta=hypot(mid[0],mid[2])-.09
    def height(q):
        v=sub(q,s)
        return s[1]+(v[1]+math.copysign(1,-s[2])*v[2])/sqrt(2)
    rise=height(y)-height(x)
    return [delta,rise,rise-.04-delta,.005-10*(rise-.04-delta)]
print(diff(a),diff(b))
e,f=diff(a)[-1],diff(b)[-1]
eye=[3,1.63,-3]
M=middle(*w['eight'])
M[1]=eye[1]
offset=sub(eye,M)
assert dist(M,[4.5,1.63,-2.5])<1e-12
def data(x):return json.dumps(x,separators=(',',':'))
output=[]
for k,(id,points,d,pair,cut,angle,receivers) in enumerate(doors):
    assert len(receivers)==(2 if not k else 0)
    C=middle(points[0],points[2])
    u=unit(sub(points[1],points[0]))
    v=unit(sub(points[2],points[1]))
    normal=unit([u[2],0,-u[0]])
    assert abs(dot(d,normal)+1)<1e-10
    axis=dot(d,normal)
    diag=sub(cut,M)
    assert abs(hypot(*diag)-(4*sqrt(2) if k%2==0 else 4))<1e-10
    assert dist(unit(sub(diag,offset)),d)<1e-12
    # Keep the measured range while transporting a wrong origin. Separately intersect its ray.
    controls=[]
    for amount in (1,0,-1,2):
        origin=plus(M,offset,amount)
        drift=sub(plus(origin,d,dist(cut,eye)),cut)
        t=dot(sub(C,origin),normal)/axis
        hit=plus(origin,d,t)
        uv=[dot(sub(hit,C),j) for j in [u,v]]
        margin=min(dist(points[0],points[1])/2-abs(uv[0]),dist(points[1],points[2])/2-abs(uv[1]))
        controls.append([amount,drift,t,uv,margin])
    assert dot(d,normal)<0 and dot(d,[-i for i in normal])>0
    pocket=[]
    for item in pair:
        q=item['center']
        assert dist(A(B(q)),q)<1e-12
        stock=[[dot(sub(pt,C),j) for j in (u,v,normal)] for pt in item['footprint']]
        pocket.append([q,B(q),stock])
    sep=sub(pair[1]['center'],pair[0]['center'])
    assert abs(dot(sep,d)-1.728035085019827)<1e-10
    for run in runs:
        r=next(r for r in run if r['id']==id)
        assert all(dist(x['center'],y['center'])<1e-10 for x,y in zip(pair,r['back']['pockets']))
    for side,run in zip('AB',runs):
        row=next(r for r in run if r['id']==id)
        for mode in ['WITHIN','ALONGSIDE WITH']:
            output.append(dict(build=build,profile_chart=side,door=id,requested=mode,
              approaches=[(r[0]['input'],[i for i,x in enumerate(r) if x['id']==id]) for r in runs if r[0]['chart']==side],
              observed='Door / ONE / TWO / Door, direct 2 1 0, 1.275 PRETEND, BACK',
              first_break='Opening ONE at [0,0] only. No ordinary first address editor before confirmation' if not k else 'Open ROOMING refused, no directed receiver',
              second='prepared only',footings='unbound / unbound',closure='unavailable here',COB='original retained, preview only',opening='unset',
              inverse='camera exact, standing and FIRST retained',fixed=[eye,w['fixed']['post'],cam],moving=row['back']['cam'],
              parent=row['mark'],native_d=d,signed_degrees=angle,receiving_face=points,cut=cut,offset_controls=controls,
              one=pocket[0],two=pocket[1],separation=sep,projected_midpoint=middle(pair[0]['center'],pair[1]['center'])))
print('first',output[0]['offset_controls'])
with Path(__file__).with_suffix('.csv').open('w') as file:
    out=csv.DictWriter(file,fieldnames=output[0],lineterminator=chr(10))
    out.writeheader()
    for r in output:out.writerow({k:data(v) if isinstance(v,list) else v for k,v in r.items()})
def reader_check():
    from playwright.sync_api import sync_playwright
    with sync_playwright() as pw:
        browser=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
        for width in [390,900,1440]:
            t=browser.new_page(viewport=dict(width=width,height=880))
            t.set_content(Path(__file__).with_suffix('.html').read_text())
            t.evaluate("""()=>{
            const click=id=>$(id).click(), set=(id,x)=>{$(id).value=x;$(id).dispatchEvent(new Event('input'))}
            const test=b=>{if(!b)throw Error($('readings').textContent)}
            for(let i=0;i<8;i++)for(let mode of ['WITHIN','ALONGSIDE WITH']){
              set('door',i);set('mode',mode)
              const initial=JSON.stringify(saved())
              buttons[2].click();click('office');click('setOpen')
              test(s.open&&!s.elect)
              for(let a of [1.27,1.275,1.28])for(let b of [1.27,1.275,1.28]){
                set('a',a);set('b',b)
                test(!$('elect').disabled===(a===1.275&&b===1.275))
              }
              click('equal');click('elect');test(s.elect)
              set('o',1.27);test(!s.open&&s.elect)
              click('setOpen');set('c',1.28);test(s.open&&!s.elect)
              click('undo');click('flip');test($('elect').disabled)
              click('undo');click('outside');test($('elect').disabled)
              click('withhold');click('dry')
              while(historyStack.length>2)click('undo')
              test(JSON.stringify(saved())===initial)
              click('back');test(JSON.stringify(saved())===JSON.stringify(origin))
              test(document.documentElement.scrollWidth<=innerWidth)
            }}""")
            print('reader passed',width)
            t.close()
        browser.close()
reader_check()
