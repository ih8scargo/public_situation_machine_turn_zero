defmodule PublicSituationMachineTurnZero.Architecture.ClaspedPassageTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ClaspedSections,
    SeatEqualization,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  test "the exact material survives two prepared successors, refusal, departure and further fashioning" do
    [first, second] = CardThreshold.source()["pockets"]

    prior =
      CardMotor.initial()
      |> Map.put("developed_pretend", true)
      |> command("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
      |> command("take_seat")
      |> open(first, 0)
      |> open(second, 1)
      |> open(first, 2)
      |> fashion("G · inherited")
      |> command("puff_seat")

    staged = fashion(prior, "G")
    id = staged["piece"]["id"]

    assert {:error, _} =
             CardMotor.command(staged, :ft, "stage_clasped", %{"id" => id, "holding" => "test"})

    clasped = command(staged, "regard_posture", %{"posture" => "CLASPING"})

    assert {:error, _} =
             CardMotor.command(clasped, :tf, "stage_clasped", %{"id" => id, "holding" => "test"})

    stage = command(clasped, "stage_clasped", %{"id" => id})
    first_record = ClaspedPassage.active(stage)
    departed = command(stage, "leave_seat")
    assert SeatEqualization.read(departed)["prepared"] == nil
    assert ClaspedPassage.active(departed) == first_record
    reseated = command(departed, "take_seat")

    elected = command(reseated, "elect_pocket", %{"id" => second["key"]})
    data = %{"id" => second["key"], "preceding" => 3, "holding" => "test"}
    unclasped = command(elected, "regard_posture", %{"posture" => "UN-CLASPING"})
    assert {:error, _} = CardMotor.command(unclasped, :ft, "open_pocket", data)

    assert {:error, _} =
             CardMotor.command(elected, :ft, "open_pocket", %{data | "preceding" => 2})

    opened = command(elected, "open_pocket", data)

    pin = ClaspedPassage.active(opened)
    assert pin["standing"] == "PROVISIONALLY PINNED"
    assert pin["interimInterimTail"]["point"] == first_record["frame"]["yt"]
    assert pin["finiteSecuring"] == nil
    assert pin["aperture"]["index"] == 4
    assert SeatEqualization.read(opened)["prepared"] == nil

    next = command(opened, "elect_pocket", %{"id" => first["key"]})

    assert {:error, _} =
             CardMotor.command(next, :ft, "open_pocket", %{
               "id" => first["key"],
               "preceding" => 4,
               "holding" => "test"
             })

    puffed = command(next, "puff_seat")

    assert {:error, "Take up this exact receiving Purchase Angle before the second RE-STEP."} =
             CardMotor.command(puffed, :ft, "open_pocket", %{
               "id" => first["key"],
               "preceding" => 4,
               "holding" => "test"
             })

    assert {:error, _} =
             CardMotor.command(puffed, :ft, "take_receiving_purchase", %{
               "id" => "substituted",
               "holding" => "test"
             })

    adopted = command(puffed, "take_receiving_purchase", %{"id" => id})
    purchase = ClaspedPassage.active(adopted)["receivingPurchase"]
    assert purchase["preceding"] == 3
    assert purchase["precedingBearing"] == 0
    assert purchase["throughFit"] == nil

    assert_in_delta get_in(purchase, ["charts", "A", "signedDegrees"]),
                    -50.710593137,
                    1.0e-9

    assert get_in(purchase, ["charts", "A", "axis"]) == [0, 1, 0]
    assert get_in(purchase, ["charts", "B", "axis"]) == [0, 0, -1]

    assert_in_delta get_in(purchase, ["charts", "A", "signedDegrees"]),
                    get_in(purchase, ["charts", "B", "signedDegrees"]),
                    1.0e-10

    native = CardRelationings.native_point(get_in(purchase, ["charts", "B", "fromHERE"]), "B")
    assert V.norm(V.sub(native, get_in(purchase, ["charts", "A", "fromHERE"]))) < 1.0e-10

    closed =
      adopted
      |> command("open_pocket", %{"id" => first["key"], "preceding" => 4})

    assert ClaspedPassage.active(closed) == nil
    [confirmed] = ClaspedPassage.records(closed)
    assert confirmed["confirmation"]["point"] == pin["interimInterimTail"]["point"]
    assert confirmed["confirmation"]["turn"] == 5
    assert confirmed["confirmation"]["extent"] == 4
    assert confirmed["confirmation"]["purchaseFrom"]["material"] == id
    assert confirmed["digest"] == first_record["digest"]
    assert confirmed["receipt"] == nil
    assert closed["open_tunnels"] == prior["open_tunnels"]

    assert Enum.take(TraversalingPurchase.course(closed)["turns"], 3) ==
             TraversalingPurchase.course(prior)["turns"]

    further = fashion(closed, "G · a longer particular String")
    new = command(further, "stage_clasped", %{"id" => further["piece"]["id"]})
    [second_record, ^confirmed] = ClaspedPassage.records(new)
    assert second_record["graphemes"] > confirmed["graphemes"]
    assert second_record["frame"]["extent"] == confirmed["frame"]["extent"]
    assert second_record["frame"] == confirmed["frame"]
    assert List.last(new["versions"]) == prior["piece"]

    assert further["piece"]["furnishing"]["receivingFrom"] ==
             confirmed["confirmation"]["purchaseFrom"]
  end

  test "signed reciprocal sections preserve source bounds, coordinates and distinct comparison outcomes" do
    valve = ClaspedSections.valve()
    assert valve.references["Tongue return"] == [3, 1, -3]
    assert valve.references["Pan axle underside"] == [3, 1.04, -3]
    assert valve.references["Station 24"] == [3.18, 1.04, -3.02]
    assert valve.references["Valve site"] == [3.18, 1.19, -3.02]
    assert_in_delta valve.interval, 0.04, 1.0e-12
    assert_in_delta valve.native_margin, -0.15, 1.0e-12
    assert_in_delta valve.relieved_margin, 0.0423678657, 1.0e-10
    assert Enum.all?(valve.lead_intersection, &(abs(Enum.at(&1, 1) - 1) < 1.0e-12))
    assert Enum.all?(valve.station_section, &(abs(Enum.at(&1, 1) - 1.04) < 1.0e-12))
    assert valve.installed_actuation == nil

    a = ClaspedSections.course("A")
    b = ClaspedSections.course("B")
    assert Enum.map(a.sections, & &1.id) == Enum.map(b.sections, & &1.id)
    assert length(a.sections) == 37

    assert Enum.all?(Enum.zip(a.sections, b.sections), fn {from, across} ->
             V.norm(V.sub(from.center, CardRelationings.native_point(across.center, "B"))) <
               1.0e-10
           end)

    footing = ClaspedSections.footing()
    assert_in_delta footing.residual, 0, 1.0e-10
    assert Enum.min(footing.loaded) < 0
    table = ClaspedSections.table("A")
    assert table.contact == 0
    assert table.bore_exclusion > 0
    assert table.twisted < 0

    return = ClaspedSections.return_reading(nil, "A")
    assert return.letters == "THEPUBLICSITUATIONMACHINE"
    assert String.at(return.letters, 12) == "U"
    assert String.slice(return.letters, 17, 2) == "NM"
    assert return.one_center == return.exact_return
    assert V.norm(return.displacement) > 0
    [positive, negative] = ClaspedSections.orientation("A")
    assert Enum.map(positive.frames, & &1.roll) == [0, 90, 180]
    assert Enum.map(negative.frames, & &1.roll) == [0, -90, -180]
    assert V.norm(V.sub(Enum.at(positive.frames, 1).up, Enum.at(negative.frames, 1).up)) > 1.99
  end

  defp fashion(cards, string),
    do: command(cards, "fashion", %{"text" => string, "door" => "ROOMING/01"})

  defp open(cards, pocket, index) do
    cards
    |> command("puff_seat")
    |> command("elect_pocket", %{"id" => pocket["key"]})
    |> command("open_pocket", %{"id" => pocket["key"], "preceding" => index})
  end

  defp command(cards, operation, data \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "test"))

    next
  end
end
