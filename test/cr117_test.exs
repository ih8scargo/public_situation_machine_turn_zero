defmodule PublicSituationMachineTurnZero.CR117Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    AtRestScore,
    AtRestScene,
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach
  }

  defp signed_room do
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    for {event, args} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => lock}},
          {"ordinary_aboard", %{}},
          {"ordinary_text",
           %{"text" => "Synthetic authored signed Road for native Sounding", "turn" => "0"}}
        ],
        reduce: CardMotor.initial() do
      cards ->
        {:ok, next} = CardMotor.command(cards, :ft, event, Map.put(args, "holding", "personal"))
        next
    end
  end

  defp operate(state, operation, args) do
    AtRestOnOn.operate(
      state,
      :current,
      Map.merge(args, %{"operation" => operation, "token" => state.token})
    )
  end

  defp move(election, station, side) do
    bar = election.instrument.bar

    operate(election, "move", %{
      "source" => bar.source,
      "point" => bar.center,
      "station" => station,
      "side" => side
    })
  end

  @choice %{
    "pulse" => 300,
    "pattern" => "X.x.",
    "frames" => "1 2 4 2 1 7 6 0\n3 3 3 0 0 1 1 0\n2 1 2 1 1 3 2 -1"
  }

  test "natural partials, independent durations, arbitrary ratios and rests" do
    src = %{text: "Aé👩‍🔬 Z", station: 3, elected: true, hz: 360, level: 0.04}
    assert {:ok, %{events: [a, b, c], ticks: 9}} = AtRestScore.compile(src, @choice)
    assert a.text == "Aé" and a.hz == 420 and a.words == 2 and a.notes == 1
    assert b.tick == 4 and b.hz == nil and b.text == ""
    assert c.tick == 7 and c.text == "é" and c.hz == 270

    for n <- 1..9 do
      choice = %{@choice | "frames" => "1 1 1 1 1 #{n} 1 0"}
      assert {:ok, %{events: [e]}} = AtRestScore.compile(%{src | hz: 90}, choice)
      assert e.hz == n * 90
    end

    for changed <- [%{src | station: 0}, %{src | elected: false}, %{src | hz: 880}],
        do: assert({:error, _} = AtRestScore.compile(changed, @choice))

    for invalid <- [
          %{"pulse" => 99},
          %{"pattern" => "X!"},
          %{"frames" => "1 1 2 3 1 1 1 0"},
          %{"frames" => "1 1 2 2 1 1 0 1"},
          %{"frames" => "1 1 2 2 2 1 1 12"},
          %{"frames" => "4 3 2 1 1 1 1 0"},
          %{"frames" => "1 1 1 -1 1 1 1 0"},
          %{"frames" => "1 1 x"}
        ] do
      assert {:error, _} = AtRestScore.compile(src, Map.merge(@choice, invalid))
    end
  end

  test "current Card writer seals an elected score, rejects stale writers and leaves the signed station untouched" do
    cards = signed_room()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    {:ok, initial} = AtRestOnOn.begin(cards, sources, "personal", :current)
    {:ok, plus, _} = move(initial, 3, "A")
    {:ok, minus, _} = move(initial, -3, "A")
    {:ok, reciprocal, _} = operate(plus, "reciprocal", %{"side" => "B"})
    tone = AtRestOnOn.tone_reference(cards)

    values = %{
      "turn" => plus.subject.turn,
      "draft" => plus.subject.revision,
      "profile_guard" => tone.guard,
      "hz" => 360,
      "level" => 4
    }

    {:ok, cards} = CardMotor.command(cards, :ft, "sounding_profile", values)
    read = fn c, state -> AtRestScore.read(c, "personal", state) end
    source = read.(cards, plus)

    data = %{
      :bar_session => plus,
      "guard" => source.guard,
      "holding" => "personal",
      "choice" => @choice
    }

    save = fn c, d -> CardMotor.command(c, :ft, "sounding_profile", d) end
    assert {:ok, saved} = save.(cards, data)
    assert Map.delete(saved, "barScore") == cards
    assert read.(saved, reciprocal).choice == @choice
    refute read.(saved, minus).choice
    retimed = %{@choice | "pulse" => 420}

    replacement = %{
      data
      | :bar_session => minus,
        "guard" => read.(saved, minus).guard,
        "choice" => retimed
    }

    assert {:ok, other} = save.(saved, replacement)
    assert read.(other, minus).choice == retimed
    refute read.(other, minus).earlier
    assert read.(other, plus).earlier == @choice
    assert read.(other, reciprocal).earlier == @choice

    assert {:ok, third} =
             save.(other, %{
               replacement
               | "guard" => read.(other, minus).guard,
                 "choice" => @choice
             })

    refute read.(third, plus).earlier
    assert read.(third, minus).earlier == retimed

    assert {:ok, empty} =
             save.(third, %{
               replacement
               | "guard" => read.(third, minus).guard,
                 "choice" => "clear"
             })

    refute read.(empty, minus).earlier
    refute read.(empty, minus).choice
    assert {:error, _} = save.(saved, data)
    assert {:error, _} = save.(cards, %{data | "holding" => "other"})
    assert {:error, _} = save.(cards, %{data | :bar_session => minus})

    assert {:ok, changed} =
             CardMotor.command(saved, :ft, "ordinary_text", %{
               "text" => "Other",
               "turn" => "0",
               "holding" => "personal"
             })

    refute read.(changed, plus).choice
    clear = %{data | "choice" => "clear", "guard" => read.(saved, plus).guard}
    assert {:error, _} = save.(changed, clear)
    assert {:ok, cleared} = save.(saved, clear)
    refute read.(cleared, plus).choice
    assert {:error, _} = save.(cleared, data)
    assert {:error, _} = save.(cleared, clear)
  end
end
