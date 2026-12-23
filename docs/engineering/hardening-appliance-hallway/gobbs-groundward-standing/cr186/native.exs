alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CardRelationings,
  FurnishingSurface,
  InauguralComingAboard,
  OperativeAtRest,
  ReSeatingThroughSix,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr186_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_CENTER_PORT"))
scratch = System.fetch_env!("GOBBS_CENTER_SCRATCH")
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
entering = Path.join(scratch, "entering-fixture.json") |> File.read!() |> Jason.decode!()

login = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  %{token: token, owner: CoStewardingProfile.active(token).owner_id}
end

profiles = Map.new(~w(a b), &{&1, login.(entering[&1])})
foreign = Fixture.profile()
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
rows = Enum.map([profiles["a"], profiles["b"], foreign], row)

exchange = fn profile, action, fields ->
  {:ok, current} = Grounding.read(profile.token)

  Grounding.harbor_exchange(
    profile.token,
    holding,
    [current["scope"], current["revision"], current["cardMotor"]["sequence"]],
    action,
    Map.put(fields, "purpose", "harbor-regard")
  )
end

stage_witness = fn side, other ->
  own = profiles[side]
  peer = profiles[other]
  fixture = entering["hailing"][side]
  fields = %{"invitation" => fixture["invitation"]}
  {:ok, %{receipt: hailing}} = exchange.(own, "metadata", fields)
  true = hailing.registration == fixture["registration"]

  stages =
    for chart <- ~w(A B) do
      center = hailing.projected_hailing.charts[chart].own_two

      request =
        Map.merge(fields, %{
          "registration" => hailing.registration,
          "chart" => chart,
          "center" => center
        })

      {:ok, %{stage: stage}} = exchange.(own, "stage-center", request)
      {:ok, %{stage: ^stage}} = exchange.(own, "stage-center", request)
      {:error, :unauthorized_pathway} = exchange.(peer, "stage-center", request)
      {:error, :unauthorized_pathway} = exchange.(foreign, "stage-center", request)

      {:error, :unauthorized_pathway} =
        exchange.(own, "stage-center", %{request | "center" => [0, 0, 0]})

      {:error, :unauthorized_pathway} =
        exchange.(own, "stage-center", %{request | "registration" => "wrong"})

      {:error, :unauthorized_pathway} =
        exchange.(own, "stage-center", %{request | "chart" => "C"})

      {:error, :unauthorized_pathway} =
        exchange.(own, "stage-center", Map.delete(request, "invitation"))

      for {field, value} <- [
            {"direction", "outward"},
            {"term", "wrong"},
            {"pathway_receipt", "wrong"}
          ] do
        {:error, :unauthorized_pathway} =
          exchange.(own, "stage-center", Map.put(request, field, value))
      end

      true = stage.center.point == center and stage.bar.toward == center
      true = stage.supplying_here.grounding != stage.receiving_here.grounding
      true = stage.turn == 1 and is_nil(stage.acquisition)

      true =
        stage.path.road ==
          entering["tuple_ships"][if(side == "a", do: "inward", else: "outward")]["chaining"][
            "road"
          ]

      true =
        stage.path.receipt ==
          entering["tuple_ships"][if(side == "a", do: "inward", else: "outward")]["receipt"]

      true = abs(stage.u13.workshop.forward.parameter - 0.6) < 1.0e-12
      true = abs(stage.u13.workshop.reverse.parameter - 0.4) < 1.0e-12
      stage
    end

  [a, b] = stages
  true = norm(sub(a.center.point, CardRelationings.native_point(b.center.point, "B"))) < 1.0e-12

  true =
    a.path.road == b.path.road and a.path.receipt == b.path.receipt and a.path.term == b.path.term

  true = a.path.bearing.native == b.path.bearing.native
  true = a.path.bearing.signed == -b.path.bearing.signed
  {:ok, %{receipt: ^hailing}} = exchange.(own, "metadata", fields)
  stages
end

stages_a = stage_witness.("a", "b")
stages_b = stage_witness.("b", "a")
[stage_a | _] = stages_a
[stage_b | _] = stages_b
true = stage_a.receiving_here == stage_b.supplying_here
true = stage_b.receiving_here == stage_a.supplying_here
^rows = Enum.map([profiles["a"], profiles["b"], foreign], row)

write = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

write.("browser-fixture.json", Map.put(entering, "build", build))

done = Path.join(scratch, "browser-done.json")

browser =
  Enum.reduce_while(1..1100, nil, fn _, _ ->
    case File.read(done) do
      {:ok, encoded} ->
        {:halt, Jason.decode!(encoded)}

      {:error, :enoent} ->
        Process.sleep(300)
        {:cont, nil}
    end
  end)

true = is_map(browser)
^rows = Enum.map([profiles["a"], profiles["b"], foreign], row)

# A separate local writer witness carries genuine PIN lineage. A stopped
# Hailing does not operate this writer. Recover the current elected local TWO.

index = fn profile -> (TheatreStanding.current_turn(cards.(profile)) || %{})["index"] || 0 end
turn = fn profile -> TheatreStanding.current_turn(cards.(profile)) end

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

blocked = login.(entering["b"])
{:ok, before_lock} = Grounding.rooming_fashion(blocked.token, holding, "read", nil)

{:ok, prepared} =
  operation.(blocked, "pending", %{
    "locality" => "two",
    "draft" => before_lock["record"]["two"]["id"]
  })

pending = prepared["record"]["pending"]

{:ok, _} =
  operation.(blocked, "elect", %{
    "pending" => pending["id"],
    "receiver" => pending["preparedReceiver"]
  })

blocked_turn = turn.(blocked)
{:error, refusal} = AtRestRestep.lock(blocked.token, cards.(blocked), holding)
^blocked_turn = turn.(blocked)

local = Fixture.profile()
place.(local)
%{turn: 0, acquired: nil} = zero = ReSeatingThroughSix.readiness(cards.(local), "A")
prepare.(local, "B distinct File B · at zero")
local_first = acquire.(local)

%{turn: 1, acquired: %{pin: previous_pin}} =
  one = ReSeatingThroughSix.readiness(cards.(local), "A")

prepare.(local, "B continuing independently at one")
local_second = acquire.(local)

%{turn: 2, acquired: %{pin: pin, previous: %{turn: 1}}} =
  two =
  ReSeatingThroughSix.readiness(cards.(local), "A")

two_b = ReSeatingThroughSix.readiness(cards.(local), "B")
true = norm(sub(pin, CardRelationings.native_point(two_b.acquired.pin, "B"))) < 1.0e-12

true =
  norm(
    sub(
      CardRelationings.native_point(two_b.acquired.previous.tail, "B"),
      one.acquired.current.tail
    )
  ) < 1.0e-12

true = turn.(local)["reciprocalSuccession"]["pinning"] == pin

write.("evidence.json", %{
  build: build,
  native_staging: %{a: stages_a, b: stages_b},
  browser: browser,
  exact_rows_after_staging: true,
  paired_local_lock: %{turn: blocked_turn["index"], refusal: refusal},
  controls:
    ~w(foreign wrong_owner wrong_chart wrong_center wrong_registration wrong_direction wrong_term wrong_pathway_receipt no_invitation held_prospect local_writer_replay),
  isolated_local_writer: %{
    zero: zero,
    one: one,
    two: two,
    two_b: two_b,
    prior_pin: previous_pin,
    first: local_first,
    second: local_second,
    finite_hailing_used_to_acquire: false
  }
})
