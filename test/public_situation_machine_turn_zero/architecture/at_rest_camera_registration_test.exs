defmodule PublicSituationMachineTurnZero.Architecture.AtRestCameraRegistrationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CardRelationings,
    CardThreshold,
    ProjectioningManifold
  }

  test "the named Crossing keeps a measured TABLE registration apart from installation" do
    source = AtRestScene.projectioning_crossing()

    for side <- ["A", "B"] do
      reading = ProjectioningManifold.corner_regard(source, "lower-left", side)
      registration = reading.mounted_registration
      assert registration.id == "invariant-table-camera"
      assert registration.state == :registered
      assert registration.corner == reading.selected
      assert registration.target.point == reading.regard.target
      assert registration.target_source == source.source
      assert registration.revision == CardThreshold.source_revision()
      assert registration.parent.anchor == CardRelationings.point([6, 3, -2], side)
      assert registration.mount.origin == CardRelationings.point([6, 6, -2], side)
      assert registration.mount.returned_origin == [6, 6, -2]

      for {actual, expected} <- Enum.zip(registration.mount.parent_ordinates, [0, 3, 0]) do
        assert_in_delta actual, expected, 1.0e-9
      end

      assert_in_delta registration.mount.finished_separation, 2.98, 1.0e-9
      assert registration.aimed.ray.state == :finite_hit
      assert_in_delta registration.aimed.ray.cut.parameter, 5.202898831, 1.0e-9
      assert registration.aimed.ray.inverse_residual < 1.0e-9
      assert registration.vertical.state == :outside
      assert registration.installation.receipt == nil

      crossing = ProjectioningManifold.crossing_regard(source, side)
      assert crossing.camera_registration == registration
      assert crossing.installed_crossing == nil
    end

    assert ProjectioningManifold.corner_regard(source, "foreign", "A") == nil
    assert ProjectioningManifold.corner_regard(source, "lower-left", "foreign") == nil
  end

  test "Door TWO retains its own seated hit, TABLE Camera and two distinct Pocketings" do
    gallery = CardThreshold.gallery_rotation("ROOMING/02")
    own = gallery.own_aperture
    assert own.first_missing == :directed_receiver
    assert_in_delta own.incidence.parameter, 4.6, 1.0e-9
    assert gallery.mounted == nil

    for side <- ["A", "B"] do
      camera = own.table_camera[side]
      assert camera.target_source == own.source
      assert camera.aimed.ray.state == :finite_hit
      assert camera.aimed.ray.return == camera.mount.origin
      assert_in_delta camera.aimed.ray.cut.parameter, 6.201197652, 1.0e-9
      assert camera.vertical.state == :parallel
      refute camera.aimed.ray.cut.point == own.charts[side].hit

      [one, two] = gallery.pockets
      assert one.table_camera[side].aimed.ray.state == :finite_hit
      assert two.table_camera[side].aimed.ray.state == :finite_hit
      refute one.optics[side]["directedReceiving"]
      assert two.optics[side]["directedReceiving"]
      refute one.optics[side]["monitorThrough"]
      refute two.optics[side]["monitorThrough"]
      assert_in_delta one.optics[side]["projection"]["receiving"]["signed"], 0.397366596, 1.0e-9
      assert one.optics[side]["eye"]["aperture"]["parameter"] > 1
      assert two.optics[side]["eye"]["aperture"]["parameter"] < 1
    end
  end

  test "an opaque Monitor cut wins over a further bounded target" do
    target = [0, -1.2, 0]
    four = [[-0.5, -1.7, 0], [0.5, -1.7, 0], [0.5, -0.7, 0], [-0.5, -0.7, 0]]

    for side <- ["A", "B"] do
      registration = ProjectioningManifold.table_camera_regard(four, target, side)
      ray = registration.aimed.ray
      assert ray.state == :occluded
      assert ray.cut.inside
      assert ray.obstruction.distance < ray.cut.parameter
      assert ray.obstruction.source =~ "cb:monitor"
      assert ray.return == registration.mount.origin
      assert registration.installation.receipt == nil
    end
  end

  test "a shared Door TWO depth cannot substitute the TABLE Camera for the Light" do
    for number <- 1..8 do
      gallery = CardThreshold.gallery_rotation("ROOMING/0#{number}")

      for pocket <- gallery.pockets, chart <- ["A", "B"] do
        contrary = pocket.light_camera_contrary[chart]
        assert contrary.equal_depth == (number == 2)
        assert contrary.light_origin != contrary.camera_origin
        assert_in_delta contrary.origin_separation, 3.951822364, 1.0e-9
        assert contrary.replacement == :refused_distinct_optical_origin
        assert pocket.transported_two.finite_hit == (number == 2)
        assert pocket.transported_two.receiver == nil

        if number == 2 do
          assert_in_delta contrary.light_arrival, contrary.camera_arrival, 1.0e-9
          assert abs(contrary.light_distance - contrary.camera_distance) > 1
        end
      end
    end
  end
end
