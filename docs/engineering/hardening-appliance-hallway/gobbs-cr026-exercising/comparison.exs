alias PublicSituationMachineTurnZero.Architecture.{EncompassingCards, OperativeAtRest}

defmodule ComparisonProbe do
  def meter(fun) do
    before = elem(Process.info(self(), :reductions), 1)
    {micros, result} = :timer.tc(fun)
    {micros, elem(Process.info(self(), :reductions), 1) - before, result}
  end

  def median(values), do: values |> Enum.sort() |> Enum.at(div(length(values), 2))

  def measure(params, context, sources) do
    {read_us, read_reds, readings} =
      meter(fn ->
        Enum.map(params, fn request ->
          {:ok, reading} = EncompassingCards.read(request, context, sources)
          reading
        end)
      end)

    {encode_us, encode_reds, bytes} =
      meter(fn -> Enum.sum_by(readings, &byte_size(Jason.encode!(&1))) end)

    %{
      read_us: read_us,
      read_reductions: read_reds,
      encode_us: encode_us,
      encode_reductions: encode_reds,
      reading_bytes: bytes
    }
  end
end

[build] = System.argv()
%{sources: sources} = OperativeAtRest.prepare(build)

context = %{
  revision: build,
  geometry_revision: "signed-reference",
  scope: "fixture",
  owner_scope: "fixture-owner",
  turn: 0,
  draft_digest: "fixture-draft"
}

current = Map.new(context, fn {key, value} -> {Atom.to_string(key), value} end)

full =
  for card <- EncompassingCards.index(), chart <- ["A", "B"] do
    Map.merge(current, %{
      "ordinal" => card.ordinal,
      "chart" => chart,
      "source" => card.charts[chart],
      "elected" => true,
      "mode" => "thing"
    })
  end

referenced =
  Enum.with_index(full, fn request, index ->
    if index < 2, do: request, else: Map.put(request, "comparison_chart", request["chart"])
  end)

# Warm both read paths before taking interleaved caller-process samples.
for requests <- [full, referenced], do: ComparisonProbe.measure(requests, context, sources)

pairs =
  for _iteration <- 1..7 do
    {ComparisonProbe.measure(full, context, sources),
     ComparisonProbe.measure(referenced, context, sources)}
  end

result =
  Map.new([full: 0, reference: 1], fn {label, index} ->
    samples = Enum.map(pairs, &elem(&1, index))

    values =
      Map.new(hd(samples), fn {key, _} ->
        {key, samples |> Enum.map(&Map.fetch!(&1, key)) |> ComparisonProbe.median()}
      end)

    {label, values}
  end)

IO.puts(Jason.encode!(%{build: build, batches: 7, readings_per_batch: 20, offline: result}))
