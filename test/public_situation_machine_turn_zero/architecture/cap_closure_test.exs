defmodule PublicSituationMachineTurnZero.Architecture.CapClosureTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CapClosure, CardRelationings, CardThreshold}

  @tolerance 1.0e-9

  test "FIVE and SIX recover the same depth by different reversible courses" do
    for {door, distances, xs, sign} <- [
          {"ROOMING/05", 0.012289036,
           [2.757142857, 2.742857143, 2.728571429, 2.721428571, 2.714285714], -1},
          {"ROOMING/06", 0.010879676,
           [3.145714286, 3.154285714, 3.162857143, 3.167142857, 3.171428571], 1}
        ] do
      %{cap_closure: closure, pockets: pockets} = CardThreshold.gallery_rotation(door)
      assert closure.phase == :pretend && closure.receiving == :held
      assert closure.depth_origin == [3, 0, -3]
      assert closure.fore_edge.points == [[2.94, 0, -2.94], [3.06, 0, -2.94]]
      assert Enum.map(closure.sections, & &1.depth) == [0.34, 0.36, 0.38, 0.39, 0.40]

      for {%{depth: depth, row: row}, x} <- Enum.zip(closure.sections, xs) do
        assert_point(row.a, [x, 1.63, -3 - depth])
        assert_point(row.ground, [x, 0, -3 - depth])
        assert_point(row.raised, [x, depth + 0.06, -2.94])
        assert_point(row.ninth.point, [x, depth + 0.06, -1])
        assert_in_delta row.ninth.distance, 1.94, @tolerance
        assert row.signed_overhang * sign > 0
        assert row.error < @tolerance
        assert_point(row.charts["A"].inverse, row.a)

        for chart <- ["A", "B"] do
          assert_point(CardRelationings.native_point(row.charts[chart].inverse, chart), row.a)
        end
      end

      for pocket <- pockets do
        assert_point(pocket.eye_cap.entry.point, hd(closure.sections).row.a)
        assert_point(pocket.eye_cap.exit.point, List.last(closure.sections).row.a)
      end

      %{bearing: bearing, fixed_x: fixed} = closure.comparisons
      assert_in_delta bearing.distance, distances, @tolerance
      assert_in_delta fixed.distance, 0.01, @tolerance
      assert_point(fixed.offset, [0, 0, 0.01])
      assert bearing.toward.a != fixed.toward.a

      for course <- [fixed, bearing] do
        assert_point(Enum.zip_with(course.toward.a, course.reverse, &+/2), course.from.a)
      end
    end
  end

  test "face, CAP and opaque Monitor are separate trials" do
    trials =
      for ordinal <- [5, 6],
          pocket <- CardThreshold.gallery_rotation("ROOMING/0#{ordinal}").cap_closure.pockets do
        assert %{edge: true, finite: false, cap: :crossing} = pocket.horizontal_10
        assert %{edge: false, finite: false, cap: nil} = pocket.horizontal_13
        assert %{finite: true, cap: :crossing, uv: center} = pocket.center_reaim
        assert_point(center, [0.5, 0.5])
        assert %{finite: true, cap: nil, uv: upper} = pocket.upper_reaim
        assert_point(upper, [0.5, 0.99875])
        assert pocket.upper_reaim.rear_clearance > 0
        pocket.upper_reaim.rear_clearance
      end

    assert_in_delta hd(trials), 0.000086844, @tolerance
    assert Enum.min(trials) == hd(trials)
  end

  test "SIX near reaches the parent Square edge below the readable Flat" do
    ninth = CapClosure.ninth_reference()
    [near | _] = ninth.reference.sections
    assert_point(ninth.landing.sacral, [3, 1.10, -3.175])
    assert_point(ninth.landing.center, [3, 1.10, -1])
    assert_in_delta ninth.landing.radius, 2, @tolerance
    assert_point(near.row.ninth.point, [3.145714286, 0.40, -1])
    assert_in_delta List.last(near.row.ninth.parent_uv), 0, @tolerance
    assert List.last(near.row.ninth.readable_uv) < 0
    assert ninth.purchase_binding == :held
  end

  defp assert_point(actual, expected) do
    assert length(actual) == length(expected)

    for {value, sample} <- Enum.zip(actual, expected) do
      assert_in_delta value, sample, @tolerance
    end
  end
end
