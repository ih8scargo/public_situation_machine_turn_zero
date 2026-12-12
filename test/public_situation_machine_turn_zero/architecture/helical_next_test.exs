defmodule PublicSituationMachineTurnZero.Architecture.HelicalNextTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    AtRestOnOn,
    AtRestScene,
    AtRestSeatBack,
    AtRestSuccessor,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding,
    TunnelingReference
  }

  test "prepared NEXT carries signed station recurrence and the fixed seated Eye" do
    reference = HelicalNext.reference()
    a = HelicalNext.regarding(reference, "A")
    b = HelicalNext.regarding(reference, "B")

    for {measured, expected} <- [
          {a.next_pitch, [0, 1, 0]},
          {b.next_pitch, [0, 0, -1]},
          {a.station_step.up, [0, 0.125, 0]},
          {b.station_step.up, [0, 0, -0.125]}
        ] do
      Enum.zip_with(measured, expected, &assert_in_delta(&1, &2, 1.0e-12))
    end

    assert a.courses.spatial.count == 145
    assert a.courses.spatial.indices == [0, 144]
    assert a.courses.spatial.degrees == 540
    assert a.courses.spatial.winding == [0, 96]
    assert a.courses.prepared.count == length(a.stations)
    assert a.courses.historical_nav.count == 169
    refute a.courses.historical_nav.mounted_here
    assert a.opening.mounted_boundary == nil
    assert a.gauge_station_binding == nil
    assert a.fixed_eye.a == b.fixed_eye.a
    assert a.independent_light.a == b.independent_light.a

    for {source, recovered} <- Enum.zip(a.stations, b.stations) do
      assert source.degrees == source.index * 45
      assert source.ordinal == rem(source.index, 8)

      Enum.zip_with(source.point.a, recovered.point.inverse, &assert_in_delta(&1, &2, 1.0e-12))
    end

    for {origin, next} <- Enum.zip(a.stations, Enum.drop(a.stations, 8)) do
      assert origin.ordinal == next.ordinal

      Enum.zip_with(origin.point.a, next.point.a, &Kernel.-(&2, &1))
      |> Enum.zip_with(a.next_pitch, &assert_in_delta(&1, &2, 1.0e-12))
    end
  end

  test "a locative successor keeps the exact first occasion, draft, holding and TURN" do
    first = first_pocketing()

    {:ok, authored} =
      CardMotor.command(first, :ft, "ordinary_text", %{
        "text" => "One signed draft",
        "turn" => "0"
      })

    candidate = InauguralComingAboard.successor_candidate(authored)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        authored,
        Map.merge(candidate, %{
          "address" => [0, 0],
          "placement" => "from-within"
        })
      )

    assert_in_delta hd(lock["through"]["offsetA"]), 1.337425367, 1.0e-9

    request = %{
      "holding" => "personal",
      "face" => "A",
      "lock" => lock,
      "expected_sequence" => authored["sequence"]
    }

    for adverse <- [
          %{request | "holding" => "work"},
          %{request | "face" => "B"},
          %{request | "expected_sequence" => authored["sequence"] - 1},
          put_in(request, ["lock", "predecessor", "occasion"], 0),
          put_in(request, ["lock", "authoredRevision"], "other"),
          put_in(request, ["lock", "receiver", "doorSource"], "substitute"),
          put_in(request, ["lock", "source"], candidate["predecessor"]["pocket"]),
          put_in(request, ["lock", "door"], "ROOMING/02"),
          put_in(request, ["lock", "address"], [8, 8]),
          put_in(request, ["lock", "placement"], "alongside")
        ] do
      assert {:error, _} = CardMotor.command(authored, :ft, "inaugural_successor", adverse)
    end

    assert {:error, _} = CardMotor.command(authored, :tf, "inaugural_successor", request)
    assert {:ok, next} = CardMotor.command(authored, :ft, "inaugural_successor", request)
    assert next["pocket"]["key"] == candidate["source"]
    assert FurnishingSurface.read(next) == FurnishingSurface.read(authored)
    assert TheatreStanding.current_turn(next) == nil

    earlier = AtRestNativeIII.read(authored, AtRestNativeIII.initial())
    later = AtRestNativeIII.read(next, AtRestNativeIII.initial())
    assert earlier.receipt == later.receipt
    assert later.successor_receipt["predecessor"] == candidate["predecessor"]
    assert later.successor_receipt["materialReceipt"] == nil
    refute later.successor
    assert {:error, _} = CardMotor.command(next, :ft, "inaugural_successor", request)
  end

  test "the exact off-center successor appears in Framing, Seat-back and the directed finite comparison" do
    {:ok, first} =
      CardMotor.command(first_pocketing(), :ft, "ordinary_text", %{
        "text" => "The same authored draft and Head",
        "turn" => "0"
      })

    candidate = InauguralComingAboard.successor_candidate(first)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        first,
        Map.merge(candidate, %{"address" => [0.03, -0.02], "placement" => "from-within"})
      )

    assert {:ok, next} =
             CardMotor.command(first, :ft, "inaugural_successor", %{
               "holding" => "personal",
               "face" => "A",
               "lock" => lock,
               "expected_sequence" => first["sequence"]
             })

    receipts = AtRestNativeIII.locative_receipts(next)
    assert [0.03, -0.02] == receipts.successor["address"]

    assert [true, true] ==
             Enum.map(AtRestSuccessor.read(next, "personal").pockets, & &1.native_receipt)

    seat = AtRestSeatBack.read(next, sources())
    assert seat.pocket == candidate["source"]
    assert Enum.map(seat.receivers, & &1.address) == [[0, 0], [0.03, -0.02]]

    a = TunnelingReference.read(receipts, "A")
    b = TunnelingReference.read(receipts, "B")
    assert Enum.map(a.through, &CardRelationings.point(&1, "B")) == b.through
    assert_in_delta a.entry.center_forward.parameter, 1.5, 1.0e-9
    assert_in_delta a.exit.center_forward.parameter, 3.228035085, 1.0e-9

    for comparison <- [a.entry, a.exit] do
      assert comparison.elected_ray.inside
      assert_in_delta comparison.elected_ray.parameter, 1.0, 1.0e-9
      assert comparison.center_reverse.parameter < 0
      refute comparison.exterior.inside
    end

    assert a.contrary.directed_receivers == []
    assert a.occupied == nil

    sources = sources()
    assert {:ok, before} = AtRestOnOn.begin(first, sources, "personal", :first)
    assert {:ok, after_successor} = AtRestOnOn.begin(next, sources, "personal", :successor)
    assert before.subject.head == after_successor.subject.head
    assert before.subject.tail == after_successor.subject.tail
    assert before.subject.section == after_successor.subject.section

    assert {:ok, _, %{reading: pivot}} =
             AtRestOnOn.operate(after_successor, :successor, %{
               "operation" => "move",
               "source" => after_successor.instrument.bar.source,
               "point" => after_successor.instrument.bar.center,
               "station" => 1,
               "side" => "A",
               "token" => after_successor.token
             })

    assert pivot.succeeding_projection.source == candidate["source"]
    assert pivot.succeeding_projection.finite
    assert pivot.succeeding_projection.mounted == false
  end

  test "ON-ON carries the one authored extent through both charts and returns to the exact station" do
    {:ok, cards} =
      CardMotor.command(first_pocketing(), :ft, "ordinary_text", %{
        "text" => "An authored finite section through the native Table",
        "turn" => "0"
      })

    sources = sources()
    assert {:ok, state} = AtRestOnOn.begin(cards, sources, "personal", :current)
    assert {:error, _} = AtRestOnOn.begin(cards, sources, "foreign", :current)
    assert {:error, _} = reciprocal(state, :current, "B")
    bar = state.instrument.bar

    params = %{
      "operation" => "move",
      "side" => "A",
      "source" => bar.source,
      "point" => bar.center,
      "station" => 1,
      "token" => state.token
    }

    assert {:ok, drawn, %{reading: a}} = AtRestOnOn.operate(state, :current, params)
    assert {:ok, opposite, %{reading: b}} = reciprocal(drawn, :current, "B")
    assert {:error, _} = reciprocal(opposite, :current, "B")
    assert {:error, _} = reciprocal(opposite, :stale, "A")
    assert {:error, _} = AtRestOnOn.operate(opposite, :current, %{params | "side" => "B"})

    assert a.section == b.section
    assert a.head == b.head
    assert a.tail == b.tail
    assert b.purchase_side == "A"
    assert a.optics.eye.incidence.inside
    refute b.optics.light.incidence.inside
    assert Enum.map(a.section, &CardRelationings.point(&1, "B")) == b.chart_section

    assert {:ok, from_b, %{reading: moved}} =
             AtRestOnOn.operate(opposite, :current, %{
               params
               | "station" => 2,
                 "side" => "B",
                 "token" => opposite.token
             })

    assert moved.section != b.section
    assert moved.subject == b.subject
    assert moved.head == a.head
    assert moved.tail == a.tail
    assert moved.return_residual < 1.0e-10

    assert {:ok, back, %{reading: restored}} = reciprocal(from_b, :current, "A")
    assert restored.section == moved.section

    assert {:ok, cleared, %{returned: true}} =
             AtRestOnOn.operate(back, :current, %{"operation" => "return", "token" => back.token})

    assert cleared.approach == state.prior
    assert cleared.contact == nil
    assert cleared.regarding_side == nil
  end

  defp reciprocal(state, revision, side) do
    AtRestOnOn.operate(state, revision, %{
      "token" => state.token,
      "operation" => "reciprocal",
      "side" => side
    })
  end

  defp sources, do: Map.new(AtRestScene.read().things, &{&1.id, &1})

  defp first_pocketing do
    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

    for {operation, params} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => prospect}}
        ],
        reduce: CardMotor.initial() do
      cards ->
        {:ok, next} =
          CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "personal"))

        next
    end
  end
end
