alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, HelicalNext}

reference = HelicalNext.reference()
indices = Enum.to_list(0..16)
select = fn chart, index ->
  read = HelicalNext.regarding(reference, chart)

  %{
    station: Enum.find(read.stations, &(&1.index == index)),
    stations: Enum.map(read.stations, & &1.index),
    source: read.source,
    fixed_eye: read.fixed_eye
  }
end

native = fn chart, index -> HelicalNext.regarding_station(reference, chart, index) end

measure = fn fun, input ->
  for index <- input, do: fun.(index)

  for index <- input do
    before = Process.info(self(), [:reductions, :memory]) |> Map.new()
    {microseconds, answer} = :timer.tc(fn -> fun.(index) end)
    after_read = Process.info(self(), [:reductions, :memory]) |> Map.new()

    %{
      index: index,
      elapsed_us: microseconds,
      reductions: after_read.reductions - before.reductions,
      heap_bytes: after_read.memory - before.memory,
      digest: :erlang.phash2(answer)
    }
  end
end

charts = Map.new(["A", "B"], fn chart ->
  pairs = Enum.map(indices, fn index ->
    same = select.(chart, index)
    ^same = native.(chart, index)
    same.station
  end)
  nil = native.(chart, 17)

  sequences = %{
    repeated: List.duplicate(9, 136),
    varied: List.flatten(List.duplicate(indices, 8))
  }

  workloads = Map.new(sequences, fn {label, input} ->
    full = measure.(fn index -> select.(chart, index) end, input)
    selected = measure.(fn index -> native.(chart, index) end, input)
    digests = fn rows -> Enum.map(rows, & &1.digest) end
    true = digests.(full) == digests.(selected)
    {label, %{full: full, selected: selected}}
  end)

  {chart, %{exact_mapped_stations: pairs, workloads: workloads, out_of_range_refused: true}}
end)

residuals = Enum.zip_with(charts["A"].exact_mapped_stations, charts["B"].exact_mapped_stations, fn a, b ->
  native_b = CardRelationings.native_point(b.point.regarded, "B")
  Enum.zip_with(a.point.regarded, native_b, fn x, y -> abs(x - y) end) |> Enum.max()
end)

result = %{era: "b647190f903d855456669932986c885f9d8c063d", schedulers: System.schedulers_online(),
           scope: "pure compiled station derivation without LiveView, filesystem fetch or fixture acquisition",
           inverse_max_component_residual: Enum.max(residuals), charts: charts}
IO.puts(Jason.encode!(result))
