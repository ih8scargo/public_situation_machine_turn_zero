defmodule PublicSituationMachineTurnZero.Architecture.AtRestDeflectioningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestDeflectioning, CardRelationings}

  test "fixed views carry the same gap marks, fail whole width and invert each ray" do
    read = AtRestDeflectioning.read()
    here = read.views["here"].charts["A"]
    table = read.views["table"].charts["A"]

    assert here.origin != table.origin
    assert Enum.map(here.ordered, & &1.edge) == Enum.map(table.ordered, & &1.edge)

    for view <- Map.values(read.views) do
      a = view.charts["A"]
      b = view.charts["B"]
      refute a.full_width_trial
      assert a.admitted == nil
      assert a.forward_order == Enum.reverse(a.reciprocal_order)
      assert a.residuals == b.residuals

      for {row, other} <- Enum.zip(a.ordered, b.ordered) do
        assert other.edge == CardRelationings.point(row.edge, "B")

        for {point, returned} <- [{row.edge, row.inverse_gap}, {a.origin, row.inverse_origin}] do
          Enum.zip_with(point, returned, &assert_in_delta(&1, &2, 1.0e-12))
        end
      end
    end
  end

  test "registered neutral heights and PRETEND YT lift remain distinct from the two SIX constructions" do
    read = AtRestDeflectioning.read()
    [xt, yt, sacral] = read.heights.charts["A"]

    assert xt.filed_height == yt.filed_height
    assert_in_delta yt.pretend_height - xt.pretend_height, 0.05, 1.0e-12
    assert sacral.filed_height == sacral.pretend_height
    assert_in_delta read.controls.six_straight.developed, 6, 1.0e-12
    assert_in_delta read.controls.six_leg.developed, 6 * :math.sqrt(2), 1.0e-12
    assert read.installed_gap == nil
    assert read.actual_directed_head == nil
  end
end
