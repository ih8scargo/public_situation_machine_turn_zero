"""Run from clean 67655c21 with MIX_ENV=test. Optional --browser uses isolated port 4531."""
import json, subprocess, sys
import numpy as np

cut='67655c21fcbde38c6eb39a59c536e2ec3118b738'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==cut
if '--browser' in sys.argv:
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        browser=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
        page=browser.new_page(viewport={'width':1280,'height':900})
        page.set_default_timeout(20000)
        assert page.goto('http://127.0.0.1:4531/machine/at-rest').status==200
        page.locator('#at-rest-aperture[data-view]').wait_for()
        root=page.locator('#at-rest')
        assert root.get_attribute('data-build')==cut
        q=lambda x: page.locator('#ninth-course-'+x)
        def state():
            return [root.get_attribute('data-'+key) for key in ['standing','encompassing-context']]+[page.locator('#at-rest-aperture').get_attribute('data-view')]
        def at(i,s):
            page.wait_for_function('''([i,s])=>{const r=JSON.parse(document.querySelector("#ninth-course").dataset.reading||"null");return r?.ordinal===i&&r.chart===s}''',arg=[i,s])
        def expand(name):
            if not q(name).evaluate('el=>el.open'):
                q(name).locator(':scope > summary').click()
        import os
        page.locator("#steward-profile > summary").click()
        page.locator("#profile_name").fill(os.environ["STATION31_FIXTURE_NAME"])
        page.locator("#profile_password").fill("synthetic-private-passphrase")
        page.locator('#steward-credentials button[value="return"]').click()
        page.locator(".phx-connected #steward-authenticated").wait_for(state="attached")
        page.locator("#at-rest-aperture[data-view]").wait_for()
        page.wait_for_timeout(800)
        before=state()
        q('open').click()
        at(0,'A')
        for s in ['B','A']:
            q('reciprocal').click()
            at(0,s)
            expand('shared-seat')
            print(s,q('shared-support').inner_text())
            expand('prepared-stations')
            q('prepared-station').select_option('26')
            detail=q('prepared-stations').locator('details')
            if not detail.evaluate('el=>el.open'):
                detail.locator('summary').click()
            print(q('prepared-station-values').inner_text().splitlines()[2])
            q('card').select_option('8')
            at(8,s)
            expand('cage-face')
            q('cage-read').click()
            page.wait_for_function('!document.querySelector("#ninth-course-cage-opposite").disabled')
            original=q('cage-status').inner_text()
            print(original)
            detail=q('cage-face').locator('details')
            if not detail.evaluate('el=>el.open'):
                detail.locator('summary').click()
            print([x for x in q('cage-values').inner_text().splitlines() if 'prepared Letter' in x])
            q('cage-opposite').click()
            page.wait_for_function('x=>document.querySelector("#ninth-course-cage-status").textContent!==x && !document.querySelector("#ninth-course-cage-opposite").disabled',arg=original)
            print(q('cage-status').inner_text())
            q('card').select_option('0')
            at(0,s)
        q('return').click()
        page.wait_for_timeout(500)
        assert before==state() and all(before)
        print('restored')
        browser.close()

probe = r"""
alias PublicSituationMachineTurnZero.Architecture.{AtRestStanchion,AtRestCobRecognition,
 AtRestCenterRegarding,HelicalNext,AtRestReadiness,AtRestFiveStations,ThereHereRegard,
 InscriptionResolution,CardMotor,DirectedHarbor,AtRestRestep,AtRestNettingSweep,
 InauguralComingAboard,ProjectioningManifold,CollarRegistration,CardRelationings}
p = %{preceding: 0,documented_source: %{"path"=>"sample","descriptor"=>"trial"}}
file = DirectedHarbor.seal({:file_file,"fixture","sample","trial"})
ground = %{turn: 0,folder: "fixture",files: %{prepared: %{status: "registered",file: file}}}
^p = AtRestStanchion.prepared_source(ground,%{prepared: p})
nil = AtRestStanchion.prepared_source(%{ground|folder: "other"},%{prepared: p})
nil = AtRestStanchion.prepared_source(%{ground|turn: 1},%{prepared: p})
false = AtRestRestep.upper_sweep?([300,60],[300,120])
false = AtRestRestep.upper_sweep?([300,60],[300,300])
true = AtRestRestep.upper_sweep?([300,60],[300,320])
trial = %{finite: true,travel: 5,scores: [-4.4,-4.4,-4,-4],last_contact: 4.4}
false = AtRestNettingSweep.sample(trial,4,4.4).meeting
true = AtRestNettingSweep.sample(trial,4.4,4.4001).meeting
false = AtRestNettingSweep.sample(trial,4.4001,4.4).meeting
[first|_] = InauguralComingAboard.pockets("ROOMING/01")
plane = ProjectioningManifold.receiving(first,[0,0],0,ProjectioningManifold.inherited_plane(nil))
collar = CollarRegistration.prospective(%{"plane"=>plane},%{"nativePin"=>CardRelationings.source()["seat"]},"A")
r = HelicalNext.reference()
rows = for s <- ~w(B A) do
  h = AtRestStanchion.read(%{holding: "trial",occurrence: "trial"},CardMotor.initial(),%{},s)
  true = Enum.all?([h.mounted_axis,h.shared_aperture,h.physical_pinnings,h.acquired,h.prepared],&is_nil/1)
  c = AtRestCenterRegarding.caging_return(r,s)
  g = AtRestFiveStations.gauge(s,AtRestReadiness.framing(s),r,c)
  %{axis: h.reference,fold: AtRestCobRecognition.through_alongs(s).return_course,
    optical: ThereHereRegard.detent_reference(s),valve: CollarRegistration.ordered_comparison(collar,s),
    gauge: Map.take(g,[:center,:axis,:comparisons,:sample_42,:u13])}
end
path = Enum.map(r.roundabout.spatial,& &1.a)
total = Enum.sum(Enum.zip_with(path,tl(path),fn a,b ->
 PublicSituationMachineTurnZero.Workshop.MaterialRibbon.norm(PublicSituationMachineTurnZero.Workshop.MaterialRibbon.sub(a,b)) end))
carried = InscriptionResolution.transport(path,total,8) |> InscriptionResolution.cages(nil)
extract = fn cages -> Enum.map(cages,fn c ->
 Map.take(c["native"],~w(from toward leadingToe trailingToe centerline)) end) end
IO.puts(Jason.encode!([rows,extract.(InscriptionResolution.curved_cages()),extract.(carried)]))
"""
from numpy.linalg import norm
from math import sqrt, hypot, asin, degrees, radians, sin, cos, atan2
[b,a],cages,transported=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',probe],text=True).splitlines()[-1])
R=np.array([[1,0,0],[0,0,1],[0,-1,0]])
offset=np.array([3,5.02,.4])
errors=[]
def check(x,y):
    errors.append(float(np.max(np.abs(np.subtract(x,y)))))
    assert errors[-1]<1e-12,(x,y)
def rotate(v,u,t):
    return v*cos(t)+np.cross(u,v)*sin(t)+u*np.dot(u,v)*(1-cos(t))
k=1-1/sqrt(2)
r=1.1*k
theta=asin(.01/(sqrt(2)*cos(radians(22.5))))
pivot=np.array([0.,4.,0.])
axis=np.array([1.,-1.,0.])/sqrt(2)
for i in (1,-1):
    for angle,z in [(67.5,.01),(337.5,.01*(sqrt(2)-1))]:
        v=np.array([2+sqrt(2)*cos(radians(angle)),2+sqrt(2)*sin(radians(angle)),0.])
        out=rotate(v-pivot,axis,i*theta)
        check(out[2],i*z)
        check(rotate(out,axis,-i*theta)+pivot,v)
    check(rotate(np.array([4,0,0])-pivot,axis,i*theta)+pivot,[4,0,0])
print('angle',degrees(theta))
assert len(cages)==len(transported)==25
for row in [b,a]:
    Q=R if row is b else np.eye(3)
    O=offset if row is b else np.zeros(3)
    def sign(x): return np.array(x)@Q.T+O
    foot,seat=np.array(row['axis'])
    up=seat-foot
    check(up,Q[:,1])
    check(np.cross(Q[:,0],-Q[:,2]),up)
    st=np.stack([Q[:,0],-Q[:,2],up])
    check(np.linalg.det(st),1)
    f=row['fold']
    check(f['signed'],sign(a['fold']['signed']))
    check(f['signed_inverse'],f['signed'][::-1])
    check(f['developed_to_e'],2*k)
    check(f['halfway'][2],f['from'][2]/2)
    check(np.sum(f['e'][:2]),4)
    assert f['detent'] is None
    e=row['optical']
    check(e['inverse'],sign(a['optical']['forward'])[::-1])
    check(e['inverse_tangents'],-np.array(e['forward_tangents'])[::-1])
    check(e['forward_tangents'],np.array(a['optical']['forward_tangents'])@Q.T)
    assert e['mounted_receiver'] is None
    print('fold E offset from Seat',f['signed'][1]-seat,'filed E',e['filed_extent'])
    print('fold return tangents',-np.array([f['outgoing_tangent'],f['incoming_tangent']]))
    valve=row['valve']
    g=valve['planeSeparation']
    check(np.dot(valve['collarNormal'],up),0)
    check(valve['lineReturn']['oppositeNormalGap'],-g)
    check(valve['lineReturn']['reverseDirectionGap'],g)
    assert valve['support'] is None and valve['standing']=='parallel-miss'
    h=hypot(g,r)
    print('g,r,h,difference,half remainder,remaining .01,inverse correction,finite',
          g,r,h,h-2*k,.5-abs(g),.01-(.5-abs(g)),abs(g)-sqrt((2*k)**2-r*r),valve['finiteParallel']['segmentDistance'])
    for series in (cages,transported):
        for j,c in enumerate(series):
            for side,toe in [('from','leadingToe'),('toward','trailingToe')]:
                frame=np.array(c[side]['basis'])@Q.T
                check(frame@frame.T,np.eye(3))
                check(np.linalg.det(frame),1)
                t,x,n=frame
                check(np.cross(-t,x),-n)
                center=sign(c[side]['origin'])
                point=sign(c[toe])
                check(center+.5*n,point)
                check(seat+((point-seat)@st.T)@st,point)
                check((point-O)@Q,c[toe])
            if j:
                check(series[j-1]['toward']['origin'],c['from']['origin'])
    print('U13 native & transported Toe',sign(cages[12]['leadingToe']),sign(transported[12]['leadingToe']))
    gauge=row['gauge']
    center=np.array(gauge['center'])
    check(center,sign([6,3.02,-2]))
    print('Table offset',center-seat,'sample separation',norm(np.subtract(gauge['sample_42']['point'],gauge['u13']['point'])))
    for item in gauge['comparisons']:
        v=item['aligned_reference']-center
        az=degrees(atan2(v@st[1],v@st[0]))
        check(rotate(v,st[0],radians(90))+center,item['raised_traversal'])
        check(rotate(rotate(v,up,np.pi),up,-np.pi),v)
        check(item['inverse'],item['aligned_reference'])
        check(item['radial_gap'],.2)
        check(item['bearing_residual'],0)
        print(item['station'],az,norm(v),norm(item['raised_gauge']-center))
print('max absolute component residual',max(errors))
