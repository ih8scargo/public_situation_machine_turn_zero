# External witness for the pinned clean Gobbs worktree. Launch only through
# scripts/thirtieth-at-rest.exs, separately in held and isolated synthetic modes.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  InauguralComingAboard,
  TheatreStanding
}

alias CR058HarborFixture, as: Fixture
{"e17d7153bb0215859971074b728389fa3e398f6c\n", 0} = System.cmd("git", ["rev-parse", "HEAD"])
"psm_thirtieth_restep_xxvi_" <> _ = db = Repo.config()[:database]
^db = System.fetch_env!("PSM_DEV_DATABASE")
nil = System.get_env("PSM_CR058_FIXTURE_FILE")
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
holding = "personal"
cards = fn p -> Grounding.diorama_standing(p.token).cards end
# CR130's ordinary author and saved-Pocketing operations.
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

profile = Fixture.profile()
sibling = Fixture.profile()
untouched = cards.(sibling)
{:error, _} = AtRestRestep.lock(profile.token, cards.(profile), holding)
{:ok, _} = author.(profile, "Line A · exact predecessor")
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
true = is_map(lock.pending)
true = lock.pending["pending"] == pending["id"]
true = AtRestRestep.synthetic?() == (System.fetch_env!("PSM_THIRTIETH_SYNTHETIC_RESTEP") == "1")
nil = lock_read.acquired
elected = lock_read.elected_line
{:ok, interp} = AtRestRestep.interpolation_read(staged_cards, holding, nil)
sweep = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}

step = fn ticket, params ->
  AtRestRestep.sweep(profile.token, staged_cards, holding, ticket, params)
end

room = fn -> Grounding.rooming_fashion(profile.token, holding, "read", nil) end
{:ok, _} = saved_before = room.()
altered = put_in(lock, [:command, "expected_elected_line", "plane", "center"], [0, 0, 0])

reversed =
  update_in(lock, [:command, "expected_elected_line", "plane", "corners"], &Enum.reverse/1)

perturbed =
  update_in(lock, [:command, "expected_elected_line", "plane", "corners"], fn [[x, y, z] | rest] ->
    [[x + 1.0e-12, y, z] | rest]
  end)

stale = put_in(lock, [:command, "expected_sequence"], staged_cards["sequence"] - 1)

for {ticket, change} <- [
      {lock, %{"face" => "B"}},
      {lock, %{"toward" => [300, -54]}},
      {lock, %{"toward" => [300, 1]}},
      {lock, %{"token" => "wrong"}},
      {reversed, %{}},
      {perturbed, %{}},
      {stale, %{}},
      {altered, %{}}
    ] do
  {:error, _} = step.(ticket, Map.merge(sweep, change))
  ^staged_cards = cards.(profile)
  ^saved_before = room.()
end

if AtRestRestep.synthetic?() do
  {:error, _} = AtRestRestep.sweep(sibling.token, untouched, holding, lock, sweep)
  ^untouched = cards.(sibling)
  {:error, _} = step.(put_in(lock, [:pending, "pending"], "other"), sweep)
  ^staged_cards = cards.(profile)
  ^saved_before = room.()
  {:ok, _} = step.(lock, sweep)
  next = cards.(profile)
  got = AtRestRestep.read(next, holding, nil).acquired
  1 = got.turn
  true = next["sequence"] == staged_cards["sequence"] + 1
  true = got.signed_corners == elected.charts
  true = got.plane == lock_read.prepared.plane
  true = got.draft_revision == elected.draft_revision
  true = got.pocket == elected.pocket and got.address == elected.address
  saved_after = room.()
  {:ok, consumed} = saved_after
  nil = consumed["record"]["pending"]
  nil = consumed["record"]["election"]
  true = got.saved_rooming["authoredRevision"] == elected.draft_revision
  true = got.saved_rooming["predecessor"]["turn"] == elected.preceding
  {:error, _} = AtRestRestep.sweep(profile.token, next, holding, lock, sweep)
  ^next = cards.(profile)
  ^saved_after = room.()
  pointer = got.groundward["pointer"]
  true = lock_read.prepared.groundward["pointer"] == pointer
  true = Map.take(got.saved_rooming, Map.keys(lock.pending)) == lock.pending
  true = got.tail == lock_read.prepared.tail
  true = got.reservation == lock_read.prepared.reservation
  true = got.authored_origin["folderPath"] == elected.source["path"]
  true = got.authored_origin["descriptor"]["id"] == elected.source["descriptor"]["id"]
  true = got.authored_origin["descriptor"]["revision"] == elected.source["descriptor"]["revision"]
  true = is_binary(got.authored_origin["ownerScope"])
  true = got.saved_rooming["receiver"] == elected.pocket
  true = got.saved_rooming["address"] == elected.address
  true = interp.purchasing.contact
  nil = got.budget.stringing.issued
  nil = got.budget.chaining.used
  nil = interp.resolutioning.supported_accommodation
  nil = pointer["pointerInterval"]
  nil = pointer["interimTail"]
  nil = pointer["preparedSeventh"]

  for face <- ~w(A B) do
    loom =
      PublicSituationMachineTurnZero.Architecture.GroundwardUpstanding.weaving(
        staged_cards,
        lock_read,
        face
      ).loom

    nil = loom.pointer.fitted_segment_pinning
    nil = loom.pointer.exact_file_wall_crossing
  end

  true = got.budget.term == got.draft_revision

  true =
    got.pointingable["point"] == got.tail["point"] and
      got.tail["point"] == interp.charts["A"].incidence

  true = got.pointingable["axis"] == List.last(got.plane["basis"])
  true = got.marks["count"] == pointer["cubicalReservation"]["extent"]
  true = got.reservation["registration"] == elected.road
  true = got.reservation["interval"] == interp.road["interval"]

  report = %{
    build: "e17d7153bb0215859971074b728389fa3e398f6c",
    before: Map.take(elected, [:charts, :preceding, :pocket, :address, :draft_revision]),
    expected_plane: lock_read.prepared.plane,
    after:
      Map.take(got, [
        :turn,
        :plane,
        :reservation,
        :signed_corners,
        :draft_revision,
        :pocket,
        :address
      ]),
    sequence: [staged_cards["sequence"], next["sequence"]],
    resolution: interp.resolutioning,
    charts: Map.new(interp.charts, fn {k, v} -> {k, Map.drop(v, [:conditional_landing])} end),
    road: interp.road,
    term: got.budget.term,
    marks: got.marks["count"],
    pointer: Map.take(pointer, ~w(status cubicalReservation)),
    pointing: Map.take(got.pointingable, ~w(point axis basis)),
    source: Map.take(elected.source["descriptor"], ~w(id revision)),
    path: elected.source["path"]
  }

  File.write!(System.fetch_env!("XXVI_OUT"), Jason.encode!(report, pretty: true) <> "\n")
else
  {:error, why} = step.(lock, sweep)
  ^staged_cards = cards.(profile)
  ^saved_before = room.()
  true = String.contains?(why, "HELD")
  IO.puts(why)
end

^untouched = cards.(sibling)
IO.puts("XXVI verified")
