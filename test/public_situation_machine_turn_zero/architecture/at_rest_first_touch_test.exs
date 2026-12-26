defmodule PublicSituationMachineTurnZero.Architecture.AtRestFirstTouchTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFirstTouch,
    AtRestNativeIII,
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

  test "explicit owner relinquishing preserves the first receipt at the same TURN" do
    cards = CardMotor.initial()
    assert {:ok, seated} = CardMotor.command(cards, :ft, "inaugural_seat", %{"holding" => "own"})
    touch = get_in(seated, ~w(inaugural_coming_aboard firstTouch))
    local = AtRestNativeIII.initial()
    %{holding_release_challenge: challenge} = AtRestNativeIII.read(seated, local, "owner")
    assert is_binary(challenge)
    assert AtRestNativeIII.read(seated, local, "another").holding_release_challenge != challenge
    assert AtRestNativeIII.read(seated, local).holding_release_challenge == nil

    operation = "inaugural_relinquish_holding"

    elected = %{
      "holding" => "own",
      "first_touch_occasion" => touch["occasion"],
      "intent" => "relinquish-first-touch"
    }

    assert {:error, _} = CardMotor.command(seated, :tf, operation, elected)

    assert {:error, _} =
             CardMotor.command(seated, :ft, operation, %{elected | "holding" => "other"})

    assert {:error, _} =
             CardMotor.command(seated, :ft, operation, %{elected | "first_touch_occasion" => 100})

    assert {:error, _} = CardMotor.command(seated, :ft, operation, Map.delete(elected, "intent"))
    assert {:ok, released} = CardMotor.command(seated, :ft, operation, elected)

    assert %{holding_release: record, holding_release_challenge: nil, first_touch: ^touch} =
             AtRestNativeIII.read(released, local, "owner")

    assert record["turn"] == 0
    assert record["firstTouchOccasion"] == touch["occasion"]
    assert record["materialEffect"] == "none"
    assert hd(released["events"])["consequential"] == false
    assert {:error, _} = CardMotor.command(released, :ft, operation, elected)
    assert {:ok, within, _, _} = InauguralComingAboard.within(released, 1)
    assert get_in(within, ~w(inaugural_coming_aboard firstTouchRelease)) == record
  end
end
