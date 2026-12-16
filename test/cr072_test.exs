defmodule PublicSituationMachineTurnZero.Cr072Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    NeedleMixingRegarding,
    WorkshopNeedleCollar
  }

  test "the finite sleeve clears the Cushion but misses two PITTON edges in both charts" do
    cards = CardMotor.initial()

    for chart <- ["A", "B"] do
      fit =
        WorkshopNeedleCollar.read(cards, chart, NeedleMixingRegarding.read(cards, chart)).active_fitment

      [_, _, probe] = fit.support_sections

      assert Enum.all?(fit.support_sections, &(not &1.contained))
      [triangle, cushion] = probe.faces
      assert cushion.contains
      refute triangle.contains
      refute probe.contained
      assert Enum.map(triangle.edges, &(&1.clearance < 0)) == [false, true, true]
      assert_in_delta List.last(triangle.edges).distance, -0.027539883, 1.0e-8
      assert Enum.all?(triangle.edges, &(&1.clearance < &1.distance))
      assert probe.axis_error < 1.0e-9
      assert triangle.inverse_error < 1.0e-9
      assert is_nil(fit.qualified_candidate)
    end
  end
end
