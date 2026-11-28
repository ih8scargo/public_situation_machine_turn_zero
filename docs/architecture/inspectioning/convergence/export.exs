# Read-only export. Run via mix run --no-start from the repository root.
alias PublicSituationMachineTurnZero.Floatationing.{Commissioning90544, Diorama, Storybooking}
alias PublicSituationMachineTurnZero.Motor

alias PublicSituationMachineTurnZero.Workshop.{
  CoBuilding,
  GeometryExploration,
  HereWedging,
  LayeringZero,
  OpeningSliceProjection,
  RoomFromHere,
  SnailBody
}

world = Diorama.build()
room = RoomFromHere.new()

change = fn s, op ->
  {:ok, next} = RoomFromHere.change(s, s.revision, op)
  next
end

{:error, :select_source_material_first} = RoomFromHere.change(room, room.revision, :appoint_stage)
selected = change.(room, {:selection, "R"})
stage = change.(selected, :appoint_stage)
{:error, :stale} = RoomFromHere.change(stage, selected.revision, :appoint_stage)
changed = change.(stage, {:selection, "M"})
nil = changed.appointment
rmodel = RoomFromHere.model(room)
context = OpeningSliceProjection.context(rmodel)
{:ok, reserved} = OpeningSliceProjection.change(OpeningSliceProjection.new(), :appoint, context)
{:ok, opened} = OpeningSliceProjection.change(reserved, :open, context)
{:ok, through} = OpeningSliceProjection.change(opened, {:progress, 1}, context)
{:ok, resolved} = OpeningSliceProjection.change(through, :resolve, context)

{:error, :inherited_projection_binding_changed} =
  OpeningSliceProjection.change(reserved, :open, put_in(context.letter_hashes["R"], "changed"))

registration = Storybooking.registration(world, Commissioning90544.witness())
slate = Storybooking.new(registration, %{"revision" => 0})

{:ok, held} =
  Storybooking.operate(
    slate,
    0,
    {:hold_slate, registration.slate.id, registration.slate.revision}
  )

{:ok, sealed} = Storybooking.operate(held, 1, {:seal, "ROOM", fn 0, _ -> :ok end})
nil = sealed.sealed["receipt"]
{:error, refusal} = Storybooking.operate(sealed, 2, :acquire)
{:error, stale} = Storybooking.operate(sealed, 1, :cancel)

{:ok, concurrent} =
  Storybooking.operate(held, 1, {:seal, "CHAIR", fn 0, _ -> {:stale, sealed.sealed} end})

true = concurrent.sealed == sealed.sealed

g = GeometryExploration.new()
{:ok, denied_geometry} = GeometryExploration.operate(g, g.revision, :acquire_frame)
true = denied_geometry.index == g.index
blocked = denied_geometry.notice

motor = Motor.new()
{:ok, motor} = Motor.operate(motor, :fixture)
{:ok, motor} = Motor.operate(motor, {:pivot, "LAB-Y"})
{:ok, motor} = Motor.operate(motor, :point)
{:ok, motor} = Motor.operate(motor, :select)
{:ok, motor} = Motor.operate(motor, :re_seat)

repeated =
  Enum.reduce(1..256, motor, fn _, state ->
    {:ok, next} = Motor.operate(state, {:nav_step, 1})
    next
  end)

true = repeated.standing == motor.standing
true = repeated.progress == 100.0

bobbin = SnailBody.new() |> Map.put("id", "convergence-fixture")
{:ok, take} = SnailBody.operate(bobbin, :take)
{:ok, issued} = SnailBody.operate(take, {:withdraw, 125})
{:ok, quilled} = SnailBody.operate(issued, {:quill, "ROOM"})
{:ok, returned} = SnailBody.operate(quilled, :return)
{:ok, gathered} = SnailBody.operate(returned, {:gather, 125})
accounts = ~w(revision needle outstanding withdrawn gathered ready_for_pinning)
true = gathered["withdrawn"] - gathered["gathered"] == gathered["outstanding"]
true = Map.take(issued, Enum.drop(accounts, 2)) == Map.take(quilled, Enum.drop(accounts, 2))

geometry = CoBuilding.model(CoBuilding.new())

stock =
  for id <-
        ~w(cb:HERE cb:square-axle cb:seat cb:seat-back cb:table cb:glass cb:inkwell cb:quilling-needle cb:doll-source cb:stage-door cb:yt-pipe cb:wedge-A cb:wedge-B),
      p = CoBuilding.selected(geometry, id),
      p != nil,
      into: %{},
      do: {id, %{faces: p.geometry.faces, lines: Map.get(p, :lines, [])}}

room_parts =
  for p <- rmodel.pieces,
      p.id in ~w(room:outer-u room:inner-u room:within-u rfh:steering-wheel),
      into: %{},
      do: {p.id, %{faces: p.geometry.faces, lines: Map.get(p, :lines, [])}}

floor = Enum.find(LayeringZero.model().pieces, &(&1.id == "gallery-door:1:ground"))
here = HereWedging.model()

out = %{
  observed: %{
    motor: %{
      samples: 256,
      before_progress: motor.progress,
      after_progress: repeated.progress,
      passages: repeated.standing["passages"],
      standing_identical: true
    },
    material:
      Enum.map([bobbin, take, issued, quilled, returned, gathered], &Map.take(&1, accounts)),
    material_events: gathered["events"],
    room: %{
      initial_selection: room.selection,
      selection: selected.selection,
      appointment: stage.appointment,
      changed_selection: changed.selection,
      changed_appointment: changed.appointment,
      event: List.last(stage.events),
      missing_selection: :select_source_material_first,
      stale: :stale,
      letter_sources: RoomFromHere.letter_sources()
    },
    projection: %{
      initial: reserved.reservation,
      resolved: resolved.reservation,
      stale: :inherited_projection_binding_changed,
      native_local: [0, 0, 0],
      projected: OpeningSliceProjection.resolve_point(0, [0, 0, 0])
    },
    slate: %{
      registration: Map.take(registration, [:standing, :slate, :qualification]),
      sealed: sealed.sealed,
      refusal: refusal.notice,
      stale_view: stale.notice,
      concurrent_refusal: concurrent.notice
    },
    protected_acquisition: blocked
  },
  world: %{
    digest: world.digest,
    fixed: world.fixed,
    six: world.six,
    eight: world.eight,
    cab: Map.take(world.cab, [:eye, :approach_eye, :aperture]),
    seventh: world.seventh,
    sail: world.sail,
    rail: Enum.take(world.rail.samples, 41),
    squares: world.squares,
    facets: world.facets
  },
  here: %{unit: here.unit, pillar: here.pillar, seat: here.seat_point},
  stock: Map.merge(stock, room_parts),
  floor: floor,
  room: %{
    digest: rmodel.source_digest,
    acquisition: rmodel.acquisition,
    assessments: Enum.slice(rmodel.material_assessment.legs, 55..87),
    ribbon: rmodel.ribbon
  },
  scope:
    "Executable source comparisons and synthetic fixtures. No production state was opened or written."
}

IO.puts(Jason.encode!(out))
