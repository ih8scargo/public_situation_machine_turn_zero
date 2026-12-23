alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestTableGauge,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  OperativeAtRest,
  SameMaterialSource,
  SeamContacts,
  CardThreshold,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr178_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_ROAD_PORT"))
scratch = System.fetch_env!("GOBBS_ROAD_SCRATCH")
true = Path.type(scratch) == :absolute and File.dir?(scratch)
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
File.mkdir_p!(System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT"))
System.delete_env("PSM_CR058_FIXTURE_FILE")

{:ok, _} = Application.ensure_all_started(:crypto)

Application.put_env(app, :private_machine,
  database: database,
  port: port,
  build: build,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2,
  operative_stock: OperativeAtRest.prepare(build)
)

Application.put_env(
  app,
  Endpoint,
  Keyword.merge(Application.get_env(app, Endpoint),
    server: true,
    watchers: [],
    code_reloader: false,
    http: [ip: {127, 0, 0, 1}, port: port],
    url: [host: "127.0.0.1", port: port],
    check_origin: ["http://127.0.0.1:#{port}"]
  )
)

{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]
true = AtRestRestep.synthetic?()

Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

profile = Fixture.profile()
holding = "personal"
owner = profile.token
{:ok, identity} = CoStewardingProfile.owner(owner)
cards = fn -> Grounding.diorama_standing(owner).cards end
row = fn -> Repo.get!(Standing, identity, log: false) end

native = cards.()

{:ok, elected} =
  InauguralComingAboard.successor_prospect(
    native,
    Map.merge(InauguralComingAboard.successor_candidate(native), %{
      "address" => [0, 0],
      "placement" => "from-within"
    })
  )

{:ok, _} =
  Fixture.event(owner, "inaugural_successor", %{
    "lock" => elected,
    "face" => "A",
    "expected_sequence" => native["sequence"],
    "expected_holding" => holding
  })

{:ok, _, file} = Grounding.ordinary_resources(owner, holding, ["garden"], "garden-notes", 0)

{:ok, _} =
  Fixture.event(owner, "ordinary_text", %{
    "turn" => "0",
    "text" => "Standing A",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

{:ok, _} = AtRestRestep.regard(owner, cards.(), holding, 9)
native = cards.()
nil = TheatreStanding.current_turn(native)
nil = SameMaterialSource.read(native)
nil = AtRestTableGauge.treadmill_course(native, holding, "forward")
nil = AtRestTableGauge.treadmill_course(native, holding, "reverse")
nil = AtRestTableGauge.treadmill_course(native, "foreign", "forward")
helical = HelicalNext.reference()
nil = helical.gauge_station_binding

true =
  nil ==
    AtRestTableGauge.treadmill_tick(nil, %{"distance" => 0, "velocity" => 0, "reverse" => false})

%{prepared: prepared, acquired: nil} = AtRestRestep.read(native, holding, nil)
"rooming:pretend/01/pocketing/02" = prepared.pocket
true = prepared.address == [0, 0]
0 = prepared.preceding

source = FurnishingSurface.read(native)

write = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

await = fn name ->
  path = Path.join(scratch, name)

  Enum.reduce_while(1..1200, nil, fn _, _ ->
    case File.read(path) do
      {:ok, encoded} ->
        {:halt, Jason.decode!(encoded)}

      {:error, :enoent} ->
        Process.sleep(300)
        {:cont, nil}
    end
  end) || raise "Timed out waiting for #{name}"
end

initial = row.()
0 = prepared.preceding
nil = TheatreStanding.current_turn(cards.())
write.("browser-fixture.json", %{name: profile.name, build: build, sequence: native["sequence"]})

%{"refusal" => "Recover the signed Road or Return from the current tick."} =
  early = await.("browser-before.json")

^initial = row.()

# The browser sign-in replaced the staging credential. Re-enter the same profile for
# native filing, then let the browser re-authenticate after the saved Road is ready.
{:ok, owner} =
  CoStewardingProfile.authenticate(profile.name, "synthetic-private-passphrase",
    preserve_standing: true
  )

{:ok, ^identity} = CoStewardingProfile.owner(owner)
cards = fn -> Grounding.diorama_standing(owner).cards end
^initial = row.()

operate = fn action, extra ->
  {:ok, room} = Grounding.rooming_fashion(owner, holding, "read", nil)

  Grounding.rooming_operation(
    owner,
    :ft,
    holding,
    nil,
    Map.merge(
      %{"action" => action, "frame" => room["frame"]["identity"], "expected" => room["revision"]},
      extra
    )
  )
end

for locality <- ~w(one two) do
  {:ok, read} = Grounding.rooming_fashion(owner, holding, "read", nil)
  {:ok, _} = operate.("save", %{"locality" => locality, "digest" => read["stringRevision"]})
end

{:ok, saved} = Grounding.rooming_fashion(owner, holding, "read", nil)

{:ok, staged} =
  operate.("pending", %{"locality" => "two", "draft" => saved["record"]["two"]["id"]})

pending = staged["record"]["pending"]
head = pending["headComputation"]
nil = TheatreStanding.current_turn(cards.())
{:ok, reloaded} = Grounding.rooming_fashion(owner, holding, "read", nil)
^pending = reloaded["record"]["pending"]

{:ok, elected} =
  operate.("elect", %{"pending" => pending["id"], "receiver" => pending["preparedReceiver"]})

election = elected["record"]["election"]
tail = election["tailComputation"]
true = tail["headComparison"] == head["comparisonReceipt"]
nil = TheatreStanding.current_turn(cards.())
{:ok, lock} = AtRestRestep.lock(owner, cards.(), holding)
current = cards.()
nil = AtRestTableGauge.treadmill_course(current, holding, "forward")
gesture = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
{:ok, _} = AtRestRestep.sweep(owner, current, holding, lock, gesture)
acquired_row = row.()
acquired_cards = cards.()
%{"index" => 1, "ship" => ^holding} = acquired_turn = TheatreStanding.current_turn(acquired_cards)
receipt = acquired_turn["reciprocalSuccession"]
true = receipt["savedRooming"]["head"] == head["comparisonReceipt"]
true = receipt["savedRooming"]["authoredRevision"] == prepared.draft_revision
true = receipt["headTail"]["head"]["projected"]["toward"] == receipt["headTail"]["tail"]["point"]
%{"opening" => 2, "issued" => 1, "remaining" => 1} = receipt["isolatedExtent"]
{:error, _} = AtRestRestep.sweep(owner, acquired_cards, holding, lock, gesture)
^acquired_row = row.()

%{"path" => road_path, "registration" => road_revision} =
  road = FurnishingSurface.acquired_road(acquired_turn)

course = AtRestTableGauge.treadmill_course(acquired_cards, holding, "forward")
^road_revision = course.source.road_revision
nil = AtRestTableGauge.treadmill_course(acquired_cards, "foreign", "forward")

write.("road-ready.json", %{
  turn: 1,
  sequence: acquired_cards["sequence"],
  roadRevision: road_revision
})

%{"tick" => tick} = browser = await.("browser-after.json")
^acquired_row = row.()
^road_revision = tick["source"]["road_revision"]
1 = tick["source"]["turn"]
^holding = tick["source"]["holding"]
nil = tick["station_arrival"]
true = tick["realized"]["displacement"] > 0

effective = [tick["road_pose"]["origin"], tick["realized_pose"]["origin"]]
gauge = tick["gauge_pose"]
true = gauge["section"] == AtRestTableGauge.gauge().section
basis = Enum.map(~w(tangent side up), &Map.fetch!(gauge, &1))

compare = fn path ->
  a = SeamContacts.finite_course(gauge["section"], path, "A")
  b = SeamContacts.finite_course(gauge["section"], path, "B")

  true = abs(a["nearest"].residual - b["nearest"].residual) < 1.0e-12

  for field <- [:from, :toward, :point, :closest] do
    native_point = CardRelationings.native_point(b["nearest"][field], "B")
    true = norm(sub(a["nearest"][field], native_point)) < 1.0e-12
  end

  separation = sub(a["nearest"].point, a["nearest"].closest)
  %{a: a, b: b, signedGaugeOffset: CardThreshold.chart(separation, [0, 0, 0], basis)}
end

effective_comparison = compare.(effective)
filed_comparison = compare.(road_path)
true = effective_comparison.a["distinctContacts"] == 0
true = effective_comparison.a["nearest"].residual > 0

write.("evidence.json", %{
  build: build,
  holding: holding,
  before: %{
    turn: 0,
    sequence: native["sequence"],
    pavement: prepared.pocket,
    address: prepared.address,
    authored: Map.take(source["authoredMarks"], ~w(revision count)),
    gauge: early
  },
  orderedAcquisition: %{
    head: Map.take(head, ~w(comparisonReceipt roomingFrame authoredRevision)),
    tail: Map.take(tail, ~w(headComparison point projected)),
    lock: "native lock consumed by the upper Monitor sweep",
    savedRooming: receipt["savedRooming"],
    receipt: Map.take(receipt, ~w(turn revision isolatedExtent)),
    replayRefused: true
  },
  road: Map.take(road, ~w(registration developed path)),
  gauge: browser,
  effectiveInterval: effective_comparison,
  wholeAcquiredRoad: filed_comparison,
  fullStandingEqualAfterGauge: true,
  helicalGaugeStationBinding: helical.gauge_station_binding
})
