ExUnit.start()

defmodule CR267Reciprocal do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{AtRestFivePocketing, CardRelationings}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [
    add: 2, sub: 2, scale: 2, dot: 2, cross: 2, norm: 1
  ]

  @tol 1.0e-9

  defp turn(vector, axis), do: sub(scale(axis, 2 * dot(axis, vector)), vector)

  test "B-first normalized FIVE reverses directed face and round trips ordered corners" do
    b = AtRestFivePocketing.read("B")
    a = AtRestFivePocketing.read("A")
    assert b.region.unit == "dimensionless PRETEND"
    assert b.region.physical_transform == nil
    in_b = Enum.find(b.squares, &(&1.id == "F-IN"))
    out_b = Enum.find(b.squares, &(&1.id == "G-OUT"))
    in_a = Enum.find(a.squares, &(&1.id == "F-IN"))
    [axis, across, direction] = in_b.basis
    assert_in_delta dot(cross(axis, across), direction), 1, @tol
    assert norm(sub(turn(direction, axis), scale(out_b.direction, -1))) < @tol

    mapping = fn corner -> add(out_b.center, turn(sub(corner, in_b.center), axis)) end
    inverse = fn corner -> add(in_b.center, turn(sub(corner, out_b.center), axis)) end
    mapped = Enum.map(in_b.corners, mapping)
    assert Enum.zip_with(mapped, Enum.reverse(out_b.corners), &norm(sub(&1, &2)))
           |> Enum.all?(&(&1 < @tol))
    assert Enum.zip_with(mapped, in_b.corners, &norm(sub(inverse.(&1), &2)))
           |> Enum.all?(&(&1 < @tol))
    refute norm(sub(hd(mapped), hd(out_b.corners))) < @tol

    origin = CardRelationings.point([0, 0, 0], "B")
    chart_vector = &sub(CardRelationings.point(&1, "B"), origin)

    assert Enum.zip_with(in_a.corners, in_b.corners, &norm(sub(chart_vector.(&1), &2)))
           |> Enum.all?(&(&1 < @tol))

    assert in_b.direction == chart_vector.(in_a.direction)
  end

  test "changing one normalized HALF preserves point and the opposite HALF" do
    for chart <- ["B", "A"] do
      initial = AtRestFivePocketing.comparison(chart, "fieldward_pair", 0.25, 0.375)
      here = AtRestFivePocketing.comparison(chart, "fieldward_pair", 0.5, 0.375)
      across = AtRestFivePocketing.comparison(chart, "fieldward_pair", 0.25, 0.5)
      assert initial.point == here.point and initial.point == across.point
      assert initial.across == here.across and initial.here == across.here
      refute initial.here == here.here
      refute initial.across == across.across
      assert AtRestFivePocketing.comparison(chart, "fieldward_pair", 0.51, 0.375) == nil
    end
  end

  test "Workshop helix parameter reverses and its developed length exceeds the chord" do
    # SnailBody.winding/1, one modeled revolution. This is Workshop precedent.
    radius = 0.13
    lead = 0.012
    revolution = 2 * :math.pi()
    pitch = lead / revolution
    speed = :math.sqrt(radius * radius + pitch * pitch)
    arc = revolution * speed
    point = fn t ->
      [-1.15 + radius * :math.cos(t), -0.6 + radius * :math.sin(t), 0.48 + pitch * t]
    end
    assert_in_delta norm(sub(point.(revolution), point.(0))), lead, @tol
    assert arc > lead
    assert_in_delta arc / speed, revolution, @tol
    assert norm(sub(point.(revolution - arc / speed), point.(0))) < @tol
  end
end
