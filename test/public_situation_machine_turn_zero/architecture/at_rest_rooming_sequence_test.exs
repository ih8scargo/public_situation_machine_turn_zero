defmodule PublicSituationMachineTurnZero.Architecture.AtRestRoomingSequenceTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardReciprocal,
    AtRestRoomingSequence,
    AtRestStandingGeometry,
    CardRelationings
  }

  test "all eight routes keep a fixed signed seated reference and their own opening availability" do
    plan = AtRestGroundwardReciprocal.survey([3, 1.63, -3])
    rows = AtRestRoomingSequence.all(plan)
    assert length(rows) == 8
    assert length(Enum.uniq_by(rows, & &1.charts["A"].ordered.parent_degrees)) == 8
    indexed = Map.new(rows, &{&1.toward, &1})
    assert indexed["ROOMING/01"].available.opening.receiver == "rooming:pretend/01/pocketing/01"
    assert length(Enum.filter(rows, &is_nil(&1.available.opening))) == 7
    assert indexed["ROOMING/05"].available.refusal =~ "own directed opening"
    assert indexed["ROOMING/05"].charts["A"].ordered.wrong_order_residual > 3

    transitions = AtRestRoomingSequence.transitions(plan)
    assert map_size(transitions) == 8

    for {_, origins} <- transitions, {from, charts} <- origins, {_, chart} <- charts do
      assert chart.from == from
      assert chart.residual < 1.0e-12
    end

    relative = transitions["ROOMING/05"]["ROOMING/01"]["A"]
    assert_in_delta relative.degrees, 164.8270846545, 1.0e-9
    assert_in_delta relative.wrong_order_residual, 3.4258184014, 1.0e-9

    for row <- rows do
      assert indexed[row.opposite].opposite == row.toward
      assert indexed[row.next].previous == row.toward
      assert row.charts["A"].fixed.seat == [3, 1, -3]
      assert row.charts["A"].fixed.eye == [3, 1.63, -3]
      assert row.charts["A"].fixed.camera == [6, 6, -2]
      assert row.charts["B"].new_occupation == nil
      assert row.charts["B"].physical_yt_offset == nil
      assert row.charts["B"].ordered.inverse_residual < 1.0e-12

      assert_close(
        CardRelationings.native_point(row.charts["B"].proposed_mark, "B"),
        row.charts["A"].proposed_mark
      )
    end
  end

  test "each Hip has two opposed .04 rises independently of civic plan displacement" do
    a = AtRestStandingGeometry.read("A", nil)
    b = AtRestStandingGeometry.read("B", nil)

    for hip <- a.seat_contact.hip_halves do
      assert_close(Enum.map(hip.levels, &Enum.at(&1, 1)), [1.10, 1.14, 1.18])
      assert Enum.all?(hip.ascending, &(abs(Enum.at(&1, 1) - 0.04) < 1.0e-12))
      assert Enum.all?(hip.descending, &(abs(Enum.at(&1, 1) + 0.04) < 1.0e-12))
      assert hip.civic_plan_residual > 0
      assert hip.civic_true_length > hip.civic_vertical
      assert hip.appointed_half_offices == nil
    end

    for hip <- b.seat_contact.hip_halves do
      assert Enum.all?(hip.ascending, &(abs(Enum.at(&1, 2) + 0.04) < 1.0e-12))
    end

    assert a.rooming_floor_trials.owner_local_fit == nil
    assert b.rooming_floor_trials.independently_supported_b == nil
    assert Enum.map(a.rooming_floor_trials.over_across_trial, &Enum.at(&1, 2)) == [5, 5, 1, 1]
    assert Enum.map(a.rooming_marks.offices, & &1.glyph) == ["O", "0", "I", "1", "+"]
    assert a.rooming_marks.prepared_ribbon_receiver.actual_i_pin == nil
    assert a.rooming_marks.installed_e == nil
    assert Enum.map_join(a.rooming_marks.situation.forward, & &1["letter"]) == "SITUATION"
    assert a.rooming_marks.situation.rooming_occurrences == nil
  end

  test "full EIGHT floor and ceiling are separate from the local FOUR and the five NIL joins" do
    {a, b} = {AtRestStandingGeometry.read("A", nil), AtRestStandingGeometry.read("B", nil)}
    floor = a.rooming_floor_trials
    assert floor.fixed_six_overlap_area == 14
    assert floor.opposite_trial_beyond_fixed_six == 0.5
    assert floor.computatorium.dimensions == [8, 8, 8]
    assert floor.computatorium.address_count_trial == 512
    assert Enum.all?(floor.computatorium.halves, &is_nil(&1.owner))
    assert floor.computatorium.floor_normal == [0, 1, 0]
    assert b.rooming_floor_trials.computatorium.ceiling_normal == [0, 0, 1]
    assert floor.computatorium.reciprocal_floor_ceiling_support == nil
    assert a.rooming_joins.denominator == 29
    assert a.rooming_joins.registered_count == 24

    assert Enum.map(a.rooming_joins.rows, & &1.id) ==
             ~w(ALCOVE GLASS POINTING-BAR JOINED-I COB-RAIL)

    assert Enum.all?(a.rooming_joins.rows, &(!&1.registered and is_nil(&1.raw_value)))
    assert_close(a.rooming_joins.eye_lift_control.remaining_glass_gaps, [0.00136, 0.001])

    for index <- 0..9, chart <- ~w(A B) do
      assert PublicSituationMachineTurnZero.Architecture.CardMotor.nav_regard(index, chart).cob_course ==
               nil
    end
  end

  defp assert_close(actual, expected) do
    assert length(actual) == length(expected)
    for {a, b} <- Enum.zip(actual, expected), do: assert_in_delta(a, b, 1.0e-12)
  end
end
