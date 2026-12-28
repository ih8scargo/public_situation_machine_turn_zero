defmodule PublicSituationMachineTurnZero.Architecture.AtRestYtPinningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestYtPinning, CardRelationings}

  test "common address, separate center steps and EARLINE returns use integer thousandths" do
    ledger = AtRestYtPinning.ledger()
    assert ledger.bounds == [[1225, 1265], [1240, 1280], [1255, 1295]]
    assert ledger.common == [1255, 1265]
    assert ledger.flanks == [[1240, 1255], [1265, 1280]]
    assert ledger.halves == [[1255, 1260], [1260, 1265]]
    assert ledger.reverse == [1275, 1260, 1245, 1230]
    assert ledger.collar_common == [1270, 1280]
    assert ledger.world_conversion == nil

    for address <- [1170, 1190, 1230, 1240, 1245, 1255, 1260, 1265, 1275, 1280, 1320, 1247, 1273] do
      assert {:ok, here} = AtRestYtPinning.travel(address, "here")
      assert {:ok, across} = AtRestYtPinning.travel(address, "across")
      assert here.from_terminal + here.from_upper == 150
      assert here.signed_from_u13 == -across.signed_from_u13
    end

    assert {:ok, %{from_terminal: 90, from_upper: 60}} = AtRestYtPinning.travel(1260, "here")
    assert {:error, _} = AtRestYtPinning.travel(1169, "here")
    assert {:error, _} = AtRestYtPinning.travel(1321, "across")
    assert {:error, _} = AtRestYtPinning.travel(1260, "foreign")
  end

  test "Ingram's held point survives all four windows and lowering fails to cure the left miss" do
    controls = [
      {0, 0.056353562340967, 0.011353562340967},
      {12, 0.01585, 0.06085},
      {24, -0.03881, 0.00619},
      {36, -0.08176, -0.04715}
    ]

    points =
      for {angle, held, lowered} <- controls do
        a = AtRestYtPinning.bellows(angle, "A")
        b = AtRestYtPinning.bellows(angle, "B")
        assert_in_delta a.held.margin, held, 1.0e-5
        assert_in_delta a.lowered.margin, lowered, 1.0e-5
        assert b.held.point == CardRelationings.point(a.held.point, "B")
        assert b.held.misses == a.held.misses
        assert b.calibrated_rim == nil and b.fold_passage == nil
        a.held.point
      end

    assert length(Enum.uniq(points)) == 1
    [_, y, _] = hd(points)
    assert_in_delta y, 2.39615, 1.0e-9

    assert %{held: %{misses: ["left", "high"]}, lowered: %{misses: ["left", "high"]}} =
             AtRestYtPinning.bellows(36, "A")

    assert %{native_depths: [%{finite: false}, %{finite: false}]} =
             AtRestYtPinning.bellows(0, "A")

    assert AtRestYtPinning.bellows(18, "A") == nil
  end
end
