alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{AtRestConjoint, AtRestRestep, OperativeAtRest}

alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr187_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_PLANES_PORT"))
scratch = System.fetch_env!("GOBBS_PLANES_SCRATCH")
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

profiles = Map.new(~w(b a), &{&1, login.(entering[&1])})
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

groundward =
  for {side, peer} <- [{"b", "a"}, {"a", "b"}] do
    profile = profiles[side]
    {:ok, current} = Grounding.read(profile.token)
    expected = [current["scope"], current["revision"], current["cardMotor"]["sequence"]]

    {:ok, folder, nil} =
      Grounding.ordinary_resources(profile.token, holding, [], nil, 1, standing: expected)

    {office, descriptor, path} =
      AtRestConjoint.acquired_file_origin(AuthoredOrigin.read(cards.(profile)))

    %{"id" => id, "revision" => revision} = descriptor

    {:ok, _, file} =
      Grounding.ordinary_resources(profile.token, holding, path, id, 1,
        standing: expected,
        revision: revision
      )

    true = file == Map.delete(descriptor, "preview")

    {:error, :resource} =
      Grounding.ordinary_resources(profile.token, holding, path, id, 1,
        standing: expected,
        revision: "substituted"
      )

    {:error, :resource} =
      Grounding.ordinary_resources(profile.token, holding, ["substituted-folder"], id, 1,
        standing: expected,
        revision: revision
      )

    {:ok, other} = Grounding.read(profiles[peer].token)
    other_expected = [other["scope"], other["revision"], other["cardMotor"]["sequence"]]

    {:ok, _, public_file} =
      Grounding.ordinary_resources(profiles[peer].token, holding, path, id, 1,
        standing: other_expected,
        revision: revision
      )

    true = file == public_file

    {:ok, %{receipt: hailing}} =
      exchange.(profile, "metadata", %{"invitation" => entering["hailing"][side]["invitation"]})

    {:error, _} =
      exchange.(profile, "metadata", %{"invitation" => entering["hailing"][peer]["invitation"]})

    for chart <- ~w(B A) do
      fields = %{
        "invitation" => entering["hailing"][side]["invitation"],
        "chart" => chart,
        "registration" => hailing.registration,
        "center" => hailing.projected_hailing.charts[chart].own_two
      }

      {:ok, %{stage: staged}} = exchange.(profile, "stage-center", fields)

      {:error, _} =
        exchange.(
          profile,
          "stage-center",
          Map.put(
            fields,
            "center",
            hailing.projected_hailing.charts[if(chart == "B", do: "A", else: "B")].own_two
          )
        )

      true = staged.turn == 1 and is_nil(staged.acquisition) and staged.six.cut.hit.inside
    end

    %{
      side: side,
      holding: folder["id"],
      acquired_office: office,
      own_descriptor_exact: true,
      catalog_descriptor_also_readable_in_peer_Holding: true,
      controls: ~w(revision folder peer_invitation swapped_receiver)
    }
  end

^rows = Enum.map([profiles["a"], profiles["b"], foreign], row)

File.write!(
  Path.join(scratch, "resource.json"),
  Jason.encode!(%{build: build, groundward: groundward, exact_rows: true}, pretty: true)
)
