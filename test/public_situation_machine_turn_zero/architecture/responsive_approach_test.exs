defmodule PublicSituationMachineTurnZero.Architecture.ResponsiveApproachTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach, as: A

  test "the nine native leaves exercise the same signed response and retain jamb and finite edges" do
    for door <- A.source()["doors"] ++ [A.source()["cylinder"]] do
      [a, b, c, d] = door["points"]
      [x, y, z] = Enum.zip_with([a, b, c, d], fn column -> Enum.sum(column) / 4 end)
      [dx, _, dz] = door["bearing"]
      toward = %{tip: [x + 0.2 * dx, y, z + 0.2 * dz], extent: A.source()["pointer"]["extent"]}
      away = %{toward | tip: [x - 0.2 * dx, y, z - 0.2 * dz]}
      positive = A.articulation(door, toward)
      negative = A.articulation(door, away)
      assert positive.angle * negative.angle < 0
      assert abs(positive.angle) <= 45
      assert positive.jamb == [a, d]
      [^a, opened_b, opened_c, ^d, ^a] = positive.points
      assert_in_delta distance(a, opened_b), distance(a, b), 1.0e-10
      assert_in_delta distance(opened_b, opened_c), distance(b, c), 1.0e-10
      assert A.articulation(door, %{toward | tip: [99, y, 99]}).points == [a, b, c, d, a]
    end
  end

  test "sweep changes signed Bearing without disturbing the finite pointer or taking a material turn" do
    initial = A.initial()
    swept = A.command(initial, "roundabout", %{"delta" => 40})
    assert swept.phase == "sweeping"
    assert swept.yaw == 40
    assert_in_delta distance(swept.pointer.cob, swept.pointer.tip), 0.5, 1.0e-10
    assert A.tamping(swept).degrees == 90
    {reading, across} = {A.tamping(swept).reading, A.tamping(swept).transverse}
    assert_in_delta Enum.zip_with(reading, across, &Kernel.*/2) |> Enum.sum(), 0, 1.0e-10
    assert A.command(swept, "step", %{}) == swept
    assert A.command(swept, "return", %{}) == initial
  end

  test "selection and lock are separate before a bounded RE-Seating" do
    initial = A.initial()
    data = %{"id" => "lower-door"}
    assert A.command(initial, "advance", data) == initial
    elected = A.command(initial, "elect", data)
    assert elected.phase == "selectioning"
    assert A.command(elected, "advance", data) == elected
    locked = A.command(elected, "lock", data)
    assert locked.phase == "clasping"
    assert locked.lock.locality == A.source()["cylinder"]["threshold"]
    re_seated = A.command(locked, "advance", data)
    assert re_seated.phase == "re-seated"
    assert Enum.map(A.doors(re_seated), & &1["id"]) == ["lower-door"]
    approached = A.command(re_seated, "point", %{"x" => 310, "y" => 400})
    assert approached.lock == locked.lock
    assert_in_delta distance(approached.pointer.cob, approached.pointer.tip), 0.5, 1.0e-10
  end

  test "direct ROOMING Navigationing reuses the registered CLASP and ordinary Return" do
    state = A.command(A.initial(), "roundabout", %{"delta" => 24})
    state = A.command(state, "draw", %{"delta" => -0.18})
    assert A.command(state, "arrive", %{"id" => "ROOMING/99"}) == state

    room = A.command(state, "arrive", %{"id" => "ROOMING/01"})
    [door | _] = A.source()["doors"]
    assert room.locality == room.selected
    assert room.lock.locality == door["threshold"]
    assert room.lock.bearing == door["bearing"]
    assert room.phase == "re-seated"
    assert A.rooming_section(room).landinging == door["first"]
    assert A.rooming_section(room).table_source == A.source()["table"]["filing"]

    restored = A.command(room, "return", %{})
    assert restored.yaw == state.yaw
    assert restored.distance == state.distance
    refute restored.lock
    refute restored.locality
  end

  defp distance(a, b),
    do: :math.sqrt(Enum.zip_with(a, b, fn x, y -> (x - y) ** 2 end) |> Enum.sum())
end
