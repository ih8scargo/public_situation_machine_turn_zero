defmodule PublicSituationMachineTurnZero.Architecture.TheatreStandingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedPassage,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  test "the same two signed Faces retain Crossing, navigation and locked references without RE-STEP" do
    standing = developed()
    a = TheatreStanding.read(standing, "A")
    b = TheatreStanding.read(standing, "B")
    assert a.turn == 7
    assert Enum.map(a.chain, & &1["id"]) == ~w(crossing here seam upper housing upward)

    assert Enum.uniq(
             Enum.chunk_every(a.chain, 2, 1, :discard)
             |> Enum.map(fn [x, y] ->
               V.norm(V.sub(x["point"], y["point"]))
             end)
           )
           |> length() > 2

    assert_in_delta a.crossing.rise, 0.61, 1.0e-12
    assert_in_delta a.bar_extent, 2.4, 1.0e-12
    assert a.grounding["roomingCell"]["FROM"] == [0, 0]
    assert a.grounding["roomingCell"]["THROUGH"] == [0, 1]
    assert_in_delta a.grounding["hereToTable"], :math.sqrt(19.1204), 1.0e-10
    assert a.correspondence.three == b.correspondence.four

    locked = run(standing, "theatre_lock", %{"id" => "table"})
    after_nav = run(locked, "theatre_nav", %{"delta" => 1})
    re_regarded = run(after_nav, "theatre_present", %{"office" => "tail"})
    read = TheatreStanding.read(re_regarded, "A")
    assert read.chapter == 1
    assert List.last(read.regarding_ray) == read.cob
    assert hd(read.reading_ray) == read.locked["point"]
    assert read.locked == TheatreStanding.read(locked, "A").locked
    assert read.geometry != TheatreStanding.read(after_nav, "A").geometry
    assert TraversalingPurchase.course(re_regarded) == TraversalingPurchase.course(standing)
    assert re_regarded["versions"] == standing["versions"]
    assert TheatreStanding.read(re_regarded, "B").chapter == 0
    assert V.norm(V.sub(a.cob, CardRelationings.native_point(b.cob, "B"))) < 1.0e-10

    assert {:error, _} =
             CardMotor.command(standing, :ft, "theatre_nav", %{"holding" => "test", "delta" => 3})
  end

  test "a signed election and satisfied Lanterning Bugs bind each qualified successor and retained Tail" do
    prior = developed()
    [first, second] = CardThreshold.source()["pockets"]

    authored =
      prior |> run("fashion", %{"text" => "G · continuing at SEVEN", "door" => "ROOMING/01"})

    id = authored["piece"]["id"]

    authored =
      authored
      |> run("regard_posture", %{"posture" => "CLASPING"})
      |> run("stage_clasped", %{"id" => id})
      |> run("theatre_elect", %{"u" => "0.12", "v" => "-0.08", "index" => 2})

    after_data = %{"id" => second["key"], "preceding" => 7, "holding" => "test"}
    assert {:error, _} = CardMotor.command(authored, :ft, "open_pocket", after_data)

    poised = run(authored, "theatre_rule", %{"condition" => "seated", "effect" => "footing"})
    reading = TheatreStanding.read(poised, "A")
    assert reading.wobbling == "TOWARD"
    assert reading.rule["ready"]

    assert reading.fold.sections["approaching"]["section"] ==
             reading.fold.sections["current"]["section"]

    assert reading.fold.sections["approaching"]["receiving"] !=
             reading.fold.sections["current"]["receiving"]

    assert reading.fold.stock == [-0.008828349, 0.008828349]

    moved_election = run(poised, "particularize", %{"u" => 0.21, "v" => -0.1})
    assert {:error, _} = CardMotor.command(moved_election, :ft, "open_pocket", after_data)

    opened = run(poised, "open_pocket", after_data)
    turn = TheatreStanding.current_turn(opened)
    assert turn["index"] == 8
    assert turn["address"] == [0.12, -0.08]
    assert turn["deformation"]["fraction"] == 0.5
    assert turn["theatreElection"]["result"] == "footing"
    assert TheatreStanding.read(opened, "A").wobbling == "FROM"

    assert ClaspedPassage.active(opened)["receivingPurchase"]["resolutioning"]["wallElection"][
             "address"
           ] == [0.12, -0.08]

    next =
      opened
      |> run("theatre_elect", %{"u" => "-0.17", "v" => "0.1", "index" => 3})
      |> run("theatre_rule", %{"condition" => "purchase", "effect" => "return"})
      |> run("puff_seat")

    assert {:error, _} =
             CardMotor.command(next, :ft, "open_pocket", %{
               "id" => first["key"],
               "preceding" => 8,
               "holding" => "test"
             })

    confirmed =
      next
      |> run("take_receiving_purchase", %{"id" => id})
      |> run("open_pocket", %{"id" => first["key"], "preceding" => 8})

    turn = TheatreStanding.current_turn(confirmed)
    assert turn["theatreElection"]["result"] == "return"
    assert turn["address"] == [-0.17, 0.1]
    assert turn["theatreElection"]["election"]["fraction"] == 0.75
    assert turn["claspedPurchaseFrom"]["material"] == id
    assert List.first(ClaspedPassage.records(confirmed))["standing"] == "RE-ZIPPERED"

    assert Enum.take(TraversalingPurchase.course(confirmed)["turns"], 7) ==
             TraversalingPurchase.course(prior)["turns"]

    assert confirmed["open_tunnels"] == prior["open_tunnels"]
  end

  defp developed do
    [first, second] = CardThreshold.source()["pockets"]

    setup =
      CardMotor.initial()
      |> Map.put("developed_pretend", true)
      |> run("originate_rooming", %{"name" => "PRETEND", "door" => "ROOMING/01"})
      |> run("take_seat")

    for {pocket, index} <- Enum.with_index([first, second, first, second, first, second, first]),
        reduce: setup do
      acc ->
        acc
        |> run("puff_seat")
        |> run("elect_pocket", %{"id" => pocket["key"]})
        |> run("open_pocket", %{"id" => pocket["key"], "preceding" => index})
    end
    |> run("puff_seat")
  end

  defp run(cards, op, params \\ %{}) do
    assert {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(params, "holding", "test"))
    next
  end
end
