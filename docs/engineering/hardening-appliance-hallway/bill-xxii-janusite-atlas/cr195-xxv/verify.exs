alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.Standing

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  OperativeAtRest,
  ThereHereRegard
}

alias PublicSituationMachineTurnZeroWeb.Endpoint

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_xxv_cr195" <> _ = database
scratch = System.fetch_env!("XXV_CR195_SCRATCH")
port = String.to_integer(System.fetch_env!("XXV_CR195_PORT"))
origin = "http://127.0.0.1:#{port}"
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"fed7c1ab433dcefc4356ed80924811399eeaf4c5" = build = String.trim(sha)
true = Mix.env() == :dev
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(scratch, "cabinet"))
System.put_env("PSM_HERE_FIXTURE", Path.join(scratch, "here-private.json"))
System.delete_env("PSM_CR058_FIXTURE_FILE")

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
    check_origin: [origin]
  )
)

{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]
{_, profiles} = Code.eval_file("test/browser/gobbs_here_engaging_fixture.exs")
profiles = Keyword.take(profiles, [:first, :second, :stale])

roles = [:second, :first]

rows = fn ->
  for {role, profile} <- profiles, into: %{} do
    {role, Repo.get!(Standing, profile.owner, log: false)}
  end
end

expected = fn profile ->
  {:ok, value} = Grounding.read(profile.token)
  [value["scope"], value["revision"], value["cardMotor"]["sequence"]]
end

before = rows.()

results =
  for role <- roles, into: %{} do
    owner = Keyword.fetch!(profiles, role)
    peer = Keyword.fetch!(profiles, Enum.find(roles, &(&1 != role)))
    ticket = expected.(owner)
    [scope, revision, sequence] = ticket
    holding = "personal"
    read = &Grounding.here_engaging(owner.token, holding, ticket, &1)
    native_b = read.("B")
    native_a = read.("A")
    ^native_b = read.("B")
    ^native_a = read.("A")
    peer_ticket = expected.(peer)
    peer_opening = Grounding.here_engaging(peer.token, holding, peer_ticket, "A")
    true = peer_opening.frame != native_a.frame and peer_opening.file != native_a.file

    if peer_ticket == ticket do
      ^peer_opening = Grounding.here_engaging(peer.token, holding, ticket, "A")
    end

    nil = Grounding.here_engaging(nil, holding, ticket, "A")
    nil = Grounding.here_engaging(owner.token, "foreign-holding", ticket, "A")
    nil = Grounding.here_engaging(owner.token, holding, [scope, revision - 1, sequence], "A")
    nil = Grounding.here_engaging(owner.token, holding, [scope, revision, sequence + 1], "A")
    nil = Grounding.here_engaging(owner.token, holding, ticket, "invalid")
    {:error, _} = Grounding.harbor_observation(nil, holding, ticket, nil, "A")

    true = native_a.reference == native_b.reference
    true = length(native_a.receiver.corners) == 4

    for {a, b} <- Enum.zip(native_a.receiver.corners, native_b.receiver.corners) do
      true =
        Enum.zip_with(b, CardRelationings.point(a, "B"), &abs(&1 - &2))
        |> Enum.all?(&(&1 < 1.0e-9))

      true =
        Enum.zip_with(a, CardRelationings.native_point(b, "B"), &abs(&1 - &2))
        |> Enum.all?(&(&1 < 1.0e-9))
    end

    cards = Grounding.diorama_standing(owner.token).cards

    conclusions =
      for opening <- [native_b, native_a], into: %{} do
        %{
          route: ~w(NINTH SEVENTH FIFTH TWO),
          turn: 0,
          prospective: nil,
          new_occupancy: 0,
          material_receipt: nil,
          tone: nil
        } = opening

        relation = ThereHereRegard.read(cards, opening.chart)
        %{mounted_e3_transform: nil, mounted_independent_receiver: nil} = relation.engagingmenting

        %{shared_e_receiver: nil, installed_fold: nil, joined_five_incidence: nil} =
          relation.safety

        {opening.chart,
         %{
           receiver: opening.receiver,
           route: opening.route,
           custody: %{
             turn: opening.turn,
             fixture_ticket_equal: peer_ticket == ticket,
             separate_peer_frame_and_file: true
           },
           road_extent: opening.road.developed,
           wall_facing: not is_nil(opening.wall_facing),
           receiving_course: not is_nil(opening.receiving_course),
           glass:
             Map.take(relation.engagingmenting.current, [:front, :back, :stock_depth, :samples]),
           mounted_e3_transform: nil,
           new_occupancy: 0,
           material_receipt: nil,
           tone: nil
         }}
      end

    {role, conclusions}
  end

^before = rows.()
evidence = %{build: build, owners: results, native_rows_equal: true, browser_rows_equal: nil}
output = Path.join(scratch, "native.json")
File.write!(output, Jason.encode!(evidence, pretty: true) <> "\n")

if System.get_env("XXV_CR195_BROWSER") == "yes" do
  done = Path.join(scratch, "browser-done")

  until_done = fn until_done, retries ->
    cond do
      File.exists?(done) ->
        :ok

      retries == 0 ->
        raise "Connected harness did not complete."

      true ->
        Process.sleep(500)
        until_done.(until_done, retries - 1)
    end
  end

  until_done.(until_done, 400)
  ^before = rows.()
  File.write!(output, Jason.encode!(%{evidence | browser_rows_equal: true}, pretty: true) <> "\n")
end
