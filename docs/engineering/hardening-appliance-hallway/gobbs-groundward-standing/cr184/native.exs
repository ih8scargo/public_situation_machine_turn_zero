alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  InauguralComingAboard,
  OperativeAtRest,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr184_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_DIRECTIONS_PORT"))
scratch = System.fetch_env!("GOBBS_DIRECTIONS_SCRATCH")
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
profiles = Map.new([:a, :b, :foreign], &{&1, Fixture.profile()})
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end

rooming = fn profile, action, fields ->
  {:ok, room} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  Grounding.rooming_operation(
    profile.token,
    :ft,
    holding,
    nil,
    Map.merge(
      %{"action" => action, "frame" => room["frame"]["identity"], "expected" => room["revision"]},
      fields
    )
  )
end

acquire = fn profile, text ->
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

  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })

  {:ok, _} = AtRestRestep.regard(profile.token, cards.(profile), holding, 9)

  for locality <- ~w(one two) do
    {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

    {:ok, _} =
      rooming.(profile, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
  end

  {:ok, saved} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  {:ok, staged} =
    rooming.(profile, "pending", %{"locality" => "two", "draft" => saved["record"]["two"]["id"]})

  pending = staged["record"]["pending"]

  {:ok, elected} =
    rooming.(profile, "elect", %{
      "pending" => pending["id"],
      "receiver" => pending["preparedReceiver"]
    })

  true =
    elected["record"]["election"]["tailComputation"]["headComparison"] ==
      pending["headComputation"]["comparisonReceipt"]

  {:ok, lock} = AtRestRestep.lock(profile.token, cards.(profile), holding)

  {:ok, _} =
    AtRestRestep.sweep(profile.token, cards.(profile), holding, lock, %{
      "token" => lock.token,
      "face" => "A",
      "from" => [300, 0],
      "toward" => [300, 54]
    })

  %{"index" => 1, "ship" => ^holding} = TheatreStanding.current_turn(cards.(profile))
end

a = profiles.a
b = profiles.b
foreign = profiles.foreign
issued_a = acquire.(a, "Inspect the registered finite Gate and retain its stop.")

issued_b =
  acquire.(b, "The finite Gate was inspected. The stop remains at its registered address.")

before_cards = {cards.(a), cards.(b), cards.(foreign)}
before_foreign = row.(foreign)

guard = fn profile ->
  {:ok, state} = Grounding.read(profile.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

pathway = fn profile, action, fields ->
  Grounding.situation_pathway(profile.token, holding, guard.(profile), action, fields)
end

offer = fn from, toward ->
  fields = %{
    "pupil" => toward.name,
    "purpose" => "situation-pathway",
    "acquired" => true,
    "paired" => true
  }

  {:ok, %{prepared: prepared}} = pathway.(from, "preview", fields)

  {:ok, %{invitation: invitation}} =
    pathway.(from, "offer", Map.put(fields, "prepared", prepared))

  invitation
end

region = fn from, toward ->
  pathway.(from, "region", %{"pupil" => toward.name, "purpose" => "paired-eighth"})
end

revoked = offer.(a, b)
{:ok, %{revoked: true}} = pathway.(a, "revoke", %{"invitation" => revoked})
{:error, :unauthorized_pathway} = pathway.(b, "receive", %{"invitation" => revoked})
ab_grant = offer.(a, b)
{:error, :unauthorized_pathway} = pathway.(foreign, "receive", %{"invitation" => ab_grant})

{:error, :unauthorized_pathway} =
  Grounding.situation_pathway(b.token, "work", guard.(b), "receive", %{"invitation" => ab_grant})

{:error, :unauthorized_pathway} =
  Grounding.situation_pathway(b.token, holding, ["personal", -1, -1], "receive", %{
    "invitation" => ab_grant
  })

{:ok, %{received: ab}} = pathway.(b, "receive", %{"invitation" => ab_grant})
{:error, :unauthorized_pathway} = pathway.(b, "receive", %{"invitation" => ab_grant})
{:error, :unauthorized_pathway} = region.(a, b)
ba_grant = offer.(b, a)
{:ok, %{received: ba}} = pathway.(a, "receive", %{"invitation" => ba_grant})

{:ok, %{tuple_ships: from_a}} = region.(a, b)
{:ok, %{tuple_ships: from_b}} = region.(b, a)
{:error, :unauthorized_pathway} = region.(foreign, a)

true =
  from_a.id == from_b.id and from_a.outward == from_b.inward and from_a.inward == from_b.outward

true = from_a.outward.from == from_a.inward.toward and from_a.outward.toward == from_a.inward.from
true = ab["id"] == from_a.outward.receipt and ba["id"] == from_a.inward.receipt
true = ab["text"] != ba["text"]
true = from_a.outward.term == issued_a["reciprocalSuccession"]["revision"]
true = from_a.inward.term == issued_b["reciprocalSuccession"]["revision"]
^before_cards = {cards.(a), cards.(b), cards.(foreign)}
^before_foreign = row.(foreign)

motor = fn profile, peer, chart, ordinal, extra ->
  pathway.(profile, "region", %{
    "pupil" => peer.name,
    "purpose" => "paired-eighth",
    "motor" => Map.merge(%{"chart" => chart, "ordinal" => ordinal}, extra)
  })
end

rows_for = fn profile, peer, pair ->
  {:ok, %{motor: %{resolution: %{refusal: _}}}} = motor.(profile, peer, "A", 2, %{})
  {:ok, %{motor: %{refusal: _}}} = motor.(profile, peer, "C", 6, %{})
  {:ok, %{motor: %{refusal: _}}} = motor.(profile, peer, "A", 6, %{"direction" => "B"})

  {:ok, %{motor: %{refusal: _}}} =
    motor.(profile, peer, "A", 6, %{"direction" => "outward", "receipt" => pair.inward.receipt})

  {:ok, %{motor: %{refusal: _}}} =
    motor.(profile, peer, "A", 6, %{"direction" => "inward", "receipt" => pair.outward.receipt})

  {:ok, %{motor: %{refusal: _}}} =
    motor.(profile, peer, "A", 6, %{"direction" => "outward", "term" => pair.inward.term})

  {:ok, %{motor: %{direction: "inward"} = default}} = motor.(profile, peer, "A", 6, %{})

  results =
    for {direction, line} <- [{"inward", pair.inward}, {"outward", pair.outward}], into: %{} do
      reads =
        for chart <- ["A", "B"] do
          {:ok,
           %{
             motor:
               %{direction: ^direction, resolution: %{law: law, occurrence: occurrence}} = view
           }} =
            motor.(profile, peer, chart, 6, %{
              "direction" => direction,
              "receipt" => line.receipt,
              "term" => line.term
            })

          true =
            occurrence.receipt == line.receipt and occurrence.from == line.from and
              occurrence.toward == line.toward

          true = occurrence.term == line.term and occurrence.file == line.file
          [3, 4] = law.segment
          true = law.radial_clearance > 1.36
          true = law.inverse_residual < 1.0e-12
          view
        end

      [a, b] = reads
      true = abs(a.resolution.law.hit.parameter + b.resolution.law.hit.parameter - 1) < 1.0e-12
      true = abs(a.resolution.law.hit.signed + b.resolution.law.hit.signed) < 1.0e-12
      {direction, reads}
    end

  true = default == hd(results["inward"])
  results
end

{:error, :unauthorized_pathway} = motor.(foreign, a, "A", 6, %{"direction" => "outward"})

{:error, :unauthorized_pathway} =
  Grounding.situation_pathway(a.token, holding, ["personal", -1, -1], "region", %{
    "pupil" => b.name,
    "purpose" => "paired-eighth",
    "motor" => %{"ordinal" => 6, "chart" => "A", "direction" => "outward"}
  })

first = rows_for.(a, b, from_a)
second = rows_for.(b, a, from_b)

for {outward, inward} <- [
      {first["outward"], second["inward"]},
      {second["outward"], first["inward"]}
    ],
    {origin, destination} <- Enum.zip(outward, inward) do
  true = origin.resolution == destination.resolution
  true = origin.relation == destination.relation and origin.chart == destination.chart
end

readings = [first, second]
^before_cards = {cards.(a), cards.(b), cards.(foreign)}

write = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

rows = {row.(a), row.(b), row.(foreign)}
write.("browser-fixture.json", %{a: a.name, b: b.name, tuple_ships: from_a, build: build})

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

true = is_map(result)
^rows = {row.(a), row.(b), row.(foreign)}

write.("evidence.json", %{
  build: build,
  motor_readings: readings,
  browser: result,
  exact_rows_after_read: true,
  unchanged_cards_during_exchange: true,
  controls:
    ~w(wrong_scope foreign stale revoked replay missing_reciprocal wrong_direction wrong_receipt wrong_term inward_default old_card),
  turns: [issued_a["index"], issued_b["index"]],
  accounts:
    Enum.map(
      [issued_a, issued_b],
      &Map.take(&1["reciprocalSuccession"]["isolatedExtent"], ~w(opening issued remaining))
    )
})
