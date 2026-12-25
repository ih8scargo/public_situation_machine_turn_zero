defmodule PublicSituationMachineTurnZero.Architecture.AtRestReadinessTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestReadiness, CardMotor}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  test "all 20 Card faces retain a common projection with different native depths" do
    for ordinal <- 0..9, chart <- ~w(A B) do
      cards = %{CardMotor.initial() | "ordinal" => ordinal}
      line = AtRestReadiness.projection_line(cards, chart)
      [first, second] = line.native_points

      assert line.source == CardMotor.face(ordinal, chart)["id"]
      assert norm(sub(first, second)) > 1
      assert line.projection_residual < 1.0e-9
      assert line.inverse_residual < 1.0e-9
      assert line.return_up == -line.up
      assert line.return_out == -line.out
      assert is_nil(line.mounted)

      other = if chart == "A", do: "B", else: "A"
      [x, y] = CardMotor.project([first, second], other, CardMotor.view(cards, other))
      assert norm(sub(x, y)) > 1.0e-9
    end
  end

  test "native 24–28 has five points, four intervals and zero native rise" do
    for chart <- ~w(A B) do
      framing = AtRestReadiness.framing(chart)
      assert Enum.map(framing.points, & &1.address) == [24, 25, 26, 27, 28]
      assert framing.return_order == [28, 27, 26, 25, 24]
      assert length(framing.segments) == 4
      assert framing.up_rise == 0
      assert framing.inverse_residual < 1.0e-9
      assert_in_delta framing.chord, 0.994976924149, 1.0e-9
      assert_in_delta framing.chord_sum, 1.019378259427, 1.0e-9
      assert framing.allocation == %{interpolationing: 3, projectioning: 1, binding: nil}
    end
  end

  test "disclosed current, retained and prepared are distinct at TURN 0, 1 and 2" do
    standings = fn current, prepared, retained ->
      AtRestReadiness.turn_states(current, prepared, retained) |> Enum.map(& &1.standing)
    end

    assert standings.(0, 1, []) == ~w(current prepared unavailable)
    assert standings.(1, 2, [0]) == ~w(retained current prepared)
    assert standings.(2, nil, [1]) == ~w(unavailable retained current)
    assert standings.(0, 2, [2]) == ~w(current unavailable unavailable)
  end
end
