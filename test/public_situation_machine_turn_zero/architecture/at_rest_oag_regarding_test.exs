defmodule PublicSituationMachineTurnZero.Architecture.AtRestOagRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOagRegarding,
    AtRestReceivingCourse,
    CardMotor,
    CardRelationings
  }

  test "finite Bar keeps order, rejects malformed and zero axes, and clamps only the closest point" do
    bar = [[0, 0, 0], [2, 0, 0]]

    assert %{parameter: 0.25, within_extent: true, residual: 1.0} =
             AtRestOagRegarding.finite_bar_endpoint([0.5, 1, 0], bar)

    assert %{parameter: 0.75, within_extent: true, residual: 1.0} =
             AtRestOagRegarding.finite_bar_endpoint([0.5, 1, 0], Enum.reverse(bar))

    assert %{parameter: 1.5, within_extent: false, closest: [2, 0, 0], residual: 1.0} =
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

    assert Enum.map(reading.offices, &{&1.id, &1.glyph, &1.codepoint}) == [
             {"string-head", "O", "U+004F"},
             {"zero-for-head", "0", "U+0030"},
             {"string-tail", "I", "U+0049"},
             {"one-for-tail", "1", "U+0031"},
             {"projectioning-crossing", "+", "U+002B"}
           ]

    assert reading.charts["A"].registered_plus.illumination == :dark
    assert reading.charts["B"].registered_plus.receipt == nil
    assert reading.charts["A"].endpoints == [[3, 2, -1], [3, 2, -2]]
    assert reading.charts["A"].reciprocal == Enum.reverse(reading.charts["A"].endpoints)
    refute reading.charts["B"].endpoints |> Enum.uniq() |> length() == 1
    assert reading.lexical.normalized_difference == 0.02
    assert reading.aperture_separation > 0
    [a, b] = Enum.map(~w(A B), &reading.charts[&1].filed_toes)

    assert Enum.map(a.ordered, &{&1.letter, &1.office}) == [
             {"inscription-letter-11", "Leading"},
             {"inscription-letter-11", "Trailing"},
             {"inscription-letter-16", "Leading"},
             {"inscription-letter-16", "Trailing"}
           ]

    assert a.u.letter == "inscription-letter-13"
    assert a.inverse_residual < 1.0e-9 and b.inverse_residual < 1.0e-9

    for key <- ~w(t1_u13 l2_u13 l2_t1)a do
      assert_in_delta a.residuals[key].distance, b.residuals[key].distance, 1.0e-9
    end

    assert is_nil(reading.toes.ordered)
    assert is_nil(reading.particular_refusal)
    assert is_nil(reading.receiver)
    assert is_nil(reading.lock_receipt)
  end

  test "registered finite Near and Far admit only ordered segments that reach their interior" do
    alias PublicSituationMachineTurnZero.Architecture.NinthPerch

    import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
      only: [add: 2, scale: 2, sub: 2]

    [near, far] = NinthPerch.read().aperture
    center = fn [a, b, c, d] -> scale(add(add(a, b), add(c, d)), 0.25) end
    near_center = center.(near)
    far_center = center.(far)
    delta = sub(far_center, near_center)
    segment = [sub(near_center, delta), add(far_center, delta)]

    for opening <- [near, far] do
      forward = AtRestOagRegarding.segment_opening(opening, segment)
      reverse = AtRestOagRegarding.segment_opening(opening, Enum.reverse(segment))
      assert forward.phase == "finite geometric hit · PRETEND"
      assert reverse.phase == forward.phase
      assert_in_delta forward.incidence.parameter + reverse.incidence.parameter, 1, 1.0e-9

      exterior = sub(hd(opening), center.(opening)) |> scale(3)

      assert %{phase: "outside finite opening"} =
               AtRestOagRegarding.segment_opening(opening, Enum.map(segment, &add(&1, exterior)))
    end

    assert %{phase: "outside ordered segment"} =
             AtRestOagRegarding.segment_opening(far, [hd(segment), near_center])

    assert %{phase: "coincident endpoints", incidence: nil} =
             AtRestOagRegarding.segment_opening(near, [near_center, near_center])
  end

  test "prepared FOUR stays source-bound and chart-signed without appointing a Crossing receiver" do
    corners = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]

    strings = %{
      chart: "A",
      term: "local-term",
      road: "local-road",
      interim_head: %{point: [1, 1, -1]},
      interim_interim_tail: %{point: [1, 1, 1]}
    }

    stage = %{
      chart: "A",
      turn: 0,
      registration: "accepted",
      direction: %{from: "other", toward: "local"},
      receiving_here: %{center: [0, 0, -1]},
      center: %{corners: corners, screen: "retained"}
    }

    opening = %{
      chart: "A",
      turn: 0,
      frame: "local",
      file: %{"id" => "local-file"},
      wall_facing: %{
        source: "local-source",
        authored_revision: "local-term",
        seat: %{},
        bearing: 30
      },
      receiver: %{corners: corners, origin: [1, 1, 0]},
      receiving_course: %{
        reference: "local-course",
        binding: %{reference: "local-wall"},
        interim_strings: strings,
        file_framing: %{phase: "prepared"}
      }
    }

    cards = CardMotor.initial()
    four = AtRestReceivingCourse.staged_four(stage, opening, strings)
    reading = AtRestReceivingCourse.zero_i(cards, four, stage)
    assert %{frame: "local", file: "local-file", screen: "retained"} = reading.purchasing_surface
    a = reading.charts["A"].purchasing_surface
    b = reading.charts["B"].purchasing_surface
    assert a.corners == corners
    assert b.corners == Enum.map(corners, &CardRelationings.point(&1, "B"))
    assert a.from_edge == [[0, 0, 0], [2, 0, 0]]
    assert a.toward_edge == [[0, 2, 0], [2, 2, 0]]
    assert a.transverse_course == [[1, 0, 0], [1, 1, 0], [1, 2, 0]]
    assert b.transverse_course == Enum.map(a.transverse_course, &CardRelationings.point(&1, "B"))
    assert a.bearing == 30 and b.bearing == -30
    assert a.segment_comparison.phase == "finite geometric hit · PRETEND"
    assert b.segment_comparison.phase == a.segment_comparison.phase

    assert is_nil(reading.receiver) and is_nil(reading.lock_receipt) and
             is_nil(reading.particular_refusal)

    assert %{purchasing_surface: nil} =
             AtRestReceivingCourse.staged_four(stage, %{opening | frame: "other"}, strings)

    assert %{purchasing_surface: nil} =
             AtRestReceivingCourse.staged_four(
               stage,
               put_in(opening.wall_facing.authored_revision, "stale"),
               strings
             )

    for changed <- [Enum.reverse(corners), Enum.map(corners, fn [x, y, _] -> [x, y, 1] end)] do
      assert %{ordered_center_matches: false, purchasing_surface: nil} =
               AtRestReceivingCourse.staged_four(
                 stage,
                 put_in(opening.receiver.corners, changed),
                 strings
               )
    end

    assert is_nil(
             AtRestReceivingCourse.staged_four(
               stage,
               put_in(opening.receiver.corners, List.duplicate([0, 0, 0], 4)),
               strings
             )
           )

    assert is_nil(AtRestReceivingCourse.staged_four(stage, opening, %{strings | road: "wrong"}))
  end
end
