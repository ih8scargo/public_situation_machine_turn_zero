defmodule PublicSituationMachineTurnZero.Architecture.OperativeStringingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HeadTailRegistration,
    OperativeStringing
  }

  test "the same native occurrence carries prospective and guarded computational custody" do
    cards =
      CardMotor.initial()
      |> operate("ordinary_aboard", %{})
      |> operate("ordinary_text", %{"text" => "ROOM", "turn" => "0"})
      |> operate("ordinary_square", %{"index" => 3})

    plan = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(plan)
    string = HeadTailRegistration.read(plan, road, nil)
    prepared = OperativeStringing.read(plan, road, string, nil)

    assert prepared["term"] == plan["draftDigest"]
    assert prepared["sourceLetter"]["cage"] == "inscription-letter-1"

    offices = prepared["machineDatum"]["sixth"]
    assert Enum.map(offices, &Enum.at(&1["A"].center, 1)) == [0, 6, 6, 12]
    assert Enum.all?(offices, &(&1["B"].center == CardRelationings.point(&1["A"].center, "B")))

    assert prepared["receiver"]["finite"]["standing"] == "finite comparative contact"
    assert prepared["chaining"]["road"]["receivingAddress"] == road["receivingAddress"]
    assert prepared["chaining"]["disposition"] == "prospective reservation"
    assert prepared["chaining"]["physicalSecuring"] == nil
    assert prepared["stringing"]["extent"] == 1.5
    assert prepared["stringing"]["physicalIssue"] == nil
    assert prepared["result"] == nil

    result = %{"turn" => 1, "revision" => plan["draftDigest"], "material" => "test material"}
    acquired = OperativeStringing.read(plan, road, Map.put(string, "result", result), nil)

    assert acquired["result"] == result
    assert acquired["stringing"] == prepared["stringing"]
    assert acquired["chaining"]["disposition"] == "retained computational reservation"

    refused_string =
      put_in(string, ["receiving", "finite", "standing"], "refused finite contact")

    refused = OperativeStringing.read(plan, road, refused_string, nil)
    assert refused["chaining"]["disposition"] == "finite receiver refused"
    assert refused["result"] == nil
  end

  test "the isolated bore positive carries both adverse joins through the reciprocal chart" do
    a = OperativeStringing.joint("A")
    b = OperativeStringing.joint("B")

    assert_in_delta a.centered_margin, 0.257631487, 5.0e-10
    assert_in_delta a.lower.occupation, 0.20, 1.0e-12
    assert b.lower.stop == CardRelationings.point(a.lower.stop, "B")
    assert b.upper.pickup == CardRelationings.point(a.upper.pickup, "B")
    assert b.installed_continuation == nil
  end

  defp operate(cards, command, params) do
    {:ok, next} = CardMotor.command(cards, :ft, command, Map.put(params, "holding", "CR-038"))
    next
  end
end
