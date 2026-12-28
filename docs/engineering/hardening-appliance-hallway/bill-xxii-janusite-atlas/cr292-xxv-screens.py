"""Clean Gobbs 90b334fa, MIX_ENV=test with dedicated migrated PSM_TEST_DATABASE=psm_thirtieth_xxv_screens, matching PSM_COMPOSITION_FIXTURE_DB and isolated Cabinet. Optional --browser requires local synthetic profile STATION31_FIXTURE_NAME on 4531."""
import json, subprocess, sys
import numpy as np

cut='90b334fa3e5246289702e90124b3743e15460c35'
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
            assert q('card').locator('option').count()==10
            expand("datum")
            assert "View "+s in q("datum-reading").inner_text()
            assert "Bodily COB" in q("datum-reading").inner_text()
            for i in [5,2,3,6,9]:
                q('card').select_option(str(i))
                at(i,s)
                print(s,i,q('direction').text_content()[:120])
                if i==5:
                    expand("fifth")
                    assert "finite passage refused" in q("fifth-reading").inner_text()
                    print(q("fifth-reading").inner_text()[:630])
                if i in (5,9):
                    expand('stanchion')
                    page.wait_for_function('s=>document.querySelector("#ninth-course-stanchion-standing").textContent.startsWith(s+" ·")',arg=s)
                    print(q('stanchion-standing').inner_text())
                    assert q('stanchion-letter').locator('option').count()==25
                    q('stanchion-letter').select_option(index=12)
                    page.wait_for_timeout(650)
                    print(q('stanchion-comparisons').inner_text()[:250])
            expand('approach')
            for target in ['two','monitor','flat','inscribed']:
                q('square').select_option(target)
                q('toward').click()
                status=q('approach-status').inner_text
                assert 'Begin FROM' in status()
                for action in ['from','through','toward']:
                    q(action).click()
                    assert ' · '+action.upper()+' · ' in status()
                    if action=='through' and s=='B':
                        q('material').click()
                        assert 'B requires its receipt' in status()
                print(target,status()[:245])
                q('restore').click()
            q('card').select_option('0')
            at(0,s)
        q('return').click()
        page.wait_for_timeout(700)
        assert before==state() and all(before)
        print('restored')
        browser.close()

# Dedicated migrated disposable test DB only, Ecto sandbox rollback.
import os
assert os.environ['PSM_TEST_DATABASE']=='psm_thirtieth_xxv_screens'
probe=r"""
alias PublicSituationMachineTurnZero.{Repo,Grounding}
alias PublicSituationMachineTurnZero.Architecture.{AtRestGlass,AtRestRegarding,AtRestHarbor,CardMotor,
 CardThreshold,CardRelationings,Computatorium,FurnishingSurface,NinthPerch,ProjectioningManifold,
 TransverseCircuit,NeedleMixingRegarding,TheatreStanding,AtRestStringing}
alias PublicSituationMachineTurnZero.Workshop.RailRecovery
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2]
Application.put_env(:public_situation_machine_turn_zero,:dev_routes,true)
:ok = Ecto.Adapters.SQL.Sandbox.checkout(Repo)
[b,a,control] = for _ <- 1..3 do
  id = Ecto.UUID.generate()
  {:ok, folder} = Grounding.open_personal(id,:ft)
  {:ok, c} = Grounding.card_event(id,:ft,"ordinary_aboard",%{},CardMotor.initial())
  {id,folder["id"],c}
end
results = for {{id,h,c},{other,foreign,_}} <- [{b,control},{a,control}] do
  point = %{"action"=>"point","along"=>0,"pivot"=>25,"address"=>[0,0],
    "occasion"=>FurnishingSurface.ordinary_occasion(c),"expected_holding"=>h}
  act = fn who, data -> Grounding.card_event(who,:ft,"ordinary_regarding",data,c) end
  {:ok, original} = Grounding.read(id)
  {:ok, before} = Grounding.read(other)
  true = h == foreign
  reply = act.(other,point)
  {:ok, changed} = Grounding.read(other)
  if id == elem(b,0) do
    {:ok,_} = reply
    true = before != changed
  else
    {:error,_} = reply
    true = before == changed
  end
  {:ok, ^original} = Grounding.read(id)
  {:error,_} = act.(id,%{point|"expected_holding"=>"unmatched"})
  {:error,_} = act.(id,%{point|"address"=>[99,0]})
  {:error,_} = act.(id,%{point|"pivot"=>91})
  {:error,_} = act.(id,%{point|"occasion"=>"stale"})
  {:ok, sight} = act.(id,point)
  {:error,_} = act.(id,point)
  draft = %{"text"=>"XXV synthetic","turn"=>"0","expected_holding"=>h,
    "expected_occasion"=>FurnishingSurface.ordinary_occasion(sight)}
  write = fn data -> Grounding.card_event(id,:ft,"ordinary_text",data,sight) end
  {:error,_} = write.(%{draft|"turn"=>"1"})
  {:error,_} = write.(%{draft|"text"=>String.duplicate("x",4097)})
  {:error,_} = write.(Map.put(draft,"expected_sequence",-1))
  {:ok, written} = write.(draft)
  {:ok, elected} = Grounding.card_event(id,:ft,"ordinary_square",%{"index"=>3,"expected_holding"=>h},written)
  p = FurnishingSurface.ordinary_proposal(elected)
  true = p["draftDigest"] == FurnishingSurface.digest(draft["text"])
  true = TheatreStanding.current_turn(c) == TheatreStanding.current_turn(elected)
  true = c["traversaling_purchase"] == elected["traversaling_purchase"]
  false = AtRestStringing.authorized?(elected,"unmatched")
  %{proposal: Map.take(p,~w(from pocket address bearing bearingSource apertureOffice)),
    center: p["plane"]["center"],basis: p["plane"]["basis"],ready: FurnishingSurface.ordinary_ready?(elected,p),
    alternate: is_map(FurnishingSurface.proposal(elected)),authorized: AtRestStringing.authorized?(elected,h)}
end
:ok = Ecto.Adapters.SQL.Sandbox.checkin(Repo)
# Reuse the unmodified inherited setup and command helpers from ConjointDioramaTest.
defmodule Station31Trial do
  import ExUnit.Assertions
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor,CardThreshold,TheatreStanding,TraversalingPurchase,FurnishingSurface}
  def compare do
    start = inherited()
    draft = run(start,"surface_text",%{"text"=>"Synthetic XXV","turn"=>"11"})
    for {h,axis,value} <- [{"foreign","across",0.25},{"test","out",0.25},{"test","across",1.0001}] do
      {:error,_} = CardMotor.command(draft,:ft,"surface_extent",%{"holding"=>h,"axis"=>axis,"pair"=>"out-up","value"=>value})
    end
    trial = draft |> run("surface_pair",%{"pair"=>"up-across"})
      |> run("surface_extent",%{"axis"=>"out","pair"=>"up-across","value"=>0.25})
      |> run("surface_pair",%{"pair"=>"across-out"})
      |> run("surface_extent",%{"axis"=>"up","pair"=>"across-out","value"=>0.5})
      |> run("surface_square",%{"index"=>3}) |> run("take_seat") |> run("puff_seat")
    other = run(trial,"surface_order",%{"order"=>"out-up"})
    for state <- [trial,other] do
      true = TheatreStanding.current_turn(start) == TheatreStanding.current_turn(state)
      true = TraversalingPurchase.course(start) == TraversalingPurchase.course(state)
      [b,a] = for s <- ~w(B A), do: FurnishingSurface.presentation(state,s)
      true = b.preview == a.preview
      true = b.preview.anchored["return"] == b.preview.plane["needle"]["pin"]
      [Map.take(b.marks,~w(four five)),Map.take(a.marks,~w(four five)),b.proposal["tablePath"],b.preview.surface["bearing"]]
    end
  end
  defp inherited do
    [first, second] = CardThreshold.source()["pockets"]

    setup =
      CardMotor.initial()
      |> Map.put("developed_pretend", true)
      |> run("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
      |> run("take_seat")

    cards =
      [first, second]
      |> Stream.cycle()
      |> Enum.take(9)
      |> Enum.reduce(setup, fn pocket, acc ->
        acc |> run("puff_seat") |> run("elect_pocket", %{"id" => pocket["key"]}) |> open()
      end)
      |> run("fashion", %{"text" => "Inherited work.", "door" => "ROOMING/01"})
      |> run("regard_posture", %{"posture" => "CLASPING"})

    id = cards["piece"]["id"]

    cards
    |> run("stage_clasped", %{"id" => id})
    |> run("puff_seat")
    |> run("elect_pocket", %{"id" => second["key"]})
    |> open()
    |> run("take_receiving_purchase", %{"id" => id})
    |> run("puff_seat")
    |> run("elect_pocket", %{"id" => first["key"]})
    |> open()
    |> run("leave_seat")
  end
  defp opening(cards) do
    %{
      "id" => cards["pocket"]["key"],
      "preceding" => TheatreStanding.current_turn(cards)["index"],
      "holding" => "test"
    }
  end

  defp open(cards) do
    data =
      Map.put(
        opening(cards),
        "preceding",
        TraversalingPurchase.index(TraversalingPurchase.course(cards))
      )

    run(cards, "open_pocket", data)
  end

  defp run(cards, operation, data \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "test"))

    next
  end
end
table = Computatorium.registration().optics.structural_table
five = NinthPerch.read().optics.five_control.from
four = Enum.zip_with(table,five,fn a,b -> a+(b-a)/1.5 end)
w = AtRestHarbor.four_reference([five,four,table])
stock = Enum.find(RailRecovery.apparatus(),&(&1.id=="RE-STEP-Wall-FOUR"))
glass = AtRestGlass.read(CardMotor.initial())
slate = CardThreshold.source()["slate"]
bounds = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]
faces = for {name,[[x,y,z],[u,v,q]]} <- [{"glass",glass.glass.bounds},{"monitor",bounds}],
  depth <- [z,q], do: [name,[[x,y,depth],[u,y,depth],[u,v,depth],[x,v,depth]]]
faces = [["slate",Enum.take(hd(slate["native"]),4)],["witness",Enum.take(slate["squareWitness"],4)],
  ["datum",ProjectioningManifold.reliable()["monitor"]["corners"]]] ++ faces
rows = for chart <- ~w(B A) do
  %{relations: rels,mounting: nil,material_effect: :none} = CardRelationings.square_office_binding(chart)
  16 = length(rels)
  sign = &CardRelationings.point(&1,chart)
  eye = sign.(glass.eye.from)
  aim = sign.(PublicSituationMachineTurnZero.Architecture.CivicInstrument.source()["cross"]["point"])
  hits = for [name,face] <- faces do
    corners = Enum.map(face,sign)
    [name,corners,ProjectioningManifold.incidence(corners,eye,sub(aim,eye)),
      ProjectioningManifold.incidence(corners,aim,sub(eye,aim)),
      ProjectioningManifold.incidence(corners,eye,sub(sign.([3,1.63,-1]),eye))]
  end
  %{hits: hits,eye: eye,aim: aim,five: FurnishingSurface.fifth_projection(chart),
    terminal: NeedleMixingRegarding.terminal_orientation(chart),standing: AtRestRegarding.standings(chart)}
end
alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach
initial = ResponsiveApproach.initial()
for address <- ~w(gallery stage human-consoling cob-consoling flat-ninth table) do
  next = ResponsiveApproach.command(initial,"surface-address",%{"address"=>address})
  ^address = next.surface_address
  ^next = ResponsiveApproach.command(next,"surface-address",%{"address"=>"not-a-station"})
end
false = NinthPerch.read().optics.five_control.through
IO.puts(Jason.encode!([ProjectioningManifold.reliable()["staging"],Station31Trial.compare(),results,w,stock.half,TransverseCircuit.longhouse_wall(),rows,
 ProjectioningManifold.one_tenth()["projected"],ProjectioningManifold.one_tenth()["mapped"],Computatorium.ninth_join().signed_direction]))
"""
values=subprocess.check_output(['mix','run','--no-compile','-e',probe],text=True).splitlines()[-1]
stage,trial,results,w,half,wall,rows,projected,mapped,down=json.loads(values)
print(trial)
print(results,w,half,wall,projected,mapped,down)
for row in rows:
    print(row['eye'],row['aim'],row['five'])
    for name,c,h,rev,miss in row['hits']:
        print(name,c[0],h,miss['uv'])
from numpy.linalg import norm
def check(a,b):
    np.testing.assert_allclose(a,b,atol=1e-12,rtol=0)
R=np.array([[1,0,0],[0,0,1],[0,-1,0]])
O=np.array([3,5.02,.4])
def B(p): return np.array(p)@R.T+O
def rotate(x,u,t):
    x,u=np.array(x),np.array(u)
    return x*np.cos(t)+np.cross(u,x)*np.sin(t)+u*np.dot(u,x)*(1-np.cos(t))
d=np.pi/4
check(trial[0][2][-1],trial[1][2][-1])
assert norm(np.subtract(trial[0][3],trial[1][3]))>.1
for b,a,_,_ in trial:
    for key in ['four','five']:
        check(B(a[key]),b[key])
        check((b[key]-O)@R,a[key])
for result in results:
    assert result['ready'] and not result['alternate'] and not result['authorized']
    check(result['basis']@np.array(result['basis']).T,np.eye(3))
    check((B(result['center'])-O)@R,result['center'])
assert w['center']['inside'] and not w['off_face']['inside']
check(w['inverse_residual'],0)
check(w['off_face']['uv'],[1.0625,.5])
check(half,[.8,1,.05])
check(wall['face']['extent'],.9)
check(rotate(np.subtract(*projected[::-1]),[1,0,0],-d),np.subtract(*mapped[::-1]))
for row in rows:
    f=row['five']
    axis=f['axis']
    check(f['angle'],d)
    u=rotate(f['outward'],axis,d)
    check(u*norm(f['offset']),f['offset'])
    check(rotate(u,axis,-d),f['outward'])
    check(rotate(u,axis,d),rotate(f['outward'],axis,2*d))
    t=row['terminal']
    assert t['angular_interchange']=='refused'
    start=t['roll']['start']
    for x,y in zip(start,t['roll']['toward']):
        check(rotate(x,start[2],np.pi),y)
        check(rotate(y,start[2],-np.pi),x)
    for face in row['standing']:
        for k in ['from','toward','interior']:
            assert face[k]['hit']['inside']
        assert not face['through']['hit']['inside']
        for ref in face['correspondence']: check(ref['inverse'],0)
    for j,(name,c,h,rev,miss) in enumerate(row['hits']):
        check(h['parameter']+rev['parameter'],1)
        check(h['signed'],-rev['signed'])
        check(h['uv'],rev['uv'])
        check(h['point'],rev['point'])
        assert h['inside']==rev['inside']==(name!='datum')
        assert miss['inside']==(name in ['monitor','datum'])
        assert (0<=h['parameter']<=1)==(j!=6)
        if row is rows[0]:
            check(c,B(rows[1]['hits'][j][1]))
            check(h['point'],B(rows[1]['hits'][j][2]['point']))
    _,c,h,_,_=row['hits'][4]
    check(h['point']-np.mean(c,axis=0),[0,0,.009625] if row is rows[0] else [0,-.009625,0])

for sign in [B,lambda p:np.array(p)]:
    p,q,_,s=sign(stage['corners'])
    basis=np.array([q-p,s-p])/stage['extent']
    local=(sign(wall['face']['corners'])-p)@basis.T/stage['extent']
    assert np.all((local>0)&(local<1))
    n=np.cross(*basis)
    gap=(sign(wall['face']['corners'])-p)@n
    check(gap,-.9/np.sqrt(2))
    check(p+stage['extent']*local@basis+gap[:,None]*n,sign(wall['face']['corners']))
    eye=sign([3,1.63,-3])
    ray=sign([3,2.4,-1])-eye
    corner=sign(wall['face']['corners'][0])
    t=((corner-eye)@n)/(ray@n)
    uv=(eye+t*ray-corner)@basis.T/.9
    assert 0<t<1 and uv[1]<0
    print('Wall separation, aimed t uv',gap[0],t,uv)
    print('Wall in Stage',local)
    cw=sign(w['face'])
    normal=np.cross(cw[1]-cw[0],cw[3]-cw[0])
    normal=normal/norm(normal)
    print('carried dot stage',normal@np.cross(*basis))
    check(np.mean(cw,axis=0),sign(w['center']['point']))
print('passed')
