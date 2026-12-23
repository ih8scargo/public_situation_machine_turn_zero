alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  ContinuityProduction,
  CardRelationings,
  ClaspedSections,
  FurnishingSurface,
  InauguralComingAboard,
  TheatreStanding,
  OperativeAtRest
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr192_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_SURFACING_PORT"))
scratch = System.fetch_env!("GOBBS_SURFACING_SCRATCH")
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

# Stage a fresh Unicode source through the existing authoring entry. No acquisition is requested.
writer = Fixture.profile()
native = cards.(writer)

{:ok, prospect} =
  InauguralComingAboard.successor_prospect(
    native,
    Map.merge(InauguralComingAboard.successor_candidate(native), %{
      "address" => [0, 0],
      "placement" => "from-within"
    })
  )

{:ok, _} =
  Fixture.event(writer.token, "inaugural_successor", %{
    "lock" => prospect,
    "face" => "A",
    "expected_sequence" => native["sequence"],
    "expected_holding" => holding
  })

{:ok, _, descriptor} =
  Grounding.ordinary_resources(writer.token, holding, ["garden"], "garden-notes", 0,
    standing: guard.(writer)
  )

text = "E  é ↔ E"

{:ok, drafted} =
  Fixture.event(writer.token, "ordinary_text", %{
    "turn" => "0",
    "text" => text,
    "draft_source" => %{"path" => ["garden"], "descriptor" => descriptor}
  })

true = drafted == cards.(writer)
true = FurnishingSurface.read(drafted)["text"] == text

true =
  Enum.map(FurnishingSurface.read(drafted)["authoredMarks"]["marks"], & &1["mark"]) ==
    String.graphemes(text)

nil = ContinuityProduction.source_line(drafted, holding, "A", writer.token, guard.(writer))
true = TheatreStanding.current_turn(drafted) == TheatreStanding.current_turn(native)
staged_row = row.(writer)

signed =
  for side <- ~w(a b), into: %{} do
    p = profiles[side]
    current = cards.(p)
    expected = guard.(p)
    a = ContinuityProduction.source_line(current, holding, "A", p.token, expected)
    b = ContinuityProduction.source_line(current, holding, "B", p.token, expected)
    back = ContinuityProduction.source_line(current, holding, "A", p.token, expected)
    true = a == back and a.exact_return == b.exact_return
    true = a.surfacing.marks == b.surfacing.marks
    true = a.surfacing.marks != []
    true = Enum.map(a.surfacing.marks, &Map.drop(&1, ["mark"])) == a.marks

    true =
      FurnishingSurface.digest(Enum.map_join(a.surfacing.marks, & &1["mark"])) ==
        a.authored_revision

    true = a.surfacing.receiver == a.course.receiver_reference

    true =
      norm(
        sub(ClaspedSections.vector(a.surfacing.receiver.normal, "B"), b.surfacing.receiver.normal)
      ) < 1.0e-12

    true =
      Enum.map(a.surfacing.glass.corners, &CardRelationings.point(&1, "B")) ==
        b.surfacing.glass.corners

    true = is_nil(a.surfacing.glass.physical_binding) and is_nil(a.surfacing.e14_geometry)
    true = is_nil(b.surfacing.mark_distance) and is_nil(a.crossing.lock_receipt)
    true = is_nil(a.crossing.opposite_receiver) and is_nil(a.succession.receiver_27)
    true = abs(a.crossing.midpoint_distance - 1.3) < 1.0e-12

    for office <- [:registered, :working], part <- [:head, :tail] do
      forward = a.crossing[office][part]
      reverse = b.crossing[office][part]
      true = abs(forward.residual - reverse.residual) < 1.0e-12

      true =
        norm(sub(forward.closest, CardRelationings.native_point(reverse.closest, "B"))) < 1.0e-12
    end

    [scope, revision, sequence] = expected

    %{surfacing: nil} =
      ContinuityProduction.source_line(current, holding, "A", p.token, [
        scope,
        revision - 1,
        sequence
      ])

    %{surfacing: nil} = ContinuityProduction.source_line(current, holding, "A", p.token, nil)
    other = profiles[if(side == "a", do: "b", else: "a")]
    nil = ContinuityProduction.source_line(current, holding, "B", other.token, guard.(other))
    nil = ContinuityProduction.source_line(current, "wrong-holding", "A", p.token, expected)

    {:error, :resource} =
      Grounding.ordinary_resources(p.token, holding, ["garden"], "absent-cr192-file", 1,
        standing: expected
      )

    {:error, :resource} =
      Grounding.ordinary_resources(p.token, holding, ["garden"], "garden-notes", 1,
        standing: [scope, revision - 1, sequence]
      )

    reading = fn x ->
      %{
        marks: length(x.surfacing.marks),
        file_ledger_exact: true,
        plane: x.surfacing.receiver,
        glass: x.surfacing.glass,
        crossing: x.crossing,
        acquired_interval: x.course.interval,
        inverse_residual: x.inverse_residual,
        turn: x.turn
      }
    end

    {side, %{a: reading.(a), b: reading.(b), owner_source_check: true}}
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
^staged_row = row.(writer)

write.("evidence.json", %{
  build: build,
  owners: signed,
  browser: browser,
  exact_saved_rows: true,
  isolated_draft: %{
    graphemes: String.length(text),
    exact_saved_draft: true,
    new_acquisition: false
  }
})
