defmodule PublicSituationMachineTurnZero.Architecture.TraversalingPurchaseTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings, CardThreshold}
  alias PublicSituationMachineTurnZero.Architecture.ProjectioningManifold, as: Manifold
  alias PublicSituationMachineTurnZero.Architecture.TraversalingPurchase, as: Purchase
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

  test "the appointed HERE SEAM meets Monitor and independently retains the hinge discrepancy" do
    seam = Purchase.seam()
    assert_in_delta seam["discrepancy"], 0.733052389, 1.0e-9
    assert close?(seam["common"], [3, 2.4, -1])
    assert Enum.all?(seam["line"], &(abs(List.last(&1) + 1) < 1.0e-12))
    assert is_nil(seam["actualPinning"])

    reliable = Manifold.reliable()
    here = reliable["here"]
    monitor = reliable["monitor"]

    assert reliable["guide"] == %{
             "origin" => [3, 2.4, -1],
             "axis" => [1, 0, 0],
             "degrees" => 0,
             "width" => 0
           }

    assert Enum.take(here["corners"], 2) == [[1.0, 2.4, -1.0], [5.0, 2.4, -1.0]]
    assert Enum.take(here["corners"], 2) == Enum.take(monitor["corners"], 2)
    assert here["extent"] == 4 && monitor["extent"] == 4
    assert Vector.dot(List.last(here["basis"]), List.last(monitor["basis"])) == 0
    assert Vector.dot([0, 1, 0], List.last(monitor["basis"])) == 0
    assert_in_delta reliable["historical"]["inclinedExcess"], seam["discrepancy"], 1.0e-10
    refute reliable["staging"]["basis"] == here["basis"]
  end

  test "both optical methods and the intervening WEDGING return through the proper Table chart" do
    [pocket | _] = CardThreshold.source()["pockets"]
    optical = Purchase.correspondence(pocket, [0.1, -0.2])
    frame = optical["framing"]
    particular = optical["particular"]
    assert length(frame["corners"]) == 4
    assert length(frame["projected"]) == 4
    returned = Enum.map(frame["reciprocal"], &CardRelationings.native_point(&1, "B"))
    assert Enum.all?(Enum.zip(returned, frame["corners"]), fn {a, b} -> close?(a, b) end)

    assert close?(
             CardRelationings.native_point(particular["reciprocal"], "B"),
             particular["common"]
           )

    refute particular["regarding"]["planes"]["nearPlane"] ==
             particular["projectioning"]["planes"]["nearPlane"]

    assert particular["needleFollows"] == optical["receiving"]["point"]
    assert optical["wedging"] == CardRelationings.center()
    assert particular["common"] == optical["receiving"]["point"]
    refute particular["common"] == particular["historicalTarget"]
    changed = Purchase.correspondence(pocket, [-0.1, 0.2])
    refute changed["particular"]["common"] == particular["common"]
    assert changed["framing"] == frame
    [first | _] = optical["sections"]
    last = List.last(optical["sections"])
    assert first["extent"] == 4
    assert last["extent"] == 0
    assert last["center"] == particular["common"]

    assert Enum.all?(Enum.chunk_every(optical["sections"], 2, 1, :discard), fn [a, b] ->
             a["extent"] > b["extent"]
           end)

    [_, interior | _] = optical["sections"]

    refute Vector.norm(
             Vector.cross(
               Vector.sub(last["center"], first["center"]),
               Vector.sub(interior["center"], first["center"])
             )
           ) < 1.0e-6
  end

  test "signed openings retain exact prior purchase, ZERO and the separate Footing index" do
    {:ok, state} =
      CardMotor.command(CardMotor.initial(), :ft, "originate_rooming", %{"name" => "Here"})

    [a, b] = CardThreshold.source()["pockets"]
    {:ok, first} = CardMotor.command(state, :ft, "elect_pocket", %{"id" => a["key"]})
    assert Purchase.index(Purchase.course(first)) == 0
    data = %{"id" => a["key"], "preceding" => 0, "holding" => "disposable-Holding"}
    assert {:error, _} = CardMotor.command(first, :tf, "open_pocket", data)
    assert {:error, _} = CardMotor.command(first, :ft, "open_pocket", %{data | "id" => b["key"]})
    {:ok, first_opened} = CardMotor.command(first, :ft, "open_pocket", data)
    turn = Purchase.current(Purchase.course(first_opened))
    {:ok, pivoted} = CardMotor.command(first_opened, :ft, "regard", %{"delta" => 15})
    assert Purchase.current(Purchase.course(pivoted)) == turn
    {:ok, same} = CardMotor.command(pivoted, :ft, "open_pocket", %{data | "preceding" => 1})
    assert Purchase.current(Purchase.course(same)) == turn

    {:ok, second} = CardMotor.command(same, :ft, "elect_pocket", %{"id" => b["key"]})
    assert {:error, _} = CardMotor.command(second, :ft, "open_pocket", %{data | "id" => b["key"]})

    {:ok, successor} =
      CardMotor.command(second, :ft, "open_pocket", %{data | "id" => b["key"], "preceding" => 1})

    next = Purchase.current(Purchase.course(successor))
    assert next["index"] == 2
    assert next["precedingOrigin"] == turn["origin"]
    assert next["precedingBasis"] == turn["basis"]
    assert next["precedingPlane"] == turn["plane"]
    assert next["bearing"] == 15
    refute Map.has_key?(next, "hipPurchase")
    assert next["groundwardZero"] == turn["groundwardZero"]
    assert next["seat"] == turn["seat"]
    assert next["footingIndex"] == turn["footingIndex"]
    refute close?(next["projectedFooting"], turn["projectedFooting"])
    refute next["consequential"]
    assert {:error, _} = CardMotor.command(successor, :ft, "receipt", %{})
    assert {:error, _} = CardMotor.command(successor, :ft, "pinning", %{})

    {:ok, furnished} =
      CardMotor.command(successor, :ft, "fashion", %{
        "text" => "  Verbatim α ",
        "door" => "ROOMING/01"
      })

    assert furnished["piece"]["text"] == "  Verbatim α "
    assert furnished["piece"]["furnishing"]["via"] == "constitutional:HERE"
    assert furnished["piece"]["furnishing"]["turn"] == 2
    assert Purchase.index(Purchase.course(furnished)) == 2

    {:ok, third_elected} = CardMotor.command(furnished, :ft, "elect_pocket", %{"id" => a["key"]})

    {:ok, third} =
      CardMotor.command(third_elected, :ft, "open_pocket", %{data | "preceding" => 2})

    third_turn = Purchase.current(Purchase.course(third))
    assert third_turn["index"] == 3
    assert third_turn["precedingPlane"] == next["plane"]
    assert third_turn["return"] == next["origin"]
    assert third_turn["groundwardZero"] == turn["groundwardZero"]
    assert third_turn["sacral"] == turn["sacral"]
    assert third_turn["seat"] == turn["seat"]

    for operation <-
          ~w(relocate_zero alternate_hip reset_turn engage_support secure_tail acquire receipt) do
      assert {:error, _} = CardMotor.command(third, :ft, operation, %{})
    end
  end

  test "particular synthetic courses reach the same WEDGING without collapsing ancestry" do
    [first, second] = Purchase.comparison_courses()
    a = Purchase.current(first)
    b = Purchase.current(second)
    assert a["aperture"] == b["aperture"]
    assert a["origin"] == b["origin"]
    assert a["groundwardZero"] == b["groundwardZero"]
    refute a["ship"] == b["ship"]
    refute a["preceding"] == b["preceding"]

    refute Enum.map(first["turns"], & &1["aperture"]) ==
             Enum.map(second["turns"], & &1["aperture"])
  end

  test "one native Needle retains an explicitly registered FROM across B and new elections" do
    [a, b] = CardThreshold.source()["pockets"]

    {:ok, state} =
      CardMotor.command(CardMotor.initial(), :ft, "originate_rooming", %{"name" => "Here"})

    {:ok, state} = CardMotor.command(state, :ft, "elect_pocket", %{"id" => a["key"]})
    data = %{"id" => a["key"], "preceding" => 0, "holding" => "this Holding"}
    assert {:error, _} = CardMotor.command(state, :ft, "appoint_needle_from", data)
    {:ok, state} = CardMotor.command(state, :ft, "open_pocket", data)
    assert {:error, _} = CardMotor.command(state, :ft, "appoint_needle_from", data)
    data = %{data | "preceding" => 1}

    assert {:error, _} =
             CardMotor.command(state, :ft, "appoint_needle_from", %{data | "holding" => "other"})

    assert {:error, _} = CardMotor.command(state, :tf, "appoint_needle_from", data)
    {:ok, held} = CardMotor.command(state, :ft, "appoint_needle_from", data)
    needle = held["needle_from"]
    assert needle["nativeShaft"] == Purchase.medium()["needle"]
    assert close?(needle["reference"], CardRelationings.native_point(needle["reciprocal"], "B"))

    {:ok, viewed} = CardMotor.command(held, :tf, "regard", %{"delta" => 15})
    {:ok, viewed} = CardMotor.command(viewed, :tf, "regard_posture", %{"posture" => "CLASPING"})
    assert CardMotor.view(viewed, "B").optics["posture"] == "CLASPING"
    assert CardMotor.view(viewed, "A").optics["posture"] == "COMMON ONWARD"
    assert Purchase.course(viewed) == Purchase.course(held)
    assert viewed["needle_from"] == needle
    {:ok, selected} = CardMotor.command(viewed, :ft, "elect_pocket", %{"id" => b["key"]})
    assert selected["needle_from"] == needle
    assert {:error, _} = CardMotor.command(selected, :ft, "appoint_needle_from", data)
    optical = Purchase.correspondence(b, [0, 0], selected)
    assert optical["particular"]["retainedFrom"] == needle
    refute optical["particular"]["common"] == needle["reference"]
  end

  test "ONE-TENTH signed correspondence, native refusal, /12 and finite Tail remain distinct" do
    interval = Manifold.one_tenth()
    assert_in_delta interval["extent"], 0.10, 1.0e-12

    assert Enum.all?(Enum.zip(interval["mapped"], interval["groundward"]), fn {a, b} ->
             close?(a, b)
           end)

    assert_in_delta interval["historicalSeparation"], 2.856211724, 1.0e-9
    assert interval["groundwardRefusal"]["station"] == 24
    assert interval["groundwardRefusal"]["margin"] == -0.15
    assert interval["groundwardRefusal"]["obstacle"] == "cb:seat"
    plane = Manifold.reliable()["here"]
    foot = Manifold.projected_footing(plane)
    assert close?(foot["native"], [4.2803300858899105, 1.5293595512902538, -1.215])

    assert close?(
             CardThreshold.chart(foot["receiving"], plane["center"], plane["basis"]),
             foot["localReceiving"]
           )

    assert List.last(foot["localReceiving"]) == 0
    refute close?(foot["receiving"], foot["native"])
    tail = Manifold.prospective_tail(%{"id" => "authored material"})
    assert tail["source"] == "room-ribbon:1"
    assert tail["width"] == 0.12
    assert tail["edge"] == [[2.94, 2.4, -1.0], [3.06, 2.4, -1.0]]
    assert tail["material"]["id"] == "authored material"
    assert is_nil(tail["actualPinning"])
  end

  defp close?(a, b), do: Enum.zip(a, b) |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-10 end)
end
