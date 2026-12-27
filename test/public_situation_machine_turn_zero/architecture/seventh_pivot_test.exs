defmodule PublicSituationMachineTurnZero.Architecture.SeventhPivotTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.SeventhPivot

  test "the radial hinge keeps SIX and the original EIGHT through both signed views" do
    read = SeventhPivot.reference()
    [zero, half, raised] = read.charts["A"].frames
    [_, _, reciprocal] = read.charts["B"].frames

    assert Enum.map([zero, half, raised], & &1.angle) == [0, 45, 90]
    assert zero.endpoint_28_separation == 0
    assert raised.hinge_residual == 0
    assert raised.passage_24 == :tangent_miss
    assert raised.passage_28 == :separated
    assert raised.common_face == nil
    assert raised.receiver == nil
    assert raised.tangent_28.separation > 0
    assert List.last(raised.stations).original == hd(read.charts["A"].eight).point
    assert hd(raised.stations).original == List.last(read.charts["A"].six).point
    assert_in_delta raised.endpoint_28_separation, 1.30, 1.0e-12
    assert_in_delta raised.rise_26.remainder, 0.002511537925383, 1.0e-12
    assert raised.tangent_control_28 != List.last(raised.stations).raised

    for frame <- read.charts["A"].frames ++ read.charts["B"].frames,
        row <- frame.stations do
      assert row.closure < 1.0e-12
      assert row.commute < 1.0e-12
    end

    assert read.charts["B"].axes.up == [0, 0, -1]
    assert_in_delta Enum.at(raised.half.vector, 2), 0.005, 1.0e-12
    assert_in_delta Enum.at(reciprocal.half.vector, 1), 0.005, 1.0e-12
    assert_in_delta raised.half.separation, 0.01, 1.0e-12
    assert_in_delta raised.fixed_slice.distance, 2.4231642536155085, 1.0e-9
    assert_in_delta raised.moving_slice.distance, 4.10548544355367, 1.0e-9

    assert [
             {0.01, true, true},
             {6.84, true, true},
             {6.85, true, false},
             {45, true, false},
             {90, true, false}
           ] ==
             Enum.map(
               read.ring_stock_trials,
               &{&1.angle, &1.six_interference, &1.eight_interference}
             )

    assert raised.half.inverse_residual < 1.0e-12
    assert Enum.all?(read.swept_stock.local_bounds, &(&1.result == :clear))
    assert read.swept_stock.occupied_passage == nil
    assert read.mounted_half == nil
    assert read.effect == :none
  end

  test "the measured Head and the straight scissors retain the defining decimals" do
    %{remainders: read} = SeventhPivot.reference()

    assert read.delta == ["0.49", "0.94", "-0.4"]
    assert read.reciprocal_delta == ["0.49", "-0.4", "-0.94"]
    assert read.precision == 48
    assert read.head_x_remainder =~ "0.000128256761430118519"
    assert read.projected_travel_remainder =~ "0.000296562312866588"
    assert read.head_residual < 1.0e-14
    assert_in_delta read.midpoint_residual, 0.15, 1.0e-12
    assert read.swapped_endpoint == ["4.79", "0.17", "-3.0"]
    assert read.support_center == ["4.565", "0.395", "-3.0"]
    assert length(read.scissors) == 13
    first = hd(read.scissors)
    center = Enum.at(read.scissors, 6)
    last = List.last(read.scissors)
    assert first.length == last.length
    assert center.from_here == center.from_across

    assert Decimal.lt?(
             Decimal.new(center.length, max_digits: read.precision),
             Decimal.new(first.length, max_digits: read.precision)
           )

    assert Enum.all?(Enum.zip(read.scissors, Enum.reverse(read.scissors)), fn {a, b} ->
             a.from_here == b.from_across and a.reciprocal == b.station
           end)
  end
end
