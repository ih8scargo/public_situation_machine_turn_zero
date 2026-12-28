"""Station 31 synthetic Gallery replay. See Return for isolated fixture requirements."""
import os, subprocess, sys


cut='b7e4552842950934d77b4a62d1af6358d3deb4f6'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==cut
if '--fixture' not in sys.argv:
    raise SystemExit("Use --fixture only in a disposable migrated local dev database. Add --browser for connected readback.")
assert os.environ["PSM_DEV_DATABASE"] == os.environ["PSM_COMPOSITION_FIXTURE_DB"] == "psm_thirtieth_xxv_nav"
assert os.environ["PSM_DB_HOST"] == "127.0.0.1" and os.environ["PGPORT"] == "55731"
assert not os.getenv("PSM_CR058_FIXTURE_FILE")
fixture = r"""
alias PublicSituationMachineTurnZero.Grounding

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestReceivingCourse,
  AtRestNativeIII,
  InauguralComingAboard,
  RoomingFashion,
  FurnishingSurface,
  AtRestGoldRing
}

true = System.fetch_env!("PSM_DEV_DATABASE") == "psm_thirtieth_xxv_nav"
nil = System.get_env("PSM_CR058_FIXTURE_FILE")

true =
  PublicSituationMachineTurnZero.Repo.config()[:database] == System.fetch_env!("PSM_DEV_DATABASE")

Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture
profile = Fixture.profile()
cards = Grounding.diorama_standing(profile.token).cards
candidate = InauguralComingAboard.successor_candidate(cards)

{:ok, lock} =
  InauguralComingAboard.successor_prospect(
    cards,
    Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
  )

{:ok, _} =
  Fixture.event(profile.token, "inaugural_successor", %{
    "lock" => lock,
    "face" => "A",
    "expected_sequence" => cards["sequence"],
    "expected_holding" => "personal"
  })

{:ok, _, file} =
  Grounding.ordinary_resources(profile.token, "personal", ["garden"], "garden-notes", 0)

{:ok, c} =
  Fixture.event(profile.token, "ordinary_text", %{
    "turn" => "0",
    "text" => "Synthetic XXV Gallery witness",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

{:ok, read} = Grounding.rooming_fashion(profile.token, "personal", "read", nil)
frame = read["frame"]

req = %{
  "frame" => frame["identity"],
  "digest" => read["stringRevision"],
  "gallery_extent" => "0.04"
}

{:ok, r} = RoomingFashion.interpolation_read(frame, c, req)
g = r.gallery

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  FirstXtLineage,
  CardRelationings,
  TheatreStanding
}

first = FirstXtLineage.issuing_origin(c, "personal")
opening = %{holding: "personal", turn: 0, wedge: %{from_occasion: first["confirmation"]}}
native = AtRestNativeIII.read(c, AtRestNativeIII.initial())

for s <- ~w(B A) do
  closure = AtRestReceivingCourse.turn_zero_closure(c, opening, s)

  IO.inspect(
    {s, closure.status,
     Map.take(closure.tongue, [:from, :toward, :developed, :inverse_residual, :seat_residual]),
     AtRestGoldRing.card_purchase(native, s).state},
    label: "SIX"
  )
end

IO.inspect(
  Map.take(g, [
    :extent,
    :available,
    :phase,
    :turn,
    :room,
    :pocket,
    :address,
    :output,
    :bearing,
    :preceding_purchase
  ]),
  label: "GAL"
)

IO.inspect({g.charts["B"].route, g.charts["B"].wall.contact}, label: "PATH")

alias PublicSituationMachineTurnZero.Architecture.{
  HeadTailRegistration,
  ProjectioningManifold,
  AtRestFiveStations,
  CardThreshold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, dot: 2, scale: 2]
plan = FurnishingSurface.ordinary_proposal(c)
{:ok, viewed, appointment} = FurnishingSurface.gallery_extent(plan, 0.04)
road = FurnishingSurface.road_registration(viewed)
head = HeadTailRegistration.read(viewed, road, TheatreStanding.current_turn(c))
true = appointment.originating_road == FurnishingSurface.road_registration(plan)["registration"]

true =
  g.source["revision"] == req["digest"] and r.term == req["digest"] and
    r.custody["term"] == req["digest"]

true = r.custody["authoredSource"] == FurnishingSurface.read(c)["draftSource"]

true =
  g.frame == frame["identity"] and g.pocket == plan["pocket"] and g.address == plan["address"]

true = g.mounted == nil and g.material_effect == :none and r.acquired == nil
true = r.road["registration"] == road["registration"]

for bad <- [
      %{req | "frame" => "wrong"},
      %{req | "digest" => "stale"},
      %{req | "gallery_extent" => "-0.1"},
      %{req | "gallery_extent" => "1"}
    ] do
  {:error, _} = RoomingFashion.interpolation_read(frame, c, bad)
end

{:error, _} = Grounding.rooming_fashion(profile.token, "foreign", "read", nil)
{:error, _} = AtRestRestep.interpolation_read(c, "foreign", {:gallery, 0.04}, frame)
{:error, _} = AtRestRestep.interpolation_read(cards, "personal", {:gallery, 0.04}, frame)

for e <- [0, g.available] do
  {:ok, _, _} = FurnishingSurface.gallery_extent(plan, e)
end

%{status: :held} = AtRestReceivingCourse.turn_zero_closure(c, %{opening | turn: 1}, "B")
%{status: :held} = AtRestReceivingCourse.turn_zero_closure(c, %{opening | holding: "other"}, "B")

%{status: :held} =
  AtRestReceivingCourse.turn_zero_closure(c, %{opening | wedge: %{from_occasion: 0}}, "B")

glass = AtRestGlass.read(c)

IO.inspect(
  {glass.body.voice, head["carrier"]["identity"], head["carrier"]["nativeToes"],
   head["carrier"]["projectedToes"], r.purchasing},
  label: "VOICE"
)

IO.inspect(
  {first["pocket"], plan["plane"]["basis"], head["receiving"]["finite"],
   head["tail"]["direction"]},
  label: "RECEIVE"
)

for s <- ~w(B A) do
  sign = &CardRelationings.point(&1, s)
  face = Enum.map(plan["plane"]["corners"], sign)
  x = sign.(head["tail"]["from"])
  y = sign.(head["tail"]["point"])
  d = sub(y, x)
  %{normal: n} = ProjectioningManifold.finite_basis(face)
  inc = ProjectioningManifold.incidence(face, x, d)
  rev = ProjectioningManifold.incidence(face, y, scale(d, -1))
  check = fn a, b -> true = abs(a - b) < 1.0e-12 end
  true = inc.inside and rev.inside
  check.(inc.parameter, 1)
  check.(rev.parameter, 0)
  check.(inc.signed, -rev.signed)
  Enum.each(inc.uv, &check.(&1, 0.5))
  short = ProjectioningManifold.incidence(face, x, scale(d, 0.5))
  check.(short.parameter, 2)
  wrong = ProjectioningManifold.incidence(face, x, scale(d, -1))
  check.(wrong.parameter, -1)
  nil = ProjectioningManifold.incidence(face, x, sub(x, x))
  %{rows: rows, committed_extent: nil} = AtRestFiveStations.prospective_framing(s)
  IO.inspect(Enum.map(rows, & &1.ordinate), label: "Framing")
  basis = g.charts[s].route
  true = Enum.reverse(basis) == g.charts[s].return
  true = Enum.reverse(g.charts[s].ninth.forward) == g.charts[s].ninth.reverse
  closure = AtRestReceivingCourse.turn_zero_closure(c, opening, s)
  true = Enum.reverse(closure.tongue.ordered_path) == closure.tongue.return_path
  nil = closure.tongue.engagement
  true = closure.tongue.inverse_residual < 1.0e-12
  axes = if s == "B", do: r.custody["receiver"]["frameB"]["basis"], else: plan["plane"]["basis"]

  for p <-
        [x, y, closure.seat, closure.tongue.from] ++
          face ++
          Enum.map(
            glass.body.voice ++ head["carrier"]["nativeToes"] ++ head["carrier"]["projectedToes"],
            sign
          ) do
    local = CardThreshold.chart(p, hd(face), axes)
    returned = CardThreshold.resolve(local, hd(face), axes)
    Enum.zip_with(p, returned, check)
    if p == closure.tongue.from, do: IO.inspect(local, label: "SIX in plane")
  end

  IO.inspect({s, x, y, face, n, dot(n, sub(x, hd(face))), dot(n, sub(y, hd(face))), inc, rev},
    label: "ORDER"
  )
end

{:ok, owner_state} = Grounding.read(profile.token)

{:ok, again} =
  Grounding.rooming_fashion(profile.token, "personal", {:interpolation_read, req}, nil)

true = again.gallery == g
foreign = Fixture.profile()

{:error, _} =
  Grounding.rooming_fashion(foreign.token, "personal", {:interpolation_read, req}, nil)

{:ok, ^owner_state} = Grounding.read(profile.token)

true =
  AtRestNativeIII.locative_receipts(cards).first == AtRestNativeIII.locative_receipts(c).first

true = cards["traversaling_purchase"] == c["traversaling_purchase"]
nil = TheatreStanding.current_turn(c)
true = g.output.particular == 0.04 and g.output.projected == g.output.return
true = g.extent == 0.04 and g.output.inverse_residual == 0.0
true = g.preceding_purchase == nil and r.purchasing.contact

true =
  first["pocket"] == "rooming:pretend/01/pocketing/01" and
    g.pocket == "rooming:pretend/01/pocketing/02"

IO.puts("REPLAY=" <> profile.name <> " " <> req["digest"])
"""
out = subprocess.run(["mix","run","--no-compile","-e",fixture],capture_output=True,text=True,check=True)
name,digest = next(line[7:].split() for line in out.stdout.splitlines() if line.startswith("REPLAY="))
print("Native SIX, ordered face, inverse and ownership checks passed")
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
        def state():
            return [root.get_attribute('data-'+key) for key in ['standing','encompassing-context']]+[page.locator('#at-rest-aperture').get_attribute('data-view')]
        page.locator("#steward-profile > summary").click()
        page.locator("#profile_name").fill(name)
        page.locator("#profile_password").fill("synthetic-private-passphrase")
        page.locator('#steward-credentials button[value="return"]').click()
        page.locator(".phx-connected #steward-authenticated").wait_for(state="attached")
        page.locator("#at-rest-aperture[data-view]").wait_for()
        page.wait_for_timeout(800)
        def open_details(d):
            if not d.evaluate('e=>e.open'): d.locator(':scope > summary').click()
        loc=page.locator
        open_details(loc('#at-rest-things'))
        loc('#at-rest-thing-list [data-thing="ninth-perch"]').click()
        loc('#at-rest-aperture[data-selected="ninth-perch"]').wait_for()
        open_details(loc('#at-rest-conjoint'))
        loc('#at-rest-conjoint[data-chart="A"]').wait_for()
        panel=loc('#at-rest-rooming-fashion')
        before=state()
        open_details(panel)
        loc('[data-rooming-fashion="one"]:enabled').wait_for()
        open_details(loc('[data-rooming-measuring]'))
        val=loc('[data-rooming-measure-values]')
        val.locator('dt').first.wait_for()
        amt=loc('[data-rooming-gallery-extent]')
        status=loc('[data-rooming-measure-status]')
        for s in ['B','A']:
            loc('[data-rooming-measure-chart]').select_option(s)
            amt.fill('0.04')
            amt.press('Enter')
            val.get_by_text('THREE · COB OUT-Reading-Menting').wait_for()
            bearings=set()
            for way in ['forward','reverse','downward']:
                loc('[data-rooming-gallery-direction]').select_option(way)
                lines=val.inner_text().splitlines()
                j=lines.index("TWO · YT TOWARD YT Return")
                bearings.add(lines[j+1])
                print(s,way,lines[j+1])
                assert "3.358600686" in lines[j+3] and "0.040000" in lines[j+7]
                assert "pocketing/02" in lines[j+5]
                assert digest in lines[j+7] and 'prospective' in lines[j+7]
            assert len(bearings)==3
            print(lines[j+3])
            amt.fill('1')
            loc('[data-rooming-gallery-preview]').click()
            status.get_by_text("The EX-TENT must be within",exact=False).wait_for()
            print(status.inner_text())
            assert 'THREE · COB OUT-Reading-Menting' not in val.inner_text()
        loc('[data-rooming-fashion="return"]').click()
        page.wait_for_timeout(600)
        print('return',[a==b for a,b in zip(before,state())])
        assert before==state() and all(before)
        browser.close()
