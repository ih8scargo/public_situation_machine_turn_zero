alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  AtRestNativeIII,
  AtRestOnOn,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  InauguralComingAboard,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach,
  StandingLandinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailWeave, SnailWeaveGeometry}
alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

cards = CardMotor.initial()
holding = "detached-earline-winding"

command = fn state, action, data ->
  CardMotor.command(state, :ft, action, Map.put(data, "holding", holding))
end

door = InauguralComingAboard.prepared()
[pocket | _] = InauguralComingAboard.pockets(door)
approach = ResponsiveApproach.initial()
survey = ResponsiveApproach.rooming(door)
[sx, sy] = StandingLandinging.aperture_origin()

swirl = fn angle, radius ->
  for index <- 0..48 do
    t = angle * index / 48
    [sx + radius * :math.cos(t), sy + radius * :math.sin(t)]
  end
end

signed = fn angle, radius ->
  InauguralComingAboard.signed_swirl(swirl.(angle, radius), [sx, sy])
end

true = signed.(2 * :math.pi(), 100) == 1
true = signed.(-2 * :math.pi(), 100) == -1
0 = signed.(2 * :math.pi(), 10)

{:ok, seated} = command.(cards, "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{"direction" => 1})
{:ok, roomed} = command.(within, "inaugural_rooming", %{"door" => door})
{:ok, lock} = InauguralComingAboard.prospect(door, pocket["key"], [0, 0], approach)
{:ok, confirmed} = command.(roomed, "inaugural_confirm", %{"lock" => lock})
{:ok, drafted} = command.(confirmed, "ordinary_text", %{"text" => "T", "turn" => "0"})
nil = TheatreStanding.current_turn(drafted)
nil = drafted["piece"]

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)
revision = [holding, drafted["sequence"]]

observe = fn side ->
  {:ok, origin} = AtRestOnOn.begin(drafted, sources, holding, revision)

  request = fn state, station ->
    %{
      "token" => state.token,
      "operation" => "move",
      "station" => station,
      "source" => instrument.bar.source,
      "point" => instrument.bar.center,
      "side" => side
    }
  end

  {:error, duplicate_zero} = AtRestOnOn.operate(origin, revision, request.(origin, 0))
  stations = Enum.to_list(-1..-5//-1) ++ Enum.to_list(-4..5)

  {ordered, state} =
    Enum.map_reduce(stations, origin, fn station, state ->
      {:ok, changed, %{reading: reading, selectioning: %{kind: "Selectioning"}}} =
        AtRestOnOn.operate(state, revision, request.(state, station))

      native = Enum.map(reading.chart_section, &CardRelationings.native_point(&1, side))

      inverse_error =
        native |> Enum.zip_with(reading.section, &V.norm(V.sub(&1, &2))) |> Enum.max()

      record =
        reading
        |> Map.take([:station, :fold, :grip, :return_residual, :seven])
        |> Map.put(:chart_inverse_residual, inverse_error)
        |> Map.put(
          :receivers,
          Enum.map(reading.receivers, &Map.take(&1, [:office, :finite, :mounted]))
        )

      {record, changed}
    end)

  {:error, limit} = AtRestOnOn.operate(state, revision, request.(state, 6))
  {:error, other_limit} = AtRestOnOn.operate(state, revision, request.(state, -6))
  {:error, stale} = AtRestOnOn.operate(state, ["stale"], request.(state, 1))

  {:ok, restored, %{returned: true}} =
    AtRestOnOn.operate(state, revision, %{"operation" => "return", "token" => state.token})

  true = restored.approach == origin.approach

  %{
    side: side,
    samples: ordered,
    restored: restored.approach.bar_scan,
    refusals: [duplicate_zero, limit, other_limit, stale]
  }
end

a = observe.("A")
b = observe.("B")
[_start, finish] = Computatorium.reference().seam
axis = V.unit(V.sub(finish, hd(Computatorium.reference().seam)))
hypothetical = RoomRibbon.rotate([0, 1, 0], axis, 3 * :math.pi() / 4)
eye = instrument.eye.origin
crossing = instrument.crossing.corners
upper_45 = fn v -> RoomRibbon.rotate(v, [1, 0, 0], :math.pi() / 4) end
lower_90 = fn v -> RoomRibbon.rotate(v, [0, -1, 0], :math.pi() / 2) end
gauge = AtRestTableGauge.gauge()
[[_, _, far], [_, _, near]] = gauge.stock["bounds"]
[g0, g1] = gauge.section
delta = V.sub(g1, g0)

gauge_hits =
  Enum.map([far, near], fn z ->
    t = (z - List.last(g0)) / List.last(delta)
    %{t: t, point: V.add(g0, V.scale(delta, t))}
  end)

cages = InscriptionResolution.curved_cages()
true = length(cages) == 25
glyph = fn cage -> cage["native"]["glyph"]["point"] end
[i11, _t12, u13, a14, _t15, i16] = selected = Enum.slice(cages, 10, 6)
line_midpoint = V.scale(V.add(glyph.(i11), glyph.(i16)), 0.5)
split = u13["native"]["toward"]["origin"]
shared = V.norm(V.sub(split, a14["native"]["from"]["origin"]))
machine = Enum.slice(cages, 18, 7)
machine_start = glyph.(hd(machine))
machine_end = glyph.(List.last(machine))
chord = V.sub(machine_end, machine_start)
length = V.norm(chord)
along = V.unit(chord)
[bar_left, bar_right] = instrument.bar.endpoints
width = V.norm(V.sub(bar_right, bar_left))

sample = fn cage ->
  offset = V.sub(glyph.(cage), machine_start)
  u = V.dot(along, offset)

  %{
    id: cage["id"],
    glyph: cage["letter"],
    along: u,
    off_straight_bar: V.norm(V.sub(offset, V.scale(along, u)))
  }
end

allocation = fn cage ->
  %{
    id: cage["id"],
    glyph: cage["letter"],
    interval: cage["interval"],
    start: cage["native"]["from"],
    finish: cage["native"]["toward"],
    glyph_position: glyph.(cage),
    cage_extent: cage["allocation"]
  }
end

frame = FurnishingSurface.geometry(0)

closure_trial = fn points, angle ->
  Enum.map(
    points,
    &V.add(frame.seam_center, RoomRibbon.rotate(V.sub(&1, frame.seam_center), axis, angle))
  )
end

upper_closed = closure_trial.(frame.upper, :math.pi() / 2)
lower_closed = closure_trial.(frame.lower, -:math.pi() / 2)

[[_, y_min, _], [_, y_max, _]] =
  pocket["center"]
  |> ProjectioningManifold.square(pocket["basis"], 2)
  |> Map.fetch!("corners")
  |> Enum.min_max_by(&Enum.at(&1, 1))
  |> Tuple.to_list()

closed = Enum.max(Enum.map(upper_closed ++ lower_closed, &abs(Enum.at(&1, 1) - 1.1)))
receiver = ProjectioningManifold.square(pocket["center"], pocket["basis"], 2)
planar_origin = frame.seam_center
planar_basis = [[1, 0, 0], [0, 0, 1], [0, -1, 0]]

receiver_chart =
  Enum.map(receiver["corners"], &CardThreshold.chart(&1, planar_origin, planar_basis))

table_y = Enum.at(Computatorium.registration().optics.finished_table, 1)
one_up = V.add(pocket["center"], [0, 1, 0])
glass = AtRestGlass.read(cards)
weave = SnailWeaveGeometry.model(SnailWeave.new())
weave_opening = Map.take(weave, [:crossing, :within_eye, :within_toward])

{door_width, door_height} =
  case survey["points"] do
    [d0, d1, _d2, d3] -> {V.norm(V.sub(d1, d0)), V.norm(V.sub(d3, d0))}
  end

extent_identity = fn name ->
  counts = name |> String.split() |> Enum.map(&String.length/1)
  %{text: name, words: counts, letters: Enum.sum(counts)}
end

report = %{
  inaugural: %{
    phases: Enum.map([cards, seated, within, roomed, confirmed], &InauguralComingAboard.phase/1),
    swirl: [signed.(2 * :math.pi(), 100), signed.(-2 * :math.pi(), 100), signed.(:math.pi(), 100)],
    door: door,
    width: door_width,
    height: door_height,
    receipt:
      Map.drop(AtRestNativeIII.read(confirmed, AtRestNativeIII.initial()).receipt, [:holding]),
    material: drafted["piece"],
    turn: TheatreStanding.current_turn(drafted)
  },
  source: %{
    world: Map.take(Computatorium.native_world(), ~w(eight six)),
    measures: Computatorium.measures(),
    halfway_table: AtRestTableGauge.signed_half(),
    band: Map.take(frame, [:seam, :bar]),
    reliable: Map.take(ProjectioningManifold.reliable(), ["guide", "here", "monitor", "staging"]),
    gauge: %{
      section: gauge.section,
      divided_axes: delta,
      seat_back_surface_hits: gauge_hits,
      hypothetical_135_arc: Enum.map([1, 1.5, 2], &(&1 * 3 * :math.pi() / 4))
    }
  },
  native_on_on: [a, b],
  optical: %{
    eye: instrument.eye,
    light: instrument.light,
    direction_135_about_guide: hypothetical,
    trial_135_from_seated_eye: ProjectioningManifold.incidence(crossing, eye, hypothetical),
    upper_after_lower: upper_45.(lower_90.([0, 0, 1])),
    lower_after_upper: lower_90.(upper_45.([0, 0, 1])),
    maximum_grip_to_here:
      ProjectioningManifold.incidence(
        crossing,
        List.last(a.samples).grip,
        V.sub(instrument.from_here, List.last(a.samples).grip)
      ),
    glass:
      Enum.map(
        glass.addresses,
        &Map.take(&1, [:label, :address, :stock_hit, :computational, :physical])
      )
  },
  closure_trial: %{
    upper: upper_closed,
    lower: lower_closed,
    plane_y_deviation: closed,
    receiving_two_y: [y_min, y_max],
    receiving_two_in_closure_chart: receiver_chart,
    installed: false
  },
  table_pin_trial: %{
    from_there: pocket["center"],
    world_one_up: one_up,
    remaining_table_y: table_y - Enum.at(one_up, 1),
    fitted: false
  },
  letters: %{
    count: length(cages),
    source: hd(cages)["source"],
    selected: Enum.map(selected, allocation),
    uncoiled_center_address_between_u_a: hd(a14["interval"]),
    u_a_boundary_residual: shared,
    u_a_boundary: split,
    straight_i_i_midpoint: line_midpoint,
    boundary_to_straight_midpoint_distance: V.norm(V.sub(line_midpoint, split)),
    machine_bar_trial: %{
      bar_span: width,
      glyph_chord: length,
      stations: Enum.map(machine, sample)
    },
    inscriptions:
      Enum.map(
        ["THIS ONE MACHINE FOR EVERY ONE", "THIS ONE MACHINE FOUR EVERY ONE"],
        extent_identity
      ),
    order_conditions: Enum.map([-0.5, 0, 0.5], &FurnishingSurface.normal_order/1)
  },
  historical_workshop: weave_opening
}

defmodule StableReadback do
  def ordered(map) when is_map(map) do
    map
    |> Enum.map(fn {key, value} -> {to_string(key), ordered(value)} end)
    |> Enum.sort_by(&elem(&1, 0))
    |> Jason.OrderedObject.new()
  end

  def ordered(list) when is_list(list), do: Enum.map(list, &ordered/1)
  def ordered(value), do: value
end

IO.puts(Jason.encode!(StableReadback.ordered(report), pretty: true))
