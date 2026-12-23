# Run with MIX_ENV=test mix run --no-start --no-compile /path/to/verify.exs
# from exact Gobbs source 0f88840165ea5f50e5f9fbe6b1660f69d9fdbc1e.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestConjoint,
  AtRestScene,
  BoundedStageOne,
  CageCensus,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  HeadTailRegistration,
  HelicalNext,
  PrimitiveRegistration,
  ProjectioningLaw,
  ProjectioningLawU13,
  ProjectioningManifold,
  RailContinuity,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{
  Inspection,
  MaterialRibbon,
  OpeningSliceProjection,
  RoomFromHere
}

import MaterialRibbon, only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
assert build == "0f88840165ea5f50e5f9fbe6b1660f69d9fdbc1e"
scene = AtRestScene.read()
cards = CardMotor.initial()

context = %{
  build: build,
  geometry_revision: scene.geometry_revision,
  shell: ApplianceShell.read(scene),
  things: Map.new(scene.things, &{&1.id, &1}),
  standing: %{holding: false, sequence: 0, turn: 0, elected_locality: nil},
  cards: cards
}

query = %{"revision" => build, "geometry_revision" => scene.geometry_revision}

read = fn id, chart ->
  {:ok, result} =
    PrimitiveRegistration.read(Map.merge(query, %{"id" => id, "chart" => chart}), context)

  assert result.consequential.approved_by_this_read == false
  assert result.held_here == context.standing
  result
end

cells = CageCensus.inventory()
summary = CageCensus.summary(cells)

assert %{
         "addresses" => 512,
         "localFaces" => 3072,
         "interiorInterfaces" => 1344,
         "boundaryFaces" => 384,
         "curvedInscriptionPositions" => 25
       } = summary

assert hd(cells)["id"] == "EIGHT/0/0/0"
assert List.last(cells)["id"] == "EIGHT/7/7/7"
assert read.("G02", "A").geometry.ids == CageCensus.address_ids()
assert length(read.("G03", "A").geometry.ids) == 216
assert length(read.("G07", "A").geometry.cages) == 25
assert read.("inscription-letter-13", "B").frame.va_vb == nil

near = fn a, b -> assert norm(sub(a, b)) < 1.0e-10 end
a_to_b = &CardRelationings.point(&1, "B")
to_a = &CardRelationings.native_point(&1, "B")
by_id = Map.new(cells, &{&1["id"], &1})

interfaces =
  cells
  |> Enum.flat_map(& &1["faces"])
  |> Enum.group_by(& &1["interface"])

for cell <- cells do
  id = cell["id"]
  assert read.(id, "A").geometry == cell
  b = read.(id, "B")
  near.(b.frame.selected.origin, cell["frameB"])
  near.(to_a.(b.frame.selected.origin), cell["center"])
end

for {_, faces} <- interfaces, face <- faces do
  aid = face["id"]
  a = read.(aid, "A")
  b = read.(aid, "B")
  assert a.geometry == b.geometry
  near.(a.frame.selected.origin, face["origin"])
  near.(to_a.(b.frame.selected.origin), face["origin"])
  [u, v, n] = face["basis"]
  near.(cross(u, v), n)
  assert face["office"] == nil and face["seam"] == nil and face["stitch"] == nil
  for p <- face["corners"], do: near.(to_a.(a_to_b.(p)), p)
end

pair_checks =
  for {interface, [f, g]} <- Enum.sort(interfaces), into: %{} do
    assert f["opposite"] == g["id"] and g["opposite"] == f["id"]
    assert Enum.sort(f["corners"]) == Enum.sort(g["corners"])
    near.(f["origin"], g["origin"])
    near.(List.last(f["basis"]), scale(List.last(g["basis"]), -1))
    # Start at each registered cell center, use the existing finite rectangle reader.
    one = by_id[g["neighbor"]]["center"]
    two = by_id[f["neighbor"]]["center"]
    direction = sub(two, one)
    forward = ProjectioningManifold.incidence(f["corners"], one, direction)
    reverse = ProjectioningManifold.incidence(g["corners"], two, scale(direction, -1))
    assert forward.inside and reverse.inside
    near.(forward.point, reverse.point)
    near.(forward.point, f["origin"])
    assert abs(forward.parameter - 0.5) < 1.0e-10
    assert abs(reverse.parameter - 0.5) < 1.0e-10
    negative = ProjectioningManifold.incidence(f["corners"], one, scale(direction, -1))
    assert negative.parameter < 0
    [u, _, _] = f["basis"]
    edge = ProjectioningManifold.incidence(f["corners"], add(one, scale(u, 0.5)), direction)
    refute edge.inside
    assert ProjectioningManifold.incidence(f["corners"], one, u) == nil

    {interface,
     %{
       source_face: f["id"],
       receiving_face: g["id"],
       point: forward.point,
       parameter: forward.parameter,
       returning: reverse.parameter
     }}
  end

assert map_size(pair_checks) == 1344

first = HeadTailRegistration.selected_cell(hd(cells))
assert first["latticeToCarrier"] == nil
assert Enum.count(first["faces"], &(&1["returnError"] == 0)) == 3
valid = Map.merge(query, %{"id" => "EIGHT/0/0/0/face/X/1", "chart" => "B"})

for {changes, reason} <- [
      {%{"id" => "EIGHT/8/0/0"}, :unregistered_cell_or_face},
      {%{"id" => "EIGHT/0/0/0/face/X/2"}, :unregistered_cell_or_face},
      {%{"chart" => "C"}, :unregistered_chart},
      {%{"revision" => "stale"}, :stale_revision},
      {%{"geometry_revision" => "stale"}, :stale_geometry_revision},
      {%{"id" => ["EIGHT/0/0/0", "EIGHT/1/0/0"]}, :ambiguous_identity}
    ] do
  assert {:error, ^reason} = PrimitiveRegistration.read(Map.merge(valid, changes), context)
end

# CR-137's explicitly appointed vertical 45° OUT lies on X-low and the Y/Z edge at every integer stop.
lower = hd(summary["bounds"])
upper = List.last(summary["bounds"])
[eight_x, eight_y, eight_z] = upper
[low_x, low_y, low_z] = lower
forty_five = [lower, [low_x, eight_y, eight_z]]
direction = sub(List.last(forty_five), lower)
assert direction == [0.0, 8, 8.0] or direction == [0, 8, 8]

cuts =
  for i <- 0..8 do
    point = add(lower, scale(direction, i / 8))
    %{from_parameter: i / 8, return_parameter: (8 - i) / 8, a: point, b: a_to_b.(point)}
  end

for %{a: p, b: q} <- cuts, do: near.(to_a.(q), p)
face_y = read.("EIGHT/0/0/0/face/Y/1", "A").geometry
face_z = read.("EIGHT/0/0/0/face/Z/1", "A").geometry
face_x = read.("EIGHT/0/0/0/face/X/-1", "A").geometry

cuts_at_first_edge =
  Enum.map([face_y, face_z], &ProjectioningManifold.incidence(&1["corners"], lower, direction))

for hit <- cuts_at_first_edge do
  assert abs(hit.parameter - 0.125) < 1.0e-10
  refute hit.inside
end

assert ProjectioningManifold.incidence(face_x["corners"], lower, direction) == nil
assert eight_x - low_x == 8 and eight_y - low_y == 8 and eight_z - low_z == 8

square = context.things["projectioning-crossing"]
half_a = ProjectioningManifold.crossing_regard(square, "A")
half_b = ProjectioningManifold.crossing_regard(square, "B")
assert half_a.edge_extent == 4
assert length(half_a.local_squares) == 4
assert length(half_a.native_squares) == 4

for diagonal <- [:a, :b] do
  a = half_a.diagonals[diagonal]
  b = half_b.diagonals[diagonal]
  assert abs(a.chord - 4 * :math.sqrt(2)) < 1.0e-10
  assert Enum.map(a.halves, & &1.office) == ["HALF FOR HERE", "HALF FOR OVER ACROSS"]

  for {left, right} <- Enum.zip(a.halves, b.halves) do
    assert abs(left.extent - 2 * :math.sqrt(2)) < 1.0e-10
    near.(left.from, to_a.(right.from))
    near.(left.toward, to_a.(right.toward))
  end
end

assert half_a.common_square_binding == nil and half_a.installed_crossing == nil
assert ProjectioningManifold.corner_regard(square, "wrong-corner", "A") == nil
assert ProjectioningManifold.corner_regard(square, "lower-left", "wrong-chart") == nil

law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
assert ProjectioningLawU13.registered?(law.u13)
assert law.u13.normalized_center == 0.5 and law.u13.id == "inscription-letter-13"
assert law.u13.contrary.id == "inscription-letter-5"
assert law.u13.locking.angle == 135 and law.u13.locking.remainder == 45
assert {:error, required} = ProjectioningLaw.require_integrated(law)
assert Enum.any?(required, &String.contains?(&1, "26-to-25"))
assert not is_nil(Inspection.station(PublicSituationMachineTurnZero.Workshop.new(), 13)["point"])

helical = HelicalNext.reference()
a_helix = HelicalNext.regarding(helical, "A")
b_helix = HelicalNext.regarding(helical, "B")
assert length(a_helix.stations) == 17 and helical.station_step.degrees == 45
assert helical.gauge_station_binding == nil

for {a, b} <- Enum.zip(a_helix.stations, b_helix.stations) do
  assert a.index == b.index
  near.(to_a.(b.point.regarded), a.point.regarded)
end

p = [0.23, -0.17, 0.11]

for ordinal <- 0..3 do
  point = OpeningSliceProjection.resolve_point(ordinal, p)
  {:ok, recovered} = OpeningSliceProjection.inverse_point(ordinal, point)
  near.(p, recovered)
end

workshop_start = RoomFromHere.new()

assert {:error, :one_wedge_predecessor_required} =
         RoomFromHere.change(
           workshop_start,
           workshop_start.revision,
           {:slice_projection, :resolve}
         )

workshop_walk = fn state, command ->
  {:ok, successor} = RoomFromHere.change(state, state.revision, command)
  successor
end

workshop_result =
  Enum.reduce(1..4, workshop_start, fn _, state ->
    state
    |> workshop_walk.({:slice_projection, :appoint})
    |> workshop_walk.({:slice_projection, :open})
    |> workshop_walk.({:slice_progress, 1.0})
    |> workshop_walk.({:slice_projection, :resolve})
    |> workshop_walk.({:slice_projection, :next})
  end)

workshop_before = RoomFromHere.model(workshop_start)
workshop_after = RoomFromHere.model(workshop_result)
assert workshop_after.acquisition.index_delta == 0
assert workshop_after.source_digest == workshop_before.source_digest
assert workshop_after.frame == workshop_before.frame

motor =
  for chart <- ~w(A B), card <- RailContinuity.read(cards, chart).cards do
    assert CardMotor.face(card["ordinal"], chart)["id"] == card["id"]
    opposing = if chart == "A", do: "B", else: "A"
    assert CardMotor.face(card["ordinal"], opposing)["id"] == card["returnTo"]
    Map.take(card, ~w(id ordinal register course source office returnTo))
  end

assert length(motor) == 20

# Keep the actual native reader path and the separate in-memory qualified writer in view.
command = fn cards, operation, params ->
  {:ok, successor} =
    CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "personal"))

  successor
end

prepared =
  cards
  |> command.("ordinary_aboard", %{})
  |> command.("ordinary_text", %{"text" => "G", "turn" => "0"})
  |> command.("ordinary_square", %{"index" => 3})

assert TheatreStanding.current_turn(prepared) == nil

phase_context =
  BoundedStageOne.context(build, scene.geometry_revision, "personal", %{turn: 0}, prepared)

joint =
  AtRestConjoint.read(
    prepared,
    context.things,
    "A",
    %{folder: nil, file: nil},
    helical,
    phase_context
  )

projections =
  for chart <- ~w(A B), into: %{} do
    assert {:ok, passage} = ProjectioningLaw.workshop_projection(law, chart)
    assert passage.id == "inscription-letter-13"
    assert_in_delta passage.forward.parameter, 0.6, 1.0e-12
    assert_in_delta passage.reverse.parameter, 0.4, 1.0e-12
    assert_in_delta passage.forward.signed, 5, 1.0e-12
    assert_in_delta passage.reverse.signed, -5, 1.0e-12
    near.(passage.forward.point, passage.center)
    near.(passage.reverse.point, passage.center)
    assert passage.return_toward_here == [passage.forward.point, hd(passage.approach)]
    {chart, passage}
  end

near.(to_a.(projections["B"].center), projections["A"].center)

for {a, b} <- Enum.zip(projections["A"].return_toward_here, projections["B"].return_toward_here) do
  near.(a, to_a.(b))
end

assert {:error, [_ | _]} = ProjectioningLaw.workshop_projection(law, "unregistered")

assert {:error, [_ | _]} =
         ProjectioningLaw.workshop_projection(put_in(law.u13.ordinal, 12), "A")

[tip | _] = joint.motor_course.interfaces
assert tip.reference.workshop_projection == %{passage: projections["A"]}
assert tip.reference.actual_return.finite_line == nil

law_at_consumer = Enum.find(joint.held, &(&1.office == "N18/M19 and RE-SOUNDING"))
assert law_at_consumer.required == Enum.join(required, " ")
assert law_at_consumer.evidence.finite_forward_interval == nil
assert law_at_consumer.evidence.signed_assent == nil
up = joint.tupleship.airiness_doll.up
down = joint.tupleship.airiness_doll.down
assert up.mounted_transform == nil
assert up.alongside =~ "CO-SITUATIONING DOLL"
near.(joint.tupleship.airiness_doll.seat, helical.seat)

proposal = FurnishingSurface.ordinary_proposal(prepared)
before = HeadTailRegistration.read(proposal, FurnishingSurface.road_registration(proposal), nil)
assert before["acquisition"] == "prospective"
token = FurnishingSurface.token(prepared, proposal)

assert {:error, _} =
         CardMotor.command(prepared, :tf, "surface_open", %{
           "token" => token,
           "holding" => "personal"
         })

acquired = command.(prepared, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
receipt = turn["reciprocalSuccession"]
reading = receipt["headTail"]
assert reading["acquisition"] == "qualified computational"
assert reading["head"] == before["head"] and reading["tail"] == before["tail"]
assert reading["result"]["revision"] == before["head"]["draftRevision"]

assert {:error, _} =
         CardMotor.command(acquired, :ft, "surface_open", %{
           "token" => token,
           "holding" => "personal"
         })

historical = fn relative -> File.read!(relative) |> Jason.decode!() end
hall = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/"
junction = historical.(hall <> "cr176-junction/evidence.json")
filed = historical.(hall <> "cr174-yt-evidence.json")["chain"]["steps"] |> hd()
assert junction["before"] == junction["after"]
assert junction["before"]["turn"] == 0 and junction["before"]["receipt"] == nil
assert junction["nativeGaugeArrival"] == nil
assert filed["receipt"]["turn"] == 1 and filed["account"]["issued"] == 1
assert filed["head"]["authoredRevision"] == junction["prepared"]["head"]["draftRevision"]

payload = %{
  build: build,
  geometry_revision: scene.geometry_revision,
  census:
    Map.take(
      summary,
      ~w(bounds addresses localFaces interiorInterfaces boundaryFaces curvedInscriptionPositions geometrySource missing)
    ),
  reader: %{cells_each_chart: length(cells), signed_faces_each_chart: 3072, consequential: false},
  finite_center_witnesses: pair_checks,
  edge_45: %{
    authority: "19f854873f2874f201d3efe4496a1a5a22639efe",
    cut: forty_five,
    length: norm(direction),
    stops: cuts,
    first_yz: cuts_at_first_edge,
    x_low: "coplanar",
    acceptance: "boundary or edge only"
  },
  four_crossing: %{a: half_a, b: half_b},
  u13:
    Map.take(law.u13, [
      :id,
      :normalized_center,
      :center,
      :zeroeth,
      :tines,
      :contrary,
      :locking,
      :historical_return
    ]),
  workshop_projection: projections,
  law_refusal: required,
  helical: %{
    source: helical.source,
    stations: Enum.map(a_helix.stations, &Map.take(&1, [:index, :point])),
    step: helical.station_step,
    pitch: helical.next_pitch,
    gauge_binding: helical.gauge_station_binding
  },
  workshop: %{unit_inverses: 4, ordered_elections: 4, acquisition_delta: 0, retained_frame: true},
  motor: motor,
  held_particular: %{seat: helical.seat, grounded: down, doll: up, law_consumer: law_at_consumer},
  in_memory_election: %{
    before_turn: 0,
    after_turn: turn["index"],
    head_revision: reading["head"]["draftRevision"],
    tail: reading["tail"],
    receipt_fields: Enum.sort(Map.keys(receipt)),
    pin: receipt["pinning"],
    wrong_face_refused: true,
    replay_refused: true
  },
  authoritative_predecessors: %{
    junction: Map.take(junction, ~w(build firstRefusal before after nativeGaugeArrival)),
    first_ex_tent: Map.take(filed["account"], ~w(turn issued remaining)),
    first_pinning: filed["receipt"]["pinning"],
    first_motor: [filed["sequenceBefore"], filed["sequenceAfter"]]
  }
}

output = System.fetch_env!("EARLINE_CR178_EVIDENCE")
File.write!(output, Jason.encode!(payload, pretty: true) <> "\n")

IO.puts(
  "Native Cage/face, FOUR halves, Workshop, U13 reciprocal passage and Motor readbacks passed. Head/Tail in-memory TURN 0→1 and wrong-face/replay refusals passed."
)
