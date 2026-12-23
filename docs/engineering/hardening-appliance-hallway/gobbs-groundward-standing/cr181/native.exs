alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestStorybooking,
  SameMaterialSource,
  InauguralComingAboard,
  OperativeAtRest,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr181_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_HAIL_PORT"))
scratch = System.fetch_env!("GOBBS_HAIL_SCRATCH")
true = Path.type(scratch) == :absolute and File.dir?(scratch)
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
File.mkdir_p!(System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT"))
System.delete_env("PSM_CR058_FIXTURE_FILE")

{:ok, _} = Application.ensure_all_started(:crypto)

Application.put_env(app, :private_machine,
  database: database,
  port: port,
  build: build,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2,
  operative_stock: OperativeAtRest.prepare(build)
)

Application.put_env(
  app,
  Endpoint,
  Keyword.merge(Application.get_env(app, Endpoint),
    server: true,
    watchers: [],
    code_reloader: false,
    http: [ip: {127, 0, 0, 1}, port: port],
    url: [host: "127.0.0.1", port: port],
    check_origin: ["http://127.0.0.1:#{port}"]
  )
)

{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]
true = AtRestRestep.synthetic?()

Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

issuer = Fixture.profile()
approaching = Fixture.profile()
true = issuer.owner != approaching.owner
holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

expected = fn profile ->
  {:ok, state} = Grounding.read(profile.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

exchange = fn profile, action, input ->
  Grounding.harbor_exchange(
    profile.token,
    holding,
    expected.(profile),
    action,
    Map.put_new(input, "purpose", "harbor-regard")
  )
end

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

{:ok, unstarted} = Grounding.rooming_fashion(approaching.token, holding, "read", nil)
%{"head" => first_zero, "tail" => second_zero} = unstarted["projectioning"]["reservedZeros"]
"reserved" = first_zero["standing"]
"reserved" = second_zero["standing"]
true = first_zero["identity"] != second_zero["identity"]
nil = second_zero["reference"]["actualPinning"]
nil = unstarted["record"]["two"]

{:ok, _} = author.(issuer, "A repeated A · same File")
{:ok, _} = author.(approaching, "B distinct File B")
one = acquire.(issuer)
{:ok, _} = Fixture.appoint(issuer.token, one.cards)

nil = TheatreStanding.current_turn(cards.(approaching))

{:ok, %{receipts: []}} =
  Grounding.situation_pathway(approaching.token, holding, expected.(approaching), "read", %{})

request = %{"kind" => "acquired", "chart" => "A"}
{:ok, %{harbor: own}} = exchange.(issuer, "own", request)
nil = own.selected
nil = own.offices

selection =
  Map.merge(request, %{
    "binding" => own.source,
    "occasion" => nil,
    "bearing" => "provision",
    "start" => 3,
    "count" => 8
  })

{:ok, %{guard: guard}} = exchange.(issuer, "inquire", selection)
{:ok, %{harbor: selected}} = exchange.(issuer, "fashion", Map.put(selection, "guard", guard))
"repeated" = selected.selected.particular
true = selected.offices["eye"].area > 0
nil = selected.offices["light"]
nil = selected.support.attachment
nil = selected.support.second_pocket_contact
{:ok, %{harbor: reflected}} = exchange.(issuer, "own", %{request | "chart" => "B"})
true = selected.support.selected_section == reflected.support.selected_section
true = selected.offices["eye"].polygon == reflected.offices["eye"].polygon

offer =
  Map.merge(request, %{
    "binding" => selected.source,
    "occasion" => selected.occasion,
    "includeSection" => true,
    "pupil" => approaching.name
  })

{:ok, %{guard: grant_guard, preview: preview}} = exchange.(issuer, "prepare", offer)
{:ok, %{invitation: invitation}} = exchange.(issuer, "hail", Map.put(offer, "guard", grant_guard))

{:ok, %{metadata: ^preview, visitor: %{chart: "B"}, order: ["light", "eye"]} = unsolicited} =
  exchange.(approaching, "metadata", %{"invitation" => invitation})

nil = unsolicited.review

{:error, _} =
  exchange.(approaching, "respond", %{
    "answer" => "receive-hailing",
    "invitation" => invitation,
    "guard" => unsolicited.guard
  })

nil = TheatreStanding.current_turn(cards.(approaching))

{:ok, %{receipts: []}} =
  Grounding.situation_pathway(approaching.token, holding, expected.(approaching), "read", %{})

p = approaching

for locality <- ~w(one two) do
  {:ok, read} = Grounding.rooming_fashion(p.token, holding, "read", nil)
  {:ok, _} = operate.(p, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
end

{:ok, reply} = exchange.(p, "metadata", %{"invitation" => invitation})
true = reply.includesSection
%{review: %{standing: prepared_standing}, receipt: nil, hailingReceived: false} = reply
%{readiness: %{turn: 0}, furnished: %{turn: 1, hailing: "awaiting election"}} = prepared_standing
%{standing: "held", turn: nil, tail_pinning: nil} = prepared_standing.acquisition

{:error, _} =
  exchange.(p, "respond", %{
    "answer" => "receive-hailing",
    "invitation" => invitation,
    "guard" => unsolicited.guard
  })

b_ready = cards.(p)

foreign = Fixture.profile()
{:error, :unauthorized_pathway} = exchange.(foreign, "metadata", %{"invitation" => invitation})

snapshot = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
before = {snapshot.(issuer), snapshot.(p), snapshot.(foreign)}
issuer_cards = cards.(issuer)
foreign_cards = cards.(foreign)
projected = reply.review.projected_hailing
true = projected.from.rooming != projected.toward.rooming
"TENTH · addressed Hailing" = projected.toward.office
"own TWO" = projected.toward.regarding_from

write = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

write.("browser-fixture.json", %{
  name: p.name,
  invitation: invitation,
  projected: projected,
  build: build
})

done = Path.join(scratch, "browser-done.json")

result =
  Enum.reduce_while(1..900, nil, fn _, _ ->
    case File.read(done) do
      {:ok, encoded} ->
        {:halt, Jason.decode!(encoded)}

      {:error, :enoent} ->
        Process.sleep(300)
        {:cont, nil}
    end
  end)

%{"receipt" => receipt, "after_reload" => true} = result
true = receipt["registration"] == projected.registration
true = receipt["projected_hailing"]["registration"] == projected.registration
nil = receipt["optical_approach"]["finite_following"]["common_forward_point"]
true = receipt["optical_approach"]["finite_following"]["screen"] == receipt["receiving"]["screen"]
issuer_after = snapshot.(issuer)
receiver_after = snapshot.(p)
{_, _, before_foreign} = before
^before_foreign = snapshot.(foreign)

stored_receipts = fn row ->
  row.standing["lanes"][row.standing["scope"]]["roomingFashion"]
  |> Map.values()
  |> Enum.flat_map(fn saved -> Map.values(saved["hailingReceipts"] || %{}) end)
end

[] = stored_receipts.(elem(before, 1))
[accepted] = stored_receipts.(receiver_after)
true = accepted == projected.registration

saved_turn = fn row ->
  row.standing["lanes"][row.standing["scope"]]["cardMotor"]
end

^issuer_cards = saved_turn.(issuer_after)
^b_ready = saved_turn.(receiver_after)
^foreign_cards = saved_turn.(before_foreign)

for {initial, final} <- [{elem(before, 0), issuer_after}, {elem(before, 1), receiver_after}] do
  scope = initial.standing["scope"]

  true =
    get_in(initial.standing, ["lanes", scope, "isolatedExtent"]) ==
      get_in(final.standing, ["lanes", scope, "isolatedExtent"])
end

write.("evidence.json", %{
  build: build,
  projected_hailing: projected,
  finite_following: receipt["optical_approach"]["finite_following"],
  correspondence: receipt["correspondence"],
  furnished_and_receiving_turns: [1, 0],
  foreign_standing_equal: true,
  saved_hailing_reference: accepted,
  native_stale_guard_refused: true,
  card_motors_and_debits_equal: true,
  browser: Map.delete(result, "receipt")
})
