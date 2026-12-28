# Loopback-only disposable replay of the ordinary Card writer and /02 receiver ticket.
alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  FurnishingSurface,
  InauguralComingAboard,
  TheatreStanding
}

"psm_thirtieth_restep_gobbs_bars_yt_cr249_" <> _ = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_DEV_DATABASE")
true = AtRestRestep.synthetic?()
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

scratch = System.fetch_env!("PSM_CR249_B04_SCRATCH")
holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
turn = fn profile -> TheatreStanding.current_turn(cards.(profile)) end
index = fn profile -> (turn.(profile) || %{})["index"] || 0 end

authorize = fn profile ->
  {:ok, token} =
    CoStewardingProfile.authenticate(profile.name, "synthetic-private-passphrase",
      preserve_standing: true
    )

  %{profile | token: token}
end

write = fn name, value ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(value))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

await = fn name ->
  until = System.monotonic_time(:second) + 120
  target = Path.join(scratch, name)

  Stream.repeatedly(fn ->
    if System.monotonic_time(:second) > until, do: raise("No browser acknowledgment for " <> name)
    if File.exists?(target), do: :ready, else: Process.sleep(100)
  end)
  |> Enum.find(&(&1 == :ready))
end

room = fn profile ->
  {:ok, value} = Grounding.rooming_fashion(profile.token, holding, "read", nil)
  value
end

operate = fn profile, action, fields ->
  value = room.(profile)

  Grounding.rooming_operation(
    profile.token,
    :ft,
    holding,
    nil,
    Map.merge(
      %{
        "action" => action,
        "frame" => value["frame"]["identity"],
        "expected" => value["revision"]
      },
      fields
    )
  )
end

place = fn profile ->
  native = cards.(profile)

  {:ok, lock} =
    InauguralComingAboard.successor_prospect(
      native,
      Map.merge(InauguralComingAboard.successor_candidate(native), %{
        "address" => [0, 0],
        "placement" => "from-within"
      })
    )

  {:ok, _} =
    Fixture.event(profile.token, "inaugural_successor", %{
      "lock" => lock,
      "face" => "A",
      "expected_sequence" => native["sequence"],
      "expected_holding" => holding
    })
end

prepare = fn profile, current ->
  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => to_string(current),
      "text" => "B04 disposable registration #{current + 1}",
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })

  {:ok, _} =
    AtRestRestep.regard(
      profile.token,
      cards.(profile),
      holding,
      if(current == 0, do: 9, else: 17)
    )

  proposal = FurnishingSurface.ordinary_proposal(cards.(profile))

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_square", %{
      "index" => 3,
      "bearing" => proposal["bearing"]
    })

  for locality <- ~w(one two) do
    {:ok, _} =
      operate.(profile, "save", %{
        "locality" => locality,
        "digest" => room.(profile)["stringRevision"]
      })
  end

  {:ok, staged} =
    operate.(profile, "pending", %{
      "locality" => "two",
      "draft" => room.(profile)["record"]["two"]["id"]
    })

  pending = staged["record"]["pending"]

  {:error, _} =
    operate.(profile, "elect", %{"pending" => "stale", "receiver" => pending["preparedReceiver"]})

  {:ok, _} =
    operate.(profile, "elect", %{
      "pending" => pending["id"],
      "receiver" => pending["preparedReceiver"]
    })

  ^current = index.(profile)
end

acquire = fn profile, foreign, current ->
  before = turn.(profile)
  before_foreign = cards.(foreign)
  {:ok, lock} = AtRestRestep.lock(profile.token, cards.(profile), holding)
  swipe = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 360]}
  {:error, _} = AtRestRestep.sweep(foreign.token, cards.(foreign), holding, lock, swipe)

  {:error, _} =
    AtRestRestep.sweep(profile.token, cards.(profile), holding, lock, %{swipe | "face" => "B"})

  ^current = index.(profile)
  {:ok, _} = AtRestRestep.sweep(profile.token, cards.(profile), holding, lock, swipe)
  acquired = turn.(profile)
  true = acquired["index"] == current + 1
  receipt = acquired["reciprocalSuccession"]

  true =
    receipt["headTail"]["predecessor"] == get_in(before, ~w(reciprocalSuccession headTail result))

  true =
    receipt["headTail"]["head"]["projected"]["toward"] == receipt["headTail"]["tail"]["point"]

  true = receipt["isolatedExtent"]["remaining"] == 1 - current
  {:error, _} = AtRestRestep.sweep(profile.token, cards.(profile), holding, lock, swipe)
  ^acquired = turn.(profile)
  ^before_foreign = cards.(foreign)

  %{
    receipt: receipt["tailLink"]["current"],
    predecessor: receipt["tailLink"]["prior"],
    term: receipt["revision"],
    material: receipt["material"],
    file: receipt["authoredOrigin"]["descriptor"]["id"],
    plane: acquired["plane"],
    road: receipt["road"]["registration"],
    head: receipt["headTail"]["head"]["projected"]["toward"],
    tail: receipt["headTail"]["tail"]["point"],
    remaining: receipt["isolatedExtent"]["remaining"],
    duplicate_refused: true,
    wrong_owner_refused: true,
    wrong_face_refused: true,
    stale_election_refused: true
  }
end

profiles = Enum.map(~w(A B), fn chart -> {chart, Fixture.profile()} end)
for {_, profile} <- profiles, do: place.(profile)

write.(
  "manifest.json",
  Enum.map(profiles, fn {chart, profile} -> %{chart: chart, profile: profile.name} end)
)

for {chart, profile} <- profiles do
  {_, foreign} = Enum.find(profiles, fn {other, _} -> other != chart end)
  await.(chart <> "-0-seen")

  for current <- 0..1 do
    prepare.(authorize.(profile), current)
    step = chart <> "-" <> to_string(current + 1)
    write.(step <> "-prepared.json", %{turn: current})
    await.(step <> "-prepared-seen")
    write.(step <> "-acquired.json", acquire.(authorize.(profile), authorize.(foreign), current))
    await.(step <> "-acquired-seen")
  end
end
