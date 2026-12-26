defmodule PublicSituationMachineTurnZero.Architecture.AtRestCenteredCourseTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBilateralPurchasing,
    AtRestCenteredCourse,
    CardRelationings
  }

  test "the filed Voice and Cage sides stay distinct under A/B with an exact signed Return" do
    center = [3.0, 2.4, -1.0]
    scope = %{screen: "current-screen", registration: "current-grant", turn: 0}

    a = AtRestBilateralPurchasing.centered(center, [%{id: "center", point: center}], scope, "A")
    signed = CardRelationings.point(center, "B")
    b = AtRestBilateralPurchasing.centered(signed, [%{id: "center", point: signed}], scope, "B")

    assert [:within_voice, :across_cage] == Enum.map(a.sides, & &1.id)
    assert a.side_separation > 1.0
    assert_in_delta a.side_separation, b.side_separation, 1.0e-9

    for {original, reciprocal} <- Enum.zip(a.sides, b.sides) do
      assert CardRelationings.point(original.from, "B") == reciprocal.from

      assert Enum.map(original.face.corners, &CardRelationings.point(&1, "B")) ==
               reciprocal.face.corners

      assert [arm] = reciprocal.arms
      assert arm.return == signed
      assert arm.out_reading.return == [signed]
      assert arm.out_reading.effect == :none
      assert is_nil(arm.forward.actual)
    end

    for relation <- [a, b] do
      %{original_through_alongs: %{regarding: eye, projectioning: light}} =
        List.last(relation.sides)

      assert eye.forward.status == :behind_origin and not eye.forward.inside
      assert light.forward.status == :behind_origin and not light.forward.inside
      assert_in_delta eye.forward.parameter, -0.131732728352, 1.0e-9
      assert_in_delta light.forward.parameter, -0.634146139491, 1.0e-9
    end
  end

  test "finite cut keeps outside, beyond, parallel and on-face arrival distinct" do
    face = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]

    cases = [
      {[1, 1, -1], [1, 1, 1], :finite_prepared_cut},
      {[3, 1, -1], [3, 1, 1], :outside_face},
      {[1, 1, -2], [1, 1, -1], :outside_segment},
      {[1, 1, -2], [0, 1, -2], :parallel_or_coplanar},
      {[1, 1, -1], [1, 1, 0], :at_target},
      {[1, 1, 0], [1, 1, -1], :at_origin}
    ]

    for {from, toward, expected} <- cases do
      assert %{status: ^expected, actual: nil} =
               AtRestBilateralPurchasing.bounded_cut(face, from, toward)
    end

    assert %{status: :invalid_face, actual: nil} =
             AtRestBilateralPurchasing.bounded_cut(List.duplicate(hd(face), 4), [1, 1, -1], [
               1,
               1,
               1
             ])
  end

  test "a view pivot returns exact prior target and ordered FOUR without material effect" do
    ordered = [[0, 0, 0], [1, 0, 0], [1, 1, 0], [0, 1, 0]]
    from = %{id: "center", point: [0.5, 0.5, 0]}
    toward = %{id: "upper-right", point: [1, 1, 0]}
    frame = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    course = %{scope: %{screen: "same"}, chart: "A", ordered_four: ordered}

    assert is_nil(AtRestCenteredCourse.pivot(course, from, from, frame))
    pivot = AtRestCenteredCourse.pivot(course, from, toward, frame)
    assert pivot.exact_four == ordered
    assert pivot.out_reading.before == [from.point]
    assert pivot.out_reading.after == [toward.point]
    assert pivot.out_reading.return == [from.point]
    assert pivot.out_reading.effect == :none
  end

  test "Hip–Sacral trials hold the original axis and sacrum through counter-pitch and inverse" do
    points = [
      [3.187101451879, 1.18, -3.121679772086],
      [3, 1.10, -3.175],
      [2.842418738325, 1.18, -3.060902909902]
    ]

    scope = %{term: "same-hail", turn: 0}

    for chart <- ~w(A B) do
      signed = Enum.map(points, &CardRelationings.point(&1, chart))
      hip = %{points: signed}
      original = AtRestCenteredCourse.hip_trial(hip, 0, scope, chart)
      negative = AtRestCenteredCourse.hip_trial(hip, -45, scope, chart)
      positive = AtRestCenteredCourse.hip_trial(hip, 45, scope, chart)
      assert original.out_reading.after == signed
      assert negative.out_reading.before == positive.out_reading.before
      assert negative.out_reading.return == signed
      assert negative == AtRestCenteredCourse.hip_trial(hip, -45, scope, chart)

      for {a, b} <- Enum.zip(negative.returned, signed), {x, y} <- Enum.zip(a, b) do
        assert_in_delta x, y, 1.0e-12
      end

      assert_in_delta negative.relative_height, 0.042975731389, 1.0e-10
      assert_in_delta positive.relative_height, -0.042975731389, 1.0e-10
      assert Enum.at(negative.out_reading.after, 1) == negative.sacral
      assert is_nil(negative.physical_turn)
      assert is_nil(AtRestCenteredCourse.hip_trial(hip, -90, scope, chart))
    end
  end
end
