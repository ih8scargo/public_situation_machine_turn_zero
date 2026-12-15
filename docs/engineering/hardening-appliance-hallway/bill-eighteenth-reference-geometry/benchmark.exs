# Run from the exact candidate checkout with compiled dependencies and MIX_ENV=test.
# This local comparison compiles a separate module in memory. It never loads a server or store.
alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning, AtRestBodilySection, AtRestConjoint, CardMotor, CardThreshold,
  EncompassingCards, FurnishingSurface, NinthPerch, OperativeAtRest, RoundaboutRegarding
}

build = "d15137eb66185f3d844380d266f1666acec24508"
{actual, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(actual)

path = "lib/public_situation_machine_turn_zero/architecture/at_rest_conjoint.ex"
source = File.read!(path)
prototype =
  source
  |> String.replace("defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjoint do",
    "defmodule ReferenceGeometryWitnessPrototype do", global: false)
  |> String.replace("def read(cards, sources, chart, groundward, basis, phase_context)",
    "def read(cards, sources, chart, groundward, basis, phase_context, fixed)", global: false)
  |> String.replace(~s'    [seam | _] = hd(CardThreshold.source()["seam"]["halfSections"])["path"]\n    reliable_six = AnchoredProjectioning.tongue(seam, body.seat)',
    "    reliable_six = fixed.reliable_six", global: false)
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
  {chart, %{full: measure.(36, fn -> full.(args) end),
    bounded_reuse: measure.(36, fn -> reused.(args) end),
    reference_rebuild: measure.(36, fn -> full.(args) end),
    fixed_recovery: measure.(36, fn -> fixed_for.(chart) end),
    full_encoding: measure.(36, fn -> Jason.encode!(reading) end),
    omitted_fragment_encoding: measure.(36, fn -> Jason.encode!(reduced) end),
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

IO.puts(Jason.encode!(%{executable: build, geometry: geometry, schedulers: System.schedulers_online(),
  reused: ~w(reliable_six perch placed), exact_case_labels: ~w(anonymous authored pivot),
  existing_card_adverse_controls: 8, live_server_or_store_started: false, charts: readings},
  pretty: true))
