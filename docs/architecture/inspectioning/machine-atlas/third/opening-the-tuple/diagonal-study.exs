ExUnit.start()

defmodule CrossedDiagonalsStudy do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, MaterialRibbon}

  test "the registered crossed pair keeps its center through a square resize" do
    references = Map.new(GeometryExploration.references(), &{&1.id, &1})
    a = references["diagonal-A"]
    b = references["diagonal-B"]
    measure = GeometryExploration.current_turn_measure()
    center = measure.center

    assert a.frame == b.frame and b.frame == measure.frame
    assert a.points == [[0, 0, 0], [6, 6, 0]]
    assert b.points == [[0, 6, 0], [6, 0, 0]]
    assert b.points == measure.points
    assert center == [3.0, 3.0, 0.0]
    refute Enum.reverse(a.points) == b.points

    for width <- [4, 6, 8] do
      [a_from, a_to] = resize(a.points, center, width)
      [b_from, b_to] = resize(b.points, center, width)
      assert midpoint(a_from, a_to) == center
      assert midpoint(b_from, b_to) == center
      assert MaterialRibbon.sub(a_to, a_from) == [width, width, 0]
      assert MaterialRibbon.sub(b_to, b_from) == [width, -width, 0]
      refute [a_to, a_from] == [b_from, b_to]

      for {from, to} <- [{a_from, a_to}, {b_from, b_to}] do
        assert_in_delta MaterialRibbon.distance(from, to), width * :math.sqrt(2), 1.0e-12
      end

      IO.puts(
        "side #{width} · common center #{inspect(center)} · A #{inspect([a_from, a_to])} · B #{inspect([b_from, b_to])}"
      )
    end

    assert GeometryExploration.references() |> Map.new(&{&1.id, &1}) == references
  end

  defp resize(points, center, width) do
    Enum.map(points, fn point ->
      offset = point |> MaterialRibbon.sub(center) |> MaterialRibbon.scale(width / 6)
      MaterialRibbon.add(center, offset)
    end)
  end

  defp midpoint(a, b), do: a |> MaterialRibbon.add(b) |> MaterialRibbon.scale(0.5)
end
