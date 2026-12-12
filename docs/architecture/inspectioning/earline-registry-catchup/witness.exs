alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestNativeIII,
  AtRestOnOn,
  AtRestScene,
  AtRestSeatBack,
  AtRestSuccessor,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  ResponsiveApproach,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.SnailBody

[build] = System.argv()
{runtime, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(runtime)
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)
true = instrument.eye.hit.inside and instrument.eye.hit.parameter > 0
false = instrument.light.hit.inside

arc = SnailBody.reference_arc()
145 = length(arc.samples)
raw_point = fn i -> Enum.at(arc.samples, i).point end

sample_inverse =
  Enum.max(
    for %{point: point} <- arc.samples do
      restored = point |> CardRelationings.point("B") |> CardRelationings.native_point("B")
      Enum.max(Enum.zip_with(point, restored, fn a, b -> abs(a - b) end))
    end
  )

door = InauguralComingAboard.prepared()
[first, second] = InauguralComingAboard.pockets(door)
[] = InauguralComingAboard.pockets("ROOMING/02")

{:ok, original} =
  InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

{:ok, alternate} =
  InauguralComingAboard.prospect(door, second["key"], [0, 0], ResponsiveApproach.initial())

roomed =
  Enum.reduce(
    [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}}
    ],
    CardMotor.initial(),
    fn {operation, params}, cards ->
      {:ok, result} =
        CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "personal"))

      result
    end
  )

{:ok, first_live} =
  CardMotor.command(roomed, :ft, "inaugural_confirm", %{
    "holding" => "personal",
    "lock" => original
  })

{:ok, alternate_live} =
  CardMotor.command(roomed, :ft, "inaugural_confirm", %{
    "holding" => "personal",
    "lock" => alternate
  })

{:error, repeat} =
  CardMotor.command(first_live, :ft, "inaugural_confirm", %{
    "holding" => "personal",
    "lock" => alternate
  })

nil = TheatreStanding.current_turn(alternate_live)

{:ok, authored} =
  CardMotor.command(first_live, :ft, "ordinary_text", %{
    "text" => "Disposable Registry witness",
    "turn" => "0"
  })

read = fn cards ->
  native = AtRestNativeIII.read(cards, AtRestNativeIII.initial())
  framing = AtRestSuccessor.read(cards, "personal")
  seat = AtRestSeatBack.read(cards, sources)

  %{
    pocket: cards["pocket"]["key"],
    first: native.receipt.pocket,
    successor_source: get_in(native, [:successor_receipt, "source"]),
    framing_receipts: Map.new(framing.pockets, &{&1.key, &1.native_receipt}),
    seatback_address: seat.pocket,
    seatback_receivers:
      Map.new(seat.receivers, &{&1.key, %{address: &1.address, present: &1.native_receipt}}),
    authored_turn: TheatreStanding.current_turn(cards)
  }
end

supported = function_exported?(InauguralComingAboard, :successor_candidate, 1)
baseline = read.(authored)

successor =
  if supported do
    candidate = apply(InauguralComingAboard, :successor_candidate, [authored])
    # An off-centre but bounded purchase detects readers that synthesize the center.
    address = [0.03, -0.02]
    args = Map.merge(candidate, %{"address" => address, "placement" => "from-within"})
    {:ok, lock} = apply(InauguralComingAboard, :successor_prospect, [authored, args])

    request = %{
      "holding" => "personal",
      "face" => "A",
      "lock" => lock,
      "expected_sequence" => authored["sequence"]
    }

    {:error, wrong_face} =
      CardMotor.command(authored, :ft, "inaugural_successor", %{request | "face" => "B"})

    {:ok, continued} = CardMotor.command(authored, :ft, "inaugural_successor", request)
    {:error, duplicate} = CardMotor.command(continued, :ft, "inaugural_successor", request)
    true = FurnishingSurface.read(continued) == FurnishingSurface.read(authored)
    before = read.(authored)
    after_read = read.(continued)
    true = after_read.first == before.first
    true = after_read.pocket == second["key"]
    true = after_read.successor_source == second["key"]
    false = after_read.framing_receipts[second["key"]]
    false = after_read.seatback_receivers[second["key"]].present
    true = after_read.seatback_receivers[second["key"]].address != address
    nil = after_read.authored_turn

    %{
      readback: after_read,
      authorized_locative_address: lock["address"],
      exact_predecessor: lock["predecessor"]["pocket"],
      offset_from_predecessor: lock["through"]["offsetA"],
      material_receipt: lock["materialReceipt"],
      wrong_face: wrong_face,
      duplicate: duplicate
    }
  end

stage = BoundedStageOne.registration(build, ApplianceShell.read(scene), sources)
stage_shape = %{fields: Map.keys(stage) |> Enum.sort(), comparison_survives: true}

helix =
  if Code.ensure_loaded?(HelicalNext) do
    reference = apply(HelicalNext, :reference, [])
    a = apply(HelicalNext, :regarding, [reference, "A"])
    b = apply(HelicalNext, :regarding, [reference, "B"])

    max_inverse =
      Enum.zip(a.stations, b.stations)
      |> Enum.map(fn {source, measured} ->
        Enum.max(Enum.zip_with(source.point.a, measured.point.inverse, fn x, y -> abs(x - y) end))
      end)
      |> Enum.max()

    %{
      native_prepared_count: length(a.stations),
      fixed_eye: a.fixed_eye.a,
      independent_light: a.independent_light.a,
      a_station_step: a.station_step,
      b_station_step_as_returned: b.station_step,
      a_net_pitch: a.next_pitch,
      b_net_pitch: b.next_pitch,
      max_inverse: max_inverse,
      opening: a.opening,
      mounted_wheel: a.mounted_wheel,
      gauge_binding: a.gauge_station_binding
    }
  end

IO.puts(
  Jason.encode!(%{
    build: build,
    geometry: scene.geometry_revision,
    sample_count: length(arc.samples),
    native_span_degrees: 540,
    sample_winding_endpoints: [raw_point.(0), raw_point.(96)],
    sample_max_inverse: sample_inverse,
    seat: sources["seat"].origin,
    civic_tunneling_things: sources["tunneling-reference"].source,
    eye: instrument.eye.hit,
    light: instrument.light.hit,
    historical_second_as_alternative: read.(alternate_live),
    repeated_inaugural_confirmation: repeat,
    baseline: baseline,
    confirmed_same_room_successor: successor,
    helical: helix,
    phase: stage_shape
  })
)
