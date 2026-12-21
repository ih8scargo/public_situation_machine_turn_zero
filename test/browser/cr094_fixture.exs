# Two independently claimed synthetic ROOMINGs. No material TURN is opened here.
path = System.fetch_env!("PSM_CR094_FIXTURE_FILE")
"psm_thirtieth_restep_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", System.fetch_env!("PSM_DEV_DATABASE"))
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture
alias PublicSituationMachineTurnZero.Grounding

alias PublicSituationMachineTurnZero.Architecture.{
  FurnishingSurface,
  InauguralComingAboard,
  TheatreStanding
}

teacher = Fixture.profile()
pupil = Fixture.profile()

capture = System.get_env("PSM_AUTHORED_SEED_TRACE")

source_phases =
  for {owner, token, text, address} <- [
        {"31-address subject", teacher.token, "A repeated A · same signed File", [0, 0]},
        {"17-address comparator", pupil.token, "B distinct File B", [0.0, 0.0]}
      ] do
    %{cards: cards} = Grounding.diorama_standing(token)
    binding = InauguralComingAboard.successor_candidate(cards)

    {:ok, prospect} =
      InauguralComingAboard.successor_prospect(
        cards,
        Map.merge(binding, %{"address" => address, "placement" => "from-within"})
      )

    {:ok, _} =
      Fixture.event(token, "inaugural_successor", %{
        "lock" => prospect,
        "face" => "A",
        "expected_sequence" => cards["sequence"],
        "expected_holding" => "personal"
      })

    {:ok, _, file} =
      Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    observe = fn ->
      %{cards: latest} = Grounding.diorama_standing(token)
      ledger = FurnishingSurface.read(latest)["authoredMarks"] || %{}
      turn = TheatreStanding.current_turn(latest)

      %{
        turn: (turn && turn["index"]) || 0,
        order: Enum.map(ledger["marks"] || [], & &1["address"]),
        term: ledger["revision"]
      }
    end

    before = if capture, do: observe.()

    {:ok, _} =
      Fixture.event(token, "ordinary_text", %{
        "turn" => "0",
        "text" => text,
        "draft_source" => %{"path" => ["garden"], "descriptor" => file}
      })

    if capture, do: %{owner: owner, before_authored_save: before, after_authored_save: observe.()}
  end

if capture, do: File.write!(capture, Jason.encode!(source_phases))

File.write!(path, Jason.encode!(%{teacher: teacher.name, pupil: pupil.name}))
