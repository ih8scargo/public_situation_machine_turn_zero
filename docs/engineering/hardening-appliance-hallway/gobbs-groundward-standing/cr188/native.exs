alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  BarLettering,
  CardMotor,
  CardRelationings,
  OperativeAtRest
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_bars_yt_cr188_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_LETTERING_PORT"))
scratch = System.fetch_env!("GOBBS_LETTERING_SCRATCH")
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

letters = BarLettering.letters()
rooms = BarLettering.roomings()
true = letters == ~w(C I T M W V R)
true = length(rooms) == 8
first_room = hd(rooms)

signed =
  for side <- ~w(a b), chart <- ~w(A B) do
    profile = profiles[side]
    native = cards.(profile)
    role = if chart == "A", do: :ft, else: :tf
    from = CardMotor.originating_bar(native, chart, nil)
    {:ok, baseline} = BarLettering.read(native, from, "", first_room)
    [] = baseline.geometry.ordered_source

    comparisons =
      for letter <- letters do
        {:ok, reading} = BarLettering.read(native, from, letter, first_room)
        true = length(reading.geometry.ordered_source) > 0
        true = reading.geometry.inverse_residual < 1.0e-12
        true = reading.purchasing.road != nil and reading.purchasing.custody.turn == 1
        true = reading.guide == baseline.guide and is_nil(reading.material_deformation)

        for ordinal <- 0..9 do
          {:ok, copy} = CardMotor.command(native, role, "card", %{"ordinal" => ordinal})
          next = CardMotor.originating_bar(copy, chart, nil)
          {:ok, ^reading} = BarLettering.read(copy, next, letter, first_room)
        end

        reading
      end

    readings =
      for room <- rooms do
        {:ok, reading} = BarLettering.read(native, from, "R", room)
        true = reading.guide == baseline.guide
        true = reading.geometry.ordered_source == List.last(comparisons).geometry.ordered_source
        true = reading.geometry.inverse_residual < 1.0e-12
        %{regarding: reading.regarding, width: reading.geometry.projection.apparent_width}
      end

    true = length(Enum.uniq_by(readings, & &1.regarding.bearing_a)) == 8
    true = length(Enum.uniq_by(readings, &Float.round(&1.width, 8))) > 1
    {:error, :unregistered_letter_or_rooming} = BarLettering.read(native, from, "?", first_room)

    {:error, :unregistered_letter_or_rooming} =
      BarLettering.read(native, from, "R", "unappointed")

    %{side: side, chart: chart, baseline: baseline, letters: comparisons, roomings: readings}
  end

for side <- ~w(a b) do
  [a, b] = Enum.filter(signed, &(&1.side == side))

  for {left, right} <- Enum.zip(a.letters, b.letters) do
    for {p, q} <-
          Enum.zip(
            Enum.concat(left.geometry.transported),
            Enum.concat(right.geometry.transported)
          ) do
      true = norm(sub(p, CardRelationings.native_point(q, "B"))) < 1.0e-12
    end

    true = left.purchasing.road == right.purchasing.road
    true = left.purchasing.authored_bearing == -right.purchasing.signed_bearing
  end
end

# Qualify the extension path on an unserved, isolated copy of the registry.
path = "lib/public_situation_machine_turn_zero/architecture/bar_lettering.ex"

extended =
  path
  |> File.read!()
  |> String.replace("Architecture.BarLettering do", "Architecture.CR188ExtensionWitness do",
    global: false
  )
  |> String.replace("@letters ~w(C I T M W V R)", "@letters ~w(C I T M W V R H)", global: false)

[{extension, _}] = Code.compile_string(extended, Path.expand(path))
a_cards = cards.(profiles["a"])
a_origin = CardMotor.originating_bar(a_cards, "A", nil)
{:ok, h} = extension.read(a_cards, a_origin, "H", first_room)

true =
  h.definition.family == "Workshop display cell faces" and h.geometry.inverse_residual < 1.0e-12

{:error, :unregistered_letter_or_rooming} = BarLettering.read(a_cards, a_origin, "H", first_room)

staging =
  for side <- ~w(a b), chart <- ~w(A B) do
    profile = profiles[side]
    fixture = entering["hailing"][side]
    invitation = %{"invitation" => fixture["invitation"]}
    {:ok, %{receipt: hailing}} = exchange.(profile, "metadata", invitation)

    {:ok, %{stage: stage}} =
      exchange.(
        profile,
        "stage-center",
        Map.merge(invitation, %{
          "chart" => chart,
          "registration" => hailing.registration,
          "center" => hailing.projected_hailing.charts[chart].own_two
        })
      )

    true = stage.six.cut.hit.inside and is_nil(stage.acquisition)

    %{
      side: side,
      chart: chart,
      six: stage.six,
      road: stage.path.road,
      bearing: stage.path.bearing
    }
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
  readings: signed,
  browser: browser,
  retained_staging: staging,
  exact_saved_rows: true,
  extension: %{letter: h.letter, definition: h.definition, served: false}
})
