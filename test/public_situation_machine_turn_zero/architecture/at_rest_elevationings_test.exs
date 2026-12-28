defmodule PublicSituationMachineTurnZero.Architecture.AtRestElevationingsTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestElevationings, CardRelationings}

  test "all eight bearings meet finite perimeter edges and reproduce /05 in both chart reads" do
    a = AtRestElevationings.read("A", "adjoining", 0)
    b = AtRestElevationings.read("B", "adjoining", 0)
    assert length(a.courses) == 8
    assert a.level == 1.75
    assert_in_delta a.rise, 0.120, 1.0e-12
    assert a.fifth == [3, 1.75, 0]
    assert a.independent_b_eye == nil
    assert a.sections.elected_ceiling == nil
    assert Enum.all?(a.courses, &(&1.a.local_four && &1.b.local_four && &1.b.reciprocal_six))

    five = Enum.find(a.courses, &(&1.door == "ROOMING/05"))
    counterpart = Enum.find(b.courses, &(&1.door == "ROOMING/05"))
    assert five.a.local_four.faces == ["A ONE → A TWO"]
    assert five.b.local_four.faces == ["B THREE → B FOUR"]
    assert_in_delta hd(five.a.local_four.point), 1.571428571428571, 1.0e-12
    assert_in_delta hd(List.last(five.a.pockets)), 1.1237427179212052, 1.0e-12
    assert counterpart.a.local_four.point == CardRelationings.point(five.a.local_four.point, "B")
    assert a.sections.stock_six.levels == [0, 6]
    assert a.sections.stock_eight.levels == [0, 8]
  end

  test "the two reversible arrangements retain their hinges and cannot install the supported ceiling" do
    a = AtRestElevationings.read("A", "adjoining", 30)
    b = AtRestElevationings.read("B", "within", -30)
    assert length(a.hinges.leaves) == 2
    assert length(b.hinges.leaves) == 4
    assert_in_delta hd(a.hinges.seam_gaps), 2 - :math.sqrt(3), 1.0e-12
    assert_in_delta hd(b.hinges.seam_gaps), 4 - 2 * :math.sqrt(3), 1.0e-12
    assert a.hinges.fitted_hinge == nil
    assert b.hinges.same_occurrence_stitch == nil

    for reading <- [a, b], leaf <- reading.hinges.leaves do
      assert leaf.restore_residual < 1.0e-12
      assert Enum.take(leaf.preview, 2) == leaf.hinge
    end

    assert a.relation.horse_gap == 0.75
    assert a.relation.horse_to_j == 3
    assert a.relation.u13.above_plane == 1.25
    assert_in_delta Enum.at(a.relation.helix, 2).height, 1.75, 1.0e-12
    assert a.relation.helix_angle_trial == 630
    assert a.relation.signed_material_to_coil_and_receiving_transform == nil
    assert AtRestElevationings.read("A", "adjoining", 46) == nil
  end
end
