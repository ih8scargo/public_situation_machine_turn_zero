defmodule PublicSituationMachineTurnZero.Architecture.HeadTailRegistrationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CageCensus,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HeadTailRegistration,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  test "the source quarter enters the Crossing and misses the native Cage mouth" do
    cards = CardMotor.initial()
    reading = registration(cards)
    assert norm(sub(reading["circle"]["center"], [3, 1.1, -1.0])) < 1.0e-9
    assert reading["circle"]["radius"] == 2.0
    assert reading["seam"]["crossing"]["contact"].inside
    assert reading["seam"]["crossing"]["contact"].parameter == 1.0
    refute reading["seam"]["cage"]["contact"].inside
    assert reading["seam"]["cage"]["contact"].parameter < 0
    assert reading["seam"]["commonPoint"] == nil
    assert reading["carrier"]["thickness"] == nil
    assert reading["carrier"]["chartInverseResidual"] < 1.0e-9

    selected = HeadTailRegistration.selected_cell(CageCensus.resolve([7, 7, 7]))
    assert selected["address"] == "EIGHT/7/7/7"
    assert length(selected["faces"]) == 6
    assert Enum.all?(selected["faces"], &(length(&1["basis"]) == 3 && length(&1["basisB"]) == 3))
    assert selected["latticeToCarrier"] == nil

    for point <- reading["carrier"]["nativeToes"] do
      returned = point |> CardRelationings.point("B") |> CardRelationings.native_point("B")
      assert norm(sub(point, returned)) < 1.0e-9
    end

    purchase = reading["receiving"]["signedTailPurchase"]
    assert_in_delta abs(purchase["A"]), abs(purchase["B"]), 1.0e-9
  end

  test "the directed purchase has positive, negative, zero and missing-axis controls" do
    axis = [0, 1, 0]
    start = [1, 0, 0]

    for angle <- [-18, 0, 18] do
      radians = angle * :math.pi() / 180
      received = [:math.cos(radians), 0, -:math.sin(radians)]
      signed = HeadTailRegistration.signed_purchase(start, received, axis)
      assert_in_delta signed["A"], angle, 1.0e-9
      assert_in_delta abs(signed["B"]), abs(angle), 1.0e-9
    end

    assert HeadTailRegistration.signed_purchase(axis, start, axis) == nil
  end

  test "a collapsed Road retains its terminal landmark and refuses its directed purchase" do
    proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())
    point = hd(proposal["wedgings"])["center"]

    proposal =
      Map.update!(proposal, "wedgings", &Enum.map(&1, fn row -> %{row | "center" => point} end))

    reading =
      HeadTailRegistration.read(proposal, FurnishingSurface.road_registration(proposal), nil)

    assert reading["road"]["developed"] == 0
    assert reading["tail"]["point"] == point
    assert reading["tail"]["direction"] == nil
    assert reading["receiving"]["signedTailPurchase"] == nil
    assert reading["receiving"]["finite"]["contact"] == nil
    assert reading["receiving"]["finite"]["refusal"] =~ "no distinct terminal segment"
  end

  test "an ordinary guarded material TURN retains the exact earlier Head and Tail comparison" do
    prepared =
      CardMotor.initial()
      |> command("ordinary_aboard")
      |> command("ordinary_text", %{"text" => "G", "turn" => "0"})
      |> command("ordinary_square", %{"index" => 3})

    compare = registration(prepared)
    assert compare["acquisition"] == "prospective"
    assert TheatreStanding.current_turn(prepared) == nil

    proposal = FurnishingSurface.ordinary_proposal(prepared)
    token = FurnishingSurface.token(prepared, proposal)
    acquired = command(prepared, "surface_open", %{"token" => token})
    receipt = TheatreStanding.current_turn(acquired)["reciprocalSuccession"]
    reading = receipt["headTail"]
    assert reading["acquisition"] == "qualified computational"
    assert reading["head"] == compare["head"]
    assert reading["tail"] == compare["tail"]
    assert reading["result"]["revision"] == compare["head"]["draftRevision"]
    assert registration(acquired)["predecessor"]["turn"] == 1

    assert {:error, _} =
             CardMotor.command(acquired, :ft, "surface_open", %{
               "token" => token,
               "holding" => "personal"
             })
  end

  defp registration(cards) do
    proposal = FurnishingSurface.ordinary_proposal(cards)

    HeadTailRegistration.read(
      proposal,
      FurnishingSurface.road_registration(proposal),
      TheatreStanding.current_turn(cards)
    )
  end

  defp command(cards, operation, params \\ %{}) do
    {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", "personal"))
    next
  end
end
