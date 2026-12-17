# Signed fixture follows Earline CR-113, ba6d3224, native-replay.exs.
defmodule PublicSituationMachineTurnZero.CR115Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    DirectedHarbor,
    Undertaking,
    FurnishingSurface
  }

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDocenting,
    AtRestOnOn,
    AtRestScene,
    CardMotor,
    CardRelationings,
    InauguralComingAboard,
    ResponsiveApproach,
    SensoryRegarding,
    TheatreStanding
  }

  # Follow the existing first-Pocketing witness without opening a material TURN.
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

  defp sound(state), do: AtRestOnOn.sound(state, :current, %{"token" => state.token})

  test "qualified terminal extent follows the same inaugural Holding through separate Door election and Return" do
    {:ok, seated} =
      CardMotor.command(CardMotor.initial(), :ft, "inaugural_seat", %{"holding" => "personal"})

    samples =
      for i <- 0..40 do
        angle = 1.75 * :math.pi() * i / 40
        radius = 90 + i
        [275 + radius * :math.cos(angle), 272 + radius * :math.sin(angle)]
      end

    assert {:error, reason} = InauguralComingAboard.within_swirl(seated, Enum.take(samples, 12))
    assert reason =~ "stopped short"
    assert {:ok, opened, _, _} = InauguralComingAboard.within_swirl(seated, samples)

    assert %{terminal: terminal, door: nil} = InauguralComingAboard.approach(opened)
    assert terminal["samples"] == 41
    assert terminal["terminal"] == List.last(samples)
    assert_in_delta terminal["outward"], 40, 1.0e-9
    assert_in_delta terminal["bearing"], -45, 1.0e-9
    assert nil == InauguralComingAboard.elected_rooming(opened)

    door = InauguralComingAboard.prepared()
    assert {:ok, room, _, _} = InauguralComingAboard.elect_rooming(opened, %{"door" => door})
    assert %{terminal: ^terminal, door: %{"id" => ^door}} = InauguralComingAboard.approach(room)
    assert {:ok, closed, _, _} = InauguralComingAboard.close_rooming(room)
    assert %{terminal: ^terminal, door: nil} = InauguralComingAboard.approach(closed)
    assert {:ok, reopened, _, _} = InauguralComingAboard.elect_rooming(closed, %{"door" => door})
    [pocket | _] = InauguralComingAboard.pockets(door)

    assert {:ok, lock} =
             InauguralComingAboard.prospect(
               door,
               pocket["key"],
               [0, 0],
               ResponsiveApproach.initial()
             )

    assert {:ok, confirmed, _, _} = InauguralComingAboard.confirm(reopened, lock)

    assert %{terminal: ^terminal, door: %{"id" => ^door}} =
             InauguralComingAboard.approach(confirmed)

    assert TheatreStanding.current_turn(confirmed) == nil
  end

  test "signed movement and reciprocal chart reads have distinct effects in native ON-ON" do
    cards = signed_room()
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    assert {:ok, initial} = AtRestOnOn.begin(cards, sources, "personal", :current)
    assert initial.instrument.piton.mount == nil
    assert {:error, _} = AtRestOnOn.begin(cards, sources, "foreign", :current)
    assert {:error, _} = sound(initial)
    assert {:error, _} = move(initial, initial.instrument.limit + 1, "A")

    assert {:ok, plus, %{reading: a, selectioning: %{kind: "Selectioning", sound: "THUMP/CLUNK"}}} =
             move(initial, 3, "A")

    assert {:ok, ^plus, %{sound: first}} = sound(plus)
    assert {:ok, ^plus, %{sound: ^first}} = sound(plus)
    assert {:error, _} = move(plus, 3, "A")

    assert {:ok, reflected, %{reading: b}} = operate(plus, "reciprocal", %{"side" => "B"})
    assert {:error, _} = AtRestOnOn.sound(reflected, :current, %{"token" => plus.token})
    assert {:error, _} = AtRestOnOn.sound(reflected, :changed, %{"token" => reflected.token})
    assert {:ok, ^reflected, %{sound: second}} = sound(reflected)
    assert a.section == b.section and a.subject == b.subject
    assert Enum.map(a.section, &CardRelationings.point(&1, "B")) == b.chart_section
    assert_in_delta first["ratio"], second["ratio"], 1.0e-12
    assert first["source"] == second["source"]
    assert first["revision"] == second["revision"]
    assert first["station"] == second["station"]

    assert {:ok, reverse, %{reading: negative}} = move(reflected, -3, "B")
    assert {:ok, ^reverse, %{sound: opposite}} = sound(reverse)
    assert negative.fold == -a.fold
    assert negative.grip != a.grip
    assert negative.section != a.section

    assert {:ok, closure, %{closure: %{sequence: nil}}} =
             AtRestOnOn.closure(reverse, :current, cards, "personal", %{
               "token" => reverse.token,
               "action" => "begin"
             })

    assert {:error, _} = sound(closure)

    assert {:error, refusal} =
             AtRestOnOn.closure(closure, :current, cards, "personal", %{
               "token" => closure.token,
               "action" => "entry"
             })

    assert refusal =~ "Successor entry remains held"
    assert opposite["station"] == -first["station"]
    assert_in_delta opposite["ratio"], first["ratio"], 1.0e-12
    assert_in_delta opposite["entered"], first["entered"], 1.0e-12

    assert {:ok, farther, %{reading: end_read}} = move(reverse, -initial.instrument.limit, "B")
    assert {:ok, ^farther, %{sound: terminal}} = sound(farther)
    assert terminal["ratio"] < opposite["ratio"]
    assert end_read.return_residual < 1.0e-9
    assert {:ok, zero, %{reading: %{station: 0}}} = move(farther, 0, "B")
    assert {:error, _} = sound(zero)
    assert {:ok, returned, %{returned: true}} = operate(zero, "return", %{})
    assert returned.approach == initial.prior
    assert returned.contact == nil
    assert {:error, _} = sound(returned)
    assert TheatreStanding.current_turn(cards) == nil

    assert {:ok, changed} =
             CardMotor.command(cards, :ft, "ordinary_text", %{
               "text" => "Different synthetic Road source",
               "turn" => "0",
               "holding" => "personal"
             })

    assert {:ok, changed_context} = AtRestOnOn.begin(changed, sources, "personal", :new_source)
    assert changed_context.subject.revision != initial.subject.revision
    assert {:error, _} = AtRestOnOn.sound(reverse, :new_source, %{"token" => reverse.token})

    assert %{internal_resounding: "HELD", bell: %{qualified_session: nil}} =
             AtRestDocenting.sounding(cards, a.subject.source)

    proposal = FurnishingSurface.ordinary_proposal(cards)
    token = AtRestOnOn.tone_reference(cards)

    values = %{
      "draft" => proposal["draftDigest"],
      "turn" => proposal["from"],
      "profile_guard" => token.guard,
      "hz" => 360,
      "level" => 4
    }

    assert {:ok, saved} = AtRestOnOn.appoint_profile(cards, values)
    assert {:error, _} = AtRestOnOn.appoint_profile(saved, values)
    assert {:error, _} = AtRestOnOn.appoint_profile(changed, values)

    for delta <- [
          %{"turn" => 1},
          %{"hz" => 881},
          %{"hz" => 79},
          %{"level" => 11},
          %{"level" => -1}
        ] do
      assert {:error, _} = AtRestOnOn.appoint_profile(cards, Map.merge(values, delta))
    end

    updated = AtRestOnOn.tone_reference(saved)

    assert {:ok, quiet} =
             AtRestOnOn.appoint_profile(saved, %{
               values
               | "profile_guard" => updated.guard,
                 "hz" => 220,
                 "level" => 0
             })

    assert {:ok, %{"level" => silent}} =
             AtRestOnOn.comparison(first, AtRestOnOn.tone_reference(quiet))

    assert silent == 0
    assert Map.delete(quiet, "sounding_profile") == Map.delete(cards, "sounding_profile")

    for measurement <- [first, second, opposite, terminal] do
      assert {:ok, %{"hz" => 360, "level" => 0.04, "endpoint" => endpoint, "secure" => nil}} =
               AtRestOnOn.comparison(measurement, updated)

      assert_in_delta endpoint, 360 * measurement["ratio"], 1.0e-10
      assert {:error, _} = AtRestOnOn.comparison(measurement, %{hz: 80, level: 0.1})
    end

    assert {:error, _} = AtRestOnOn.comparison(SensoryRegarding.ratio(2, 2.5, 0), updated)
  end

  test "NEXT retains an ordered grapheme range only, with the exact current revision and prior election" do
    text = "A👩‍🔬é Z"

    cmd = %{
      "action" => "elect-next",
      "start" => 2,
      "count" => 2,
      "guard" => Undertaking.guard("one", %{})
    }

    assert {:ok, room} = Undertaking.elect(text, "one", %{}, cmd)
    saved = room["undertakingNext"]
    assert saved == %{"start" => 2, "count" => 2, "source" => "one"}
    assert %{text: "👩‍🔬é", extent: [2, 3]} = Undertaking.read(text, "one", saved)
    refute Undertaking.read(text, "two", saved)
    assert {:error, _} = Undertaking.elect(text, "two", %{}, cmd)
    assert {:error, _} = Undertaking.elect(text, "one", room, cmd)

    for {a, b} <- [{0, 1}, {1, 0}, {4, 1}, {5, 2}, {1.2, 1}] do
      assert {:error, _} =
               Undertaking.elect(text, "one", %{}, %{cmd | "start" => a, "count" => b})
    end

    clear = %{"action" => "clear-next", "guard" => Undertaking.guard("one", room)}
    assert {:ok, cleared} = Undertaking.elect(text, "one", room, clear)
    refute cleared["undertakingNext"]
    assert {:error, _} = Undertaking.elect(text, "one", cleared, cmd)
    current = %{cmd | "guard" => Undertaking.guard("one", cleared)}
    assert {:ok, again} = Undertaking.elect(text, "one", cleared, current)
    assert again["undertakingNext"] == saved
    assert {:error, _} = Undertaking.elect(text, "one", again, clear)
    same = %{cmd | "guard" => Undertaking.guard("one", again)}
    assert {:ok, ^again} = Undertaking.elect(text, "one", again, same)
  end

  test "sender reference distinguishes issues and never supplies a live timestamp for old slots" do
    g = %{
      "issuedAt" => 100,
      "nonce" => "one",
      "binding" => "range",
      "from" => "frame",
      "recipient" => "B"
    }

    slot = DirectedHarbor.record(g)
    assert Map.keys(slot) |> Enum.sort() == [:issued, :received, :reference, :response]
    assert DirectedHarbor.live?(g, 3_700_000, 3600)
    refute DirectedHarbor.live?(g, 3_700_001, 3600)
    refute DirectedHarbor.live?(Map.delete(g, "issuedAt"), 100_000, 3600)
    refute DirectedHarbor.live?(g, 99_999, 3600)
    assert DirectedHarbor.outgoing(%{"pathwayOffers" => %{"harbor:B" => g}}, slot.reference) == g

    refute DirectedHarbor.outgoing(
             %{"pathwayOffers" => %{"harbor:B" => %{g | "nonce" => "two"}}},
             slot.reference
           )

    refute DirectedHarbor.outgoing(%{}, slot.reference)
  end

  test "a genuine re-save at TWO retires NEXT even if identical content returns" do
    alias PublicSituationMachineTurnZero.Architecture.RoomingFashion
    cards = signed_room()
    {:ok, frame} = RoomingFashion.frame(cards, "personal", "owner")

    save = fn record, model ->
      digest = FurnishingSurface.digest(FurnishingSurface.read(model)["text"])

      {:ok, saved} =
        RoomingFashion.change(
          frame,
          record,
          model,
          %{
            "action" => "save",
            "locality" => "two",
            "digest" => digest,
            "frame" => frame["identity"],
            "expected" => record["revision"]
          },
          fn _, _ -> :error end
        )

      saved
    end

    a = save.(%{"one" => %{}, "revision" => 3}, cards)
    selected = Map.put(a, "undertakingNext", %{"start" => 1, "count" => 3})
    assert save.(selected, cards) == selected

    {:ok, other} =
      CardMotor.command(cards, :ft, "ordinary_text", %{
        "holding" => "personal",
        "turn" => "0",
        "text" => "Another draft"
      })

    b = save.(selected, other)
    refute b["undertakingNext"]
    restored = save.(b, cards)
    assert restored["two"] == a["two"]
    assert restored["twoOccurrence"] > a["twoOccurrence"]
    refute restored["undertakingNext"]
  end
end
