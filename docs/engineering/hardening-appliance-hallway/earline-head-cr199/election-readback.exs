alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  FurnishingSurface,
  ResoundingReadiness,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.Standing
"psm_thirtieth_restep_gobbs_bars_yt_earline_cr199_control" = Repo.config()[:database]
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
scratch = System.fetch_env!("EARLINE_CR199_SCRATCH")
path = &Path.join(scratch, &1)
holding = "personal"
cards = &Grounding.diorama_standing(&1.token).cards
row = &Repo.get!(Standing, &1.owner, log: false)
index = fn state -> (TheatreStanding.current_turn(state) || %{})["index"] || 0 end
control = CR058HarborFixture.profile()
control_before = row.(control)
# Use the native standalone synthetic preparation for the single election control.
issuer = CR058HarborFixture.profile()
token = issuer.token
read_cards = fn -> cards.(issuer) end
previous = read_cards.()
0 = index.(previous)
door = PublicSituationMachineTurnZero.Architecture.InauguralComingAboard
binding = door.successor_candidate(previous)

{:ok, prospect} =
  door.successor_prospect(
    previous,
    Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
  )

{:ok, _} =
  CR058HarborFixture.event(token, "inaugural_successor", %{
    "lock" => prospect,
    "face" => "A",
    "expected_sequence" => previous["sequence"],
    "expected_holding" => holding
  })

{:ok, _, file} = Grounding.ordinary_resources(token, holding, ["garden"], "garden-notes", 0)

{:ok, _} =
  CR058HarborFixture.event(token, "ordinary_text", %{
    "turn" => "0",
    "text" => "Standing A",
    "draft_source" => %{"path" => ["garden"], "descriptor" => file}
  })

prepared = read_cards.()

guard_proof = %{
  working_door: FurnishingSurface.ordinary_proposal(prepared)["workingTable"]["door"],
  current_locality: get_in(prepared, ["native", "A", "locality"]),
  seated: PublicSituationMachineTurnZero.Architecture.SeatEqualization.read(prepared)["taken"]
}

{:ok, _} = AtRestRestep.regard(token, prepared, holding, 9)

room = fn action, fields ->
  {:ok, current} = Grounding.rooming_fashion(token, holding, "read", nil)

  Grounding.rooming_operation(
    token,
    :ft,
    holding,
    nil,
    Map.merge(
      %{
        "action" => action,
        "frame" => current["frame"]["identity"],
        "expected" => current["revision"]
      },
      fields
    )
  )
end

for locality <- ~w(one two) do
  {:ok, current} = Grounding.rooming_fashion(token, holding, "read", nil)
  {:ok, _} = room.("save", %{"locality" => locality, "digest" => current["stringRevision"]})
end

{:ok, saved} = Grounding.rooming_fashion(token, holding, "read", nil)
{:ok, staged} = room.("pending", %{"locality" => "two", "draft" => saved["record"]["two"]["id"]})
pending = staged["record"]["pending"]

{:ok, _} =
  room.("elect", %{"pending" => pending["id"], "receiver" => pending["preparedReceiver"]})

{:ok, lock} = AtRestRestep.lock(token, read_cards.(), holding)
before_sweep = row.(issuer)
base = %{"token" => lock.token, "face" => "A"}

{:error, reverse} =
  AtRestRestep.sweep(
    token,
    read_cards.(),
    holding,
    lock,
    Map.merge(base, %{"from" => [300, 54], "toward" => [300, 0]})
  )

^before_sweep = row.(issuer)

{:ok, _} =
  AtRestRestep.sweep(
    token,
    read_cards.(),
    holding,
    lock,
    Map.merge(base, %{"from" => [300, 0], "toward" => [300, 54]})
  )

current = read_cards.()
1 = index.(current)
after_sweep = row.(issuer)

{:error, duplicate} =
  AtRestRestep.sweep(
    token,
    current,
    holding,
    lock,
    Map.merge(base, %{"from" => [300, 0], "toward" => [300, 54]})
  )

^after_sweep = row.(issuer)
^control_before = row.(control)
turn = TheatreStanding.current_turn(current)
receipt = turn["reciprocalSuccession"]
cupping = ResoundingReadiness.cupping(current, 1)
nil = cupping.qualified_resounding
nil = cupping.operative_tone
nil = cupping.observationing_bell

out = %{
  build: System.fetch_env!("THIRTIETH_EXPECT_BUILD"),
  isolated: true,
  before: 0,
  after: 1,
  reverse_refused: reverse,
  duplicate_refused: duplicate,
  control_exact: true,
  source_entry: guard_proof,
  receipt: Map.take(receipt, ~w(turn material revision aperture headTail needles)),
  consequent_netting: receipt["netting"],
  cupping: %{count: length(cupping.retained), qualified: nil, tone: nil, bell: nil}
}

File.write!(path.("single-election.json"), Jason.encode!(out, pretty: true))
