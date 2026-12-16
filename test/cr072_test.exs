defmodule PublicSituationMachineTurnZero.Cr072Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBoundedFurnishing,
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

  test "UP OVER retains opposite faces, exact inverse and both finite refusals" do
    rows = AtRestBoundedFurnishing.roof_offsets()
    assert Enum.map(rows, & &1.label) == ~w(upper-right upper-left lower-left lower-right)
    assert hd(rows).face == "EIGHT/5/5/2/face/Y/1"
    assert hd(rows).signed["A"].four == [6.5, 6, -4.5]

    for row <- rows, {_, chart} <- row.signed do
      assert_in_delta row.length, :math.sqrt(2), 1.0e-9
      assert chart.reverse == Enum.map(chart.delta, &(-&1))
      assert chart.recovered == [row.signed["A"].six, row.signed["A"].four]
      upper = String.starts_with?(row.label, "upper")

      assert_in_delta chart.forward.parameter,
                      if(upper, do: 10.523076923, else: -4.523076923),
                      1.0e-8

      assert_in_delta chart.backward.parameter, 1 - chart.forward.parameter, 1.0e-9
      refute chart.forward.inside or chart.backward.inside
      assert Enum.all?(chart.ninth, &(not &1.inside))
      assert_in_delta hd(chart.ninth).parameter, if(upper, do: -4 / 3, else: 0.8), 1.0e-9
    end
  end
end
