defmodule PublicSituationMachineTurnZero.Architecture.AtRestFramingReadTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFramingRead,
    CardMotor,
    ProjectioningManifold
  }

  test "entrance, authored Storybook and the appointed conditional FOLD retain distinct offices" do
    reading = AtRestFramingRead.read(CardMotor.initial(), "fixture", %{}, [6.20, 3, -2])
    assert reading.turn == 0
    assert reading.current.phase == "entering"
    assert reading.current.receipt == nil
    assert reading.approaching.phase == "unavailable"
    assert reading.story.transition["angle"] == -90
    assert reading.story.transition["axis"] == [0, 1, 0]
    assert reading.story.charts["B"].axis == [0, 0, -1]
    assert reading.story.from["A"].corners |> length() == 4
    assert reading.datums["B"].inverse < 1.0e-12
    assert_in_delta hd(reading.datums["B"].sample_offset), 0.20, 1.0e-12
    assert reading.fold.developed == 0.20
    assert reading.fold.chord == nil
    assert_in_delta reading.fold.comparison_chords.perpendicular, 0.141421356237, 1.0e-12
    assert Enum.all?(reading.fold.legs, &is_nil(&1.direction))
  end

  test "only a matching next preparation is pictured and election does not acquire it" do
    cards = CardMotor.initial()

    preparation = %{
      preceding: 0,
      plane: ProjectioningManifold.reliable()["here"],
      documented_source: "prepared fixture",
      draft_revision: "term",
      pocket: "zero",
      address: "eligible"
    }

    for {token, phase} <- [
          {nil, "prepared"},
          {"fixture-election", "elected · material succession held"}
        ] do
      r =
        AtRestFramingRead.read(cards, "fixture", %{prepared: preparation, token: token}, [
          6.2,
          3,
          -2
        ])

      assert r.turn == 0
      assert r.approaching.phase == phase
      assert r.approaching.frame["B"]
      assert r.approaching.receipt == nil
    end

    bad = %{prepared: %{preparation | preceding: 1}}
    r = AtRestFramingRead.read(cards, "fixture", bad, [6.2, 3, -2])
    assert r.approaching.phase == "unavailable"
    assert r.approaching.frame == nil
  end
end
