defmodule PublicSituationMachineTurnZero.Architecture.WorkshopNeedleCollarTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    NeedleMixingRegarding,
    WorkshopNeedleCollar
  }

  test "the common attachment carries relative extents without presupposing loaded contact" do
    cards = CardMotor.initial()
    a = WorkshopNeedleCollar.read(cards, "A", NeedleMixingRegarding.read(cards, "A"))
    b = WorkshopNeedleCollar.read(cards, "B", NeedleMixingRegarding.read(cards, "B"))

    assert a.attachment == "THIS ONE CONSTITUTIONING HUMAN–MACHINE PIECE"
    assert_in_delta a.cushion.plan_separation, 1.31041978, 1.0e-8
    assert a.cushion.loaded_center == nil
    assert a.cushion.occupied_travel == nil
    assert a.cushion.transmission_ratio == nil
    assert a.xt.mounted_joint == nil
    assert a.cushion.comparisons |> Enum.all?(&(!&1.finite_contact))
    [posterior, sacral, _] = a.cushion.comparisons
    assert_in_delta posterior.segment_miss, 1.8319661569, 1.0e-9
    refute posterior.point == sacral.point

    for {here, across} <- Enum.zip(a.cushion.comparisons, b.cushion.comparisons) do
      assert CardRelationings.point(here.point, "B") == across.point
      assert_in_delta here.axis_parameter, across.axis_parameter, 1.0e-9
      assert_in_delta here.segment_miss, across.segment_miss, 1.0e-9
    end

    assert a.directed_extent.half == 0.5
    assert_in_delta a.directed_extent.one, 1, 1.0e-10
    assert a.directed_extent.minus == Enum.reverse(a.directed_extent.plus)
    assert b.directed_extent.minus == Enum.reverse(b.directed_extent.plus)
    assert a.cloth.prepared_elevation == 45
    assert a.cloth.appointed_seventh_elevation == 35.264389683
    assert a.cloth.loaded_deformation == nil
    assert Enum.map(a.approach.comparisons, & &1.source) == ["snail:coil/12", "snail:coil/24"]
    assert a.approach.terminal_wall_camera == nil

    assert a.active_fitment.qualified_candidate == nil
    [lower_hold, upper_hold] = a.active_fitment.cloth_elevation_trials
    assert Enum.map(lower_hold.nodal_displacements, &(&1 < 1.0e-9)) == [true, true, false, false]
    assert Enum.map(upper_hold.nodal_displacements, &(&1 < 1.0e-9)) == [false, false, true, true]
    assert lower_hold.inverse_residual < 1.0e-9
    assert upper_hold.inverse_residual < 1.0e-9

    [posterior_trial, sacral_trial] = a.active_fitment.candidates
    assert_in_delta posterior_trial.stock.length, 0.213072757526625, 1.0e-10
    assert_in_delta sacral_trial.stock.length, 0.254017715917611, 1.0e-10

    assert posterior_trial.stock.maximum_radius_from_faces >
             sacral_trial.stock.maximum_radius_from_faces

    for {here, across} <- Enum.zip(a.active_fitment.candidates, b.active_fitment.candidates) do
      assert here.course.reverse == Enum.reverse(here.course.forward)

      assert across.course.forward ==
               Enum.map(here.course.forward, &CardRelationings.point(&1, "B"))

      assert across.signed_inverse_residual < 1.0e-9
      assert here.stock.cushion_stock_interval == [0, 1]
      assert here.stock.isolated_sleeve.simulated_radial_clearance > 0
      assert here.stock.isolated_sleeve.cushion_lateral_edge_margin > 0
      assert here.valve.incidence < 0
      assert here.reverse_valve.incidence == -here.valve.incidence
      assert here.collar.reverse_cloth_contact.incidence == -here.collar.cloth_contact.incidence
      assert here.mixing.lower == 0.27 and here.mixing.upper == 0.28

      assert Enum.filter(here.sweep, & &1.finite_reach)
             |> Enum.map(& &1.degrees_about_native_xt)
             |> Enum.member?(0)

      assert Enum.all?([hd(here.sweep), List.last(here.sweep)], &(!&1.finite_reach))
      assert List.last(here.down).required_axial_change < 0

      assert Enum.all?(
               here.first_xt ++ here.second_xt,
               &(&1.finite_tie_span > 1 and is_nil(&1.mounted_face))
             )

      assert here.first_xt_axis.finite_lateral_gap > 0

      assert_in_delta across.first_xt_axis.finite_lateral_gap,
                      here.first_xt_axis.finite_lateral_gap,
                      1.0e-9

      assert here.second_xt_face.contact.edge_margin > 0

      assert here.second_xt_face.contact.incidence ==
               -here.second_xt_face.reverse_contact.incidence

      assert here.second_xt_face.mounted == nil
      refute here.qualified
    end
  end
end
