defmodule PublicSituationMachineTurnZero.Architecture.AtRestWaterTableTest do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestWaterTable,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach
  }

  test "identical eligible pre-draft cards lose two different bearings" do
    cards = first_pocketing()

    draft = %{
      "text" => "I",
      "turn" => "0",
      "expected_occasion" => FurnishingSurface.ordinary_occasion(cards)
    }

    samples =
      for angle <- [-5.710593137499642, 26.56505117707799] do
        {:ok, next} =
          CardMotor.command(cards, :ft, "ordinary_text", Map.put(draft, "bearing", angle))

        get_in(next, ["inaugural_coming_aboard", "firstHead"])
      end

    assert [head, head] = samples
    assert Map.keys(head) |> Enum.sort() == ["character", "revision"]
    assert head["character"] == "I"
  end

  test "Water Table section keeps unresolved joints NIL and returns the signed survey offset" do
    cards = first_pocketing()
    a = AtRestWaterTable.read(cards, "A", "ROOMING/01", "ROOMING/02")
    b = AtRestWaterTable.read(cards, "B", "ROOMING/01", "ROOMING/02")

    assert a.original.first == [0, 0]
    assert a.original.wheel_at_issuing == nil
    assert a.original.touch_offset == nil
    assert a.mounting.normal == nil
    assert a.mounting.tip_signed_distances == nil
    assert a.landing.finite_sweep_clearance == nil
    assert a.landing.modeled_here_clearance > 0
    assert a.landing.here == a.landing.inverse_origin
    assert b.landing.here == CardRelationings.point(a.landing.here, "B")
    assert b.landing.next.threshold == CardRelationings.point(a.landing.next.threshold, "B")
    assert a.courses.pointing_rod == nil
    assert a.courses.prepared.elevation == 45
    assert_in_delta Enum.at(a.courses.prepared.direction, 1), :math.sqrt(0.5), 1.0e-12
    assert a.courses.prepared.five_forward_miss > 0

    b_first = AtRestWaterTable.read(cards, "B", "ROOMING/05", "ROOMING/06")
    assert b_first.original.first == nil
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
