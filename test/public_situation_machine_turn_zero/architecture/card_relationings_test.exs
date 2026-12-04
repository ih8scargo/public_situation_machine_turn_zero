defmodule PublicSituationMachineTurnZero.Architecture.CardRelationingsTest do
  use ExUnit.Case, async: true
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings}

  test "every face holds the same seat, keeps its reciprocal and restricts passage" do
    records = CardRelationings.source()["cards"]
    assert length(records) == 20

    for record <- records do
      assert Enum.find(records, &(&1["id"] == record["reciprocal"]))["reciprocal"] == record["id"]
      assert record["from"] == CardRelationings.source()["pivot"]
    end

    start = CardMotor.initial()
    assert {:error, _} = CardMotor.command(start, :ft, "apron", %{})
    assert {:error, _} = CardMotor.command(start, :tf, "fashion", %{"text" => "other authority"})
    assert {:error, _} = CardMotor.command(start, :ft, "re-step", %{})
    assert {:ok, next} = CardMotor.command(start, :ft, "next", %{})
    assert next["ordinal"] == 1
    assert next["events"] |> hd() |> Map.fetch!("consequential") == false
    assert CardMotor.view(next, "A").from.seat == CardMotor.view(next, "B").from.seat
  end

  test "the same Machine Piece pivots its upper and lower parts separately, from fixed support" do
    start = CardMotor.initial()
    {:ok, lower} = CardMotor.command(start, :ft, "waist", %{"delta" => 90})
    {:ok, upper} = CardMotor.command(lower, :ft, "cross", %{"delta" => 45})
    a = fn s -> Map.new(CardRelationings.piece(s["views"]["A"])) end
    assert a.(start)["piece-seat"] == a.(upper)["piece-seat"]
    refute a.(start)["piece-lower"] == a.(lower)["piece-lower"]
    assert a.(start)["piece-upper"] == a.(lower)["piece-upper"]
    refute a.(lower)["piece-upper"] == a.(upper)["piece-upper"]
    assert a.(lower)["piece-lower"] == a.(upper)["piece-lower"]
  end

  test "four original boundaries and a one-tenth comparison stay differentiable" do
    source = CardRelationings.source()
    assert length(Enum.uniq_by(source["squares"], & &1["center"])) == 4
    field = List.last(source["squares"])

    assert Enum.map(field["sourceBoundary"], &CardRelationings.point(&1, "B")) ==
             field["boundary"]

    assert_in_delta source["foot"]["delta"], 0.1, 1.0e-10
    assert source["threshold"]["pan"]["margin"] == -0.15
  end
end
