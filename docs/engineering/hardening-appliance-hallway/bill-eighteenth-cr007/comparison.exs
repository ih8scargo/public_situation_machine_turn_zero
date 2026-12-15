# Isolated comparison. Pass the receiving checkout as argv[0].
alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning, AtRestBodilySection, AtRestConjoint, CardMotor, CardThreshold,
  CageCensus, CardRelationings, EncompassingCards, FurnishingSurface, HelicalNext, NinthPerch,
  OperativeAtRest, RoundaboutRegarding
}

[repo] = System.argv()
build = "b647190f903d855456669932986c885f9d8c063d"
base = "d15137eb66185f3d844380d266f1666acec24508"
lib = "lib/public_situation_machine_turn_zero/architecture"
path = Path.join(lib, "at_rest_conjoint.ex")
names = ~w(at_rest_conjoint at_rest_docenting at_rest_harbor groundward_upstanding helical_next)
modules = Enum.map(names, &Path.join(lib, &1 <> ".ex"))
git = fn args ->
  {result, 0} = System.cmd("git", args, cd: repo)
  result
end
true = Enum.sort(String.split(git.(["diff", "--name-only", base, build, "--", lib]), "\n", trim: true)) ==
  Enum.sort(modules)
extract = Path.join(System.tmp_dir!(), "rail-line-" <> System.pid())
File.mkdir!(extract)
fixture = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
for file <- [fixture | modules] do
  local = Path.join(extract, file)
  File.mkdir_p!(Path.dirname(local))
  File.write!(local, git.(["show", "#{build}:#{file}"]))
end
Code.compiler_options(ignore_module_conflict: true)
{:ok, _, _} = Kernel.ParallelCompiler.compile(Enum.map(modules, &Path.join(extract, &1)))
source = File.read!(Path.join(extract, path))
prototype =
  source
  |> String.replace("defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjoint do",
    "defmodule ReferenceGeometryWitnessPrototype do", global: false)
  |> String.replace("def read(cards, sources, chart, groundward, basis, phase_context)",
    "def read(cards, sources, chart, groundward, basis, phase_context, fixed)", global: false)
  |> String.replace("    reliable_six = reliable_six(body.seat)",
    "    reliable_six = fixed.reliable_six", global: false)
  |> String.replace("    NinthPerch,\n", "", global: false)
  |> String.replace("    RoundaboutRegarding,\n", "", global: false)
  |> String.replace("    perch = NinthPerch.read()", "    perch = fixed.perch", global: false)
  |> String.replace("    placed = RoundaboutRegarding.read(basis.roundabout, chart)", "    placed = fixed.placed", global: false)

true = Enum.all?(~w(reliable_six perch placed), &String.contains?(prototype, "fixed." <> &1))
[{ReferenceGeometryWitnessPrototype, _}] = Code.compile_string(prototype, Path.expand(path))
stock = OperativeAtRest.prepare(build)
basis = stock.invariant_basis.helical
geometry = stock.scene.geometry_revision
context = %{revision: build, geometry_revision: geometry, scope: "test-scope",
  owner_scope: "test-owner", turn: 0, draft_digest: nil}
ground = %{folder: nil, file: nil, acquired_file: nil, comparison: nil, provenance: nil,
  standing: "Fresh synthetic authorized read"}
command = fn cards, event, params ->
  {:ok, next} = CardMotor.command(cards, :ft, event, Map.put(params, "holding", "synthetic"))
  next
end
idle = CardMotor.initial()
draft = idle |> command.("ordinary_aboard", %{}) |> command.("ordinary_text", %{"text" => "Synthetic reference", "turn" => "0"})
pivot = command.(draft, "ordinary_regarding", %{"occasion"=> FurnishingSurface.ordinary_occasion(draft),
  "action"=>"point", "along"=>0, "pivot"=>18, "address"=>[0,0]})
variants = [
  {idle, ground, context},
  {draft, %{ground | standing: "Changed fresh draft reading"}, context},
  {pivot, ground, context}
]

fixed_for = fn chart ->
  body = AtRestBodilySection.read()
  [seam | _] = hd(CardThreshold.source()["seam"]["halfSections"])["path"]
  %{reliable_six: AnchoredProjectioning.tongue(seam, body.seat),
    perch: NinthPerch.read(), placed: RoundaboutRegarding.read(basis.roundabout, chart)}
end

summarize = fn samples ->
  Map.new([p50: 0.5, p95: 0.95], fn {k, q} ->
    ordered = Enum.sort(samples)
    {k, Enum.at(ordered, ceil(length(ordered) * q) - 1)}
  end)
end

measure = fn n, run ->
  Enum.each(1..6, fn _ -> run.() end)
  samples = for _ <- 1..n do
    {:reductions, r0} = Process.info(self(), :reductions)
    {:memory, m0} = Process.info(self(), :memory)
    {us, result} = :timer.tc(run)
    {:reductions, r1} = Process.info(self(), :reductions)
    {:memory, m1} = Process.info(self(), :memory)
    {:erlang.phash2(result), us, r1 - r0, m1 - m0}
  end
  %{n: n, elapsed_us: summarize.(Enum.map(samples, &elem(&1, 1))),
    reductions: summarize.(Enum.map(samples, &elem(&1, 2))),
    process_memory_delta_bytes: summarize.(Enum.map(samples, &elem(&1, 3)))}
end

fields = ~w(sections reliable_six workshop cloth_wedgings regarding workshop_fitment conjoint_zero appointed_body)a

readings = Map.new(["A","B"], fn chart ->
  fixed = fixed_for.(chart)
  full = fn {cards,g,c} -> AtRestConjoint.read(cards, stock.sources, chart, g, basis, c) end
  reused = fn {cards,g,c} ->
    ReferenceGeometryWitnessPrototype.read(cards, stock.sources, chart, g, basis, c, fixed)
  end
  Enum.each(variants, fn args ->
    exact = full.(args)
    ^exact = reused.(args)
  end)
  args = hd(variants)
  reading = full.(args)
  reduced = Map.drop(reading, fields)
  ^reading = Map.merge(reduced, Map.take(reading, fields))
  {chart, %{full: measure.(24, fn -> full.(args) end),
    bounded_reuse: measure.(24, fn -> reused.(args) end),
    reference_rebuild: measure.(24, fn -> full.(args) end),
    fixed_recovery: measure.(24, fn -> fixed_for.(chart) end),
    full_encoding: measure.(24, fn -> Jason.encode!(reading) end),
    omitted_fragment_encoding: measure.(24, fn -> Jason.encode!(reduced) end),
    full_payload_json_bytes: byte_size(Jason.encode!(reading)),
    omitted_fragment_json_bytes: byte_size(Jason.encode!(reduced)),
    fixed_external_term_bytes: byte_size(:erlang.term_to_binary(fixed)),
    exact_full_equality_cases: length(variants)}}
end)

packet = %{"revision"=>build, "geometry_revision"=>geometry, "scope"=>context.scope,
  "owner_scope"=>context.owner_scope, "turn"=>0, "draft_digest"=>nil, "ordinal"=>0,
  "chart"=>"A", "source"=>CardMotor.face(0, "A")["id"],"mode"=>"thing", "elected"=>true}
{:ok, _} = EncompassingCards.read(packet, context, stock.sources)
for {key, invalid, error} <- [
  {"revision", "stale", :stale_revision}, {"geometry_revision", "stale", :stale_geometry_revision},
  {"scope", "foreign", :foreign_receiver}, {"owner_scope", "foreign", :foreign_owner},
  {"turn", 1, :stale_turn}, {"draft_digest", "stale", :stale_draft},
  {"source", "foreign", :wrong_source}, {"elected", false, :missing_election}
] do
  {:error, ^error} = EncompassingCards.read(Map.put(packet, key, invalid), context, stock.sources)
end

ref = HelicalNext.reference()
index = 9
station_readings = Map.new(["A", "B"], fn chart ->
  full = fn ->
    regard = HelicalNext.regarding(ref, chart)
    %{station: Enum.find(regard.stations, &(&1.index == index)),
      stations: Enum.map(regard.stations, & &1.index), source: regard.source, fixed_eye: regard.fixed_eye}
  end
  selected = fn -> HelicalNext.regarding_station(ref, chart, index) end
  exact = full.()
  ^exact = selected.()
  nil = HelicalNext.regarding_station(ref, chart, 17)
  {chart, %{full_chart_then_select: measure.(120, full), native_station_only: measure.(120, selected),
    station_json_bytes: byte_size(Jason.encode!(exact)), station: exact.station,
    indices: exact.stations, eye: exact.fixed_eye}}
end)

defmodule RailLineHEExComparison do
  use Phoenix.Component

  attr :world, :map, required: true
  def coarse(assigns) do
    ~H"""
    <section id="reference"><%= @world |> Map.fetch!(:cage) %></section><output id="regard"><%= @world |> Map.fetch!(:regard) %></output>
    """
  end

  attr :cage, :string, required: true
  attr :regard, :string, required: true
  def separated(assigns) do
    ~H"""
    <section id="reference"><%= @cage %></section><output id="regard"><%= @regard %></output>
    """
  end
end

cage = CageCensus.resolve([0, 0, 0])
cage_native = CardThreshold.source()["paths"]["c-cage"]
cage_data = Jason.encode!(cage)
old = Jason.encode!(HelicalNext.regarding_station(ref, "A", 8))
new = Jason.encode!(HelicalNext.regarding_station(ref, "A", 9))
world = %{cage: cage_data, regard: new}
coarse = fn -> RailLineHEExComparison.coarse(%{world: world, __changed__: %{world: true}}).dynamic.(true) end
separate = fn -> RailLineHEExComparison.separated(%{cage: cage_data, regard: new,
  __changed__: %{regard: old}}).dynamic.(true) end
[fixed_slot, changing_slot] = coarse.()
[nil, ^changing_slot] = separate.()
html = fn render -> render |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary() end
true = html.(RailLineHEExComparison.coarse(%{world: world})) ==
  html.(RailLineHEExComparison.separated(%{cage: cage_data, regard: new}))
heex = %{coarse: measure.(120, coarse), separated: measure.(120, separate),
  dynamic_slots_coarse: 2, dynamic_slots_separated: 1,
  unchanged_escaped_iodata_bytes: :erlang.iolist_size(fixed_slot),
  changed_escaped_iodata_bytes: :erlang.iolist_size(changing_slot)}

{:error, held_onward} = HelicalNext.onward(idle)
points_a = for n <- 0..16, do: HelicalNext.regarding_station(ref, "A", n).station.point.regarded
points_b = for n <- 0..16, do: HelicalNext.regarding_station(ref, "B", n).station.point.regarded
returned = Enum.map(points_b, &CardRelationings.native_point(&1, "B"))
residual = Enum.zip(points_a, returned) |> Enum.flat_map(fn {a, b} -> Enum.zip_with(a, b, &abs(&1 - &2)) end) |> Enum.max()
true = residual < 1.0e-12
rail_path = "docs/architecture/inspectioning/machine-atlas/third/rail-source.json"
rail = Jason.decode!(git.(["show", "#{build}:#{rail_path}"]))
File.rm_rf!(extract)
IO.puts(Jason.encode!(%{executable: build, tree: String.trim(git.(["rev-parse", build <> "^{tree}"])),
  basis_build: base, compiled_architecture_modules: modules, geometry: geometry,
  otp: to_string(:erlang.system_info(:otp_release)), elixir: System.version(),
  schedulers: System.schedulers_online(), reused: ~w(reliable_six perch placed),
  exact_case_labels: ~w(anonymous authored pivot), existing_card_adverse_controls: 8,
  live_server_or_store_started: false, charts: readings, station_selection: station_readings,
  heex_prototype: heex, native: %{station_a: points_a, station_b: points_b, inverse_max_component_residual: residual,
    rail_source: rail_path, rail_reference: Enum.map(rail["samples"], &Map.take(&1, ~w(id point tangent))),
    cage_sample: cage, cage_threshold: cage_native, fixed_eye: ref.eye, independent_light: ref.light,
    next_pitch: ref.next_pitch, seat: ref.seat, ground_to_seam: ref.ground_to_seam,
    missing_mounted_opening: is_nil(ref.opening.mounted_boundary), held_onward_refusal: held_onward}},
  pretty: true))
