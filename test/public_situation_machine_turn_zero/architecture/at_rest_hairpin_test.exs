defmodule PublicSituationMachineTurnZero.Architecture.AtRestHairpinTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlass,
    AtRestHairpin,
    CardMotor,
    CardRelationings
  }

  @face [[-1, -1, 0], [1, -1, 0], [1, 1, 0], [-1, 1, 0]]

  test "ordered finite cuts are reciprocal in both signed charts" do
    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      face = Enum.map(@face, sign)
      road = Enum.map([[0, 0, -3], [0, 0, 1]], sign)

      assert [cut] = AtRestHairpin.finite_reciprocal(road, face)
      assert_in_delta cut.forward.parameter, 0.75, 1.0e-9
      assert_in_delta cut.reverse.parameter, 0.25, 1.0e-9
      assert cut.forward.signed * cut.reverse.signed < 0
      assert cut.parameter_residual < 1.0e-9
      assert cut.point_residual < 1.0e-9
    end
  end

  test "the exact ROAD terminal qualifies separately in both signed charts" do
    for chart <- ~w(A B) do
      sign = &CardRelationings.point(&1, chart)
      face = Enum.map(@face, sign)
      road = Enum.map([[0, 0, -3], [0, 0, -2], [0, 0, 0]], sign)
      terminal = List.last(road)

      assert AtRestHairpin.finite_reciprocal(road, face) == []

      assert %{segment: 1, terminal: ^terminal, forward: forward, reverse: reverse} =
               AtRestHairpin.terminal_meeting(road, face, terminal)

      assert_in_delta forward.parameter, 1, 1.0e-9
      assert_in_delta reverse.parameter, 0, 1.0e-9
      assert forward.signed * reverse.signed < 0

      assert AtRestHairpin.terminal_meeting(road, face, hd(road)) == nil
      assert AtRestHairpin.terminal_meeting(Enum.reverse(road), face, terminal) == nil
    end
  end

  test "a prior hit, edge, exterior, extension and parallel are not terminal meetings" do
    for road <- [
          [[0, 0, -1], [0, 0, 0], [0, 0, 1]],
          [[1, 0, -1], [1, 0, 0]],
          [[2, 0, -1], [2, 0, 0]],
          [[0, 0, 2], [0, 0, 1]],
          [[0, 0, 1], [1, 0, 1]]
        ] do
      assert AtRestHairpin.terminal_meeting(road, @face, List.last(road)) == nil
    end
  end

  test "extension, edge, outside, endpoint and parallel comparisons produce no finite cut" do
    for segment <- [
          [[0, 0, 2], [0, 0, 1]],
          [[1, 0, -1], [1, 0, 1]],
          [[2, 0, -1], [2, 0, 1]],
          [[0, 0, 0], [0, 0, 1]],
          [[0, 0, 1], [1, 0, 1]]
        ] do
      assert AtRestHairpin.finite_reciprocal(segment, @face) == []
    end
  end

  test "filed historical arcs preserve the same side of the originating Glass" do
    a = AtRestGlass.paired_arcs(CardMotor.initial(), "A").sided_comparison
    b = AtRestGlass.paired_arcs(CardMotor.initial(), "B").sided_comparison
    assert Enum.any?(a.paired_depths, &(&1.relation == :same_side))
    assert a.appointed_relation == :same_side_of_this_glass
    assert a.filed_pair_same_side and b.filed_pair_same_side

    for {here, there} <- Enum.zip(a.paired_depths, b.paired_depths) do
      assert here.relation == there.relation
      assert_in_delta here.reference_depth, there.reference_depth, 1.0e-9
      assert_in_delta here.particular_depth, there.particular_depth, 1.0e-9
      assert there.inverse_residual < 1.0e-9
    end

    assert a.table.finished_reference != a.table.centered_plan_reference
    assert a.table.bound_common_center == nil
    assert a.actual_ft_cob_arc == nil
  end
end
