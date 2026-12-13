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
  end
end
