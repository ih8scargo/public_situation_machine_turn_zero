defmodule Inaugural30Test do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false
  alias PublicSituationMachineTurnZero.{Repo, Grounding}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  test "seat and Bar" do
    prev_db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    prior = Application.fetch_env(:public_situation_machine_turn_zero, :dev_routes)
    Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case prior do
        {:ok, value} ->
          Application.put_env(:public_situation_machine_turn_zero, :dev_routes, value)

        :error ->
          Application.delete_env(:public_situation_machine_turn_zero, :dev_routes)
      end

      if prev_db,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", prev_db),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)

    owner = Ecto.UUID.generate()
    {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [one, _] = InauguralComingAboard.pockets(door)

    {:ok, p} =
      InauguralComingAboard.prospect(door, one["key"], [0, 0], ResponsiveApproach.initial())

    op = fn action, data ->
      {:ok, _} = Grounding.card_event(owner, :ft, action, data, CardMotor.initial())
    end

    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestFirstTouch,
      AtRestStagePlate,
      SeatEqualization,
      AtRestCobRecognition,
      FirstXtLineage
    }

    input = %{
      "mode" => "pointer",
      "viewport" => [0.5, 0.5],
      "origin" => [3, 2.4, -2.01],
      "ray" => [0, 0, 1],
      "monitor" => AtRestStagePlate.first_touch_monitor().source
    }

    trial = fn change ->
      case AtRestFirstTouch.capture(CardMotor.initial(), Map.merge(input, change), "personal") do
        {:ok, t} -> t["presentation"]
        {:error, _} -> "refused"
      end
    end

    a = trial.(%{})
    b = trial.(%{"viewport" => [0.9, 0.1]})
    assert a["finitePoint"] && a["finitePoint"] == b["finitePoint"]

    snap = fn ->
      c = Grounding.diorama_standing(owner).cards

      %{
        seat:
          Map.take(
            SeatEqualization.read(c),
            ~w(taken puffed equalized seat sacral turn qualified physicalTransmission)
          ),
        phase: InauguralComingAboard.phase(c),
        bar01: AtRestCobRecognition.available?(c, owner, door),
        bar05: AtRestCobRecognition.available?(c, owner, "ROOMING/05"),
        origin: FirstXtLineage.issuing_origin(c, "personal") != nil,
        head: get_in(c, ~w(inaugural_coming_aboard firstHead)),
        second: InauguralComingAboard.successor_candidate(c) != nil,
        turn: TheatreStanding.current_turn(c)
      }
    end

    before = snap.()
    op.("inaugural_seat", %{"firstTouchInput" => input})
    saved = Grounding.diorama_standing(owner).cards
    touch = get_in(saved, ~w(inaugural_coming_aboard firstTouch))
    assert touch["presentation"] == a
    assert {:error, _} = InauguralComingAboard.seat(saved, %{})
    seated = snap.()
    op.("inaugural_within", %{"direction" => 1})
    op.("inaugural_rooming", %{"door" => door})
    within = snap.()
    op.("inaugural_confirm", %{"lock" => p})
    confirmed = snap.()
    op.("ordinary_aboard", %{})

    {:ok, _, exact} =
      Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)

    op.("ordinary_text", %{
      "turn" => "0",
      "text" => "I",
      "draft_source" => %{"path" => ["garden"], "descriptor" => exact}
    })

    assert touch ==
             get_in(
               Grounding.diorama_standing(owner).cards,
               ~w(inaugural_coming_aboard firstTouch)
             )

    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestInauguralHolding,
      AtRestStationRegistration,
      ClaspedSections,
      TraversalingPurchase,
      ThereHereRegard,
      InscriptionResolution,
      CageCensus
    }

    final = Grounding.diorama_standing(owner).cards
    reg = touch["inauguralRegistrations"]
    assert reg["occasion"] == touch["occasion"]
    assert List.last(reg["pair"])["authoredOccurrence"] == nil
    assert get_in(final, ~w(inaugural_coming_aboard firstHead character)) == "I"

    act = fn local, op ->
      AtRestInauguralHolding.operate(saved, local, owner, "personal", %{
        "operation" => op,
        "occasion" => touch["occasion"]
      })
    end

    assert {:error, _} = act.(%{}, "squeeze-here")

    {_, trail} =
      Enum.reduce(
        ~w(hold purchase squeeze-here release hold squeeze-across withhold),
        {%{}, []},
        fn op, {local, trail} ->
          {:ok, x} = act.(local, op)
          {x, trail ++ [[op, x.inaugural_hold.phase, x.inaugural_hold.choice]]}
        end
      )

    m = TraversalingPurchase.medium()

    IO.puts(
      "DATA " <>
        Jason.encode!(%{
          trail: trail,
          valve: ClaspedSections.valve(),
          cup: m["soundCup"],
          fittings: Map.take(m["machinePiece"]["fittings"], ~w(collar sail)),
          pipe: AtRestStationRegistration.ring("A").stations,
          detent: ThereHereRegard.detent_reference("A"),
          letters: InscriptionResolution.letters(),
          section: ClaspedSections.r58_along_axle("A"),
          cages:
            Enum.map(InscriptionResolution.curved_cages(), fn c ->
              Map.take(c["native"], ~w(from toward leadingToe trailingToe))
            end),
          census: CageCensus.summary(),
          states: [before, seated, within, confirmed, snap.()],
          touch: touch,
          viewport: b,
          origin: trial.(%{"origin" => [3.09, 2.4, -2.01]}),
          otherFace: trial.(%{"origin" => [3, 2.4, 1], "ray" => [0, 0, -1]}),
          back: trial.(%{"ray" => [0, 0, -1]}),
          foreign: trial.(%{"monitor" => "wrong"}),
          outside: trial.(%{"viewport" => [1.1, 0.1]})
        })
    )
  end
end
