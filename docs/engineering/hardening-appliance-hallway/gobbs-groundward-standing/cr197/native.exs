alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestPurchasingSurfacing,
  AtRestRestep,
  CardRelationings,
  OperativeAtRest
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
alias PublicSituationMachineTurnZeroWeb.Endpoint
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_gobbs_cr197_" <> _ = database
true = Mix.env() == :dev
port = String.to_integer(System.fetch_env!("GOBBS_PURCHASING_PORT"))
scratch = System.fetch_env!("GOBBS_PURCHASING_SCRATCH")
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

entering = Path.join(scratch, "entering-fixture.json") |> File.read!() |> Jason.decode!()

login = fn name ->
  {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
  {token, CoStewardingProfile.active(token).owner_id}
end

read = fn side ->
  {token, owner} = login.(entering[side])
  cards = Grounding.diorama_standing(token).cards
  restep = AtRestRestep.read(cards, "personal", nil)
  {Repo.get!(Standing, owner, log: false), cards, restep}
end

before =
  for side <- ~w(a b), into: %{} do
    {row, cards, restep} = read.(side)

    %{charts: %{"A" => a, "B" => b}, resolution: resolution} =
      native = AtRestPurchasingSurfacing.read(cards, restep)

    true = resolution.extent == 0.01
    true = resolution.inverse_residual < 1.0e-9 and is_nil(resolution.mounted_receiver)

    for chart <- [a, b] do
      true = abs(norm(chart.direction) - 1) < 1.0e-9
      true = abs(norm(chart.displacement) - 0.01) < 1.0e-9
      true = norm(sub(chart.from, chart.returned)) < 1.0e-9
    end

    true = norm(sub(a.toward, CardRelationings.native_point(b.toward, "B"))) < 1.0e-9
    true = length(a.relations) == length(b.relations)
    true = Enum.count(a.relations, &String.starts_with?(&1.name, "ROOMING/")) == 8
    true = Enum.any?(a.relations, &String.contains?(&1.name, "Dandelion"))
    true = Enum.any?(a.relations, &String.starts_with?(&1.name, "CUBICAL cabinet"))
    true = Enum.any?(a.relations, &(&1.phase == "archived Body comparison"))
    true = Enum.all?(a.relations, &(&1.inverse_residual < 1.0e-9))
    1 = restep.acquired.turn

    {side, %{row: row, cards: cards, native: native, count: length(a.relations)}}
  end

false = before["a"].row.owner_id == before["b"].row.owner_id

write = fn name, payload ->
  path = Path.join(scratch, name)
  File.write!(path <> ".next", Jason.encode!(payload, pretty: true))
  File.chmod!(path <> ".next", 0o600)
  File.rename!(path <> ".next", path)
end

write.("browser-fixture.json", Map.take(entering, ~w(a b)) |> Map.put("build", build))
browser_path = Path.join(scratch, "browser-done.json")

true =
  Enum.reduce_while(1..420, false, fn _, _ ->
    if File.exists?(browser_path) do
      {:halt, true}
    else
      Process.sleep(500)
      {:cont, false}
    end
  end)

for side <- ~w(a b) do
  {actual, cards, restep} = read.(side)
  %{row: expected, cards: ^cards, native: native} = before[side]
  ^expected = actual
  ^native = AtRestPurchasingSurfacing.read(cards, restep)
end

sample = before["a"].native

write.("native-result.json", %{
  executable: build,
  resolution: sample.resolution,
  charts:
    Map.new(sample.charts, fn {name, chart} ->
      {name, Map.take(chart, [:from, :toward, :direction, :displacement, :returned])}
    end),
  relation_counts: Map.new(before, fn {side, evidence} -> {side, evidence.count} end),
  owners: 2,
  saved_rows_equal: true,
  acquired_turn: 1,
  new_turns: 0,
  native_regarding_equal: true
})
