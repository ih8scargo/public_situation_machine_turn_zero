defmodule PublicSituationMachineTurnZero.Architecture.GalleryInspectionTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardThreshold, GalleryInspection}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, scale: 2, norm: 1]

  test "the terminal axis reaches EIGHT forward while the separate FOUR plane is behind H" do
    gallery = CardThreshold.gallery_rotation("ROOMING/04")
    axis = gallery.inspection.axis
    four = axis.cuts["ROOMING/04"]

    assert_in_delta axis.shell.distance, 5.797509044, 1.0e-9
    assert_in_delta four.incidence.parameter, -5.298055092, 1.0e-9
    refute axis.shell.point == four.incidence.point

    for {_door, cut} <- axis.cuts do
      refute cut.incidence.inside
    end

    for chart <- ["A", "B"] do
      assert four.charts[chart].residual < 1.0e-9
      assert norm(sub(axis.charts[chart].inverse, gallery.regarding.eye)) < 1.0e-9
    end
  end

  test "Groundward ZERO, Post foot, Seat and both charts retain distinct elevations" do
    %{inspection: %{elevations: read}} = CardThreshold.gallery_rotation("ROOMING/02")

    assert read.groundward_zero == [3, 0, -2]
    assert read.foot == [3, 0, -3]
    assert read.seat == [3, 1, -3]
    assert read.wrong_foot_displacement == [0, 0, 1]
    assert read.horizontal_depths == List.duplicate(0.0, 8)
    assert norm(sub(read.charts["B"].offset, [0, 0, -0.1])) < 1.0e-9
    assert norm(sub(read.charts["B"].inverse, read.eye)) < 1.0e-9
  end

  test "a virtual viewpoint changes elevation and aim without supplying a receiver" do
    gallery = CardThreshold.gallery_rotation("ROOMING/02")
    own_yaw = gallery.selected_plan.entered_azimuth
    request = %{"yaw" => own_yaw, "pitch" => 0, "offset" => [0, 0.1, 0], "target" => 0}

    assert preview = GalleryInspection.pretend(gallery, request)
    assert preview.kind == :pretend
    assert preview.native_seat == gallery.pivot
    assert preview.native_eye == gallery.regarding.eye
    assert preview.reading.incidence.inside
    assert preview.first_limit == :opaque_monitor
    assert preview.obstruction.distance < preview.reading.incidence.parameter
    assert preview.receiver == nil
    assert preview.physical_support == nil
    assert norm(sub(preview.charts["B"].displacement, [0, 0, -0.1])) < 1.0e-9
    assert norm(sub(preview.charts["B"].constitutional_return, gallery.regarding.eye)) < 1.0e-9

    up = GalleryInspection.pretend(gallery, %{request | "pitch" => 90})
    assert up.reading.incidence == nil
    assert up.first_limit == :parallel

    reversed = GalleryInspection.pretend(gallery, %{request | "yaw" => own_yaw - 180})
    assert reversed.first_limit == :behind
    assert reversed.reading.incidence.parameter < 0
    assert GalleryInspection.pretend(gallery, %{request | "target" => 3}) == nil
    assert GalleryInspection.pretend(gallery, %{request | "pitch" => 91}) == nil
  end

  test "the proposal still distinguishes origin contact, edge and a forward read" do
    gallery = CardThreshold.gallery_rotation("ROOMING/02")
    eye = gallery.regarding.eye
    opening = gallery.own_aperture.charts["A"]
    center = gallery.selected_plan.door_center
    [x, _, z] = center
    [edge_x, _, edge_z] = hd(opening.four)
    height = Enum.at(eye, 1)
    own = %{"yaw" => gallery.selected_plan.entered_azimuth, "pitch" => 0, "target" => 0}

    at_origin =
      GalleryInspection.pretend(gallery, Map.put(own, "offset", sub([x, height, z], eye)))

    assert at_origin.first_limit == :at_origin

    approach = scale(gallery.bearing, 0.01)
    beyond_monitor = sub(sub([x, height, z], approach), eye)

    assert GalleryInspection.pretend(gallery, Map.put(own, "offset", beyond_monitor)).first_limit ==
             :finite_hit

    edge_origin = sub([edge_x, height, edge_z], approach)
    edge = GalleryInspection.pretend(gallery, Map.put(own, "offset", sub(edge_origin, eye)))
    assert edge.first_limit == :edge
    refute edge.reading.incidence.inside
    assert_in_delta hd(edge.reading.incidence.uv), 0, 1.0e-9
  end

  test "the eight transported TWO extensions retain their negative parameters" do
    rooms = for n <- 1..8, do: CardThreshold.gallery_rotation("ROOMING/0#{n}")

    behind =
      for room <- rooms,
          pocket <- room.pockets,
          pocket.transported_two.limit == :behind,
          do: {room.door, pocket.ordinal, pocket.transported_two}

    assert length(behind) == 8

    assert MapSet.new(behind, fn {door, _, _} -> door end) ==
             MapSet.new(~w(ROOMING/04 ROOMING/05 ROOMING/06 ROOMING/07))

    {_, _, fourth_second} =
      Enum.find(behind, fn {door, ordinal, _} -> door == "ROOMING/04" and ordinal == 2 end)

    assert_in_delta fourth_second.parameter, -26.025250876, 1.0e-9
    assert fourth_second.finite_hit == false
    assert fourth_second.receiver == nil
  end
end
