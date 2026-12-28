defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryCourseTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGalleryCourse,
    CardMotor,
    CardRelationings
  }

  test "eight relative rotations recover the independent absolute poses and original TWO" do
    read = AtRestGalleryCourse.read(CardMotor.initial())
    assert read.tuple_order == Enum.map(1..8, &"ROOMING/0#{&1}")
    assert read.sequence == Enum.map([2, 3, 4, 5, 6, 7, 8, 1, 2], &"ROOMING/0#{&1}")

    for chart <- Map.values(read.charts) do
      assert length(chart.legs) == 8
      assert chart.return_two.source == "ROOMING/02"
      assert chart.return_two.position_residual < 1.0e-10
      assert chart.return_two.angular_residual < 1.0e-10

      for leg <- chart.legs do
        assert abs(leg.delta_degrees) <= 180
        assert leg.one_residual < 1.0e-10
        assert leg.two_residual < 1.0e-10
        assert leg.inverse_residual < 1.0e-10
      end
    end

    a = read.charts["A"].tuple["ROOMING/05"]
    b = read.charts["B"].tuple["ROOMING/05"]
    assert_in_delta a.gallery_degrees, -144.46232220802563, 1.0e-9
    assert_in_delta a.native_degrees, -125.53767779197437, 1.0e-9
    assert_in_delta a.separation, 1.728035085, 1.0e-9
    assert b.acquired_receiver == nil
    assert b.eye == CardRelationings.point(a.eye, "B")
    assert b.local_first == nil
  end

  test "FIVE recovers both prepared pivot trials but holds the receiver and independent extremity" do
    read = AtRestGalleryCourse.read(CardMotor.initial())
    f = read.charts["A"].five
    assert f.centered_square.margin_each == 1
    assert abs(f.quarter_degrees) == 90
    assert length(f.boundaries) == 2
    assert f.recentered_residual < 1.0e-10
    assert_in_delta f.depth_residual, 0.008035085, 1.0e-9
    assert f.outstanding == nil
    assert f.receiver == nil
    assert read.directed_head == nil
  end
end
