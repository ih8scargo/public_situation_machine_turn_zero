defmodule PublicSituationMachineTurnZero.Architecture.AtRestIncidencePlateTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestIncidencePlate,
    CardMotor,
    CardRelationings,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1]

  test "finite Monitor stock and proper perpendicularizing retain independent signed sources" do
    a = AtRestIncidencePlate.read(CardMotor.initial(), "A")
    b = AtRestIncidencePlate.read(CardMotor.initial(), "B")

    for chart <- [a, b] do
      plate = chart.pretend.square_pair
      assert_in_delta plate.signed_degrees, -90, 1.0e-10
      assert plate.normals_dot == 0
      assert plate.seam == Enum.take(plate.monitor.corners, 2)
      assert plate.seam == Enum.take(plate.here.corners, 2)
      assert plate.corner_residual < 1.0e-9
      assert plate.inverse_residual < 1.0e-9
      assert_in_delta chart.real.near.width, 2.4, 1.0e-9
      assert_in_delta chart.real.near.height, 1.8, 1.0e-9
      refute chart.real.near.native_depth == chart.real.far.native_depth
      refute chart.real.near.corners == chart.pretend.monitor.corners
      assert_in_delta chart.folds.left_rise, 0.08, 1.0e-9
      assert_in_delta chart.folds.right_rise, 0.08, 1.0e-9
      assert Enum.map(chart.folds.offices, & &1.extent) == [0.04, 0.04]
      refute chart.material_incidence
      refute chart.folds.supported_axes
    end

    assert b.real.near.corners == Enum.map(a.real.near.corners, &CardRelationings.point(&1, "B"))

    for office <- [:eye, :light] do
      from = a.real.near.rays[office].forward
      toward = b.real.near.rays[office].forward
      assert from.status == toward.status

      if from[:point] do
        assert norm(sub(from.point, CardRelationings.native_point(toward.point, "B"))) < 1.0e-9
      end
    end
  end

  test "near Monitor admits the finite center and refuses parallel, outside and behind controls" do
    %{real: %{near: %{corners: corners}}} = AtRestIncidencePlate.read(CardMotor.initial(), "A")

    assert %{inside: true, parameter: t} =
             ProjectioningManifold.incidence(corners, [3, 2.4, -3], [0, 0, 1])

    assert_in_delta t, 1.99, 1.0e-9
    assert %{inside: false} = ProjectioningManifold.incidence(corners, [20, 2.4, -3], [0, 0, 1])

    assert %{inside: true, parameter: reverse} =
             ProjectioningManifold.incidence(corners, [3, 2.4, -3], [0, 0, -1])

    assert_in_delta reverse, -t, 1.0e-9
    refute ProjectioningManifold.incidence(corners, [3, 2.4, -3], [1, 0, 0])
  end
end
