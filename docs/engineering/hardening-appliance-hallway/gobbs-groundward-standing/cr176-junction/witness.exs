alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestNativeIII,
  AtRestRestep,
  AtRestTableGauge,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  OperativeAtRest,
  SameMaterialSource,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_junction_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_JUNCTION_PORT"))
scratch = System.fetch_env!("GOBBS_JUNCTION_SCRATCH")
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
  synthetic_restep: false,
  operative_stock: OperativeAtRest.prepare(build)
)

Application.put_env(app, Endpoint,
  Keyword.merge(Application.get_env(app, Endpoint),
    server: true,
    code_reloader: false,
    http: [ip: {127, 0, 0, 1}, port: port],
    url: [host: "127.0.0.1", port: port],
    check_origin: ["http://127.0.0.1:#{port}"]
  )
)

{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]
false = AtRestRestep.synthetic?()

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
  InauguralComingAboard.successor_prospect(native,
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
true = nil == AtRestTableGauge.treadmill_tick(nil, %{"distance" => 0, "velocity" => 0, "reverse" => false})

%{prepared: prepared, acquired: nil} = AtRestRestep.read(native, holding, nil)
"rooming:pretend/01/pocketing/02" = prepared.pocket
[0, 0] = prepared.address
0 = prepared.preceding

source = FurnishingSurface.read(native)
locative = AtRestNativeIII.locative_receipts(native)
frame = InauguralComingAboard.successor_candidate(native)
refuse = fn cards -> AtRestTableGauge.treadmill_course(cards, holding, "forward") end
nil = refuse.(native)
snapshot = row.()

resources = fn stored ->
  standing = stored.standing
  lane = standing["lanes"][standing["scope"]]
  current = TheatreStanding.current_turn(lane["cardMotor"])

  %{
    turn: (current && current["index"]) || 0,
    sequence: lane["cardMotor"]["sequence"],
    rooming: lane["roomingFashion"],
    receipt: current && current["reciprocalSuccession"],
    isolatedExtent: lane["isolatedExtent"],
    ordinaryResource: lane["cardMotor"]["ordinaryResource"],
    continuity: lane["continuity"],
    revision: stored.revision
  }
end

before = resources.(snapshot)
0 = before.turn
nil = before.receipt
nil = before.isolatedExtent

corners = prepared.plane["corners"]
inverse = fn point -> CardRelationings.native_point(CardRelationings.point(point, "B"), "B") end
residual =
  for p <- corners, {x, y} <- Enum.zip(p, inverse.(p)), reduce: 0 do
    out -> max(out, abs(x - y))
  end
true = residual < 1.0e-12

privately = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

privately.("browser-fixture.json", %{name: profile.name, build: build, sequence: before.sequence})

# Log the authoritative result only after both fresh browser contexts have returned.
done = Path.join(scratch, "browser-done.json")
result =
  Enum.reduce_while(1..900, nil, fn _, _ ->
    case File.read(done) do
      {:ok, encoded} -> {:halt, Jason.decode!(encoded)}
      {:error, :enoent} -> Process.sleep(300); {:cont, nil}
    end
  end)

true = is_map(result)
after_row = row.()
true = after_row == snapshot

privately.("native-readback.json", %{
  build: build,
  route: "/machine/at-rest",
  holding: holding,
  prepared: Map.take(prepared, [:pocket, :address, :preceding, :draft_revision, :reservation, :plane, :signed_corners, :mark_count, :head, :tail, :budget]),
  readOnlyApproach: %{
    registeredSeat: helical.seat,
    registeredEye: helical.eye,
    referenceSource: helical.source,
    locative: locative,
    nextCandidate: frame,
    originalPreparedHead: prepared.head
  },
  authoredFile: Map.take(file, ~w(id revision)),
  authoredMarks: source["authoredMarks"],
  proposedOpening: 2,
  consequenceEnabled: false,
  inverseResidual: residual,
  firstRefusal: "No acquired directed Road in the current TURN 0 Holding.",
  nativeGaugeStation: AtRestTableGauge.toy_station(),
  nativeGaugeArrival: nil,
  sourceComparisons: %{
    currentMaterial: nil,
    sameHoldingForwardCourse: nil,
    sameHoldingReverseCourse: nil,
    foreignHoldingCourse: nil,
    scrubOrStoppedTickWithoutCourse: nil,
    registeredHelicalGaugeBinding: nil
  },
  before: before,
  after: resources.(after_row),
  fullStandingEqual: true,
  browser: result
})

System.halt(0)
