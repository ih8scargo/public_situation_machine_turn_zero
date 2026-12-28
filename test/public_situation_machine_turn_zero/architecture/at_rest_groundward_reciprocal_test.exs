defmodule PublicSituationMachineTurnZero.Architecture.AtRestGroundwardReciprocalTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardReciprocal,
    AtRestStandingGeometry
  }

  test "keeps the Groundward candidates, common center, native stock and CAP roles distinct" do
    ar = AtRestStandingGeometry.read("A", nil).groundward_reciprocal
    br = AtRestStandingGeometry.read("B", nil).groundward_reciprocal
    ground = ar.groundward

    assert ground.common_edge == [[6, 0, 0], [0, 0, 0]]
    assert ground.common_center == [3, 0, 0]
    assert ground.eye_projection == [3, 0, -3]
    assert ground.common_i.fitted_axis == nil
    assert ground.length == 12
    assert_in_delta ground.four_diagonal, 4 * :math.sqrt(2), 1.0e-12
    assert ground.transverse.h_overhang == 1.5
    assert ground.transverse.m_from_h == [-1.5, 4.5]
    assert ground.transverse.fitted_corners == nil
    assert ground.transverse.support == nil
    assert ground.reference_ones.inverse == Enum.reverse(ground.reference_ones.forward)
    assert br.up == [0, 0, -1]
    assert ar.cap.face.basis.normal == [0, 1, 0]
    assert br.cap.face.basis.normal == [0, 0, -1]
    assert ar.cap.independent_b == nil
    assert ar.cap.inclined_center == [3, 1.75, -2.0875]

    assert Enum.map(ar.cap.columns, & &1.reciprocal_coordinate_id) ==
             Enum.map(br.cap.columns, & &1.id)

    for row <- ar.cap.columns ++ br.cap.columns do
      assert row.extent == 1.75
      assert row.inverse == Enum.reverse(row.forward)
      assert row.inverse_residual < 1.0e-12
      assert row.appointed_role == nil
      assert row.owner_local_mate == nil
      assert row.finite_support == nil
    end
  end

  test "applies chart C after historical Seat yaw and preserves all source keys" do
    body = AtRestStandingGeometry.read("B", nil).groundward_reciprocal.historical_body
    assert body.count == 29
    assert body.reciprocal_count == 29
    assert body.point_association == nil
    assert body.independently_filed_b == nil
    assert body.landmarks["eye"].signed == body.landmarks["eye"].signed_yaw
    assert body.landmarks["Leye"].signed_yaw == body.landmarks["Reye"].signed

    wrist = body.landmarks["Lwrist"]
    assert wrist.groundward_elevation == 1.36
    assert_close(wrist.signed, [6.175, 2.42, -0.96])
    assert_close(wrist.signed_yaw, [5.825, 1.62, -0.96])

    for {_, row} <- body.landmarks do
      assert row.inverse_residual < 1.0e-12
      assert row.yaw_source_residual < 1.0e-12
      assert row.registered_current_identity == nil
    end
  end

  test "exchanges shell cuts while the actual Door and both eye-height rays miss" do
    read =
      [3, 1.63, -3]
      |> AtRestGroundwardReciprocal.survey()
      |> AtRestGroundwardReciprocal.roomings()

    assert read.first == "rooming:pretend/01/pocketing/01"
    assert read.next == "rooming:pretend/01/pocketing/02"
    assert read.reciprocal_first == nil
    assert read.reciprocal_next == nil
    assert read.adjustments.shell_residual < 1.0e-12
    assert_in_delta read.adjustments.local_adjustment, 15.172915345525, 1.0e-9
    assert_in_delta read.adjustments.door_center_residual, 2.795849474157, 1.0e-9

    for {_, chart} <- read.charts do
      assert_in_delta chart.reversed_five_from_h.jamb_margin, -0.827457627119, 1.0e-9
      assert_in_delta chart.reversed_five_from_turned_h.jamb_margin, -0.259684122516, 1.0e-9
      assert_close(chart.turned_five_camera_aim.uv, [1.309147765, 2.027688122])
      assert chart.reversed_five_from_h.inside == false
      assert chart.reversed_five_from_turned_h.inside == false
      assert chart.turned_five_camera_aim.inside == false
      assert chart.turned_five_camera_aim.residual < 1.0e-12
    end

    assert read.charts["A"].turned_h_at_eye_height == [6, 1.63, -2]
    assert read.charts["A"].camera == [6, 6, -2]
    assert read.charts["B"].camera_down == [0, 0, 1]
  end

  defp assert_close(actual, expected) do
    assert length(actual) == length(expected)
    for {a, b} <- Enum.zip(actual, expected), do: assert_in_delta(a, b, 1.0e-9)
  end
end
