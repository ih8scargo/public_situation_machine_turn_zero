alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestBodilySection,
  AtRestGroundwardGallery,
  InscriptionResolution,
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
"psm_thirtieth_restep_gobbs_bars_yt_cr194_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_SECTIONS_PORT"))
scratch = System.fetch_env!("GOBBS_SECTIONS_SCRATCH")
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

bunting = InscriptionResolution.model()
true = length(bunting["letters"]) == 25
true = Enum.map_join(bunting["letters"], & &1["letter"]) == "THEPUBLICSITUATIONMACHINE"
true = Enum.all?(bunting["letters"], &(length(&1["samples"]) == 9))
true = is_nil(bunting["twist"]["angle"])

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

    true = a.collar.opened_at == b.collar.opened_at
    true = length(a.collar.cloth["purchases"]) == 4
    true = a.collar.cloth["inverseResidual"] < 1.0e-12
    true = is_nil(a.collar.valve["matchedAttachment"])
    true = is_nil(a.collar.mounted_cavity) and !a.collar.successor
    true = Enum.map(a.collar.tracks, & &1.address) == ~w(xtToXt xtTowardYt ytTowardYt ytToXt)

    for {in_a, in_b} <- Enum.zip(a.collar.tracks, b.collar.tracks) do
      true = norm(sub(ClaspedSections.vector(in_a.direction, "B"), in_b.direction)) < 1.0e-12
      true = norm(sub(CardRelationings.point(in_a.from, "B"), in_b.from)) < 1.0e-12
      true = in_a.inverse_residual < 1.0e-12 and in_b.inverse_residual < 1.0e-12
    end

    first = AtRestGroundwardGallery.bellows(current, "A")
    second = AtRestGroundwardGallery.bellows(current, "B")
    true = length(first.bearings) == 8
    true = Enum.map(first.slices, & &1.index) == [0, 3]
    true = is_nil(first.mounted_receiver)

    for {in_a, in_b} <- Enum.zip(first.slices, second.slices) do
      true = norm(sub(ClaspedSections.vector(in_a.normal, "B"), in_b.normal)) < 1.0e-12

      true =
        norm(sub(CardRelationings.point(in_a.post_section.point, "B"), in_b.post_section.point)) <
          1.0e-12
    end

    body_a = AtRestBodilySection.resurfacing("A")
    body_b = AtRestBodilySection.resurfacing("B")
    true = length(body_a.rows) > 20
    true = is_nil(body_a.contact) and is_nil(body_b.installed_transform)

    for {in_a, in_b} <- Enum.zip(body_a.rows, body_b.rows) do
      true = in_a.id == in_b.id

      true =
        norm(sub(ClaspedSections.vector(in_a.toward_table, "B"), in_b.toward_table)) < 1.0e-12

      true = in_a.inverse_residual < 1.0e-12 and in_b.inverse_residual < 1.0e-12
    end

    {side,
     %{
       marks: length(a.marks),
       turn: a.turn,
       collar: %{a: a.collar, b: b.collar},
       bellows: %{a: first, b: second},
       body: %{a: body_a, b: body_b}
     }}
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

write.("evidence.json", %{
  build: build,
  owners: signed,
  bunting: bunting,
  browser: browser,
  exact_saved_rows: true
})
