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

# Optional adverse path under the already isolated thirtieth launcher.
if AtRestRestep.synthetic?() do
  profile = Fixture.profile()
  foreign = Fixture.profile()
  {:ok, _} = author.(profile, "Standing A")
  acquire.(profile)
  owner = profile.token
  {:ok, lock} = AtRestRestep.lock(owner, cards.(profile), holding)
  current = cards.(profile)

  alias PublicSituationMachineTurnZero.Architecture.AtRestExtent
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  row = fn token ->
    {:ok, id} = CoStewardingProfile.owner(token)
    Repo.get!(Standing, id, log: false)
  end

  account = fn ->
    standing = row.(owner).standing
    get_in(standing, ["lanes", standing["scope"], "isolatedExtent"])
  end

  nil = account.()

  snapshot = fn ->
    {Grounding.read(owner), Grounding.rooming_fashion(owner, holding, "read", nil),
     Grounding.read(foreign.token), row.(owner), row.(foreign.token)}
  end

  before = snapshot.()
  swipe = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 360]}

  for change <- [
        %{"face" => "B"},
        %{"token" => "expired"},
        %{"toward" => [300, 20]},
        %{"from" => [300, 88]},
        %{"from" => [300, 125]}
      ] do
    {:error, _} = AtRestRestep.sweep(owner, current, holding, lock, Map.merge(swipe, change))
    ^before = snapshot.()
  end

  for bad <- [
        nil,
        %{lock | pending: nil},
        put_in(lock.pending["pin"], nil),
        put_in(lock.pending["pending"], "other"),
        put_in(lock.pending["pin"], "other"),
        put_in(lock.command["expected_sequence"], -1),
        put_in(lock.command["ordinary_source"], nil),
        put_in(lock.command["expected_elected_line"]["pocket"], "other"),
        put_in(lock.command["expected_elected_line"]["plane"]["corners"], [])
      ] do
    {:error, _} = AtRestRestep.sweep(owner, current, holding, bad, swipe)
    ^before = snapshot.()
  end

  {:error, _} = AtRestRestep.sweep(foreign.token, current, holding, lock, swipe)
  ^before = snapshot.()

  if AtRestExtent.opening() == 0 do
    {:error, "Insufficient isolated EX-TENT balance."} =
      AtRestRestep.sweep(owner, current, holding, lock, swipe)

    ^before = snapshot.()
    IO.puts("Passed empty balance and unchanged rows")
  else
    if AtRestExtent.opening() == 1 do
      {:error, :discard_trial} =
        Repo.transaction(
          fn ->
            {:ok, _} = AtRestRestep.sweep(owner, current, holding, lock, swipe)
            %{"issued" => 1, "remaining" => 0} = account.()
            Repo.rollback(:discard_trial)
          end,
          timeout: 60000
        )

      ^before = snapshot.()
      IO.puts("Passed forced rollback including saved owner and sibling")
    end

    {:ok, _} = AtRestRestep.sweep(owner, current, holding, lock, swipe)
    after_one = snapshot.()
    {:error, _} = AtRestRestep.sweep(owner, cards.(profile), holding, lock, swipe)
    ^after_one = snapshot.()
    held = AtRestRestep.read(current, holding, lock).prepared
    filed = AtRestRestep.read(cards.(profile), holding, nil).acquired
    true = filed.turn == 1 and filed.saved_rooming["pending"] == lock.pending["pending"]
    true = filed.saved_rooming["predecessor"]["turn"] == held.preceding
    true = filed.marks["count"] == held.mark_count and filed.tail == held.tail
    true = filed.budget.term == held.budget.term and filed.reservation == held.reservation
    nil = filed.budget.stringing.paid_out
    nil = filed.budget.chaining.used

    if AtRestExtent.opening() == 1 do
      %{"opening" => 1, "issued" => 1, "remaining" => 0, "turn" => 1} = account.()
      true = Map.take(account.(), Map.keys(filed.isolated_extent)) == filed.isolated_extent
      true = held.signed_corners == filed.signed_corners
      true = filed.isolated_extent["carried"] == filed.seventh_phase.carried
      true = held.prepared_fraction == filed.seventh_phase.prepared
      IO.inspect(filed.seventh_phase, label: "SEVENTH")
    end

    IO.puts("Passed refusal snapshots and single ticket consumption")
  end
end
