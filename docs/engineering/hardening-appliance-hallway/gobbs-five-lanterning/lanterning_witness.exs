# Existing Cabinet and Harbor controls only. The fixture enforces an isolated
# synthetic database and performs the one guarded A capture.
alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CardMotor,
  DirectedHarbor,
  RoundaboutGallery,
  TheatreStanding
}

true = AtRestRestep.synthetic?()
"psm_thirtieth_restep_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")

env = &System.fetch_env!/1
holding = "personal"

digest = fn term ->
  :crypto.hash(:sha256, :erlang.term_to_binary(term, [:deterministic])) |> Base.encode16()
end

build = env.("THIRTIETH_EXPECT_BUILD")

read = fn token ->
  {:ok, state} = Grounding.read(token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

request = %{"kind" => "filed", "chart" => "A", "purpose" => "harbor-regard"}

exchange = fn token, action, input ->
  Grounding.harbor_exchange(token, holding, read.(token), action, Map.merge(request, input))
end

if System.get_env("PSM_LANTERNING_RESUME") == "1" do
  saved = env.("PSM_LANTERNING_LOGIN") |> File.read!() |> Jason.decode!()
  name = Map.fetch!(saved, "owner")

  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")

  {:ok, %{observations: [%{"reference" => ref}]}} =
    Grounding.harbor_observation(token, holding, read.(token), nil, "A")

  {:ok, %{harbor: harbor}} = exchange.(token, "own", %{"reference" => ref})
  true = is_map(harbor.selected) and digest.(harbor.selected) == saved["selection"]
  %{"index" => 2} = TheatreStanding.current_turn(Grounding.diorama_standing(token).cards)

  File.write!(
    env.("PSM_LANTERNING_RECORD"),
    Jason.encode!(%{
      build: build,
      exactSelection: true,
      observedTurn: harbor.turn,
      processRestart: true
    })
  )
else
  {_, pair} = Code.eval_file("test/browser/cr130_fixture.exs")
  issuer = Keyword.fetch!(pair, :issuer)
  other = Keyword.fetch!(pair, :approaching)
  token = issuer.token
  before_cards = Grounding.diorama_standing(token).cards
  ref = Keyword.fetch!(pair, :ref)
  filed = %{"reference" => ref}

  # Public historical Gallery retrieval is deterministic and local.
  gallery = RoundaboutGallery.initial()
  lexical = RoundaboutGallery.filter(gallery, %{"query" => "Lanterning", "bearing" => "geometry"})
  visible = RoundaboutGallery.view(lexical)
  same = RoundaboutGallery.filter(gallery, %{"query" => "  LANTERNING ", "bearing" => "geometry"})
  true = visible.count > 0
  true = visible.rows == RoundaboutGallery.view(same).rows
  empty = RoundaboutGallery.filter(gallery, %{"query" => "synthetic-absent-operand-39102"})
  0 = RoundaboutGallery.view(empty).count

  {:ok, %{harbor: own}} = exchange.(token, "own", filed)

  select = %{
    "reference" => ref,
    "binding" => own.source,
    "occasion" => nil,
    "bearing" => "provision",
    "start" => 3,
    "count" => 8
  }

  {:ok, %{guard: guard}} = exchange.(token, "inquire", select)
  ^before_cards = Grounding.diorama_standing(token).cards
  {:ok, %{harbor: confirmed}} = exchange.(token, "fashion", Map.put(select, "guard", guard))
  {:error, _} = exchange.(token, "fashion", Map.put(select, "guard", guard))
  {:error, _} = exchange.(other.token, "inquire", select)
  ^before_cards = Grounding.diorama_standing(token).cards

  parent = self()

  subscribe = fn entered, name ->
    spawn_monitor(fn ->
      :ok = Grounding.subscribe_cards(entered)
      send(parent, {:subscribed, name})

      receive do
        :card_motor_changed -> send(parent, {:motor, name})
        :stop -> :ok
      after
        5_000 -> :ok
      end
    end)
  end

  {a, ma} = subscribe.(token, :owner)
  {b, mb} = subscribe.(other.token, :foreign)

  for name <- [:owner, :foreign] do
    receive do
      {:subscribed, ^name} -> :ok
    after
      1_000 -> raise "Synthetic subscription did not start"
    end
  end

  # Measure only the test subscriber while parked in a receive, not system idle cost.
  Process.sleep(25)
  {:reductions, start} = Process.info(a, :reductions)
  {:memory, bytes} = Process.info(a, :memory)
  Process.sleep(100)
  {:reductions, finish} = Process.info(a, :reductions)
  now = System.system_time(:second)
  true = DirectedHarbor.live?(%{"issuedAt" => now}, now * 1000, 3600)
  false = DirectedHarbor.live?(%{"issuedAt" => now - 3601}, now * 1000, 3600)

  occurrence = before_cards["sequence"]

  {:ok, after_cards} =
    Grounding.card_event(
      token,
      :ft,
      "card",
      %{"ordinal" => 9, "face" => "A", "expected_sequence" => occurrence},
      CardMotor.initial()
    )

  receive do
    {:motor, :owner} -> :ok
  after
    1_000 -> raise "Committed Card event did not reach the owner"
  end

  {:error, _} =
    Grounding.card_event(
      token,
      :ft,
      "card",
      %{"ordinal" => 8, "face" => "A", "expected_sequence" => occurrence},
      CardMotor.initial()
    )

  receive do
    {:motor, _} -> raise "Foreign or stale Card notification"
  after
    100 -> :ok
  end

  for {pid, monitor} <- [{a, ma}, {b, mb}] do
    send(pid, :stop)

    receive do
      {:DOWN, ^monitor, :process, ^pid, :normal} -> :ok
    after
      1_000 -> raise "Synthetic subscription did not terminate"
    end
  end

  true = TheatreStanding.current_turn(after_cards) == TheatreStanding.current_turn(before_cards)
  {:ok, %{harbor: returned}} = exchange.(token, "own", filed)
  true = returned.selected == confirmed.selected

  File.write!(
    env.("PSM_LANTERNING_LOGIN"),
    Jason.encode!(%{owner: issuer.name, selection: digest.(returned.selected)})
  )

  File.write!(
    env.("PSM_LANTERNING_RECORD"),
    Jason.encode!(
      %{
        build: build,
        galleryMatches: visible.count,
        lexicalCaseAndTrim: true,
        lexicalSelectionPersisted: true,
        duplicateSelectionRefused: true,
        foreignSelectionRefused: true,
        ownerEventOnly: true,
        staleEventRefused: true,
        explicitActivationEvent: "card",
        subscriptionEnded: true,
        monitoredSubscriberIdleMilliseconds: 100,
        monitoredSubscriberReductionDelta: finish - start,
        monitoredSubscriberMemoryBytes: bytes,
        expiredHailingRefused: true,
        oneUseHailingAndSeparateCartridgeVerifiedByFixture: true,
        observedTurn: returned.turn,
        currentTurn: TheatreStanding.current_turn(after_cards)["index"],
        paidBoostOrRankExercised: false
      },
      pretty: true
    ) <> "\n"
  )
end
