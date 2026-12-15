# Run from the compiled CR-030 peer checkout with MIX_ENV=test mix run --no-compile --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  AtRestOnOn,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  RoadRelationings,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

executable = "6431d8707ee2e2164e18d4af895f436d90b11ea3"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^executable = String.trim(revision)
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)

command = fn cards, op, params ->
  {:ok, next} =
    CardMotor.command(cards, :ft, op, Map.put(params, "holding", "CR-035 prepared only"))

  next
end

initial = CardMotor.initial()

prepared =
  initial
  |> command.("ordinary_aboard", %{})
  |> command.("ordinary_text", %{"text" => "ROOM", "turn" => "0"})
  |> command.("ordinary_square", %{"index" => 3})

nil = TheatreStanding.current_turn(prepared)
plan = FurnishingSurface.ordinary_proposal(prepared)
road = FurnishingSurface.road_registration(plan)
head_tail = HeadTailRegistration.read(plan, road, nil)
gauge = AtRestTableGauge.toy_read(plan, instrument, prepared)
harbor = AtRestHarbor.read(sources).harbor
true = harbor.four.center.inside
true = not harbor.four.off_face.inside
false = harbor.ninth.direct_five.through
true = harbor.four.inverse_residual < 1.0e-10

gauge_point = gauge.table_regarding.tail.point_of_purchasing
finite_tail = head_tail["receiving"]["finite"]
true = gauge_point == get_in(finite_tail, ["contact", :point])
nil = gauge.table_regarding.tail.acquired_pinning
nil = gauge.table_regarding.tail.qualified_same_occasion_meeting

table = AtRestTableGauge.table()
[tx, ty, tz] = table.structural_table
[_, top, _] = table.finished_table
[[low, _, _], [high, _, _]] = Computatorium.native_world()["stock"]["cb:table"]["bounds"]
measure = Computatorium.measures()
true = tx - low == measure.footing_here and high - tx == measure.footing_there
table_order = [[low, top, tz], table.finished_table, [high, top, tz]]
three = norm(sub(List.last(table_order), hd(table_order)))
true = three == measure.footing
road_reference = Computatorium.ordinary_road_measures(road)
[_, [cx, cy, cz] = cob] = road_reference.cob.rise
true = cy - ty == measure.cob_up
half = measure.cob_ahead
cob_split = [[cx - half, cy, cz], cob, [cx + half, cy, cz]]
%{"cob-table-through" => [cob_through]} = Computatorium.stringing_sections()
[^low, ^cy, ^tz] = hd(cob_through)
[^high, ^cy, ^tz] = List.last(cob_through)

cross_center = CivicInstrument.source()["cross"]["point"]

geometry = %{
  table_halves: table_order,
  table_structural: [tx, ty, tz],
  cob_rise: road_reference.cob.rise,
  cob_transverse_extent_comparison: cob_split,
  cob_through_table: cob_through,
  working_seam: Computatorium.reference().seam,
  cross_center: cross_center,
  historical_ground_to_table: [[3, 0, -3], [tx, ty, tz]],
  r59: harbor.r59,
  r62_source_wall: harbor.four.source_face,
  r59_four_comparison: harbor.four.face,
  directed_prepared_tail: [head_tail["tail"]["from"], head_tail["tail"]["point"]],
  r59_center_hit: harbor.four.center.point,
  r59_off_face_hit: harbor.four.off_face.point,
  r59_direct_to_ninth: Enum.map(harbor.ninth.direct_five.hits, & &1.point),
  purchasing_point: gauge_point
}

chart_value = fn
  nil, _face ->
    nil

  [a, b, c] = point, face when is_number(a) and is_number(b) and is_number(c) ->
    CardRelationings.point(point, face)

  path, face ->
    Enum.map(path, &CardRelationings.point(&1, face))
end

charts =
  Map.new(["A", "B"], fn face ->
    {face, Map.new(geometry, fn {key, value} -> {key, chart_value.(value, face)} end)}
  end)

error = fn point ->
  norm(sub(point, point |> CardRelationings.point("B") |> CardRelationings.native_point("B")))
end

raw_points =
  Enum.flat_map(Map.values(geometry), fn
    nil -> []
    [a, b, c] = point when is_number(a) and is_number(b) and is_number(c) -> [point]
    path -> path
  end)

inverse = Enum.max(Enum.map(raw_points, error))
true = inverse < 1.0e-10

joints = RoadRelationings.read(prepared, plan, road, "A")
lead_cage = InscriptionResolution.leading_cage()

# Replay the historical Quilling ledger in its own integer thousandths.
alias PublicSituationMachineTurnZero.Workshop.SnailBody
keys = ~w(needle withdrawn outstanding gathered ready_for_pinning)

step = fn state, action ->
  {:ok, next} = SnailBody.operate(state, action)
  true = next["withdrawn"] == next["outstanding"] + next["gathered"]
  next
end

returned =
  SnailBody.new()
  |> step.(:take)
  |> step.({:withdraw, 1500})
  |> step.({:quill, "ROOM"})
  |> step.(:return)

partially_gathered = step.(returned, {:gather, 500})
{:error, denial} = SnailBody.operate(partially_gathered, {:gather, 1001})
gathered = step.(partially_gathered, {:gather, 1000})
true = returned["material"] == gathered["material"]

workshop = %{
  source: "SnailBody.operate/2 · historical Quilling ledger",
  unit: "integer thousandths of the Workshop experimental unit",
  returned: Map.take(returned, keys),
  partially_gathered: Map.take(partially_gathered, keys),
  excessive_gather_refused: denial,
  gathered: Map.take(gathered, keys),
  exact_authored_record_survived: true
}

IO.puts(
  Jason.encode!(%{
    executable: executable,
    workshop_stringing: workshop,
    chart_inverse_residual: inverse,
    unchanged_turn: TheatreStanding.current_turn(prepared),
    table: table,
    measures: measure,
    cob_operating_ground_vs_finished: %{
      structural: cob,
      finished: gauge.table_regarding.cob_up_upon
    },
    cob_directed_road_prospect: road_reference.cob.prospective,
    charts: charts,
    structural_five_to_ninth: harbor.ninth.direct_five,
    wall_and_finite_controls: harbor.four,
    piton: instrument.piton,
    separate_rays: %{eye: instrument.eye, light: instrument.light, crossing: instrument.crossing},
    inspection_source: Map.take(plan, ~w(pocket address draftDigest workingTable plane)),
    distinct_road_addresses:
      Map.take(
        road,
        ~w(source registration identity path interval chord developed receivingAddress)
      ),
    prepared_tail: head_tail,
    native_consumer: gauge.table_regarding.tail,
    road_relationings: Map.take(joints, ~w(points weave continuity occupied)),
    leading_letter: Map.take(lead_cage, ~w(id source)),
    leading_letter_native: Map.take(lead_cage["native"], ~w(from leadingToe trailingToe))
  })
)
