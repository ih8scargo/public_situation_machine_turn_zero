# Run against the exact b647190f compiled test checkout. No Endpoint or writer.
alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell, AtRestInscriptioning, AtRestOnOn, AtRestTableGauge, CageCensus,
  CardRelationings, CardThreshold, ClosingFraming, Computatorium, OperativeAtRest,
  ProjectioningManifold, TransverseCircuit
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

build = "b647190f903d855456669932986c885f9d8c063d"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(head)
stock = OperativeAtRest.prepare(build)
basis = stock.invariant_basis.helical.roundabout
shell = ApplianceShell.read(stock.scene)
reference = Computatorium.registration()
fixture = fn face ->
  AtRestInscriptioning.cages(basis, face)
end

prepared = Map.new(["A", "B"], &{&1, fixture.(&1)})
a = prepared["A"]
b = prepared["B"]
ids = Enum.map(a, & &1["id"])
^ids = Enum.map(b, & &1["id"])
true = ids == ~w(inscription-letter-17 inscription-letter-18 inscription-letter-19)
point = fn value, chart -> CardRelationings.point(value, chart) end
inverse = fn value -> CardRelationings.native_point(value, "B") end
vector = fn value -> sub(point.(value, "B"), point.([0, 0, 0], "B")) end

signed_residual =
  Enum.zip(a, b)
  |> Enum.map(fn {native, reciprocal} ->
    true = native.native == reciprocal.native
    norm(sub(native.signed.anchor, inverse.(reciprocal.signed.anchor)))
  end)
  |> Enum.max()
true = signed_residual < 1.0e-12

# A and B share one exact selected outcome. The held map models pure reference reuse.
runs = for _ <- 1..20, chart <- ["A", "B"], id <- ids, do: {chart, id}
pick = fn list, id -> Enum.find(list, &(&1["id"] == id)) end
full = fn {chart, id} -> pick.(fixture.(chart), id) end
reuse = fn {chart, id} -> pick.(prepared[chart], id) end
Enum.each(runs, fn test ->
  exact = full.(test)
  ^exact = reuse.(test)
end)
nil = reuse.({"A", "unregistered-cage"})
nil = CageCensus.resolve("EIGHT/8/0/0")

quantiles = fn values ->
  sorted = Enum.sort(values)
  for {label, p} <- [p50: 0.5, p95: 0.95], into: %{},
    do: {label, Enum.at(sorted, ceil(p * length(sorted)) - 1)}
end

measure = fn run ->
  results = Enum.map(runs, fn test ->
    {:reductions, before} = Process.info(self(), :reductions)
    {time, answer} = :timer.tc(run, [test])
    {:reductions, after_count} = Process.info(self(), :reductions)
    true = is_map(answer)
    {time, after_count - before}
  end)
  %{n: length(results), time_us: quantiles.(Enum.map(results, &elem(&1, 0))),
    reductions: quantiles.(Enum.map(results, &elem(&1, 1)))}
end

[half_here, half_across] =
  Enum.map(["half-here", "half-across"], fn id ->
    Enum.find(reference.inscriptions, &(&1.id == id))
  end)
[start, common] = half_here.points
[^common, finish] = half_across.points
from_path = [start, common, finish]
inherited = Computatorium.measures()
half_lengths = [norm(sub(common, start)), norm(sub(finish, common))]
true = abs(Enum.sum(half_lengths) - inherited.re_step) < 1.0e-12
half_inverse =
  Enum.map(from_path, fn p -> norm(sub(p, inverse.(point.(p, "B")))) end) |> Enum.max()
true = half_inverse < 1.0e-12
gauge_half = AtRestTableGauge.signed_half()
registered_here = ProjectioningManifold.reliable()["here"]
road_comparison = Computatorium.ordinary_road_measures(%{
  "fromFrame" => %{"center" => start, "basis" => registered_here["basis"]},
  "receivingFrame" => %{"center" => registered_here["center"]}
})
true = abs(road_comparison.re_step.extent - inherited.re_step) < 1.0e-12
optics = AtRestOnOn.instrument(stock.sources)
[cage_outline] = CardThreshold.source()["paths"]["c-cage"]
finite_optics = fn ray ->
  ProjectioningManifold.incidence(Enum.take(cage_outline, 4), ray.origin, ray.direction)
end

census = CageCensus.inventory()
faces = Enum.flat_map(census, & &1["faces"])
by_id = Map.new(faces, &{&1["id"], &1})
paired = Enum.filter(faces, & &1["opposite"])
Enum.each(paired, fn face ->
  opposite = by_id[face["opposite"]]
  true = opposite["opposite"] == face["id"]
  true = opposite["interface"] == face["interface"]
  true = norm(add(List.last(face["basis"]), List.last(opposite["basis"]))) < 1.0e-12
  true = norm(sub(face["origin"], opposite["origin"])) < 1.0e-12
  true = face["seam"] == nil and face["stitch"] == nil
end)

arguments = %{"revision" => build, "geometry_revision" => shell.revision, "chart" => "A"}
context = %{build: build, shell: shell}
read = fn office, id, extra ->
  {:ok, result} = TransverseCircuit.read(Map.merge(arguments, %{"office" => office, "id" => id})
    |> Map.merge(extra), context)
  result
end

circuit = TransverseCircuit.registration(build, shell)
legs = Enum.map(circuit.legs, fn %{id: id} -> read.("leg", id, %{}) end)
flat = Enum.find(legs, &(&1.id == "flat"))
glass = Enum.map(circuit.glass, fn %{id: id} -> read.("glass", id, %{}) end)
framing = read.("framing", "what-for", %{})
{:error, :held_consequential_or_unqualified} =
  TransverseCircuit.read(Map.merge(arguments, %{"office" => "re-step", "id" => "no"}), context)
{:error, :stale_revision} =
  TransverseCircuit.read(Map.put(arguments, "revision", "obsolete"), context)
{:error, :outside_bar} =
  TransverseCircuit.read(Map.merge(arguments, %{"office" => "lock", "id" => "from", "station" => 6}), context)
true = framing.actual_acquisition == false and is_nil(framing.receipt)

compiled_utc = DateTime.utc_now() |> DateTime.truncate(:second) |> DateTime.to_iso8601()
IO.puts(Jason.encode!(%{
  build: build, generatedUTC: compiled_utc, geometryRevision: stock.scene.geometry_revision,
  source_protected_specimen: prepared, maxSpecimenInverseResidual: signed_residual,
  comparisons: %{rederiveAndSelect: measure.(full), retainedChartAndSelect: measure.(reuse),
    equalityCases: length(runs), retainedExternalTermBytes: byte_size(:erlang.term_to_binary(prepared)),
    sameSelectedEncodedBytes: Enum.map(["A", "B"], fn chart ->
      id = List.first(ids)
      %{chart: chart, selected: byte_size(Jason.encode!(reuse.({chart, id}))),
        allPrepared: byte_size(Jason.encode!(prepared[chart]))}
    end)},
  half: %{offices: [half_here, half_across], A: from_path, B: Enum.map(from_path, &point.(&1, "B")),
    lengths: half_lengths, developed: Enum.sum(half_lengths), chord: norm(sub(finish, start)),
    directedA: [sub(common, start), sub(finish, common)],
    directedB: [vector.(sub(common, start)), vector.(sub(finish, common))],
    inverseResidual: half_inverse, gaugeMidplaneComparison: gauge_half,
    comparisonMeasures: inherited, detachedOriginatingFrameComparison: road_comparison},
  optics: %{fromHere: optics.from_here, cross: optics.crossing, eye: optics.eye, light: optics.light,
    cage: cage_outline, eyeToCage: finite_optics.(optics.eye), lightToCage: finite_optics.(optics.light),
    signedFlatQuarter: flat.evidence},
  census: %{summary: CageCensus.summary(census), checkedDirectedInteriorFaces: length(paired),
    address: CageCensus.resolve("EIGHT/0/0/0")},
  circuit: %{registered: circuit, legs: Enum.map(legs, &Map.take(&1, [:id, :order, :source, :extent, :limit])),
    glass: glass, framing: framing, closure: ClosingFraming.read("A"),
    refused: ~w(stale_revision outside_bar held_consequential_or_unqualified)},
  noServerOrWriter: true, schedulers: System.schedulers_online(), otp: to_string(:erlang.system_info(:otp_release))
}, pretty: true))
