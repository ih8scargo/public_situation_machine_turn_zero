defmodule PublicSituationMachineTurnZero.Architecture.ConjointZeroTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    ConjointZero,
    HelicalNext,
    NeedleMixingRegarding,
    NinthPerch,
    TraversalingPurchase,
    WorkshopNeedleCollar
  }

  test "the three-point finite trial follows the native sacral line and preserves both earlier candidates" do
    cards = CardMotor.initial()

    a =
      WorkshopNeedleCollar.read(cards, "A", NeedleMixingRegarding.read(cards, "A")).active_fitment

    b =
      WorkshopNeedleCollar.read(cards, "B", NeedleMixingRegarding.read(cards, "B")).active_fitment

    assert Enum.map(a.candidates, & &1.name) == [
             "Posterior-aligned upper-face sleeve",
             "Sacral-aligned upper-face sleeve"
           ]

    %{support: support, trial: third, elected: nil} = a.conjoint_investigation
    assert length(support.three_native_pittons) == 3
    assert support.inside_cushion_face
    refute support.inside_projected_support
    assert_in_delta support.support_minimum, -0.0275398825821, 1.0e-10
    assert_in_delta support.parameter, 1.16363636363636, 1.0e-10
    assert_in_delta third.stock.length, 0.2724377250851777, 1.0e-10
    assert_in_delta third.stock.maximum_radius_from_faces, 0.004400869393409299, 1.0e-10
    assert third.course.reverse == Enum.reverse(third.course.forward)
    assert third.valve.incidence == -third.reverse_valve.incidence
    assert_in_delta third.first_xt_axis.finite_lateral_gap, 0.7977560743, 1.0e-9
    assert third.stock.isolated_sleeve.installed == nil
    assert third.material_pressure == nil
    assert b.conjoint_investigation.support.point == CardRelationings.point(support.point, "B")
    assert_in_delta b.conjoint_investigation.trial.stock.length, third.stock.length, 1.0e-10
    refute third.qualified
  end

  test "reference offsets give the same discrete Snail advance with separate fixed-origin ranges" do
    basis = HelicalNext.reference()
    medium = TraversalingPurchase.medium()
    perch = NinthPerch.read()
    groundward = %{folder: %{"id" => "personal"}}
    a = ConjointZero.regard(medium, basis, perch, groundward, nil, "A")
    b = ConjointZero.regard(medium, basis, perch, groundward, nil, "B")

    assert a.lower.groundward_folder == groundward.folder
    assert b.lower.native_mouth == CardRelationings.point(a.lower.native_mouth, "B")
    assert length(Enum.uniq(a.lower.bodily.sides)) == 3
    assert Enum.all?(a.lower.bodily.vertical_rises, &(&1 > 0))
    assert a.upper.pretend.degrees == 45
    assert a.signed_resolution.sixth == "invariant SIXTH"
    assert_in_delta a.signed_resolution.difference, -9.735610317, 1.0e-9
    assert a.signed_resolution.reciprocal == -a.signed_resolution.difference
    assert length(a.paired_extent.stations) == 17
    assert a.paired_extent.max_rate_residual < 1.0e-9
    assert b.paired_extent.max_rate_residual < 1.0e-9
    assert a.paired_extent.mounted_lanterning == nil

    assert Enum.any?(a.paired_extent.stations, fn station ->
             abs(station.same_target_optical_extent - station.regarding_extent) > 1.0e-5
           end)

    for station <- a.paired_extent.stations do
      assert_in_delta station.offset_extent, station.regarding_extent, 1.0e-9
    end
  end
end
