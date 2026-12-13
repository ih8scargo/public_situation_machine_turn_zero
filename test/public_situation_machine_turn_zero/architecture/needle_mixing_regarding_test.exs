defmodule PublicSituationMachineTurnZero.Architecture.NeedleMixingRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    NeedleMixingRegarding
  }

  test "separate signed native sections and original Bar retain finite fitment refusals" do
    cards = CardMotor.initial()
    a = NeedleMixingRegarding.read(cards, "A")
    b = NeedleMixingRegarding.read(cards, "B")
    assert a == NeedleMixingRegarding.read(cards, "A")
    assert a.standing == :prepared
    assert length(a.stations) == 5

    expected = [
      [2.3, 1.55, -1.4],
      [2.3, 1.2, -1.4],
      [3.18, 1.47, -3.02],
      [3.18, 1.19, -3.02],
      [3.18, 0.92, -3.02]
    ]

    Enum.zip_with(Enum.map(a.stations, & &1.point), expected, &same_point/2)

    for {native, reciprocal} <- Enum.zip(a.stations, b.stations) do
      assert native.id == reciprocal.id
      assert native.source == reciprocal.source
      same_point(CardRelationings.point(native.point, "B"), reciprocal.point)
      same_point(native.point, reciprocal.inverse)
    end

    for {measured, expected} <- [
          {a.chains.needle.span, 0.35},
          {a.chains.sixth.extent, 0.28},
          {a.chains.seventh.extent, 0.27},
          {a.chains.developed_mixing, 0.55},
          {a.valve.enclosure, 0.06},
          {a.valve.lower_closure, 0.04},
          {a.comparisons.rigid_endpoint_lower_bound, 0.04},
          {a.valve.native_needle["parameter"], -0.01}
        ],
        do: assert_in_delta(measured, expected, 1.0e-10)

    assert a.valve.native_needle["finiteContact"] == false
    assert a.valve.native_lower["finiteContact"] == true
    assert a.valve.native_upper_reverse["finiteContact"] == true
    assert a.valve.installed_actuation == nil
    assert a.chains.seventh_reverse.continuation_through_five == nil
    assert a.comparisons.trial_half_turn_x.fitted == false
    assert a.comparisons.trial_half_turn_z.fitted == false
    refute a.comparisons.trial_half_turn_z.mapped == a.comparisons.trial_half_turn_x.mapped
    refute a.comparisons.seated_bar_out_of_range.fitted
    [first_mate, second_mate] = a.comparisons.single_end_mates
    same_point(first_mate.errors, [0, 0.08])
    same_point(second_mate.errors, [-0.08, 0])
    [opposite, forward] = a.comparisons.collar_fold
    assert opposite.sight["parameter"] < 0
    assert forward.sight["parameter"] > 0
    assert forward.sight["forwardInsideSection"] == false

    assert a.comparisons.balanced_scalar_reflection.appointed == false
    same_point(a.comparisons.valve_scalar_reflection.errors, [-0.09, -0.01])
    same_point(b.comparisons.valve_scalar_reflection.errors, [0.09, 0.01])
    assert a.bar.held == [:out, :up]
    assert a.bar.free == :across
    assert a.bar.fold_limit == 45
    assert a.bar.terminal.over_across.degrees == 135
    assert a.bar.terminal.roll.degrees == 180
    assert a.bar.mounted_joint == nil
    assert length(a.seam) == 5
    assert Enum.sum(Enum.map(a.seam, & &1.sample_spans)) == 33
    assert length(a.origin.roomings) == 8
    assert a.origin.appointed_needle_increment == -0.125
    assert a.origin.inaugural_half == 0.5
    assert a.origin.first_xt.mounted == nil
    assert a.origin.second_xt.mounted == nil
    assert a.origin.installed_needle_increment == nil
    assert a.medium.appointments == ["MEDIUM CASE", "MEDIUM SHOE", "STEADY PLUS STEADY"]
    refute a.ready_for_reclasping
  end

  defp same_point(first, second) do
    for {a, b} <- Enum.zip(first, second), do: assert_in_delta(a, b, 1.0e-10)
  end
end
