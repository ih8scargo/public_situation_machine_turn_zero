defmodule CR094Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardThreshold,
    CardRelationings,
    ConditionalCorrespondencing,
    DirectedSleeve,
    NinthPerch,
    ReciprocalWedging,
    ResponsiveApproach,
    StorybookingCourse,
    VisitingTupleShip
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, add: 2]

  test "overlap is finite, coplanar and orientation independent" do
    box = [[0, 0, 0], [2, 0, 0], [2, 2, 0], [0, 2, 0]]
    shift = fn d -> Enum.map(box, &add(&1, d)) end
    assert %{area: 2.0} = StorybookingCourse.overlap(Enum.reverse(box), shift.([1, 0, 0]))

    for d <- [[2, 0, 0], [2, 2, 0], [0, 0, 1]] do
      refute StorybookingCourse.overlap(box, shift.(d))
    end

    refute StorybookingCourse.overlap(box, [])
    refute StorybookingCourse.overlap([hd(box), hd(box), hd(box)], box)
  end

  test "A and B keep their own transverse order and signed cuts across distinct seated pivots" do
    id = hd(ResponsiveApproach.source()["doors"])["id"]
    pose = ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => id})
    plane = CardThreshold.source()["here"]

    plane =
      PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.square(
        plane["center"],
        plane["basis"],
        6
      )

    read = fn face, degrees ->
      state = ResponsiveApproach.command(pose, "pivot-human", %{"delta" => degrees})
      cards = Map.put(CardMotor.initial(), "native", %{"A" => state})
      VisitingTupleShip.regard(cards, face, plane, plane["corners"]).wedging
    end

    a = read.("A", 0)
    b = read.("B", 0)
    other = read.("B", 31)
    assert a.openings == b.openings

    for w <- [a, b, other] do
      assert w.inverse < 1.0e-9
      for [[left, _, _], [right, _, _], _, _] <- w.openings, do: assert(left < right)
      refute w.offices["eye"].origin == w.offices["light"].origin
    end

    refute other.offices["eye"].origin == b.offices["eye"].origin
    refute other.offices["eye"].wedge == b.offices["eye"].wedge
  end

  test "a face may receive beyond SEVENTH even when its center misses, in both charts" do
    for face <- ["A", "B"] do
      sign = &CardRelationings.point(&1, face)
      section = Enum.map([[0.5, -1, 1], [2, -1, 1], [2, 1, 1], [0.5, 1, 1]], sign)
      target = Enum.map([[-2, -2, 2], [2, -2, 2], [2, 2, 2], [-2, 2, 2]], sign)
      origin = sign.([0, 0, 0])
      assert DirectedSleeve.trace(origin, sign.([0, 0, 2]), section, face).position == "outside"
      assert DirectedSleeve.trace(origin, sign.([1, 0, 0]), section, face).position == "parallel"
      result = StorybookingCourse.through_section(origin, section, target)
      assert_in_delta result.area, 4, 1.0e-8
      assert result.inverse < 1.0e-9
      refute StorybookingCourse.through_section(origin, target, section)
    end
  end

  test "reverse cuts recompute actual incidence and preserve a visible alternate order" do
    p = NinthPerch.read()
    [near, far] = p.aperture
    delta = sub(hd(far), hd(near))

    for {base, offset, ordered} <- [{near, sub([0, 0, 0], delta), true}, {far, delta, false}] do
      sleeve = Enum.map(base, &add(&1, offset))
      sections = [near, far, p.eighth]
      eye = p.optics.eye.from
      sight = StorybookingCourse.visible(eye, sleeve, sections, "A")
      assert sight
      result = ReciprocalWedging.reciprocal(eye, sight, [sleeve | sections])
      assert result.ordered == ordered
      assert result.reverse == Enum.reverse(sight.order)
      assert result.inverse < 1.0e-9
      refute ReciprocalWedging.reciprocal(eye, sight, [sleeve, far, near, p.eighth])
    end
  end

  test "Buttoning does not request, a bare request does not Button and a visitor cannot request" do
    cards = CardMotor.initial()
    story = %{phase: "prepared", chart: "A", turn: 0}
    lock = %{token: "current", pending_buttoning: nil}
    read = ConditionalCorrespondencing.own(story, lock, "current", cards)
    assert read.disposition =~ "Gallery floor"
    refute read.twist
    ticket = %{"pending" => "pending", "frame" => "frame", "election" => "id", "pin" => "pin"}
    buttoned = %{lock | pending_buttoning: ticket}
    refute ConditionalCorrespondencing.own(story, buttoned, nil, cards).twist

    assert %{degrees: 180, applied: false} =
             ConditionalCorrespondencing.own(story, buttoned, "current", cards).twist

    refute ConditionalCorrespondencing.own(story, buttoned, "stale", cards)

    refute ConditionalCorrespondencing.own(
             %{story | phase: "visiting"},
             buttoned,
             "current",
             cards
           )
  end

  test "neither a lone direction nor a substituted pose or receiving frame supplies assent" do
    cards = CardMotor.initial()
    from = %{"identity" => "A"}
    toward = %{"identity" => "B"}
    draft = %{"course" => %{}, "id" => "one"}
    pair = &ConditionalCorrespondencing.pair(draft, &1, from, &2, true)
    a = pair.(cards, toward)
    refute a == pair.(cards, %{"identity" => "C"})
    refute a == pair.(Map.put(cards, "native", %{"A" => %{"human_pivot" => 31}}), toward)
    refute ConditionalCorrespondencing.pair(%{"id" => "one"}, cards, from, toward, true)
    assert draft == ConditionalCorrespondencing.pair(draft, cards, from, toward, false)
    b = ConditionalCorrespondencing.pair(draft, cards, toward, from, true)
    ab = %{"pathwayReceipts" => %{a["id"] => a}}
    ba = %{"pathwayReceipts" => %{b["id"] => b}}

    for {saved, received} <- [
          {%{}, %{}},
          {ba, %{}},
          {%{}, ab},
          {ba, put_in(ab, ["pathwayReceipts", a["id"], "paired"], false)}
        ] do
      assert {:error, :unauthorized_pathway} =
               ConditionalCorrespondencing.mutual(
                 {from, cards, saved, a},
                 {toward, cards, received, b}
               )
    end
  end

  test "both signed charts distinguish endpoint, coincidence, boundary and finite transit" do
    for face <- ["A", "B"] do
      sign = &CardRelationings.point(&1, face)
      section = Enum.map([[-1, -1, 0], [1, -1, 0], [1, 1, 0], [-1, 1, 0]], sign)

      for {start, stop, expected} <- [
            {-1, 1, "through"},
            {-1, 0, "endpoint"},
            {0, 0, "coincident"},
            {1, 2, "beyond"}
          ] do
        result = DirectedSleeve.trace(sign.([0, 0, start]), sign.([0, 0, stop]), section, face)
        assert result.position == expected
        if start != stop, do: assert(result.inverse < 1.0e-9)
      end

      assert DirectedSleeve.trace(sign.([1, 0, -1]), sign.([1, 0, 1]), section, face).position ==
               "boundary"
    end
  end
end
