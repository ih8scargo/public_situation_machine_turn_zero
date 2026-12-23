alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  ContinuityProduction,
  ResoundingReadiness,
  ThereHereRegard,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

"psm_thirtieth_restep_gobbs_bars_yt_earline_cr195_" <> _ = Repo.config()[:database]
scratch = System.fetch_env!("EARLINE_CR195_SCRATCH")
true = Path.type(scratch) == :absolute and File.dir?(scratch)
test_path = Path.expand("test/browser")
path = &Path.join(scratch, &1)

System.put_env("PSM_HERE_FIXTURE", path.("here-fixture.json"))
{_, own_profiles} = Code.eval_file("gobbs_here_engaging_fixture.exs", test_path)
System.put_env("PSM_HERE_FIXTURE", path.("wall-here-fixture.json"))
Code.eval_file("gobbs_seated_wall_facing_fixture.exs", test_path)

wall = path.("wall-here-fixture.json") |> File.read!() |> Jason.decode!()
seated = path.("seated-fixture.json") |> File.read!() |> Jason.decode!()
holding = "personal"

profile = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  %{token: token, owner: CoStewardingProfile.active(token).owner_id}
end

profiles = [
  own_profiles[:first],
  own_profiles[:second],
  own_profiles[:stale],
  profile.(wall["first"]),
  profile.(wall["second"]),
  profile.(wall["stale"])
]

[_, _, _, issuer, receiver, _] = profiles
row = &Repo.get!(Standing, &1.owner, log: false)
cards = &Grounding.diorama_standing(&1.token).cards

guard = fn p ->
  {:ok, state} = Grounding.read(p.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

exchange = fn p, foreign_holding, ticket, action, fields ->
  Grounding.harbor_exchange(p.token, foreign_holding, ticket, action, fields)
end

metadata = %{"purpose" => "harbor-regard", "invitation" => seated["invitation"]}

{:ok, %{receipt: nil} = preview} =
  exchange.(receiver, holding, guard.(receiver), "metadata", metadata)

{:error, _} = exchange.(issuer, holding, guard.(issuer), "metadata", metadata)
{:error, _} = exchange.(receiver, "different-holding", guard.(receiver), "metadata", metadata)
{:error, _} = exchange.(receiver, holding, [], "metadata", metadata)

a = ContinuityProduction.source_line(cards.(issuer), holding, "A", issuer.token, guard.(issuer))
b = ContinuityProduction.source_line(cards.(issuer), holding, "B", issuer.token, guard.(issuer))
true = a.exact_return == b.exact_return
true = max(a.inverse_residual, b.inverse_residual) < 1.0e-9

nil =
  ContinuityProduction.source_line(cards.(issuer), holding, "A", receiver.token, guard.(receiver))

1 = a.turn
nil = TheatreStanding.current_turn(cards.(receiver))
cup = ResoundingReadiness.cupping(cards.(issuer), a.turn)
nil = cup.qualified_resounding
nil = cup.operative_tone
nil = cup.observationing_bell

there_here =
  for chart <- ~w(A B), into: %{} do
    read = ThereHereRegard.read(cards.(receiver), chart)
    {chart, read}
  end

entered_rows = Enum.map(profiles, row)
entered_material = Enum.map(profiles, &TraversalingPurchase.course(cards.(&1)))
File.write!(path.("ready"), "ready\n")

deadline = System.monotonic_time(:second) + 480

wait_for_browser = fn wait ->
  cond do
    File.exists?(path.("browser-status")) ->
      File.read!(path.("browser-status"))

    System.monotonic_time(:second) >= deadline ->
      raise "Ordinary browser witness timed out"

    true ->
      Process.sleep(150)
      wait.(wait)
  end
end

status = wait_for_browser.(wait_for_browser)

[own_a, own_b, stale, sender_before, receiver_before, foreign] = entered_rows

[after_a, after_b, after_stale, sender_after, receiver_after, after_foreign] =
  Enum.map(profiles, row)

true =
  [own_a, own_b, stale, foreign] == [after_a, after_b, after_stale, after_foreign]

^entered_material = Enum.map(profiles, &TraversalingPurchase.course(cards.(&1)))
issuer = profile.(wall["first"])
receiver = profile.(wall["second"])
nil = TheatreStanding.current_turn(cards.(receiver))
1 = TheatreStanding.current_turn(cards.(issuer))["index"]
{:ok, returned} = exchange.(receiver, holding, guard.(receiver), "metadata", metadata)

later =
  ContinuityProduction.source_line(cards.(issuer), holding, "A", issuer.token, guard.(issuer))

true = a.exact_return == later.exact_return
{:ok, sender_outcome} = exchange.(issuer, holding, guard.(issuer), "outcome", metadata)

result = %{
  build: System.fetch_env!("THIRTIETH_EXPECT_BUILD"),
  browser_exit: String.trim(status),
  source_file: Map.take(a.file, [:id, :revision, :path]),
  source_term: a.authored_revision,
  source_material: a.material,
  source_turn: a.turn,
  exact_current_source_after: true,
  sender_outcome: Map.take(sender_outcome, [:outcome, :hailingReceived]),
  source_road: a.registration,
  inverse: [a.inverse_residual, b.inverse_residual],
  receiver_turn: 0,
  receiver_receipt_changed: receiver_before != receiver_after,
  all_material_courses_exact: true,
  other_four_rows_exact: true,
  sender_pathway_row_changed: sender_before != sender_after,
  preview_without_receipt: is_nil(preview.receipt),
  native_review:
    preview.review &&
      Map.take(preview.review, [
        :frame,
        :term,
        :turn,
        :pocket,
        :address,
        :elected_facing,
        :projected_hailing
      ]),
  source_owner_as_recipient_refused: true,
  foreign_holding_refused: true,
  missing_current_standing_refused: true,
  peer_source_read_refused: true,
  after_return:
    returned.receipt &&
      Map.take(returned.receipt, [
        :registration,
        :particular,
        :inverse,
        :mounted,
        :receiving_term,
        :issuing_term,
        :finite_receiving
      ]),
  cupping: %{retained: length(cup.retained), qualified: nil, operative_tone: nil, bell: nil},
  there_here: there_here
}

File.write!(path.("native.json"), Jason.encode!(result, pretty: true))
