alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestScene,
  SituatedCamera,
  ContinuityProduction,
  CardRelationings,
  ClaspedSections,
  OperativeAtRest
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr193_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_BILATERAL_PORT"))
scratch = System.fetch_env!("GOBBS_BILATERAL_SCRATCH")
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

guard = fn profile ->
  {:ok, standing} = Grounding.read(profile.token)
  [standing["scope"], standing["revision"], standing["cardMotor"]["sequence"]]
end

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})

signed =
  for side <- ~w(a b), into: %{} do
    profile = profiles[side]
    current = cards.(profile)
    expected = guard.(profile)
    a = ContinuityProduction.source_line(current, holding, "A", profile.token, expected)
    b = ContinuityProduction.source_line(current, holding, "B", profile.token, expected)
    true = a.exact_return == b.exact_return
    true = a.surfacing.marks == b.surfacing.marks
    true = a.e_appointment == b.e_appointment
    %{allocation: %{here: 0.5, over_across: 0.5}, extent: 1, ordered_lines: nil} = a.e_appointment
    true = is_nil(a.regarding.e14.binding) and is_nil(a.crossing.lock_receipt)

    reference = SituatedCamera.tamping_reference(current, sources, holding)
    {:ok, "tamp"} = SituatedCamera.tamping_step(reference, "square", "away")
    {:ok, "square"} = SituatedCamera.tamping_step(reference, "tamp", "toward")
    {:error, _} = SituatedCamera.tamping_step(reference, "square", "toward")
    {:error, _} = SituatedCamera.tamping_step(reference, "tamp", "away")

    snapshots =
      for position <- ~w(square tamp), into: %{} do
        a = SituatedCamera.tamping_comparison(reference, position, "A")
        b = SituatedCamera.tamping_comparison(reference, position, "B")
        true = abs(a.interval.extent - 1.0) < 1.0e-12
        true = a.center == a.bilateral.target and b.center == b.bilateral.target
        true = norm(sub(ClaspedSections.vector(a.axis, "B"), b.axis)) < 1.0e-12
        true = a.pointingable == b.pointingable
        true = is_nil(a.bilateral.contact) and is_nil(b.bilateral.installed_seat_to_wrist)
        true = a.bilateral.left.landmarks["wrist"] != a.bilateral.right.landmarks["wrist"]

        for hand <- [:left, :right] do
          left = a.bilateral[hand]
          right = b.bilateral[hand]
          true = left.reach_margin < 0 and right.reach_margin < 0
          true = is_nil(left.index_origin) and is_nil(right.digit_articulation)
          true = left.inverse_residual < 1.0e-12 and right.inverse_residual < 1.0e-12
          true = left.poses.filed.origin == left.poses.forearm.origin
          true = left.poses.filed.extent == left.poses.forearm.extent
          true = left.poses.filed.endpoint != left.poses.forearm.endpoint

          for pose <- [:filed, :forearm] do
            forward = left.poses[pose]
            across = right.poses[pose]

            true =
              norm(sub(ClaspedSections.vector(forward.direction, "B"), across.direction)) <
                1.0e-12

            true =
              norm(sub(CardRelationings.point(forward.endpoint, "B"), across.endpoint)) < 1.0e-12

            true = is_nil(forward.cut) or !forward.cut.finite
            true = is_nil(across.cut) or !across.cut.finite
          end
        end

        snapshot = fn reading ->
          Map.take(reading, [
            :position,
            :interval,
            :chart,
            :axis,
            :appointment,
            :bilateral,
            :boundary,
            :held_here,
            :inverse_residual,
            :pointingable
          ])
        end

        {position, %{a: snapshot.(a), b: snapshot.(b)}}
      end

    {side,
     %{positions: snapshots, marks: length(a.marks), e_appointment: a.e_appointment, turn: a.turn}}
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
  Enum.reduce_while(1..1400, nil, fn _, _ ->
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
write.("evidence.json", %{build: build, owners: signed, browser: browser, exact_saved_rows: true})
