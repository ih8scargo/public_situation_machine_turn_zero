alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestOnOn,
  AtRestScene,
  AtRestSeatBack,
  AtRestTableGauge,
  CardMotor,
  Computatorium,
  InauguralComingAboard,
  NinthPerch,
  ResponsiveApproach,
  TheatreStanding
}

defmodule OrderedRecord do
  def encode(value) when is_map(value) do
    value
    |> Enum.map(fn {k, v} -> {to_string(k), encode(v)} end)
    |> Enum.sort_by(&elem(&1, 0))
    |> Jason.OrderedObject.new()
  end

  def encode(value) when is_list(value), do: Enum.map(value, &encode/1)
  def encode(value), do: value
end

initial = CardMotor.initial()
holding = "earline-detached-regarding"
revision = ["detached-regarding"]
command = fn cards, name, data ->
  CardMotor.command(cards, :ft, name, Map.put(data, "holding", holding))
end

door = InauguralComingAboard.prepared()
[first, second | _] = InauguralComingAboard.pockets(door)
{:ok, seated} = command.(initial, "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{"direction" => 1})
{:ok, roomed} = command.(within, "inaugural_rooming", %{"door" => door})

{:ok, lock} =
  InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

{:ok, confirmed} = command.(roomed, "inaugural_confirm", %{"lock" => lock})
{:ok, drafted} = command.(confirmed, "ordinary_text", %{"text" => "T", "turn" => "0"})
scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})
seat_original = AtRestSeatBack.read(drafted, things)
{:ok, alternate} = AtRestSeatBack.elect(drafted, things, holding, second["key"])
{:error, unrelated} = AtRestSeatBack.elect(drafted, things, holding, "foreign-pocket")
true = seat_original.pocket == first["key"] and alternate.pocket == second["key"]
true = seat_original == AtRestSeatBack.read(drafted, things)

{:ok, onon} = AtRestOnOn.begin(drafted, things, holding, revision)
{:ok, drawn, drawing} =
  AtRestOnOn.operate(onon, revision, %{
    "operation" => "move",
    "token" => onon.token,
    "station" => 1,
    "source" => onon.instrument.bar.source,
    "point" => onon.instrument.bar.center,
    "side" => "A"
  })

closure = fn state, action, extra ->
  params = Map.merge(extra, %{"action" => action, "token" => state.token})
  AtRestOnOn.closure(state, revision, drafted, holding, params)
end

{:ok, fitting, _} = closure.(drawn, "begin", %{})
{:ok, centered, accepted} = closure.(fitting, "fit", %{"value" => "first"})
{:ok, halfway, first_half} = closure.(centered, "half", %{})
{:ok, top, second_half} = closure.(halfway, "half", %{})
{:error, coincidence} = closure.(top, "fit", %{"value" => "coincident"})
{:error, offset} = closure.(top, "fit", %{"value" => "offset"})
{:error, entry} = closure.(top, "entry", %{})

{:ok, restored, %{returned: true}} =
  AtRestOnOn.operate(top, revision, %{"operation" => "return", "token" => top.token})

true = restored.approach == onon.approach and restored.closure == nil
nil = drafted["piece"]
nil = TheatreStanding.current_turn(drafted)

gauge = AtRestTableGauge.gauge()
[_, end_at] = gauge.section
[start_at | _] = gauge.section
[_, _, near_stock] = hd(gauge.stock["bounds"])
t = (near_stock - List.last(start_at)) / (List.last(end_at) - List.last(start_at))
gauge_hit = Enum.zip_with(start_at, end_at, fn a, b -> a + (b - a) * t end)

# The Human's scalar comparison, with no physical margin or aperture inference.
developed = 1.3962357113
reference = :math.sqrt(2)
delta = reference - developed

data = %{
  seat: %{
    original: Map.take(seat_original, [:pocket, :here_here, :from_here, :seat_chord, :mounted]),
    alternate: Map.take(alternate, [:pocket, :here_here, :from_here, :seat_chord, :mounted]),
    unrelated_refusal: unrelated,
    source_reread_equals_prior: true
  },
  on_on: Map.take(drawing.reading, [:station, :fold, :grip, :return_residual]),
  selectioning: Map.take(drawing.selectioning, [:kind, :sound]),
  native_rays: Map.take(onon.instrument, [:eye, :light, :from_here]),
  fitting: %{
    subject_unchanged: Enum.all?([accepted, first_half, second_half], &(&1.closure.held == accepted.closure.held)),
    trial: Map.take(accepted.closure.fit, [:a, :b, :basis, :open, :thickness, :carriers]),
    optical: Enum.map([accepted, first_half, second_half], & &1.closure.light),
    coincidences_and_entry: [coincidence, offset, entry],
    returned_station: restored.approach.bar_scan,
    acquired_piece: drafted["piece"],
    current_turn: TheatreStanding.current_turn(drafted)
  },
  established_objects: %{
    gauge: %{source: things["gauge"].source, datum: things["gauge"].origin, seat_back_hit: gauge_hit},
    table: Computatorium.registration().optics,
    ninth: Map.take(NinthPerch.read(), [:origin, :eighth_reference]),
    axle: Map.take(AtRestAxleSection.read(), [:source, :origin, :basis, :box, :bore, :width, :axial_interval])
  },
  scalar_comparison: %{
    developed: developed, sqrt_two: reference, difference: delta, divided_for_regarding: delta / 2,
    physical_margin: nil
  }
}

IO.puts(Jason.encode!(OrderedRecord.encode(data), pretty: true))
