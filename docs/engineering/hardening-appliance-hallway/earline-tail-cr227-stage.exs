alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  CardRelationings,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.Standing
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

candidate = "6f03e7face42d647fef8c4c38202bbac01734d05"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^candidate = String.trim(revision)
app = :public_situation_machine_turn_zero
db = "psm_thirtieth_restep_earline_cr227_stage_b"
^db = System.fetch_env!("PSM_TEST_DATABASE")
System.put_env("PSM_DEV_DATABASE", db)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
System.put_env("PSM_TEST_SYNTHETIC_RESTEP", "1")
System.delete_env("PSM_CR058_FIXTURE_FILE")
Application.put_env(app, :dev_routes, true)
Logger.configure(level: :warning)

Application.put_env(
  app,
  Repo,
  Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool)
)

Application.put_env(app, :private_machine,
  database: db,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2
)

{:ok, _} = Application.ensure_all_started(app)
^db = Repo.config()[:database]
true = AtRestRestep.synthetic?()

fixture = Path.expand("test/browser/gobbs_seated_wall_facing_fixture.exs")
# Use the repository's existing disposable pair through invitation metadata.
[setup, _gallery_tests] =
  String.split(File.read!(fixture), "pathway = fn profile", parts: 2)

{_, context} = Code.eval_string(setup, [], file: fixture)
exchange = Keyword.fetch!(context, :exchange)
expected = Keyword.fetch!(context, :expected)
source = Keyword.fetch!(context, :issuer)
student = Keyword.fetch!(context, :visitor)
foreign = Keyword.fetch!(context, :foreign)
invitation = Keyword.fetch!(context, :invitation)
lookup = %{"invitation" => invitation}
read_cards = fn p -> Grounding.diorama_standing(p.token).cards end
current_cards = Enum.map([source, student, foreign], read_cards)

[1, nil, nil] =
  Enum.map(current_cards, fn cards ->
    case TheatreStanding.current_turn(cards) do
      %{"index" => index} -> index
      nil -> nil
    end
  end)

snapshot = fn ->
  Enum.map([source, student, foreign], &Repo.get!(Standing, &1.owner, log: false))
end

before = snapshot.()
{:ok, %{receipt: nil, guard: guard}} = exchange.(student, "metadata", lookup)
^before = snapshot.()
true = match?({:error, _}, exchange.(foreign, "metadata", lookup))
true = match?({:error, _}, exchange.(student, "stage-center", lookup))

true =
  match?(
    {:error, _},
    exchange.(
      student,
      "respond",
      Map.merge(
        lookup,
        %{"answer" => "receive-hailing", "guard" => "wrong-election"}
      )
    )
  )

{:ok, _} =
  exchange.(
    student,
    "respond",
    Map.merge(
      lookup,
      %{"answer" => "receive-hailing", "guard" => guard}
    )
  )

{:ok, %{receipt: receipt}} = exchange.(student, "metadata", lookup)
after_acceptance = snapshot.()
center = fn chart -> receipt.projected_hailing.charts[chart].own_two end

request = fn chart ->
  Map.merge(lookup, %{
    "chart" => chart,
    "registration" => receipt.registration,
    "center" => center.(chart)
  })
end

for chart <- ~w(B A) do
  true =
    match?(
      {:error, _},
      exchange.(student, "stage-center", Map.put(request.(chart), "direction", "outward"))
    )

  true =
    match?(
      {:error, _},
      exchange.(student, "stage-center", Map.put(request.(chart), "center", [0, 0, 0]))
    )

  true = match?({:error, _}, exchange.(foreign, "stage-center", request.(chart)))
  true = match?({:error, _}, exchange.(student, "stage-center", Map.put(request.(chart), "term", "wrong-term")))
end

stages =
  for chart <- ~w(B A B) do
    {:ok, %{stage: stage}} = exchange.(student, "stage-center", request.(chart))
    nil = stage.acquisition
    station = stage.oag_station
    "YT TOWARD YT FROM HERE" = station.appointment
    true = station.issuing.turn == 1 and station.receiving.turn == 0
    true = abs(station.gauge.distance - 3.2280350850198274) < 1.0e-9
    true = station.gauge.inverse_residual < 1.0e-9
    nil = station.gauge.station_binding
    nil = station.gauge.station_arrival
    advance = stage.staged_advance
    [3, 2, 1, 0] = advance.return_order
    [2.63, 2.76, 2.89, 3.02] = Enum.map(advance.stages, & &1.reference_height)
    nil = advance.supported_receiver
    nil = advance.eligible_restep
    0 = advance.current.turn
    1 = advance.current.source_turn
    true = Enum.all?(advance.stages, &(&1.tail == advance.reference_tail.endpoints))
    %{facing: %{selected_fold: nil, occupied_incidence: nil, signed_normal_dot: positive},
      up_one: %{elected_five: nil}, gallery: %{doors: doors}} = stage.prepared_purchasing
    true = positive > 0
    8 = length(doors)
    0 = stage.turn
    stage
  end

[b, a, back] = stages
^b = back
true = b.path == %{a.path | bearing: b.path.bearing}
true = b.direction == a.direction

true =
  norm(sub(CardRelationings.native_point(b.center.point, "B"), a.center.point)) < 1.0e-9

true = b.center.screen == a.center.screen
true = after_acceptance != snapshot.()
^current_cards = Enum.map([source, student, foreign], read_cards)

{:ok, %{receipt: ^receipt}} = exchange.(student, "metadata", lookup)
{:ok, outcome} = exchange.(source, "outcome", lookup)
true = outcome.hailingReceived
nil = b.path.receipt
nil = a.path.receipt
nil = Grounding.netting_receipt(student.token, "personal", expected.(student), "unfiled")
{:ok, _} = exchange.(source, "withdraw", lookup)
true = match?({:error, _}, exchange.(student, "stage-center", request.("B")))
true = match?({:error, _}, exchange.(student, "metadata", lookup))
^current_cards = Enum.map([source, student, foreign], read_cards)

offer = Keyword.fetch!(context, :offer)
{:ok, %{guard: decline_offer_guard}} = exchange.(source, "prepare", offer)

{:ok, %{invitation: declined_invitation}} =
  exchange.(source, "hail", Map.put(offer, "guard", decline_offer_guard))

declined_lookup = %{"invitation" => declined_invitation}

{:ok, %{receipt: nil, guard: decline_guard}} =
  exchange.(student, "metadata", declined_lookup)

{:ok, %{response: "declined"}} =
  exchange.(
    student,
    "respond",
    Map.merge(declined_lookup, %{"answer" => "declined", "guard" => decline_guard})
  )

{:ok, %{outcome: "declined", observation: nil}} =
  exchange.(source, "outcome", declined_lookup)

true =
  match?(
    {:error, _},
    exchange.(student, "stage-center", Map.put(request.("B"), "invitation", declined_invitation))
  )

^current_cards = Enum.map([source, student, foreign], read_cards)
{:ok, %{withdrawn: true}} = exchange.(source, "withdraw", declined_lookup)

report = %{
  candidate: candidate,
  scope: "Separate synthetic FT TURN 1 supplier and TF prepared TURN 0 recipient",
  before_assent_unchanged: true,
  before_assent_receipt: nil,
  same_result_after_b_a_b: true,
  stage_persisted_without_card_motor_change: true,
  unchanged_card_motor_after_withdrawal: true,
  revoked_stage_refused: true,
  local_netting_from_stage: nil,
  exact_storybooking_pathway_on_this_stage: nil,
  declined_offer_no_observation_or_stage: true,
  accepted_origin_outcome_scope: Map.take(outcome, [:outcome, :observation, :term, :current]),
  adverse: [
    "foreign reader",
    "unaccepted stage",
    "bad response guard",
    "wrong direction",
    "wrong CENTER",
    "wrong TERM",
    "withdrawn grant"
  ],
  stages_b_first:
    Enum.map(
      [b, a],
      &Map.take(
        &1,
        [
          :chart,
          :office,
          :paired_cob,
          :prepared_purchasing,
          :oag_station,
          :staged_advance,
          :center,
          :path,
          :six,
          :succession,
          :groundward_registration,
          :turn,
          :acquisition
        ]
      )
    )
}

File.write!("/workspace/tb227-work/stage.json", Jason.encode!(report, pretty: true))
