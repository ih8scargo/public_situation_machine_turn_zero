# Run without the application server. All authored material is synthetic.
ExUnit.start(autorun: false, seed: 113)

defmodule EarlineCR113.NativeReplay do
  use ExUnit.Case, async: false

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDocenting,
    AtRestOnOn,
    AtRestScene,
    CardMotor,
    CardRelationings,
    InauguralComingAboard,
    ProjectioningLaw,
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

    IO.puts(
      "CR-113 signed samples " <>
        Jason.encode!(%{
          bound: initial.instrument.limit,
          positive: Map.take(first, ~w(station chord developed entered ratio)),
          reflected: Map.take(second, ~w(station entered ratio)),
          negative: Map.take(opposite, ~w(station entered ratio)),
          boundary: Map.take(terminal, ~w(station entered ratio)),
          folds: [a.fold, negative.fold, end_read.fold],
          inverse: end_read.return_residual,
          repeatedExplicitReadEqual: true,
          zeroRatio: SensoryRegarding.ratio(2, 2.5, 0),
          purchasedMount: nil,
          internalResounding: "HELD"
        })
    )
  end

  test "the existing signed profile writer validates tone and level without changing native geometry" do
    cards = signed_room()

    proposal =
      PublicSituationMachineTurnZero.Architecture.FurnishingSurface.ordinary_proposal(cards)

    election = %{
      "turn" => proposal["from"],
      "draft" => proposal["draftDigest"],
      "hz" => "220",
      "level" => "0"
    }

    assert {:ok, updated} = SensoryRegarding.appoint_profile(cards, election)
    assert Map.delete(updated, "sounding_profile") == Map.delete(cards, "sounding_profile")
    assert %{"hz" => 220.0, "level" => 0.0} = updated["sounding_profile"]
    assert {:error, _} = SensoryRegarding.appoint_profile(cards, %{election | "draft" => "stale"})
    assert {:error, _} = SensoryRegarding.appoint_profile(cards, %{election | "hz" => "79"})
    assert {:error, _} = SensoryRegarding.appoint_profile(cards, %{election | "level" => "11"})
  end

  test "the current Horn release and its adverse cases remain consequential refusals" do
    phase = %{receiver: "synthetic-receiving-locality"}
    exact = %{"receiver" => phase.receiver, "ship" => "approaching", "hand" => 1}
    assert {:error, refusal} = ProjectioningLaw.horn_release(phase, exact)
    assert refusal =~ "same asymmetric Letter"

    assert {:error, wrong} =
             ProjectioningLaw.horn_release(phase, Map.put(exact, "receiver", "elsewhere"))

    assert wrong =~ "wrong receiving locality"

    assert {:error, duplicate} =
             ProjectioningLaw.horn_release(phase, Map.put(exact, "already_rolled", true))

    assert duplicate =~ "duplicate roll"
  end
end

System.halt(ExUnit.run().failures)
