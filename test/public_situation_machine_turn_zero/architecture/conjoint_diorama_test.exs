defmodule PublicSituationMachineTurnZero.Architecture.ConjointDioramaTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    ConjointDiorama,
    SheetAugmentation,
    TheatreStanding,
    TraversalingPurchase
  }

  test "one voiced String follows the signed Motor with the Valve at rest" do
    cards = inherited()
    from = ConjointDiorama.reference(cards)
    assert ConjointDiorama.read(cards, "A").phase == "AT REST"

    reciprocal = run(cards, "theatre_nav", %{"delta" => 1, "regard_face" => "B"})
    assert TheatreStanding.read(reciprocal, "A").chapter == 0
    assert TheatreStanding.read(reciprocal, "B").chapter == 1
    assert hd(reciprocal["events"])["side"] == "B"
    assert TraversalingPurchase.course(reciprocal) == TraversalingPurchase.course(cards)
    assert {:error, _} = CardMotor.command(cards, :ft, "puff_seat", %{"holding" => "test"})

    voiced =
      cards
      |> run("take_seat")
      |> run("puff_seat")
      |> run("conjoint_voice", %{"text" => "One exact String through the Gallery."})

    id = voiced["piece"]["id"]
    assert ConjointDiorama.valve(voiced) == "CLOSED"
    assert ConjointDiorama.read(voiced, "A").phase == "STANDING FOR STAGING"
    assert voiced["piece"] == ConjointDiorama.current(voiced)
    assert CardMotor.groundward_track(voiced, %{"id" => "test"}).toward == id

    staged =
      voiced
      |> run("stage_clasped", %{"id" => id})
      |> run("theatre_present", %{"office" => "standing"})
      |> run("sheet_panel", %{"index" => 1})
      |> elect(0.12, -0.08, "seated")

    shadow = staged |> run("sheet_panel", %{"index" => 2}) |> elect(0.12, -0.08, "seated")
    assert TraversalingPurchase.course(staged) == TraversalingPurchase.course(shadow)
    prospective = TheatreStanding.read(staged, "A").publication

    assert prospective.plane["basis"] !=
             TheatreStanding.read(shadow, "A").publication.plane["basis"]

    assert prospective.plane["needle"]["pin"] == from["pin"]
    assert prospective.plane["needle"]["purchase"] == from["purchase"]
    assert prospective.anchored["return"] == from["pin"]
    assert ConjointDiorama.read(staged, "A").phase == "UP FOR Regarding"
    assert ConjointDiorama.read(staged, "A").course == []

    opened = open(staged)
    turn = TheatreStanding.current_turn(opened)
    assert turn["plane"] == prospective.plane
    assert turn["anchored"] == prospective.anchored
    assert turn["consequential"] == false
    assert ClaspedPassage.active(opened)["interimInterimTail"]["point"] == turn["origin"]
    assert ConjointDiorama.valve(opened) == "CLOSED"

    poised = opened |> run("puff_seat") |> elect(-0.08, 0.14, "purchase")
    assert {:error, _} = CardMotor.command(poised, :ft, "open_pocket", opening(poised))

    finished =
      poised
      |> run("take_receiving_purchase", %{"id" => id})
      |> open()
      |> run("leave_seat")

    a = ConjointDiorama.read(finished, "A")
    b = ConjointDiorama.read(finished, "B")
    assert a.phase == "AT REST · CONFIRMED"
    assert a.valve == "CLOSED"
    assert a.history == b.history
    assert a.inkwell == [2.25, 1.275, -1.425]
    assert a.history.record["confirmation"]["turn"] == 13
    assert Enum.map(a.history.turns, & &1["index"]) == [12, 13]
    assert a.history.record["receipt"] == nil

    for {native, returned} <-
          Enum.zip(a.valve_site, CardRelationings.native_point(b.valve_site, "B")) do
      assert_in_delta native, returned, 1.0e-10
    end

    assert Enum.take(TraversalingPurchase.course(finished)["turns"], 11) ==
             TraversalingPurchase.course(cards)["turns"]

    referenced = run(finished, "conjoint_reference", %{"id" => id})
    assert TheatreStanding.read(referenced, "A").locked["thing"] == id
    assert ConjointDiorama.read(referenced, "A").history == a.history

    assert finished |> run("take_seat") |> run("conjoint_valve_open") |> ConjointDiorama.valve() ==
             "OPEN"
  end

  test "native Wedges furnish four ordered Squares and the attained ceiling can become the next floor" do
    a = SheetAugmentation.waistband("A")
    b = SheetAugmentation.waistband("B")
    assert Enum.map(a.wedges, & &1["office"]) == ["CLASPING", "UN-CLASPING", "COMING ONWARD"]
    assert Enum.map(a.squares, & &1["index"]) == [0, 1, 2, 3]

    assert Enum.map(a.wedges, fn wedge -> Enum.map(wedge["edges"], &List.last/1) end) ==
             Enum.map(tl(a.squares), & &1["waistband"])

    assert Enum.map(a.squares, fn square ->
             Enum.map(square["waistband"], &CardRelationings.point(&1, "B"))
           end) ==
             Enum.map(b.squares, & &1["waistband"])

    at_rest = ConjointDiorama.framing([], "A")
    [x, y, z] = at_rest.ceiling
    trial = [%{"index" => 1, "projectedFooting" => [x, y - 0.001, z]}]
    assert ConjointDiorama.framing(trial, "A").completed == []

    frame =
      ConjointDiorama.framing(
        trial ++
          [
            %{"index" => 2, "projectedFooting" => at_rest.ceiling},
            %{"index" => 3, "projectedFooting" => [x, y * 2, z]}
          ],
        "A"
      )

    assert frame.zero == at_rest.zero
    assert frame.floor == [x, y * 2, z]
    assert Enum.map(frame.completed, & &1.turn) == [2, 3]
    assert frame.camera == [6, 6, -2]
  end

  defp inherited do
    [first, second] = CardThreshold.source()["pockets"]

    setup =
      CardMotor.initial()
      |> Map.put("developed_pretend", true)
      |> run("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
      |> run("take_seat")

    cards =
      [first, second]
      |> Stream.cycle()
      |> Enum.take(9)
      |> Enum.reduce(setup, fn pocket, acc ->
        acc |> run("puff_seat") |> run("elect_pocket", %{"id" => pocket["key"]}) |> open()
      end)
      |> run("fashion", %{"text" => "Inherited work.", "door" => "ROOMING/01"})
      |> run("regard_posture", %{"posture" => "CLASPING"})

    id = cards["piece"]["id"]

    cards
    |> run("stage_clasped", %{"id" => id})
    |> run("puff_seat")
    |> run("elect_pocket", %{"id" => second["key"]})
    |> open()
    |> run("take_receiving_purchase", %{"id" => id})
    |> run("puff_seat")
    |> run("elect_pocket", %{"id" => first["key"]})
    |> open()
    |> run("leave_seat")
  end

  defp elect(cards, u, v, condition) do
    cards
    |> run("theatre_elect", %{"u" => u, "v" => v, "index" => 2})
    |> run("theatre_rule", %{"condition" => condition, "effect" => "return"})
  end

  defp opening(cards) do
    %{
      "id" => cards["pocket"]["key"],
      "preceding" => TheatreStanding.current_turn(cards)["index"],
      "holding" => "test"
    }
  end

  defp open(cards) do
    data =
      Map.put(
        opening(cards),
        "preceding",
        TraversalingPurchase.index(TraversalingPurchase.course(cards))
      )

    run(cards, "open_pocket", data)
  end

  defp run(cards, operation, data \\ %{}) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "test"))

    next
  end
end
