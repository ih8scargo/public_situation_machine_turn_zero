defmodule PublicSituationMachineTurnZero.Architecture.RuggingSteeringTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, RuggingSteering}

  test "one Groundward center supplies the two contact trials and a signed upright inverse" do
    reading = RuggingSteering.reference()
    ground = reading.ground
    assert ground.center == [3, 0, -3]
    assert ground.foot_circle.radius == 1.5
    assert ground.foot_circle.center == ground.center
    assert ground.opening_circle["radius"] == 1.15
    assert ground.radius == 2
    assert_in_delta ground.corner_radius, 2 * :math.sqrt(2), 1.0e-12
    assert ground.midpoints == [[3, 0, -1], [5, 0, -3], [3, 0, -5], [1, 0, -3]]
    assert ground.fore_edge == [[2.94, 0, -2.94], [3.06, 0, -2.94]]
    assert ground.unrolling.floor_supported
    assert ground.unrolling.registered_plane_hit.inside
    assert ground.unrolling.opaque_monitor_hit == nil
    assert ground.unrolling.mounted_join == nil
    assert ground.attachment == nil
    assert reading.upright.inverse_residual < 1.0e-9
    assert reading.upright.supported_mount == nil
    assert [tangent] = reading.computer.rugging_contacts
    assert tangent.point == [4.5, 0, -3]
    assert length(reading.computer.side_middle_trial) == 2
    assert reading.computer.real_pretend_underside.lowest_y == 0.12
    assert_in_delta reading.computer.real_pretend_underside.projected_maximum, 0.565685425, 1.0e-9
    assert_in_delta reading.upright.foot_to_upright_scale, 4 / 3, 1.0e-12
    assert_in_delta reading.upright.parent_clipping.below_parent, 1.30, 1.0e-12
    assert_in_delta reading.upright.parent_clipping.below_flat, 0.44, 1.0e-12
    assert reading.effect == :none
  end

  test "quarter turns return the sacral point and keep the Eye and TABLE references distinct" do
    reading = RuggingSteering.reference()
    body = reading.body
    assert_in_delta body.radius, 0.175, 1.0e-12
    assert_in_delta body.diameter, 0.35, 1.0e-12
    assert Enum.map(body.orbit, & &1.quarter) == [0, 1, 2, 3, 4]
    assert Enum.all?(body.orbit, &(&1.residual < 1.0e-9 and "cb:seat" in &1.stock))
    assert body.eye == [3, 1.63, -3]
    assert body.table == [6, 3, -2]
    assert body.table_up == [6, 4, -2]
    assert body.finished_table == [6, 3.02, -2]
    assert reading.eye_bar.eye == body.eye
    assert_in_delta reading.eye_bar.finite_head_miss, 1.138165426, 1.0e-9
    assert [dx, dy, dz] = Enum.zip_with(body.table_up, body.table, &-/2)
    assert_in_delta dx, 0, 1.0e-12
    assert_in_delta dy, 1, 1.0e-12
    assert_in_delta dz, 0, 1.0e-12
    assert reading.charts["B"].sacral == CardRelationings.point(body.sacral, "B")
    assert reading.tenth.four == reading.tenth.returned
    assert reading.course_sample["up"] |> hd() == -0.03228780701204363
  end

  test "the Cylinder reaches the parent with a separate finite Flat and paired apertures" do
    reading = RuggingSteering.reference()
    wheel = reading.wheel
    assert wheel.parent_hit.inside
    assert wheel.parent_rim_hits == 32
    refute wheel.readable.hit.inside
    assert Enum.map(wheel.openings, & &1.rim_hits) == [0, 0]
    assert wheel.inverse == wheel.center
    assert wheel.mount == nil and wheel.outgoing_course == nil
    assert length(reading.targets) == 9
    assert Enum.map(reading.targets, & &1.id) == RuggingSteering.target_ids()
    [u, v, n] = reading.wall.gallery
    assert reading.wall.restep == [Enum.map(u, &-/1), v, Enum.map(n, &-/1)]
    assert length(reading.wall.ordered_four) == 4
  end
end
