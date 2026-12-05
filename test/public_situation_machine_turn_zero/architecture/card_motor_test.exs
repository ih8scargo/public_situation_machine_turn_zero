defmodule PublicSituationMachineTurnZero.Architecture.CardMotorTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.CardMotor, as: Motor

  test "all ten Cards retain their exact paired faces and their inherited sequence" do
    for n <- 0..9 do
      {:ok, state} = Motor.command(Motor.initial(), :ft, "card", %{"ordinal" => n})
      a = Motor.view(state, "A")
      b = Motor.view(state, "B")
      assert a.card["returnTo"] == b.card["id"]
      assert b.card["returnTo"] == a.card["id"]
      assert a.card["paths"] != []
      assert a.from.seat == b.from.seat
      assert a.from.eye != b.from.eye
      assert a.authority == "HELD"
      if n > 0, do: assert(a.previous["ordinal"] == n - 1)
    end
  end

  test "a signed half extent and the two held references survive a prospective TURN" do
    {:ok, state} = Motor.command(Motor.initial(), :ft, "card", %{"ordinal" => 2})
    {:ok, tunneled} = Motor.command(state, :ft, "tunnel", %{})
    view = Motor.view(tunneled, "A")

    length =
      Enum.zip_with(view.cob.upon, view.cob.toward, &((&1 - &2) ** 2))
      |> Enum.sum()
      |> :math.sqrt()

    assert_in_delta length, 0.5, 1.0e-10

    {:ok, waist} = Motor.command(tunneled, :ft, "waist", %{"delta" => 90})
    {:ok, cross} = Motor.command(waist, :ft, "cross", %{"delta" => -45})
    assert cross["views"]["A"]["waist"] == 90
    assert cross["views"]["A"]["cross"] == -45
    assert cross["views"]["B"] == state["views"]["B"]
    assert Enum.map(cross["events"], & &1["consequential"]) == [false, false, false, false]
    assert {:error, _} = Motor.command(cross, :ft, "waist", %{"delta" => 45})
  end

  test "the first authored character takes the office and earlier occasions stay immutable" do
    initial = Motor.initial()
    {:ok, first} = Motor.command(initial, :ft, "fashion", %{"text" => "First"})
    {:ok, later} = Motor.command(first, :ft, "fashion", %{"text" => "Later"})
    assert first["reservation"]["head"] == "F"
    assert later["reservation"]["head"] == "L"
    assert later["reservation"]["terminalPin"] == nil
    assert later["piece"]["text"] == "Later"
    assert {:ok, historical} = Motor.command(later, :tf, "history", %{"index" => 1})
    assert Motor.view(historical, "B").state["piece"]["text"] == "First"
    assert Motor.view(historical, "A").state["piece"]["text"] == "Later"
    assert Motor.command(historical, :tf, "fashion", %{"text" => "Refused"}) |> elem(0) == :error
    assert Motor.command(historical, :ft, "re-step", %{}) |> elem(0) == :error
    assert Motor.command(historical, :ft, "receipt", %{}) |> elem(0) == :error
  end

  test "a Groundward track has an authored ROOMING, exact originating reference and actual PRETEND occasion" do
    initial = Motor.initial()
    folder = %{"id" => "test-floor"}
    refute Motor.groundward_track(initial, folder)

    {:ok, named} =
      Motor.command(initial, :ft, "originate_rooming", %{
        "door" => "ROOMING/01",
        "name" => "My HERE"
      })

    {:ok, authored} =
      Motor.command(named, :ft, "fashion", %{"door" => "ROOMING/01", "text" => " First α "})

    {:ok, older_profile} = Motor.command(authored, :ft, "fashion", %{"text" => "Loose String"})
    refute Motor.groundward_track(named, folder)
    assert Motor.rooming_piece(older_profile)["text"] == " First α "
    track = Motor.groundward_track(older_profile, folder)
    assert track.from == folder["id"]
    assert track.toward == authored["piece"]["id"]
    assert track.place == named["rooming"]["here"]
    assert track.occasion == authored["piece"]["occasion"]
    refute authored["reservation"]["terminalPin"]
  end
end
