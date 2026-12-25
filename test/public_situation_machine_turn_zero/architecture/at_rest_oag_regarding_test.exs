defmodule PublicSituationMachineTurnZero.Architecture.AtRestOagRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestOagRegarding, CardMotor}

  test "finite Bar keeps order, rejects malformed and zero axes, and clamps only the closest point" do
    bar = [[0, 0, 0], [2, 0, 0]]

    assert %{parameter: 0.25, within_extent: true, residual: 1.0} =
             AtRestOagRegarding.finite_bar_endpoint([0.5, 1, 0], bar)

    assert %{parameter: 0.75, within_extent: true, residual: 1.0} =
             AtRestOagRegarding.finite_bar_endpoint([0.5, 1, 0], Enum.reverse(bar))

    assert %{parameter: 1.5, within_extent: false, closest: [2.0, 0.0, 0.0], residual: 1.0} =
             AtRestOagRegarding.finite_bar_endpoint([3, 0, 0], bar)

    refute AtRestOagRegarding.finite_bar_endpoint([0, 0, 0], [[2, 0, 0], [2, 0, 0]])
    refute AtRestOagRegarding.finite_bar_endpoint([:unavailable, 0, 0], bar)
  end

  test "a screen-coincident pair at different depths remains two distinct signed points" do
    context = %{role: "receiving", phase: "prepared", turn: 0}

    strings = %{
      chart: "A",
      road: "local",
      interim_head: %{point: [3, 2, -1]},
      interim_interim_tail: %{point: [3, 2, -2]}
    }

    reading = AtRestOagRegarding.zero_i(CardMotor.initial(), strings, context)
    assert Enum.map(reading.offices, & &1.glyph) == ["0", "I"]
    assert reading.charts["A"].endpoints == [[3, 2, -1], [3, 2, -2]]
    assert reading.charts["A"].reciprocal == Enum.reverse(reading.charts["A"].endpoints)
    refute reading.charts["B"].endpoints |> Enum.uniq() |> length() == 1
    assert reading.lexical.normalized_difference == 0.02
    assert reading.aperture_separation > 0
    assert is_nil(reading.toes.ordered)
    assert is_nil(reading.particular_refusal)
    assert is_nil(reading.receiver)
    assert is_nil(reading.lock_receipt)
  end
end
