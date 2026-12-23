alias PublicSituationMachineTurnZero.Repo

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestDocenting,
  AtRestRestep,
  AtRestScene,
  CardRelationings,
  ClaspedSections,
  ContinuityProduction,
  FurnishingSurface,
  HelicalNext,
  OperativeAtRest,
  ResponsiveApproach,
  SeventhReference,
  StandingLandinging,
  TerminalBearinging,
  TraversalingPurchase,
  TwoZeroLocalities,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Grounding.Standing
alias PublicSituationMachineTurnZeroWeb.Endpoint

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [dot: 2, norm: 1, scale: 2, sub: 2]

app = :public_situation_machine_turn_zero
scratch = System.fetch_env!("GOBBS_LINE_SCRATCH")
port = String.to_integer(System.fetch_env!("GOBBS_LINE_PORT"))
true = File.dir?(scratch)
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
"897b04f660e37d99ee05ad5ded0bf4c4739d99ea" = build

Application.put_env(
  app,
  Endpoint,
  Keyword.merge(Application.fetch_env!(app, Endpoint),
    server: true,
    watchers: [],
    code_reloader: false,
    check_origin: ["http://127.0.0.1:#{port}"],
    http: [ip: {127, 0, 0, 1}, port: port],
    url: [host: "127.0.0.1", port: port]
  )
)

# Reuse the sealed Tail B fixture. It witnesses the missing saved receiver
# refusal before the actual second /02 election and preserves the visitor at TURN 0.
{_, prior} = Code.eval_file(System.fetch_env!("EARLINE_CR189_REPLAY"))

Application.put_env(
  app,
  :private_machine,
  Keyword.merge(Application.fetch_env!(app, :private_machine),
    port: port,
    build: build,
    operative_stock: OperativeAtRest.prepare(build)
  )
)

{:ok, _} = Application.ensure_all_started(app)
true = AtRestRestep.synthetic?()
runtime = prior[:witness]
cards = runtime[:cards]
holding = runtime[:holding]
old_b = prior[:b_cards]
old_a = prior[:a_cards]
foreign = prior[:b]
issuer = prior[:a]
nil = ContinuityProduction.source_line(old_a, holding, "B", foreign.token, nil)
nil = TerminalBearinging.read(old_b)

%{terminal: %{"turn" => 1}, head: %{"turn" => 2}, mounted_terminal: nil, landing_receipt: nil} =
  handoff = TerminalBearinging.read(old_a)

# Form independent /02 sources for the connected B-first and A-first controls.
b = CR058HarborFixture.profile()
a = CR058HarborFixture.profile()
true = a.owner != b.owner
{:ok, _} = runtime[:author].(b, "B · separate pocketed source and retained authored marks")
{:ok, _} = runtime[:author].(a, "A · independently authored source")
b_turn = runtime[:acquire].(b)
a_turn = runtime[:acquire].(a)
true = a_turn.term != b_turn.term
db_row = fn p -> Repo.get!(Standing, p.owner, log: false) end
baselines = Enum.map([b, a, foreign, issuer], db_row)

readings =
  for {side, profile} <- [{"B", b}, {"A", a}] do
    native_cards = cards.(profile)
    local = ContinuityProduction.source_line(native_cards, holding, side, profile.token, nil)
    cross_chart = if side == "A", do: "B", else: "A"

    reciprocal =
      ContinuityProduction.source_line(native_cards, holding, cross_chart, profile.token, nil)

    true = local.exact_return == reciprocal.exact_return and local.marks == reciprocal.marks
    true = length(local.addresses) == 10 and length(reciprocal.addresses) == 10
    true = local.inverse_residual < 1.0e-9 and reciprocal.inverse_residual < 1.0e-9
    [%{index: 1, predecessor: 0} = prefix] = local.course.intervals
    5 = length(local.course.filed.intervals)
    true = abs(local.course.interval |> List.last() |> Kernel.-(prefix.extent)) < 1.0e-9
    true = norm(sub(prefix.reverse_tangent, scale(prefix.tangent, -1))) < 1.0e-9
    nil = local.course.mark_distance_binding
    %{lexical_address: 14, binding: nil} = local.regarding.e14
    %{"nearest" => %{residual: miss}, "contacts" => []} = local.regarding.bar
    true = miss > 2.20 and miss < 2.22
    true = local.regarding.groundward.reference != local.regarding.monitor.line
    nil = local.regarding.groundward.mounted_seam
    nil = local.regarding.groundward.ribbon_closure
    nil = local.resounding.qualified_resounding
    true = length(local.resounding.retained) == 1
    true = length(local.marks) > 0

    origins = TwoZeroLocalities.read("origins", side, native_cards)
    nil = origins.human.issue_point
    nil = origins.machine.aperture
    axle = AtRestAxleSection.read()
    [[x0, floor, z0], [x1, top, z1]] = axle.stock["bounds"]
    foot = [(x0 + x1) / 2, floor, (z0 + z1) / 2]
    true = abs(x1 - x0 - 0.12) < 1.0e-9 and abs(z1 - z0 - 0.12) < 1.0e-9
    true = abs(top - floor - 0.94) < 1.0e-9

    medium = TraversalingPurchase.medium()

    offsets =
      for {name, here} <- [
            {"Seat", medium["seat"]},
            {"sacral", medium["sacral"]},
            {"XT", medium["hips"]["left"]},
            {"YT", medium["hips"]["right"]},
            {"Eye", medium["eye"]},
            {"Cup", medium["soundCup"]}
          ] do
        true = is_list(here)
        signed = CardRelationings.point(here, side)
        offset = sub(signed, CardRelationings.point(foot, side))
        true = norm(sub(offset, ClaspedSections.vector(sub(here, foot), side))) < 1.0e-9
        true = norm(sub(here, CardRelationings.native_point(signed, side))) < 1.0e-9
        {name, offset}
      end

    up = ClaspedSections.vector([0, 1, 0], side)
    offsets_by_name = Map.new(offsets)
    true = abs(dot(sub(offsets_by_name["XT"], offsets_by_name["YT"]), up)) < 1.0e-9
    true = origins.transverse.reliable_monitor.source != origins.transverse.monitor.center.source

    %{
      chart: side,
      prefix: prefix.extent,
      marks: length(local.marks),
      full: local.course.filed.developed,
      inverse: local.inverse_residual,
      bar_miss: miss,
      at_seat_origin: origins.seat_taking.axial_zero.signed,
      offsets: offsets
    }
  end

[for_center, four_center] = SeventhReference.inscription_references()
nil = for_center["geometry"]
nil = four_center["geometry"]
nil = SeventhReference.inscription_ancestry()["geometry"]

for {chart, snapshot} <- [{"B", cards.(b)}, {"A", cards.(a)}] do
  approach =
    snapshot
    |> get_in(["native", chart])
    |> ResponsiveApproach.restore()
    |> ResponsiveApproach.command("bar-regarding", %{"station" => "0"})
    |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
    |> Map.put(:seventh_reference, true)

  proposal = FurnishingSurface.ordinary_proposal(snapshot)
  read = StandingLandinging.read(snapshot, approach, proposal, chart)

  %{
    "additionalU" => %{"signedBarCorrespondence" => nil},
    "seams" => %{"sixth" => nil, "seventh" => nil}
  } = read.seventh_reference
end

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

{:ok, docent} =
  AtRestDocenting.read(
    sources,
    AtRestRestep.read(old_a, holding, nil),
    HelicalNext.reference(),
    "ninth-perch",
    "B",
    1,
    old_a
  )

nil = docent.string_offices.interim_head_reappointment
%{interim_interim_tail: %{source: _, point: _, edge: [_, _]}} = docent.string_offices

coil = PublicSituationMachineTurnZero.Workshop.SnailBody.reference_arc()
points = Enum.map(coil.samples, & &1.point)
plan_repeats = Enum.zip(Enum.take(points, 49), Enum.drop(points, 96))
49 = length(plan_repeats)

for {from, toward} <- plan_repeats do
  [x, y, z] = sub(toward, from)
  true = abs(x) < 1.0e-9 and abs(z) < 1.0e-9
  true = abs(y + 1) < 1.0e-9
end

IO.inspect(%{owners: readings, terminal: Map.keys(handoff), repeated_plan_pairs: 49},
  label: "CR-190 Tail B"
)

true = baselines == Enum.map([b, a, foreign, issuer], db_row)
fixture = Path.join(scratch, "browser-fixture.json")
File.write!(fixture, Jason.encode!(%{a: a.name, b: b.name, build: build}))

if System.get_env("EARLINE_CR190_CONNECTED") == "1" do
  finished = Path.join(scratch, "browser-done.json")
  deadline = System.monotonic_time(:second) + 150

  wait = fn wait ->
    if File.exists?(finished) do
      result = finished |> File.read!() |> Jason.decode!()
      true = Enum.map(result["results"], & &1["firstChart"]) == ["B", "A"]
      true = Enum.all?(result["results"], &(length(&1["faces"]) == 20 and &1["audioStarts"] == 0))
      true = baselines == Enum.map([b, a, foreign, issuer], db_row)
      IO.puts("CR-190 connected B-first and A-first · exact four saved rows · no audio")
    else
      true = System.monotonic_time(:second) < deadline
      Process.sleep(200)
      wait.(wait)
    end
  end

  wait.(wait)
end
