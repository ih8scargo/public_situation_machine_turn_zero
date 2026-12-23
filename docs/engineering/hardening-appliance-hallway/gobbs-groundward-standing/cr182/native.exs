alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  FurnishingSurface,
  FurnishingSurface,
  InauguralComingAboard,
  OperativeAtRest,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr182_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_CONTINUING_PORT"))
scratch = System.fetch_env!("GOBBS_CONTINUING_SCRATCH")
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

holding = "personal"
a = Fixture.profile()
b = Fixture.profile()
foreign = Fixture.profile()
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
turn = fn profile -> TheatreStanding.current_turn(cards.(profile)) end
index = fn profile -> (turn.(profile) || %{})["index"] || 0 end

guard = fn profile ->
  {:ok, state} = Grounding.read(profile.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

exchange = fn profile, action, fields ->
  Grounding.harbor_exchange(
    profile.token,
    holding,
    guard.(profile),
    action,
    Map.put(fields, "purpose", "harbor-regard")
  )
end

room = fn profile ->
  {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)
  read
end

operation = fn profile, action, fields ->
  r = room.(profile)

  Grounding.rooming_operation(
    profile.token,
    :ft,
    holding,
    nil,
    Map.merge(
      %{"action" => action, "frame" => r["frame"]["identity"], "expected" => r["revision"]},
      fields
    )
  )
end

place = fn profile ->
  native = cards.(profile)

  {:ok, prospect} =
    InauguralComingAboard.successor_prospect(
      native,
      Map.merge(
        InauguralComingAboard.successor_candidate(native),
        %{"address" => [0, 0], "placement" => "from-within"}
      )
    )

  {:ok, _} =
    Fixture.event(profile.token, "inaugural_successor", %{
      "lock" => prospect,
      "face" => "A",
      "expected_sequence" => native["sequence"],
      "expected_holding" => holding
    })
end

prepare = fn profile, text ->
  current = index.(profile)

  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => Integer.to_string(current),
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })

  {:ok, _} =
    AtRestRestep.regard(
      profile.token,
      cards.(profile),
      holding,
      if(current == 0, do: 9, else: 17)
    )

  plan = FurnishingSurface.ordinary_proposal(cards.(profile))

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_square", %{"index" => 3, "bearing" => plan["bearing"]})

  for locality <- ~w(one two) do
    {:ok, _} =
      operation.(profile, "save", %{
        "locality" => locality,
        "digest" => room.(profile)["stringRevision"]
      })
  end

  ^current = index.(profile)
  room.(profile)
end

acquire = fn profile ->
  current = index.(profile)
  prior = turn.(profile)

  {:ok, staged} =
    operation.(profile, "pending", %{
      "locality" => "two",
      "draft" => room.(profile)["record"]["two"]["id"]
    })

  head = staged["record"]["pending"]
  true = is_map(head["headComputation"])
  true = is_nil(staged["record"]["election"])
  ^current = index.(profile)

  {:ok, elected} =
    operation.(profile, "elect", %{
      "pending" => head["id"],
      "receiver" => head["preparedReceiver"]
    })

  tail = elected["record"]["election"]["tailComputation"]
  true = tail["headComparison"] == head["headComputation"]["comparisonReceipt"]
  ^current = index.(profile)
  {:ok, lock} = AtRestRestep.lock(profile.token, cards.(profile), holding)
  swipe = %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
  {:ok, _} = AtRestRestep.sweep(profile.token, cards.(profile), holding, lock, swipe)
  result = turn.(profile)
  true = result["index"] == current + 1
  receipt = result["reciprocalSuccession"]

  true =
    receipt["headTail"]["predecessor"] == get_in(prior, ~w(reciprocalSuccession headTail result))

  true =
    receipt["headTail"]["head"]["projected"]["toward"] == receipt["headTail"]["tail"]["point"]

  %{"issued" => 1, "remaining" => balance} = receipt["isolatedExtent"]
  true = balance == 1 - current
  saved = row.(profile)
  {:error, _} = AtRestRestep.sweep(profile.token, cards.(profile), holding, lock, swipe)
  ^saved = row.(profile)

  %{
    turn: result["index"],
    prior: current,
    xt: receipt["firstXt"],
    pin: receipt["pinning"],
    head_tail: receipt["headTail"],
    balance: balance,
    replay_refused: true
  }
end

invite = fn from, toward ->
  request = %{"kind" => "acquired", "chart" => "A"}
  {:ok, %{harbor: own}} = exchange.(from, "own", request)

  selection =
    Map.merge(request, %{
      "binding" => own.source,
      "occasion" => own.occasion,
      "bearing" => "provision",
      "start" => 3,
      "count" => 8
    })

  {:ok, %{guard: guard}} = exchange.(from, "inquire", selection)
  {:ok, %{harbor: selected}} = exchange.(from, "fashion", Map.put(selection, "guard", guard))

  offer =
    Map.merge(selection, %{
      "binding" => selected.source,
      "occasion" => selected.occasion,
      "includeSection" => true,
      "pupil" => toward.name
    })

  {:ok, %{guard: guard}} = exchange.(from, "prepare", offer)
  {:ok, %{invitation: invitation}} = exchange.(from, "hail", Map.put(offer, "guard", guard))
  invitation
end

receive_hailing = fn from, recipient, invitation ->
  before = {cards.(from), cards.(recipient), row.(foreign)}
  packet = %{"invitation" => invitation}
  {:error, :unauthorized_pathway} = exchange.(foreign, "metadata", packet)

  {:ok, %{review: review, guard: current, receipt: nil}} =
    exchange.(recipient, "metadata", packet)

  true = review.turn == index.(recipient)

  {:error, _} =
    exchange.(
      recipient,
      "respond",
      Map.merge(packet, %{"answer" => "receive-hailing", "guard" => :stale})
    )

  {:ok, %{receipt: receipt}} =
    exchange.(
      recipient,
      "respond",
      Map.merge(packet, %{"answer" => "receive-hailing", "guard" => current})
    )

  {:ok, %{receipt: ^receipt}} = exchange.(recipient, "metadata", packet)
  ^before = {cards.(from), cards.(recipient), row.(foreign)}
  true = receipt.projected_hailing == review.projected_hailing
  true = receipt.projected_hailing.toward.rooming != receipt.projected_hailing.from.rooming
  true = receipt.issuing.turn == index.(from) and receipt.receiving.turn == index.(recipient)

  %{
    issuing: receipt.issuing.turn,
    receiving: receipt.receiving.turn,
    registration: receipt.registration,
    projected_hailing: receipt.projected_hailing,
    preparation: review.prepared_receiver,
    finite_following: receipt.optical_approach.finite_following,
    receiving_gap: receipt.receiving_gap,
    selectioning: receipt.selectioning,
    reseating: Map.take(receipt[:reseating] || %{}, [:reference, :office]),
    seam:
      Map.take(receipt[:seam_accounts] || %{}, [
        :stopping,
        :actual_tail_pinning,
        :authored_what_for
      ])
  }
end

place.(a)
place.(b)
prepare.(a, "A repeated A · same File")
prepare.(b, "B distinct File B · at zero")
a_one = acquire.(a)
{:ok, _} = Fixture.appoint(a.token, cards.(a))
zero_invitation = invite.(a, b)
zero = receive_hailing.(a, b, zero_invitation)

b_one = acquire.(b)
{:ok, _} = Fixture.appoint(b.token, cards.(b))
{:error, _} = exchange.(b, "metadata", %{"invitation" => zero_invitation})
prepare.(a, "A continuing independently at one")
prepare.(b, "B continuing independently at one")

reverse_invitation = invite.(b, a)
one_reverse = receive_hailing.(b, a, reverse_invitation)
one_invitation = invite.(a, b)
one_forward = receive_hailing.(a, b, one_invitation)

b_two = acquire.(b)
{:error, _} = exchange.(b, "metadata", %{"invitation" => one_invitation})
prepare.(b, "B current signed saved TWO after the second acquisition")
two_invitation = invite.(a, b)
two = receive_hailing.(a, b, two_invitation)

a_file = row.(a)
b_file = row.(b)
[1, 2] = [index.(a), index.(b)]

write = fn file, payload ->
  target = Path.join(scratch, file)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

write.("browser-fixture.json", %{
  name: b.name,
  invitation: two_invitation,
  registration: two.registration,
  build: build
})

done = Path.join(scratch, "browser-done.json")

browser =
  Enum.reduce_while(1..900, nil, fn _, _ ->
    case File.read(done) do
      {:ok, encoded} ->
        {:halt, Jason.decode!(encoded)}

      {:error, :enoent} ->
        Process.sleep(300)
        {:cont, nil}
    end
  end)

%{"turn" => 2, "equal" => true} = browser
^a_file = row.(a)
^b_file = row.(b)

write.("evidence.json", %{
  build: build,
  same_two_owners: true,
  acquisitions: %{a: [a_one], b: [b_one, b_two]},
  readings: [zero, one_reverse, one_forward, two],
  native_hailing_invariance: true,
  exact_connected_reload: browser
})
