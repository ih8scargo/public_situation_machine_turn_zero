defmodule PublicSituationMachineTurnZero.Cr072Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBoundedFurnishing,
    AtRestFitment,
    ClaspedSections,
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

  test "FIVE keeps measured offsets, both hands, ordered socket and contrary directed passage" do
    cards = CardMotor.initial()

    for chart <- ~w(A B) do
      needle = NeedleMixingRegarding.read(cards, chart)
      p = WorkshopNeedleCollar.read(cards, chart, needle).purchasing
      assert_in_delta needle.valve.native_needle["parameter"], -0.01, 1.0e-9
      refute needle.valve.native_needle["finiteContact"]
      assert is_nil(needle.chains.seventh_reverse.continuation_through_five)
      assert_in_delta p.plan.parameter, 1.163636364, 1.0e-9
      assert_in_delta p.plan.extension, 0.028636364, 1.0e-9
      assert_in_delta p.plan.degrees, -15.945395900922856, 1.0e-10
      assert p.plan.recalled_limits == [true, false]
      assert_in_delta p.plan.norm, 0.18 * :math.sqrt(53), 1.0e-10
      assert_in_delta List.last(p.plan.orthonormal), 0.636396103067893, 1.0e-10
      assert_in_delta p.footing.extent, 0.90, 1.0e-10
      assert p.reservations.offices == ["HERE", "OVER ACROSS"]
      assert_in_delta p.reservations.retained, 0.88, 1.0e-10
      assert abs(p.reservations.residual) < 1.0e-10
      assert p.reservations.thickness_across == 0
      assert p.course.count == 85 and p.course.shared
      assert_in_delta p.course.platform_margin, 0.06450179112211352, 1.0e-10
      assert p.course.contact == 0
      assert p.course.max_inverse < 1.0e-9
      assert p.course.max_half_error < 1.0e-9
      assert p.course.hands > 0
      assert p.course.corner_minimum < 0
      assert p.course.limiting_pair == ["Mixing · UPSTANDING", "RAIL coupling approach"]
      assert p.pivots.bar_gap > 2 and p.pivots.support_gap > 2
      assert p.pivots.order_gap > 1 and p.pivots.inverse < 1.0e-9
      refute p.pivots.mounted
      assert p.tuple.operation.acquired_delta == 0
      refute p.tuple.operation.push_off_alone_permits_re_step
      tail = List.last(ClaspedSections.course("A").sections)

      reversed =
        AtRestFitment.check_section(%{tail | vertices: Enum.reverse(tail.vertices)}, chart)

      assert reversed.hand < 0 and reversed.half_error > 0.019
    end
  end
end
