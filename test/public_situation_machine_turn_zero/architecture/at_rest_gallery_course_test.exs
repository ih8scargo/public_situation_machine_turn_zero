defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryCourseTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGalleryCourse,
    AtRestGalleryCameraCourse,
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

  test "Camera courses distinguish raw wrapping from the signed offset and recover both arrivals" do
    charts = AtRestGalleryCourse.read(CardMotor.initial()).charts

    for chart <- ~w(A B) do
      c = charts[chart].camera_courses
      assert Enum.map(c.paths, &List.last/1) == ["ROOMING/06", "ROOMING/02", "ROOMING/02"]
      assert_in_delta c.steps["ROOMING/02"]["ROOMING/04"].middle, -90, 1.0e-8
      assert_in_delta c.steps["ROOMING/04"]["ROOMING/06"].middle, -90, 1.0e-8
      entry = c.steps["ROOMING/08"]["ROOMING/01"]
      exit = c.steps["ROOMING/01"]["ROOMING/02"]
      assert_in_delta entry.raw, 171.219630, 1.0e-6
      assert_in_delta entry.offset, -8.780370, 1.0e-6
      assert_in_delta exit.raw, -18.159301, 1.0e-6
      assert_in_delta exit.offset, 161.840699, 1.0e-6
      assert_in_delta c.steps["ROOMING/01"]["ROOMING/08"].offset, -entry.offset, 1.0e-9
      assert length(c.bellows) == 4
      assert Enum.all?(c.bellows, &(length(&1.original) == 2))
      assert List.last(c.bellows).preview
      assert c.lily.correspondence == nil
      assert c.rows["ROOMING/01"].pivot.degrees == -90
      assert c.rows["ROOMING/01"].pivot.residual < 1.0e-9
      assert c.rows["ROOMING/01"].pivot.receiving_transform == nil
    end

    a = charts["A"].camera_courses.rows["ROOMING/05"].eye_trial
    b = charts["B"].camera_courses.rows["ROOMING/05"].eye_trial
    [x, y, z] = a.xt
    assert_in_delta x, -0.5037242244922644, 1.0e-9
    assert_in_delta y, -0.3700000000000001, 1.0e-9
    assert_in_delta z, -4.464283807472118, 1.0e-9
    assert b.xt == CardRelationings.point(a.xt, "B")

    assert AtRestGalleryCameraCourse.sense(-1.0e-12) == -1
    assert AtRestGalleryCameraCourse.sense(0) == 1
    assert AtRestGalleryCameraCourse.sense(1.0e-12) == 1
  end
end
