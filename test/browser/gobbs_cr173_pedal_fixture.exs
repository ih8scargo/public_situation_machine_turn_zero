# Use CR-130 preparation only. Leave every sweep to the ordinary browser.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  InauguralComingAboard,
  TheatreStanding
}

"psm_thirtieth_restep_gobbs_" <> _ = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB")
System.delete_env("PSM_CR058_FIXTURE_FILE")
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture
holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

author = fn profile, text ->
  native = cards.(profile)
  binding = InauguralComingAboard.successor_candidate(native)

  {:ok, prospect} =
    InauguralComingAboard.successor_prospect(
      native,
      Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
    )

  {:ok, _} =
    Fixture.event(profile.token, "inaugural_successor", %{
      "lock" => prospect,
      "face" => "A",
      "expected_sequence" => native["sequence"],
      "expected_holding" => holding
    })

  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })
end

operate = fn profile, action, extra ->
  {:ok, room} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  guard = %{
    "action" => action,
    "frame" => room["frame"]["identity"],
    "expected" => room["revision"]
  }

  Grounding.rooming_operation(profile.token, :ft, holding, nil, Map.merge(guard, extra))
end

acquire = fn profile ->
  nil = TheatreStanding.current_turn(cards.(profile))
  {:ok, _} = AtRestRestep.regard(profile.token, cards.(profile), holding, 9)

  for locality <- ~w(one two) do
    {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

    {:ok, _} =
      operate.(profile, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
  end

  {:ok, saved} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  {:ok, staged} =
    operate.(profile, "pending", %{"locality" => "two", "draft" => saved["record"]["two"]["id"]})

  pending = staged["record"]["pending"]

  {:ok, _} =
    operate.(profile, "elect", %{
      "pending" => pending["id"],
      "receiver" => pending["preparedReceiver"]
    })
end

profiles =
  for mode <- ~w(pointer touch keyboard sibling), into: %{} do
    profile = Fixture.profile()
    {:ok, _} = author.(profile, "Standing A")
    acquire.(profile)
    {mode, profile.name}
  end

File.write!(System.fetch_env!("PSM_CR173_RESOUNDING_FIXTURE"), Jason.encode!(profiles))
