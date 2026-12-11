defmodule PublicSituationMachineTurnZero.Architecture.TwoArrowsTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    TheatreStanding,
    TwoArrows
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, scale: 2, sub: 2]

  test "directed finite incidence distinguishes useful, reversed, skew, exterior and ambiguous meetings" do
    a = ray([0, 0, 0], [1, 0, 0])
    b = ray([1, -1, 0], [0, 2, 0])

    assert %{"point" => point, "parameters" => [1.0, 0.5], "refusal" => nil} =
             TwoArrows.directed_incidence(a, b, :segment)

    assert point == [1, 0, 0]

    for {changed, message} <- [
          {ray([-1, -1, 0], [0, 2, 0]), "behind"},
          {ray([1, -3, 0], [0, 2, 0]), "beyond"},
          {ray([1, -1, 1], [0, 2, 0]), "Skew"},
          {ray([0, 1, 0], [1, 0, 0]), "Parallel"},
          {ray([1, 0, 0], [1, 0, 0]), "Coincident"},
          {nil, "unavailable"}
        ] do
      assert %{"point" => nil, "refusal" => refusal} =
               TwoArrows.directed_incidence(a, changed, :segment)

      assert refusal =~ message
    end
  end

  test "two elected meetings retain the held Tail and furnish the succeeding receipt reference" do
    initial = command(CardMotor.initial(), "ordinary_aboard")

    Enum.reduce([{[0.2, 0.1], 9}, {[-0.1, 0.15], 18}], initial, fn {address, pivot}, cards ->
      prior = TheatreStanding.current_turn(cards)
      before = prepare(cards)
      index = (prior && prior["index"]) || 0

      draft =
        command(cards, "ordinary_text", %{
          "text" => "Synthetic Road #{index}",
          "turn" => "#{index}"
        })

      directed =
        command(draft, "ordinary_regarding", %{
          "occasion" => FurnishingSurface.ordinary_occasion(draft),
          "action" => "point",
          "along" => 0,
          "pivot" => pivot,
          "address" => address
        })

      ready = command(directed, "ordinary_square", %{"index" => 3})
      prepared = prepare(ready)
      assert TheatreStanding.current_turn(ready) == prior
      assert prepared["tail"]["held"] == before["tail"]["held"]
      assert prepared["tail"]["closure"]["end"] == nil
      assert prepared["tail"]["closure"]["standing"] == "held"
      meeting = prepared["head"]["prospectivePinning"]
      assert meeting["standing"] == "prospective PINNING"
      assert Enum.all?(meeting["charts"]["A"]["parameters"], &(&1 > 0))
      refute meeting["crossing"]["eye"].inside
      refute meeting["obstruction"]["geometricThrough"]

      assert norm(
               sub(
                 meeting["point"],
                 CardRelationings.native_point(meeting["charts"]["B"]["point"], "B")
               )
             ) < 1.0e-9

      proposal = FurnishingSurface.ordinary_proposal(ready)

      if prior do
        road = FurnishingSurface.road_registration(proposal)

        zero =
          TwoArrows.prepare(
            proposal,
            %{road | "developed" => 0, "projection" => %{"weight" => 0}},
            prior
          )

        assert zero["projectioning"]["developed"] == 0
        assert zero["tail"]["held"] == before["tail"]["held"]
        assert zero["tail"]["held"]["direction"] != nil
        assert zero["head"]["prospectivePinning"] == meeting
        assert zero["tail"]["closure"]["end"] == nil
      end

      reversed = update_in(proposal["opticalPurchase"], ["eye", "direction"], &scale(&1, -1))
      assert TwoArrows.optical_meeting(reversed)["refusal"] =~ "behind"
      token = FurnishingSurface.token(ready, proposal)
      acquired = command(ready, "surface_open", %{"token" => token})
      receipt = TheatreStanding.current_turn(acquired)["reciprocalSuccession"]["twoArrows"]
      assert receipt["result"]["turn"] == index + 1
      assert receipt["head"]["prospectivePinning"] == meeting

      assert receipt["tail"]["consequence"]["pinning"] ==
               prepared["head"]["precedingPinning"]["point"]

      assert receipt["tail"]["reZippering"]["standing"] == "held"
      assert prepare(acquired)["head"]["precedingPinning"]["point"] == meeting["point"]

      assert {:error, _} =
               CardMotor.command(acquired, :ft, "surface_open", %{
                 "token" => token,
                 "holding" => "synthetic"
               })

      acquired
    end)
  end

  defp prepare(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)

    TwoArrows.prepare(
      proposal,
      FurnishingSurface.road_registration(proposal),
      TheatreStanding.current_turn(cards)
    )
  end

  defp ray(origin, direction), do: %{"origin" => origin, "direction" => direction}

  defp command(cards, operation, data \\ %{}) do
    {:ok, result} =
      CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "synthetic"))

    result
  end
end
