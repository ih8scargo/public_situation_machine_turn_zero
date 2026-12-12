defmodule PublicSituationMachineTurnZero.Architecture.HelicalNextTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardMotor,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  test "prepared NEXT carries signed station recurrence and the fixed seated Eye" do
    reference = HelicalNext.reference()
    a = HelicalNext.regarding(reference, "A")
    b = HelicalNext.regarding(reference, "B")

    for {measured, expected} <- [
          {a.next_pitch, [0, 1, 0]},
          {b.next_pitch, [0, 0, -1]},
          {a.station_step.up, [0, 0.125, 0]}
        ] do
      Enum.zip_with(measured, expected, &assert_in_delta(&1, &2, 1.0e-12))
    end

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
