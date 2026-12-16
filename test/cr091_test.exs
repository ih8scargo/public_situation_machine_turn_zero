defmodule CR091Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    CageCensus,
    HeadTailRegistration,
    CardMotor,
    CardRelationings,
    CardThreshold,
    NinthPerch,
    StorybookingCourse,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, norm: 1, add: 2]

  test "source-ordered SEVENTH must replay at its elected phase with the actual coupled remainder" do
    plane = CardThreshold.source()["here"]

    for phase <- CardThreshold.source()["material"] do
      election = %{
        "waist" => 9,
        "cross" => -17,
        "interpolation" => phase["fraction"],
        "surfacing" => %{"partition" => %{"interpolation" => 0.125}}
      }

      {fraction, section, _, _, _, carried} =
        TraversalingPurchase.seventh_transfer(plane["center"], plane["basis"], election)

      turn = %{
        "plane" => plane,
        "regarding" => election,
        "deformation" => %{
          "source" => section["corners"],
          "fraction" => fraction,
          "carried" => carried
        }
      }

      assert {:ok, %{"inverse" => error}} = AtRestStorybooking.replay(turn)
      assert error < 1.0e-9

      for path <- [["deformation", "carried"], ["deformation", "source"]] do
        assert :unavailable == AtRestStorybooking.replay(update_in(turn, path, &Enum.reverse/1))
      end

      assert :unavailable == AtRestStorybooking.replay(put_in(turn, ["regarding", "cross"], 17))

      assert :unavailable ==
               AtRestStorybooking.replay(put_in(turn, ["regarding", "interpolation"], -1))
    end
  end

  test "the actual aperture order and signed return constrain a finite section, independently of center incidence" do
    perch = NinthPerch.read()
    %{from: origin} = perch.optics.eye
    [near, far] = perch.aperture
    [a, b, _, _] = near
    offset = sub(hd(far), a)
    sleeve = Enum.map(near, &sub(&1, offset))
    openings = [near, far, perch.eighth]
    p = StorybookingCourse.visible(origin, sleeve, openings, "A")
    assert p.order == ~w(seventh near far eighth)
    sign = &CardRelationings.point(&1, "B")

    q =
      StorybookingCourse.visible(
        sign.(origin),
        Enum.map(sleeve, sign),
        Enum.map(openings, &Enum.map(&1, sign)),
        "B"
      )

    assert norm(sub(sign.(p.target), q.target)) < 1.0e-9
    assert p.inverse < 1.0e-9 and q.inverse < 1.0e-9
    refute StorybookingCourse.visible(origin, sleeve, [far, near, perch.eighth], "A")

    refute StorybookingCourse.visible(
             origin,
             Enum.map(sleeve, &add(&1, sub(b, a))),
             openings,
             "A"
           )

    refute StorybookingCourse.visible(origin, near, openings, "A")

    for t <- [1.0 - 1.0e-15, 1.0, 1.0 + 1.0e-15] do
      assert StorybookingCourse.position(%{inside: true, parameter: t}) == "endpoint"
    end
  end

  test "opposed Cage faces return on their own interface and leave external boundaries alone" do
    for id <- [[0, 0, 0], [4, 5, 6], [7, 7, 7]] do
      selected = HeadTailRegistration.selected_cell(CageCensus.resolve(id))

      for face <- selected["faces"] do
        if face["neighbor"],
          do: assert(face["returnError"] < 1.0e-9),
          else: assert(is_nil(face["returnError"]))
      end

      refute selected["latticeToCarrier"]
    end
  end

  test "ordinary Strings and wrong frames confer no acquired visitor scope" do
    frame = %{"identity" => "receiver", "two" => %{"source" => "pocket", "address" => [0, 0]}}
    receipt = %{"text" => "A", "from" => "author", "toward" => "receiver", "digest" => "other"}
    cards = CardMotor.initial()
    refute AtRestStorybooking.visit(cards, frame, receipt)
    course = %{"pocket" => "pocket", "address" => [0, 0]}
    with_course = Map.put(receipt, "course", course)
    assert AtRestStorybooking.addressed?(with_course, frame)
    refute AtRestStorybooking.addressed?(with_course, put_in(frame, ["two", "address"], [0, 1]))
    refute AtRestStorybooking.visit(cards, frame, with_course)
    refute AtRestStorybooking.visit(cards, frame, Map.put(with_course, "toward", "other"))
    assert {:error, :resource} = AtRestStorybooking.acquired_draft(cards, %{}, frame)
  end
end
