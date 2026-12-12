defmodule PublicSituationMachineTurnZero.Architecture.CardMotorTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.CardMotor, as: Motor

  alias PublicSituationMachineTurnZero.Architecture.{
    FurnishingSurface,
    ResponsiveApproach,
    TheatreStanding
  }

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

  test "the EIGHT subject resolves at the Bow while NINE retains the mounted Perch" do
    for chart <- ["A", "B"] do
      eight = Motor.face(8, chart)
      nine = Motor.face(9, chart)
      assert eight["object"] == nine["object"]
      assert %{"id" => "bow-string", "paths" => [points]} = Motor.native_subject(eight)
      assert points == Motor.source()["bow"]["points"]
      assert %{"id" => "ninth-perch", "point" => point} = Motor.native_subject(nine)
      assert point == PublicSituationMachineTurnZero.Architecture.NinthPerch.origin()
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

  test "an authored prospect may open only from its retained working Table" do
    text = " Exact α "
    data = %{"holding" => "signed private witness"}
    at_rest = ResponsiveApproach.initial()
    table = FurnishingSurface.ordinary_table()
    approached = ResponsiveApproach.command(at_rest, "arrive", %{"id" => table["door"]})

    assert {:ok, at_table} =
             Motor.command(Motor.initial(), :ft, "observe", %{
               "thing" => "Responsive Gallery · arrive",
               "reading" => %{"toward" => approached}
             })

    assert {:ok, draft} =
             Motor.command(at_table, :ft, "ordinary_text", %{"text" => text, "turn" => "0"})

    assert {:ok, seated} = Motor.command(draft, :ft, "take_seat", data)
    assert {:ok, equalized} = Motor.command(seated, :ft, "puff_seat", data)
    assert {:ok, four} = Motor.command(equalized, :ft, "ordinary_square", %{"index" => 3})
    prospect = FurnishingSurface.ordinary_proposal(four)
    step = Map.put(data, "token", FurnishingSurface.token(four, prospect))

    assert {:ok, away} =
             Motor.command(four, :ft, "observe", %{
               "thing" => "Responsive Gallery · return",
               "reading" => %{"toward" => at_rest}
             })

    assert {:error, _} = Motor.command(away, :ft, "surface_open", step)
    assert FurnishingSurface.read(away)["text"] == text
    assert is_nil(TheatreStanding.current_turn(away))

    assert {:ok, registered} = Motor.command(four, :ft, "surface_open", step)
    assert %{"index" => 1, "plane" => plane} = TheatreStanding.current_turn(registered)
    assert plane == prospect["plane"]
    assert %{"text" => ^text, "ordinaryTable" => ^table} = registered["piece"]
    assert {:error, _} = Motor.command(registered, :ft, "surface_open", step)

    assert {:error, _} =
             Motor.command(registered, :ft, "surface_open", Map.put(step, "bearing", "wrong"))

    next_text = " Continued α "

    assert {:ok, staged} =
             Motor.command(registered, :ft, "ordinary_text", %{"text" => next_text, "turn" => "1"})

    assert {:ok, fourth} = Motor.command(staged, :ft, "ordinary_square", %{"index" => 3})
    continuation = FurnishingSurface.ordinary_proposal(fourth)
    next_step = Map.put(data, "token", FurnishingSurface.token(fourth, continuation))
    assert {:error, _} = Motor.command(fourth, :ft, "surface_open", next_step)
    assert {:ok, prepared} = Motor.command(fourth, :ft, "puff_seat", data)
    assert {:ok, onward} = Motor.command(prepared, :ft, "surface_open", next_step)

    assert %{
             "index" => 2,
             "plane" => ^plane,
             "succession" => %{"office" => "retained-tunnel", "road" => 2}
           } =
             TheatreStanding.current_turn(onward)

    assert %{"text" => ^next_text} = onward["piece"]

    assert hd(onward["traversaling_purchase"]["turns"]) ==
             TheatreStanding.current_turn(registered)
  end
end
