defmodule PublicSituationMachineTurnZero.Architecture.AtRestFirstTouchTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFirstTouch,
    AtRestStagePlate,
    CardMotor,
    CardRelationings,
    InauguralComingAboard
  }

  test "retains two separately identified HALFs without making a POOFING lock" do
    cards = CardMotor.initial()
    data = %{"holding" => "own", "firstTouchInput" => %{"mode" => "keyboard-or-assistive"}}

    assert {:ok, seated, _, _} = InauguralComingAboard.seat(cards, data)
    touch = get_in(seated, ~w(inaugural_coming_aboard firstTouch))
    assert touch["holding"] == "own"
    assert touch["turn"] == 0
    assert touch["presentation"]["viewport"] == nil
    assert touch["poofingCrossLock"] == nil
    assert Enum.map(touch["halves"], & &1["id"]) == ["human-retained", "cob-toward-finger"]
    assert Enum.sum(Enum.map(touch["halves"], & &1["extent"])) == 1
    assert Enum.all?(touch["halves"], &(&1["materialTransferred"] == false))
    assert {:error, _} = InauguralComingAboard.seat(seated, data)
    assert {:ok, within, _, _} = InauguralComingAboard.within(seated, 1)
    assert get_in(within, ~w(inaugural_coming_aboard firstTouch)) == touch
  end

  test "checks a finite presentation ray in both charts and refuses unbounded input" do
    monitor = AtRestStagePlate.first_touch_monitor()
    [x, y, z] = point = monitor.faces["A"].origin
    cards = CardMotor.initial()

    input = %{
      "mode" => "pointer",
      "viewport" => [0.5, 0.5],
      "origin" => [x, y, z + 1],
      "ray" => [0, 0, -1],
      "monitor" => monitor.source
    }

    assert {:ok, %{"presentation" => read, "actualFinger" => nil}} =
             AtRestFirstTouch.capture(cards, input, "own")

    assert read["finitePoint"]["A"] == point
    assert read["finitePoint"]["B"] == CardRelationings.point(point, "B")
    assert read["uv"] == [0.5, 0.5]

    assert {:ok, %{"presentation" => %{"finitePoint" => nil}}} =
             AtRestFirstTouch.capture(cards, %{input | "ray" => [0, 0, 1]}, "own")

    assert {:error, _} =
             AtRestFirstTouch.capture(cards, %{input | "viewport" => [1.01, 0.5]}, "own")

    assert {:error, _} = AtRestFirstTouch.capture(cards, %{input | "monitor" => "foreign"}, "own")
  end
end
