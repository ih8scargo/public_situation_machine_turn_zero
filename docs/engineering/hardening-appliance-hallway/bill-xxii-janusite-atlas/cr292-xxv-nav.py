"""Run in the compiled 67655c21 checkout with MIX_ENV=test and NumPy."""
import json
import subprocess
import numpy as np

cut = '67655c21fcbde38c6eb39a59c536e2ec3118b738'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip() == cut
probe = r"""
alias PublicSituationMachineTurnZero.Architecture.{CardMotor,CardRelationings,
  AtRestRestep,AtRestScene,EncompassingCards,NinthPerch,CollarRegistration,
  ClaspedSections,InauguralComingAboard,ProjectioningManifold,Computatorium}
things = Map.new(AtRestScene.read().things,&{&1.id,&1})
alias PublicSituationMachineTurnZero.Architecture.AtRestNettingSweep
trial = %{finite: true,travel: 1,scores: [-0.5,-0.5,-0.2,-0.2],last_contact: 0.5}
for {before,after_t,want} <- [{0,0.4,false},{0.4,0.5,false},{0.5,0.5000000005,false},
  {0.5,0.500000002,true},{0.4,0.6,true},{0.6,0.6,false},{0.6,0.4,false}] do
  ^want = AtRestNettingSweep.sample(trial,before,after_t).meeting
end
nil = AtRestNettingSweep.sample(%{trial|finite: false},0.4,0.6)
[first|_] = InauguralComingAboard.pockets("ROOMING/01")
plane = ProjectioningManifold.receiving(first,[0,0],0,ProjectioningManifold.inherited_plane(nil))
r = CollarRegistration.prospective(%{"plane"=>plane},%{"nativePin"=>CardRelationings.source()["seat"]},"A")
for {_face,role} <- [{"B",:tf},{"A",:ft}] do
  initial = CardMotor.initial()
  {:ok,start} = CardMotor.command(initial,role,"card",%{"ordinal"=>0})
  last = Enum.reduce(1..9,start,fn i,state ->
    {:ok,t} = CardMotor.command(state,role,"next",%{})
    true = t["ordinal"] == i and t["traversaling_purchase"] == initial["traversaling_purchase"]
    t
  end)
  {:error,_} = CardMotor.command(last,role,"next",%{})
  for i <- 9..0//-1 do
    {:ok,t} = CardMotor.command(last,role,"card",%{"ordinal"=>i})
    true = t["ordinal"] == i and t["traversaling_purchase"] == initial["traversaling_purchase"]
  end
end
for {y,v,want} <- [{60,92,false},{60,300,false},{60,320,true},{60,0,false},{320,60,false}] do
  ^want = AtRestRestep.upper_sweep?([300,y],[300,v])
end
for owner <- ~w(first second), i <- 9..0//-1 do
  c = %{revision: "nav",geometry_revision: 1,scope: "trial",owner_scope: owner,
        turn: 0,draft_digest: "fixture",receiver_revision: [0,1]}
  read = fn side ->
    req = Map.new(c,fn {k,v} -> {to_string(k),v} end) |> Map.merge(%{
      "chart"=>side,"ordinal"=>i,"source"=>CardMotor.face(i,side)["id"],
      "mode"=>"pretending","elected"=>true})
    for {k,v,why} <- [{"turn",1,:stale_turn},{"owner_scope","other",:foreign_owner},
      {"line",%{"bad"=>true},:wrong_line_source},{"source","other",:wrong_source},
      {"ordinal",10,:unregistered_ordinal},{"revision","past",:stale_revision},
      {"elected",false,:missing_election},{"generation",99,:stale_receiver}] do
      {:error,^why} = EncompassingCards.read(Map.put(req,k,v),c,things)
    end
    {:ok,t} = EncompassingCards.read(req,c,things)
    nav = t.nav_regard
    true = nav.card == t.card and nav.total == 6 and is_nil(nav.cob_course)
    true = is_nil(nav.permanent_stock_length) and is_nil(nav.anchored_turn_index)
    true = Enum.zip(nav.interval,[i*0.6,(i+1)*0.6]) |> Enum.all?(fn {a,b} -> abs(a-b)<1.0e-12 end)
    true = nav.path == [t.direction.from,t.direction.toward]
    binding = t.square_office_binding
    true = t.shared_seat.material_delta == 0 and binding.material_effect == :none and is_nil(binding.mounting)
    true = length(binding.relations) == 16
    for row <- binding.relations do
      true = length(row.corners) == 4
      rev = Enum.find(binding.relations,&(&1.from == row.toward and &1.toward == row.from))
      for {p,q} <- Enum.zip(row.corners,rev.corners) do
        true = p.inverse_residual < 1.0e-12 and p.forward_residual < 1.0e-12
        true = q.from == p.toward and q.delta == Enum.map(p.delta,&(-&1))
      end
    end
    t
  end
  [b,a,b1,a1] = Enum.map(~w(B A B A),read)
  true = b == b1 and a == a1
end
data = %{perch: NinthPerch.reciprocal_regard(),route: ClaspedSections.valve().route,
  cloth: r["cupToCollar"],valve: r["valve"]["nativeThrough"]["valve"],
  refs: Computatorium.registration().inscriptions,
  charts: (for side <- ~w(B A) do
    %{face: side, collar: CollarRegistration.ordered_comparison(r,side),
      path: (for i <- 0..9 do
        f = CardMotor.face(i,side)
        hd(f[if(side=="B", do: "across", else: "paths")])
      end)}
  end)}
IO.puts(Jason.encode!(data))
"""
d = json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',probe],text=True).splitlines()[-1])
R = np.array([[1,0,0],[0,0,1],[0,-1,0]])
o = np.array([3,5.02,.4])
norm = np.linalg.norm
def close(a,b):
    assert np.max(np.abs(np.subtract(a,b))) < 1e-12

b,a = d['charts']
close(np.array(b['path']),np.array(a['path'])@R.T+o)
route = np.array(d['route']['closure_rail']+[d['route']['toward']])
for data in (b,a):
    is_b = data is b
    path = np.array(data['path'])
    close(path[:-1,-1],path[1:,0])
    close(norm(np.diff(path,axis=1),axis=2).sum(axis=1),.6)
    rail = np.vstack((path[:,0],path[-1,-1]))
    rev = rail[::-1]
    close(rev[::-1],rail)
    p = d['perch']
    suffix = 'B' if is_b else ''
    origin,axis,target = (np.array(p[k+suffix]) for k in ['from','direction','toward'])
    back = (rev[1]-rev[0])/.6
    print(data['face'],'reverse',back,'dot',axis@back,'angle',np.degrees(np.arccos(axis@back)),
          'target miss',norm(np.cross(target-origin,axis)),'rail origin gap',norm(origin-rev[0]))
    f = data['collar']
    lead,exit,end = route@R.T+o if is_b else route
    v = np.array(f['direction'])
    n = np.array(f['collarNormal'])
    corner = np.array(f['collarSection'][0])
    close(exit-lead,.27*v)
    close(end-exit,.28*v)
    close(exit,f['archivedExit'])
    p,q,_,s = np.array(f["valveSection"])[:4]
    close(p+.5*(q-p)+.5*(s-p),exit)
    close(v@n,0)
    g = (exit-corner)@n
    close(g,-.49023398720124556)
    close((end-corner)@n,g)
    close((exit-corner)@(-n),-g)
    projected = exit-g*n
    close((projected-corner)@n,0)
    close(norm(np.cross(v,projected-exit)),abs(g))
    close(np.cross(v,-v),0)
    close(v@(-v),-1)
    assert f['standing']=='parallel-miss' and f['parameter'] is None and f['support'] is None
    line = f['lineReturn']
    assert line['real'] is None
    close(line['pretending']['points'],[lead,exit,end])
    close(line['pretending']['return'],[end,exit,lead])
    close(line['reverseDirectionGap'],g)
    close(line['oppositeNormalGap'],-g)
    close(line['projectedControl']['planeGap'],0)
    close(line['projectedControl']['signedIncidence'],0)
    close(f['valveEntry']['point'],exit)
    close(f['valveEntry']['uv'],[.5,.5])
    z = f['finiteParallel']
    close(np.hypot(g,z['signedLateralExcess']),z['segmentDistance'])
    print('gap',g,'finite',z['segmentDistance'],'projected lateral',z['signedLateralExcess'])
assert d['valve']['forwardInsideSection']
close(d['valve']['intersection'],route[1])
close(d['cloth']['purchases'],d['cloth']['recovered'])
refs = {r['id']:np.array(r['points']) for r in d['refs']}
prev = None
for name in ['half-here','half-across','xt-to-xt','xt-toward-yt','yt-toward-yt','yt-to-xt']:
    x,y = refs[name]
    print(name,'B',x@R.T+o,y@R.T+o,'length',norm(y-x),'join',None if prev is None else norm(x-prev))
    prev = y
# Negative comparison only. Cup-to-Collar chord is not an elected return.
for data in (b,a):
    ob = data is b
    cup,collar = (np.array(d['cloth'][k]) for k in ('cup','collar'))
    if ob:
        cup,collar = R@cup+o,R@collar+o
    chord = collar-cup
    u = chord/norm(chord)
    f = data['collar']
    direction = np.array(f['direction'])
    exit = np.array(f['archivedExit'])
    area = np.cross(direction,u)
    gap = abs((cup-exit)@area)/norm(area)
    print('chord control',data['face'],direction@u,norm(area),gap)
    assert gap > 0 and norm(area)>0
    close((exit+.28*direction)-.28*direction,exit)
    close(np.cross(direction,direction),0)

# Optional Playwright replay on the isolated thirtieth-at-rest server at port 4531.
import sys
if '--desktop' in sys.argv:
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
     b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
     page=b.new_page(viewport={'width':1280,'height':900})
     page.set_default_timeout(12000)
     page.on('pageerror',lambda x:print('error',str(x)[:130]))
     page.on('console',lambda x:print(x.text[:130]) if x.type=='error' else None)
     print(page.goto('http://127.0.0.1:4531/machine/at-rest').status)
     page.wait_for_timeout(3000)
     q=lambda x:page.locator('#ninth-course-'+x)
     root=page.locator('#at-rest')
     assert root.get_attribute('data-build')=='67655c21fcbde38c6eb39a59c536e2ec3118b738'
     def state():
      return [root.get_attribute('data-'+n) for n in ['standing','encompassing-context']]+[page.locator('#at-rest-aperture').get_attribute('data-view')]
     before=state()
     def at(i,s):
      page.wait_for_function('''([i,s])=>{let r=JSON.parse(document.querySelector("#ninth-course").dataset.reading||"null");return r?.ordinal===i&&r.chart===s}''',arg=[i,s],timeout=25000)
     q('open').click()
     at(0,'A')
     assert q('back').is_disabled()
     q('card').select_option('9')
     at(9,'A')
     q('nav').locator('summary').click()
     assert q('nav-interval').is_visible() and q('nav-bearing').is_visible()
     assert '6.00 → 5.40' in q('nav-interval').inner_text()
     print('direct',q('nav-interval').inner_text(),q('nav-bearing').inner_text())
     assert q('next').is_disabled()
     q('square-relationing').locator('summary').click()
     ids=q('square-from').locator('option').all_text_contents()
     print('ids',ids)
     def pair(i,j):
      q('square-from').select_option(ids[i])
      q('square-toward').select_option(ids[j])
      value=q('square-status').inner_text()
      assert ids[i]+' → '+ids[j] in value and 'HELD' in value
      assert q('square-values').inner_text().count('inverse')==4
     pair(1,3)
     print(q('square-values').inner_text()[:300])
     q('square-reverse').click()
     assert ids[3]+' → '+ids[1] in q('square-status').inner_text()
     q('reciprocal').click()
     at(9,'B')
     pair(1,3)
     print(q('square-values').inner_text()[:300])
     for s in ['A','B']:
      q('reciprocal').click()
      at(9,s)
     for i in range(9,-1,-1):
      if i!=9:
       q('back').click()
       at(i,'B')
      for s in ['B','A']:
       if s=='A':
        q('reciprocal').click()
        at(i,s)
       for j in range(4):
        for k in range(4):pair(j,k)
       print(i,s,'16',q('nav-interval').inner_text()[:55])
      q('reciprocal').click()
      at(i,'B')
     for i in range(1,10):
      q('next').click()
      at(i,'B')
     q('return').click()
     page.wait_for_timeout(400)
     print('return', [a==z for a,z in zip(before,state())],q('sign').is_hidden())
     assert state()==before
     b.close()
if '--touch' in sys.argv:
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
     b=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
     page=b.new_page(viewport={'width':390,'height':844},has_touch=True)
     page.set_default_timeout(12000)
     page.on('pageerror',lambda x:print('error',str(x)[:130]))
     page.on('console',lambda x:print(x.text[:130]) if x.type=='error' else None)
     print(page.goto('http://127.0.0.1:4531/machine/at-rest').status)
     page.wait_for_timeout(3000)
     q=lambda x:page.locator('#ninth-course-'+x)
     root=page.locator('#at-rest')
     assert root.get_attribute('data-build')=='67655c21fcbde38c6eb39a59c536e2ec3118b738'
     def state():
      return [root.get_attribute('data-'+n) for n in ['standing','encompassing-context']]+[page.locator('#at-rest-aperture').get_attribute('data-view')]
     before=state()
     def at(i,s):
      page.wait_for_function('''([i,s])=>{let r=JSON.parse(document.querySelector("#ninth-course").dataset.reading||"null");return r?.ordinal===i&&r.chart===s}''',arg=[i,s],timeout=25000)
     q('open').tap()
     at(0,'A')
     assert q('back').is_disabled()
     q('card').select_option('9')
     at(9,'A')
     q('nav').locator('summary').click()
     assert q('nav-interval').is_visible() and q('nav-bearing').is_visible()
     assert '6.00 → 5.40' in q('nav-interval').inner_text()
     print('direct',q('nav-interval').inner_text(),q('nav-bearing').inner_text())
     assert q('next').is_disabled()
     q('square-relationing').locator('summary').tap()
     ids=q('square-from').locator('option').all_text_contents()
     print('ids',ids)
     def pair(i,j):
      q('square-from').select_option(ids[i])
      q('square-toward').select_option(ids[j])
      value=q('square-status').inner_text()
      assert ids[i]+' → '+ids[j] in value and 'HELD' in value
      assert q('square-values').inner_text().count('inverse')==4
     pair(1,3)
     print(q('square-values').inner_text()[:300])
     q('square-reverse').tap()
     assert ids[3]+' → '+ids[1] in q('square-status').inner_text()
     q('reciprocal').tap()
     at(9,'B')
     pair(1,3)
     print(q('square-values').inner_text()[:300])
     for s in ['A','B']:
      q('reciprocal').tap()
      at(9,s)
     print("present", [x is not None for x in before])
     q('back').tap()
     at(8,'B')
     assert 'DOWN THROUGH' in q('nav-interval').inner_text() and '5.40 → 4.80' in q('nav-interval').inner_text()
     print('back',q('nav-interval').inner_text())
     q('next').tap()
     at(9,'B')
     q('return').tap()
     page.wait_for_timeout(600)
     print('touch return',[a==z for a,z in zip(before,state())])
     assert state()==before
     b.close()
