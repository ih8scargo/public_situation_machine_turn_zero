defmodule PublicSituationMachineTurnZero.CR124Test do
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

  test "an exact repeat preserves the distinct predecessor and still checks current authority" do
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

    duplicate = %{replacement | "guard" => read.(other, minus).guard}
    assert {:ok, repeated} = save.(other, duplicate)
    assert read.(repeated, plus).earlier == @choice
    assert repeated == other
    assert {:error, _} = save.(other, replacement)

    # A different signed key remains a new choice even with identical music.
    back = Map.merge(duplicate, %{:bar_session => plus, "guard" => read.(other, plus).guard})
    assert {:ok, changed} = save.(other, back)
    assert read.(changed, minus).earlier == retimed
    refute read.(changed, plus).earlier
    assert read.(changed, plus).choice == retimed
    assert {:error, _} = save.(changed, duplicate)
  end
end
