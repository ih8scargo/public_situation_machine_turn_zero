defmodule PublicSituationMachineTurnZero.Architecture.AtRestAgarTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestAgar, CardRelationings}

  test "the detached comparison rotates a marked point and carries direction through the fixed center" do
    a = AtRestAgar.read("A")
    b = AtRestAgar.read("B")

    assert a.detent.original_a == [[0, 0, 0], [6, 6, 0]]
    assert a.detent.reciprocal_a == Enum.reverse(a.detent.original_a)
    assert a.detent.fixed_outlet.origin == a.detent.fixed_outlet.turned_origin
    assert a.detent.fixed_outlet.direction != a.detent.fixed_outlet.turned_direction
    assert a.detent.eccentric_outlet.origin != a.detent.eccentric_outlet.turned_origin
    assert_in_delta a.detent.radius, :math.sqrt(18), 1.0e-12
    assert_in_delta a.detent.plane_residual, 0, 1.0e-12
    assert_in_delta a.detent.radius_residual, 0, 1.0e-12
    assert_in_delta a.detent.ordered_comparison.inverse_residual, 0, 1.0e-12
    assert a.detent.ordered_comparison.wrong_order_residual > 0.3
    assert b.detent.turned_a == Enum.map(a.detent.turned_a, &CardRelationings.point(&1, "B"))
  end

  test "the stock, support triangle and angular trial retain independent mount boundaries" do
    a = AtRestAgar.read("A")
    assert a.horse == [[3, 0, -3], [3, 1, -3]]
    assert List.last(a.post) == [3, 6, -3]
    assert a.body.apex == nil
    assert a.axle.mounted_axis == nil
    assert a.axle.physical_pinnings == nil
    assert a.detent.same_occurrence_join == nil
    assert a.perpendiculars.seat_monitor.right_angle_residual == 0
    assert a.perpendiculars.ground_restep.finite_common_support == nil
    assert a.glass_trial.actual_receiving == nil
    assert_in_delta a.glass_trial.stock_thickness, 0.009, 1.0e-12
  end
end
