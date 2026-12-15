# Run in the compiled CR-034 checkout: MIX_ENV=test mix run --no-compile --no-start /path/to/joint-witness.exs
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  Computatorium,
  EncompassingCards,
  FurnishingSurface,
  HeadTailRegistration,
  ProjectioningManifold,
  RoadRelationings,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{OpeningSliceProjection, RoomFromHere, SnailBody}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

executable = "19a1b5888a2cf32e3b5c040975c7ede898fe504e"
{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^executable = String.trim(commit)
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
reference = EncompassingCards.reference(sources)
true = reference.charts["A"].fifth.wall.contact.inside
false = reference.charts["B"].fifth.wall.outside.inside
false = reference.charts["A"].fifth.direct.through

composition_path = "docs/architecture/inspectioning/one-working-machine/composition.json"
composition = composition_path |> File.read!() |> Jason.decode!()
things = Map.new(composition["things"], &{&1["id"], &1})
table = things["table-bore"]["anchor"]
[top_ring, _, [bore_start, bore_end]] = things["table-bore"]["paths"]
n = length(top_ring) - 1
[tx, _, tz] = table
[x, _, z] = hd(top_ring)
radius = norm([x - tx, 0, z - tz])
bore_apothem = radius * :math.cos(:math.pi() / n)
half_section = [0.12 / 2, 0, 0.02 / 2]
radial_margin = bore_apothem - norm(half_section)
true = n == 32 and abs(radial_margin - 0.257631487) < 5.0e-10

pp = things["pp-computer"]["paths"] |> List.flatten() |> Enum.chunk_every(3)
mins = for index <- 0..2, do: pp |> Enum.map(&Enum.at(&1, index)) |> Enum.min()
maxs = for index <- 0..2, do: pp |> Enum.map(&Enum.at(&1, index)) |> Enum.max()
[minx, miny, minz] = mins
[maxx, maxy, maxz] = maxs
guide = [tx, 2.80, tz]
true = minx + 0.06 < tx and tx < maxx - 0.06 and minz + 0.01 < tz and tz < maxz - 0.01
true = miny < 2.80 and maxy == 3.0
interior = maxy - 2.80

# Exact existing signed sections. A low passage and an upper bend have separate source supports.
[_, cob] = things["cob-table-through"]["paths"] |> hd() |> Enum.take(2)
^cob = [6, 4, -2]
upper_bend_end = [6, 4.10, -1.90]
upper_pickup = [6, 4.10, -1.00]
upper_length = 0.1 * :math.pi() / 2 + norm(sub(upper_pickup, upper_bend_end))
reliable = ProjectioningManifold.reliable()["seam"]
working = Computatorium.reference().seam
[reliable_from, reliable_to] = reliable
axis = [1, 0, 0]
true = Enum.at(reliable_to, 0) < hd(upper_pickup)
reliable_residual = sub(upper_pickup, reliable_to)

# Workshop Tube-to-Table terminal comparison with its own carrier and support requirements.
tube_terminal = [6.9, 3.03, -2]
top = Enum.at(bore_end, 1)
rotating_half = norm([0.03, 0.03, 0])
lowered_margin = Enum.at(tube_terminal, 1) - top - rotating_half
raised_margin = Enum.at(tube_terminal, 1) + 0.04 - top - rotating_half
true = lowered_margin < 0 and raised_margin > 0

# Native prepared TWO-to-THREE / FIFTH and its two signed receiving faces.
entering = CardMotor.initial()

command = fn cards, op, params ->
  {:ok, next} =
    CardMotor.command(cards, :ft, op, Map.put(params, "holding", "CR-037 prepared inspection"))

  next
end

prepared =
  entering
  |> command.("ordinary_aboard", %{})
  |> command.("ordinary_text", %{"text" => "ROOM", "turn" => "0"})
  |> command.("ordinary_square", %{"index" => 3})

nil = TheatreStanding.current_turn(prepared)
plan = FurnishingSurface.ordinary_proposal(prepared)
road = FurnishingSurface.road_registration(plan)
string = HeadTailRegistration.read(plan, road, nil)
gauge = AtRestTableGauge.toy_read(plan, AtRestOnOn.instrument(sources), prepared)
tail_view = gauge.table_regarding.tail
contact = string["receiving"]["finite"]["contact"]
true = contact.inside and abs(contact.parameter - 1) < 1.0e-10
true = tail_view.point_of_purchasing == contact.point
nil = tail_view.acquired_pinning
nil = tail_view.qualified_same_occasion_meeting
nil = AtRestOnOn.instrument(sources).piton.mount
relationings = RoadRelationings.read(prepared, plan, road, "A")

# A → B points, inverse B → A. Unit vector uses the linear map from the same origins.
addresses = %{
  lower_guide: guide,
  lower_obstruction: table,
  bore: [bore_start, bore_end],
  hub: cob,
  upper_bend_end: upper_bend_end,
  upper_pickup: upper_pickup,
  reliable_receiver: [reliable_from, reliable_to],
  working_receiver: working,
  tube_terminal: tube_terminal,
  tube_lifted: [6.9, 3.07, -2],
  authored_tail_contact: contact.point
}

chart_value = fn
  [x, y, z] = point, side when is_number(x) and is_number(y) and is_number(z) ->
    CardRelationings.point(point, side)

  points, side ->
    Enum.map(points, &CardRelationings.point(&1, side))
end

charts =
  for side <- ["A", "B"], into: %{} do
    {side, Map.new(addresses, fn {k, v} -> {k, chart_value.(v, side)} end)}
  end

point_error = fn
  [x, y, z] = a, b when is_number(x) and is_number(y) and is_number(z) ->
    norm(sub(a, CardRelationings.native_point(b, "B")))

  a, b ->
    Enum.zip_with(a, b, fn x, y -> norm(sub(x, CardRelationings.native_point(y, "B"))) end)
    |> Enum.max()
end

inverse = Enum.max(for {key, a} <- charts["A"], do: point_error.(a, charts["B"][key]))
true = inverse < 1.0e-10

# Historical Quilling rehearsal preserves authored identity while the loose line is gathered.
stock_step = fn state, op ->
  {:ok, next} = SnailBody.operate(state, op)
  true = next["withdrawn"] == next["outstanding"] + next["gathered"]
  next
end

returned =
  SnailBody.new()
  |> stock_step.(:take)
  |> stock_step.({:withdraw, 1500})
  |> stock_step.({:quill, "ROOM"})
  |> stock_step.(:return)

partial = stock_step.(returned, {:gather, 500})
{:error, :condition} = SnailBody.operate(partial, {:gather, 1001})
final = stock_step.(partial, {:gather, 1000})
true = returned["material"] == final["material"]

# v15 stages one immutable reservation and resolves the same Letter after straight issue.
room = RoomFromHere.new()

room_step = fn state, op ->
  {:ok, next} = RoomFromHere.change(state, state.revision, op)
  next
end

{:error, :one_wedge_predecessor_required} =
  RoomFromHere.change(room, room.revision, {:slice_projection, :resolve})

appointed = room_step.(room, {:slice_projection, :appoint})

{:error, :one_wedge_predecessor_required} =
  RoomFromHere.change(appointed, appointed.revision, {:slice_projection, :appoint})

resolved =
  appointed
  |> room_step.({:slice_projection, :open})
  |> room_step.({:slice_progress, 1.0})
  |> room_step.({:slice_projection, :resolve})

view = RoomFromHere.model(resolved)
original = RoomFromHere.model(room)
true = view.source_digest == original.source_digest
true = view.acquisition.index_delta == 0
material = hd(resolved.opening_projection.resolved)
q = [0, 0.2, -0.3]

{:ok, q_back} =
  OpeningSliceProjection.inverse_point(0, OpeningSliceProjection.resolve_point(0, q))

q_residual = norm(sub(q, q_back))
true = q_residual < 1.0e-8

ledger_keys = ~w(needle withdrawn outstanding gathered ready_for_pinning)

IO.puts(
  Jason.encode!(%{
    executable: executable,
    native_reference: reference,
    chart_points: charts,
    maximum_inverse_residual: inverse,
    workshop_bore: %{
      source: composition_path <> "#/things/table-bore",
      sides: n,
      radius: radius,
      apothem: bore_apothem,
      half_section: half_section,
      conservative_margin: radial_margin,
      closed_stock_bounds: [mins, maxs],
      interior_occupation: interior
    },
    workshop_upper: %{
      axis: axis,
      length_beyond_cob: upper_length,
      residual_to_nearest_reliable_endpoint: reliable_residual
    },
    workshop_terminal: %{
      normal: [1, 0, 0],
      u: [0, 0, -1],
      v: [0, 1, 0],
      lift: 0.04,
      lowered_envelope_margin: lowered_margin,
      raised_envelope_margin: raised_margin
    },
    prepared: %{
      road:
        Map.take(road, ~w(identity source registration interval developed chord receivingAddress)),
      head_tail: string,
      surface_consumer: tail_view,
      signed_points: Enum.filter(relationings["points"], &(&1["id"] in ~w(J03 J04 J05 J06 J07))),
      material_turn: 0
    },
    quilling: %{
      unit: "integer thousandths of the experimental Workshop unit",
      readbacks: Enum.map([returned, partial, final], &Map.take(&1, ledger_keys)),
      excessive_gather_refused: 1001,
      outstanding_on_refusal: partial["outstanding"],
      authored_record_retained: true
    },
    v15: %{
      source: OpeningSliceProjection.contract(),
      source_digest: view.source_digest,
      material: material,
      sampled_inverse_residual: q_residual,
      acquired_delta: view.acquisition.index_delta,
      premature_resolution: "one_wedge_predecessor_required",
      repeated_appointment: "one_wedge_predecessor_required"
    }
  })
)
