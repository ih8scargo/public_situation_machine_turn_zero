defmodule PublicSituationMachineTurnZero.Architecture.GalleryPlanTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardThreshold,
    Computatorium,
    GalleryPlan,
    ResponsiveApproach
  }

  test "the offset Horse Stanchion gives the filed sequence of corner and side cuts" do
    plan =
      GalleryPlan.read(
        Computatorium.native_world(),
        ResponsiveApproach.source()["doors"],
        [3, 1.63, -3]
      )

    assert plan.horse_plan == [3, 0, -3]
    assert plan.table_camera_plan == [6, 0, -2]
    assert plan.middle_plan == [4.5, 0, -2.5]
    assert plan.six_center == [4.5, 3, -2.5]
    assert plan.eight_center == [4.5, 4, -2.5]
    assert plan.half_vector == [1.5, 0, 0.5]
    assert plan.midpoint_residual == 0
    assert plan.charts["A"].returned_eye == [3, 1.63, -3]
    assert plan.charts["B"].returned_eye == [3, 1.63, -3]
    assert plan.charts["B"].inverse_residual < 1.0e-9

    expected = [
      {8.5, 1.5, 45, 7.106335, ["+X", "+Z"]},
      {4.5, 1.5, 0, 4.743416, ["+Z"]},
      {0.5, 1.5, -45, 5.147815, ["-X", "+Z"]},
      {0.5, -2.5, -90, 2.549510, ["-X"]},
      {0.5, -6.5, -135, 4.301163, ["-X", "-Z"]},
      {4.5, -6.5, 180, 3.807887, ["-Z"]},
      {8.5, -6.5, 135, 6.519202, ["+X", "-Z"]},
      {8.5, -2.5, 90, 5.522681, ["+X"]}
    ]

    for {row, {x, z, angle, distance, faces}} <- Enum.zip(plan.doors, expected) do
      assert row.cut.faces == faces
      assert_in_delta Enum.at(row.cut.point, 0), x, 1.0e-9
      assert_in_delta Enum.at(row.cut.point, 2), z, 1.0e-9
      assert_in_delta abs(row.centered_azimuth - angle), 0, 1.0e-9
      assert_in_delta row.cut.distance, distance, 1.0e-6
      assert_in_delta row.door_distance, 4.6, 1.0e-9
      assert row.recentered_offset > 1.0e-3
    end

    assert Enum.map(Enum.filter(plan.doors, & &1.before_door), & &1.door) ==
             ["ROOMING/04", "ROOMING/05", "ROOMING/06"]

    assert Enum.map(Enum.filter(plan.doors, &Map.has_key?(&1, :half)), & &1.half.between) ==
             [
               ["ROOMING/01", "ROOMING/03"],
               ["ROOMING/03", "ROOMING/05"],
               ["ROOMING/05", "ROOMING/07"],
               ["ROOMING/07", "ROOMING/01"]
             ]

    for row <- Enum.filter(plan.doors, &Map.has_key?(&1, :half)) do
      assert row.half.residual < 1.0e-9
      [left, right] = row.half.half_angles
      assert_in_delta left, 22.5, 1.0e-9
      assert_in_delta right, -22.5, 1.0e-9
    end
  end

  test "the ordinary Door TWO keeps Seat, opaque limit and target eligibility separate" do
    gallery = CardThreshold.gallery_rotation("ROOMING/02")
    assert gallery.post_pivot_residual < 1.0e-9
    assert gallery.post_inverse_residual < 1.0e-9
    assert gallery.plan.charts["A"].post == [[3, 0, -3], [3, 6, -3]]
    assert_in_delta gallery.selected_plan.remaining_to_shell, 0.14341649, 1.0e-7
    assert_in_delta gallery.selected_plan.recentered_offset, 4 / 3, 1.0e-9
    assert gallery.own_aperture.first_missing == :directed_receiver

    [one, two] = gallery.pockets
    assert one.eye_monitor == nil
    refute one.optics["A"]["directedReceiving"]
    assert two.optics["A"]["directedReceiving"]
    assert two.eye_monitor.source =~ "cb:monitor"
    assert two.eye_monitor.distance < two.extent
    assert Enum.all?(gallery.pockets, &(length(&1.eight_plan) == 4))
    assert gallery.mounted == nil
  end
end
