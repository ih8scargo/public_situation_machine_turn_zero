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

  test "the fixed Eye distinguishes linear and angular HALFs at the actual four jamb pairs" do
    plan = CardThreshold.gallery_rotation("ROOMING/02").plan
    even_doors = Enum.filter(plan.doors, &Map.has_key?(&1, :half))

    expected = [
      {10.827995, -0.231356, -0.194339, false},
      {-86.758463, -0.276296, -0.232088, false},
      {169.004435, 1.684297, -0.574809, false},
      {86.590893, 0.670692, 0.276619, true}
    ]

    for {%{half: half}, {azimuth, u, margin, inside}} <- Enum.zip(even_doors, expected) do
      assert half.linear.origin == half.angular.origin
      assert half.linear.incidence.inside
      assert_in_delta hd(half.linear.incidence.uv), 0.5, 1.0e-9
      assert half.angular.incidence.inside == inside
      assert_in_delta half.angular.azimuth, azimuth, 1.0e-6
      assert_in_delta hd(half.angular.incidence.uv), u, 1.0e-6
      assert_in_delta half.angular.jamb_margin, margin, 1.0e-6

      for ray <- [half.linear, half.angular], chart <- ["A", "B"] do
        assert ray.charts[chart].residual < 1.0e-9

        assert ray.charts[chart].returned
               |> Enum.zip_with(ray.origin, &(&1 - &2))
               |> Enum.all?(&(abs(&1) < 1.0e-9))
      end
    end

    [two | _] = even_doors
    assert_in_delta two.half.separation, 7.606954304, 1.0e-9
  end

  test "opposite marks and centered contrary hits keep their separate frames" do
    %{plan: %{doors: doors}} = CardThreshold.gallery_rotation("ROOMING/04")
    [_, _, _, four, _, _, seven, eight] = doors

    for row <- doors do
      mate = Enum.find(doors, &(&1.door == row.opposite.door))
      assert mate.opposite.door == row.door
      assert row.opposite.cut_residual < 1.0e-9
      assert row.opposite.center_residual > 1.0e-9
      assert_in_delta mate.opposite.center_residual, row.opposite.center_residual, 1.0e-9
      assert row.opposite.camera.origin == [6, 6, -2]
    end

    assert_in_delta four.opposite.center_residual, 2.946836, 1.0e-6
    refute seven.opening.centered_ray.incidence.inside
    assert_in_delta hd(seven.opening.centered_ray.incidence.uv), -0.007725504, 1.0e-9
    assert_in_delta seven.opening.centered_ray.jamb_margin, -0.006489423, 1.0e-9
    assert eight.opening.moved_origin.incidence.inside
    assert_in_delta hd(eight.opening.moved_origin.incidence.uv), 0.068877400, 1.0e-9
    assert_in_delta eight.opening.moved_origin.jamb_margin, 0.057857016, 1.0e-9
  end

  test "Camera from the structural TABLE keeps distinct Door center and boundary targets" do
    %{plan: %{doors: doors}} = CardThreshold.gallery_rotation("ROOMING/04")
    expected = [16.323, -24.673, -60.006, -90.747, -129.895, -167.198, 165.755, 110.257]

    for {row, azimuth} <- Enum.zip(doors, expected) do
      %{camera_door: door, camera_shell: shell} = row.opening
      assert door.origin == shell.origin
      assert door.origin == [6, 6, -2]
      assert door.target == row.door_center
      assert shell.target == row.cut.point
      assert_in_delta door.azimuth, azimuth, 0.001
      assert door.charts["A"].residual < 1.0e-9
      assert door.charts["B"].residual < 1.0e-9
    end

    four = Enum.at(doors, 3).opening
    assert_in_delta four.camera_door.azimuth, -90.746535, 1.0e-6
    assert_in_delta four.camera_shell.azimuth, -95.194429, 1.0e-6
    assert_in_delta four.camera_door.target_distance, 9.009461, 1.0e-6
  end

  test "every transported even bearing hits its own two finite targets only" do
    doors = ResponsiveApproach.source()["doors"]
    even = ~w(ROOMING/02 ROOMING/04 ROOMING/06 ROOMING/08)

    for %{"id" => door} <- doors, pocket <- CardThreshold.gallery_rotation(door).pockets do
      assert map_size(pocket.transported_bearings) == 8

      for even_door <- even do
        read = pocket.transported_bearings[even_door]
        assert read.finite_hit == (door == even_door)
        assert read.receiver == nil
        assert is_nil(read.return_residual) || read.return_residual < 1.0e-9
      end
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
