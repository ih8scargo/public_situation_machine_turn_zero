alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestStorybooking,
  InauguralComingAboard,
  FurnishingSurface,
  SameMaterialSource,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.Standing

"psm_thirtieth_restep_gobbs_bars_yt_cr182_" <> _ = Repo.config()[:database]
true = AtRestRestep.synthetic?()
System.delete_env("PSM_CR058_FIXTURE_FILE")
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

issuer = Fixture.profile()
approaching = Fixture.profile()
other = Fixture.profile()
true = issuer.owner != approaching.owner
holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

author = fn profile, text, path, id ->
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
    Grounding.ordinary_resources(profile.token, holding, path, id, 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => path, "descriptor" => file}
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

  {:ok, lock} = AtRestRestep.lock(profile.token, cards.(profile), holding)

  staged_cards = cards.(profile)
  lock_read = AtRestRestep.read(staged_cards, holding, lock)

  %{phase: "prepared", turn: 0} =
    before = AtRestStorybooking.local(staged_cards, "A", lock_read, nil)

  nil = AtRestStorybooking.local(staged_cards, "B", lock_read, nil)
  nil = TheatreStanding.current_turn(staged_cards)

  sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
  {:ok, _} = AtRestRestep.sweep(profile.token, staged_cards, holding, lock, sweep)
  next = cards.(profile)
  %{"index" => 1} = TheatreStanding.current_turn(next)
  {:error, _} = AtRestRestep.sweep(profile.token, next, holding, lock, sweep)
  %{turn: turn, binding: material} = source = SameMaterialSource.read(next)
  %{phase: "acquired", turn: 1} = a = AtRestStorybooking.local(next, "A", nil, source)
  %{phase: "acquired", turn: 1} = b = AtRestStorybooking.local(next, "B", nil, source)
  ^a = AtRestStorybooking.local(next, "A", nil, source)
  keys = [:term, :order, :count, :road, :pocket, :address]
  true = Map.take(before, keys) == Map.take(a, keys)
  true = Map.take(a, keys) == Map.take(b, keys)
  %{cards: next, term: material.term, token: material.token, turn: turn, a: a, b: b}
end

{:ok, _} = author.(issuer, "My signed HERE and TWO", ["garden"], "garden-notes")
{:ok, _} =
  author.(approaching, "My independent signed HERE and TWO", ["garden", "plans"], "garden-log")

revision = FurnishingSurface.ordinary_proposal(cards.(issuer))["draftDigest"]
{:ok, _} =
  Fixture.event(issuer.token, "ordinary_station", %{
    "revision" => revision,
    "count" => 2,
    "predicate" => "seated",
    "branch" => "single",
    "effect" => "return"
  })
one = acquire.(issuer)
{:ok, _} = Fixture.appoint(issuer.token, one.cards)

for locality <- ~w(one two) do
  {:ok, read} = Grounding.rooming_fashion(approaching.token, holding, "read", nil)

  {:ok, _} =
    operate.(approaching, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
end

nil = TheatreStanding.current_turn(cards.(approaching))

{:ok, %{"frame" => originating_frame}} =
  Grounding.rooming_fashion(issuer.token, holding, "read", nil)

{:ok, %{"frame" => receiving_frame}} =
  Grounding.rooming_fashion(approaching.token, holding, "read", nil)

true = originating_frame["identity"] != receiving_frame["identity"]

profiles = %{origin: issuer, receiver: approaching, unrelated: other}

rows = fn ->
  Map.new(profiles, fn {label, profile} ->
    {label, Repo.get!(Standing, profile.owner, log: false)}
  end)
end

entering = rows.()
manifest = System.fetch_env!("PSM_CR182_FIXTURE")
directory = Path.dirname(manifest)

write = fn path, value ->
  tmp = path <> ".next"
  File.write!(tmp, Jason.encode!(value, pretty: true) <> "\n")
  File.chmod!(tmp, 0o600)
  File.rename!(tmp, path)
end

write.(manifest, %{
  names: Map.new(profiles, fn {label, profile} -> {label, profile.name} end),
  term: one.term,
  own_two_b: receiving_frame["two"]["pointB"],
  pin: one.turn["reciprocalSuccession"]["pinning"]
})

await = fn basename ->
  Enum.reduce_while(1..900, nil, fn _, _ ->
    if File.exists?(Path.join(directory, basename)) do
      {:halt, :ok}
    else
      Process.sleep(500)
      {:cont, nil}
    end
  end) || raise "Timed out waiting for " <> basename
end

lanes = fn row -> get_in(row.standing, ["lanes", "personal"]) end
await.("staged.json")
before = rows.()
true = entering.origin == before.origin and entering.unrelated == before.unrelated
initial = lanes.(entering.receiver)
staged = lanes.(before.receiver)
nil = TheatreStanding.current_turn(initial["cardMotor"])
nil = TheatreStanding.current_turn(staged["cardMotor"])
true = initial["isolatedExtent"] == staged["isolatedExtent"]
true = initial["folder"] == staged["folder"]
write.(Path.join(directory, "staging-confirmed.json"), %{
  before_sequence: initial["cardMotor"]["sequence"],
  after_sequence: staged["cardMotor"]["sequence"],
  material_turn: 0, unchanged_account: true
})

await.("browser.json")
after_rows = rows.()
true = before.unrelated == after_rows.unrelated

standing =
  Map.new([:origin, :receiver], fn label ->
    old = lanes.(before[label])
    new = lanes.(after_rows[label])
    true = old["cardMotor"] == new["cardMotor"]
    true = old["folder"] == new["folder"]
    true = old["isolatedExtent"] == new["isolatedExtent"]

    for {frame, room} <- old["roomingFashion"] do
      true = room["one"] == get_in(new, ["roomingFashion", frame, "one"])
      true = room["two"] == get_in(new, ["roomingFashion", frame, "two"])
    end

    turn = TheatreStanding.current_turn(new["cardMotor"])

    result = %{
      turn: (turn && turn["index"]) || 0,
      sequence: new["cardMotor"]["sequence"],
      pin: get_in(turn, ["reciprocalSuccession", "pinning"]),
      account:
        get_in(turn, ["reciprocalSuccession", "isolatedExtent"]) &&
          Map.take(turn["reciprocalSuccession"]["isolatedExtent"], ~w(opening issued remaining)),
      whole_motor_unchanged: true,
      saved_authored_records_unchanged: true
    }

    {label, result}
  end)

registration =
  Path.join(directory, "browser.json")
  |> File.read!()
  |> Jason.decode!()
  |> get_in(["receipt", "registration"])

receipts =
  lanes.(after_rows.receiver)["roomingFashion"]
  |> Map.values()
  |> Enum.flat_map(fn room -> Map.values(room["hailingReceipts"] || %{}) end)

[^registration] = receipts

write.(Path.join(directory, "database.json"), %{
  standing: standing,
  unrelated_row_unchanged: true,
  distinct_rooms: true,
  stored_hailing_reference_matches: true
})
