alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRegarding,
  AtRestRestep,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  OperativeAtRest
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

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

assert_near = fn a, b -> true = norm(sub(a, b)) < 1.0e-9 end

signed =
  for side <- ~w(a b), into: %{} do
    profile = profiles[side]
    native = cards.(profile)
    source = AtRestRestep.read(native, holding, nil)

    reads =
      for chart <- ~w(A B) do
        receiver = AtRestRegarding.receiver(source.prepared || source.acquired, chart)
        origin = CardMotor.originating_bar(native, chart, receiver)
        direction = CardMotor.regard_sacral(native, origin, receiver, "two-to-sacral")
        pivot = CardMotor.regard_sacral(native, origin, receiver, "pivot-nine")
        nil = CardMotor.regard_sacral(native, origin, receiver, "unappointed-pivot")
        assert_near.(direction.direction.from, origin.two.registered_cross)
        assert_near.(direction.direction.toward, origin.zero.pivot)
        assert_near.(pivot.direction.toward, origin.zero.pivot)
        true = length(direction.direction.sections) == 3

        for row <- direction.direction.sections do
          true = row.area > 0 and row.incidence.locality == "shared finite vertex"
          true = abs(row.incidence.parameter - 1) < 1.0e-9
        end

        true =
          pivot.planes.pivoting.comparison == 9 and
            pivot.planes.pivoting.inverse_residual < 1.0e-9

        true = pivot.planes.pivoting.retained == direction.planes.pivoting.retained

        true =
          Enum.map(pivot.direction.sections, & &1.vertices) !=
            Enum.map(direction.direction.sections, & &1.vertices)

        true = direction.planes.standing_from.plane.id == "grounded-HERE"
        true = direction.planes.regarding_toward.plane.id == "constitutional:HERE"
        true = direction.planes.regarding_toward.start_in_registered_plane

        true =
          direction.planes.standing_from.plane.frame.origin !=
            direction.planes.regarding_toward.plane.frame.origin

        true = direction.planes.recepting_framing.corners == receiver.corners

        %{disposition: :coplanar, coplanar_interval: %{ordered: [start, _], extent: extent}} =
          direction.medium.two

        assert_near.(start, direction.planes.recepting_framing.origin)
        true = abs(extent - 2) < 1.0e-9
        %{direction: direction, pivot: pivot}
      end

    [a, b] = reads

    for {point, reciprocal} <-
          Enum.zip(
            a.direction.medium.two.coplanar_interval.ordered,
            b.direction.medium.two.coplanar_interval.ordered
          ) do
      assert_near.(point, CardRelationings.native_point(reciprocal, "B"))
    end

    assert_near.(
      a.direction.direction.from,
      CardRelationings.native_point(b.direction.direction.from, "B")
    )

    assert_near.(
      a.direction.direction.toward,
      CardRelationings.native_point(b.direction.direction.toward, "B")
    )

    assert_near.(
      b.direction.direction.direction,
      ClaspedSections.vector(a.direction.direction.direction, "B")
    )

    for {left, right} <- Enum.zip(a.pivot.direction.sections, b.pivot.direction.sections),
        {p, q} <- Enum.zip(left.vertices, right.vertices),
        do: assert_near.(p, CardRelationings.native_point(q, "B"))

    {side, reads}
  end

stages =
  for side <- ~w(a b), chart <- ~w(A B) do
    profile = profiles[side]
    fixture = entering["hailing"][side]
    invitation = %{"invitation" => fixture["invitation"]}
    {:ok, %{receipt: hailing}} = exchange.(profile, "metadata", invitation)

    {:ok, %{stage: staged}} =
      exchange.(
        profile,
        "stage-center",
        Map.merge(invitation, %{
          "chart" => chart,
          "registration" => hailing.registration,
          "center" => hailing.projected_hailing.charts[chart].own_two
        })
      )

    true = staged.six.cut.hit.inside and staged.turn == 1 and is_nil(staged.acquisition)
    %{side: side, chart: chart, six: staged.six, u13: staged.u13.source, road: staged.path.road}
  end

write = fn name, payload ->
  target = Path.join(scratch, name)
  File.write!(target <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(target <> ".next", 0o600)
  File.rename!(target <> ".next", target)
end

^rows = Enum.map([profiles["a"], profiles["b"], foreign], row)
write.("browser-fixture.json", Map.take(entering, ~w(a b)) |> Map.put("build", build))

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

write.("evidence.json", %{
  build: build,
  native: signed,
  retained_center_staging: stages,
  browser: browser,
  exact_rows_after_read: true,
  controls: ~w(owner chart face plane direction term turn generation invalid_pivot)
})
