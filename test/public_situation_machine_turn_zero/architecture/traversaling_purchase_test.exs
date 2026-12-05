defmodule PublicSituationMachineTurnZero.Architecture.TraversalingPurchaseTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings, CardThreshold}
  alias PublicSituationMachineTurnZero.Architecture.TraversalingPurchase, as: Purchase

  test "the appointed HERE SEAM meets Monitor and independently retains the hinge discrepancy" do
    seam = Purchase.seam()
    assert_in_delta seam["discrepancy"], 0.733052389, 1.0e-9
    assert close?(seam["common"], [3, 2.4, -1])
    assert Enum.all?(seam["line"], &(abs(List.last(&1) + 1) < 1.0e-12))
    assert is_nil(seam["actualPinning"])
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
    {:ok, pivoted} = CardMotor.command(first_opened, :ft, "cross", %{"delta" => 45})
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
    assert next["precedingHipPurchase"] == turn["hipPurchase"]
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

  defp close?(a, b), do: Enum.zip(a, b) |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-10 end)
end
