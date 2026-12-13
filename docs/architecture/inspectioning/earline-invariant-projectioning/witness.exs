# Standalone in-memory audit. No application start or Repo is required.
defmodule Earline.ProjectioningWitness do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    BoundedStageOne,
    CardMotor,
    EighteenthFiling,
    FurnishingSurface,
    OperativeAtRest,
    RoundaboutRegarding,
    TheatreStanding,
    TwoZeroLocalities
  }

  @build "31ed0c90e4cab4352eebc813abe646a7154f5aad"
  @holding "personal"
  @charts ~w(A B)
  @states ~w(arriving authored first second)a
  @standing_candidates ~w(authority chart reliable_six cloth_wedgings workshop computing optical regarding)a
  @shared {__MODULE__, :read_only_bench_stock}

  def run(out) do
    {stock, cold} = observe(fn -> OperativeAtRest.prepare(@build) end)
    cases = states()
    matrix = Map.new(for c <- @charts, s <- @states, do: {{c, s}, read(stock, cases, s, c)})
    reference = stock.invariant_basis.helical.roundabout
    roundabout = Map.new(@charts, &{&1, RoundaboutRegarding.read(reference, &1)})
    keys = stable_fields(matrix)

    cases_guard =
      Map.new(matrix, fn {{chart, state}, packet} ->
        {{chart, state}, guard(stock, cases, state, chart, packet)}
      end)

    fragments =
      Map.new(matrix, fn {{chart, state} = id, packet} ->
        stable = Map.take(packet, keys)
        changed = Map.drop(packet, keys)
        proof = cases_guard[id]
        digest = fingerprint(stable)
        envelope = %{reference: digest, chart: chart, context: proof, fields: changed}
        true = Map.merge(stable, changed) == packet
        packet_with_refusals = Map.merge(stable, envelope.fields)
        true = packet_with_refusals.held == packet.held
        true = packet_with_refusals.groundward == packet.groundward
        {{chart, state}, %{stable: stable, envelope: envelope, full: packet}}
      end)

    first = fragments[{"A", :arriving}]
    {:ok, exact} = resolve(first.envelope, first.stable, first.envelope.context)
    true = exact == first.full
    refuse_variations(first)
    true = matrix[{"A", :first}].material != matrix[{"A", :second}].material
    true = matrix[{"A", :authored}].groundward != matrix[{"A", :arriving}].groundward
    true = matrix[{"A", :arriving}].optical == matrix[{"A", :second}].optical

    full = fn -> read(stock, cases, :arriving, "A") |> Jason.encode!() end
    compact_repeat = fn -> repeat(first.envelope, first.envelope.context) |> Jason.encode!() end

    warm_miss = fn ->
      stock |> read(cases, :second, "A") |> Map.drop(keys) |> Jason.encode!()
    end

    all = %{
      measured: %{
        runtime: %{
          elixir: System.version(),
          otp: System.otp_release(),
          schedulers: System.schedulers_online()
        },
        cold_stock: cold,
        traces: %{
          full_ninth_A: file_reads(full),
          full_ninth_B: file_reads(fn -> read(stock, cases, :arriving, "B") end),
          full_roundabout_B: file_reads(fn -> RoundaboutRegarding.read(reference, "B") end)
        },
        warm_full_ninth: series(32, full),
        warm_full_on_material_miss: series(24, warm_miss),
        warm_authorized_repeat_comparison: series(100, compact_repeat),
        warm_changed_data_encoding_only:
          series(100, fn -> Jason.encode!(fragments[{"A", :second}].envelope) end),
        warm_full_roundabout:
          series(100, fn -> RoundaboutRegarding.read(reference, "B") |> Jason.encode!() end),
        warm_bearing_index:
          series(100, fn ->
            bearing(roundabout["B"], 24, stock.scene.geometry_revision) |> Jason.encode!()
          end),
        computing_A_twice: series(32, fn -> computing_pair(cases.arriving) end),
        computing_A_once: series(32, fn -> same_chart_computing(cases.arriving) end),
        eighteenth_integrity_read: series(32, fn -> {:ok, _} = EighteenthFiling.fetch() end),
        four_callers_full: parallel(full, 4, 12),
        four_callers_repeat: parallel(compact_repeat, 4, 12)
      },
      packet_comparison: %{
        reference_keys: keys,
        scoped_held_and_authorship_always_in_current_fields: true,
        per_case:
          Map.new(fragments, fn {{chart, state}, fragment} ->
            {chart <> "/" <> Atom.to_string(state), byte_profile(fragment)}
          end),
        roundabout_B: %{
          full_bytes: encoded_size(roundabout["B"]),
          bearing_only_comparison_bytes:
            encoded_size(bearing(roundabout["B"], 24, stock.scene.geometry_revision)),
          station_controls: locate_all(roundabout["B"], stock.scene.geometry_revision)
        }
      },
      custody_controls: %{
        reference_stamp_and_receiver_refusals: true,
        semantic_full_reconstruction_A_B_each_case: true,
        earlier_chart_retains_own_prepared_evidence: true,
        synthetic_material_revision_changes_required: true,
        existing_authorized_Filing_and_SQL_from_prior_report: true,
        native_operations_or_changes_to_served_machine: false
      },
      copy_comparison: memory(16, first.stable),
      executable: @build,
      geometry: stock.scene.geometry_revision
    }

    File.write!(out, Jason.encode!(all, pretty: true) <> "\n")
  end

  defp states do
    initial = CardMotor.initial()
    {:ok, seated} = CardMotor.command(initial, :ft, "ordinary_aboard", %{"holding" => @holding})
    authored = draft(seated, "Earline · held String", 0)
    first = issue(authored, 0.0)
    second = first |> draft("Earline · particular successor", 1) |> issue(-1.25)
    %{arriving: initial, authored: authored, first: first, second: second}
  end

  defp draft(cards, text, turn) do
    {:ok, draft} =
      CardMotor.command(cards, :ft, "ordinary_text", %{"text" => text, "turn" => to_string(turn)})

    {:ok, staged} = CardMotor.command(draft, :ft, "ordinary_square", %{"index" => 3})
    staged
  end

  defp issue(staged, bearing) do
    proposal = FurnishingSurface.ordinary_proposal(staged, bearing)

    request = %{
      "holding" => @holding,
      "bearing" => proposal["bearing"],
      "token" => FurnishingSurface.token(staged, proposal)
    }

    {:error, _} = CardMotor.command(staged, :tf, "surface_open", request)
    {:ok, cards} = CardMotor.command(staged, :ft, "surface_open", request)
    cards
  end

  defp read(stock, cases, state, chart) do
    cards = cases[state]
    turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0

    phase =
      BoundedStageOne.context(
        @build,
        stock.scene.geometry_revision,
        @holding,
        %{turn: turn},
        cards
      )

    ground = %{
      folder: nil,
      file: nil,
      acquired_file: nil,
      standing: "Synthetic " <> Atom.to_string(state)
    }

    AtRestConjoint.read(cards, stock.sources, chart, ground, stock.invariant_basis.helical, phase)
  end

  defp stable_fields(packets) do
    stable =
      Enum.filter(@standing_candidates, fn key ->
        Enum.all?(@charts, fn chart ->
          values = for state <- @states, do: Map.fetch!(packets[{chart, state}], key)
          length(Enum.uniq(values)) == 1
        end)
      end)

    true = Enum.all?([:workshop, :computing, :regarding, :optical], &(&1 in stable))
    stable
  end

  defp guard(stock, cases, state, chart, packet) do
    %{
      build: @build,
      geometry: stock.scene.geometry_revision,
      owner_scope: "isolated-proof-owner",
      holding: @holding,
      receiver: fingerprint(packet.regarding),
      chart: chart,
      evidence_revision: fingerprint({cases[state], packet.groundward})
    }
  end

  defp resolve(envelope, stable, current) do
    if envelope.context == current && envelope.reference == fingerprint(stable) do
      {:ok, Map.merge(stable, envelope.fields)}
    else
      {:error, :stale}
    end
  end

  defp repeat(%{context: current, reference: ref}, current),
    do: %{reference: ref, authorized: current, changes: []}

  defp repeat(_, _), do: %{refusal: "Recover the current signed source and receiver."}

  defp refuse_variations(fragment) do
    envelope = fragment.envelope

    for field <- [
          :build,
          :geometry,
          :owner_scope,
          :holding,
          :receiver,
          :chart,
          :evidence_revision
        ] do
      wrong = Map.put(envelope.context, field, "different")
      {:error, :stale} = resolve(envelope, fragment.stable, wrong)
      %{refusal: _} = repeat(envelope, wrong)
    end

    {:error, :stale} =
      resolve(%{envelope | reference: "different"}, fragment.stable, envelope.context)
  end

  defp byte_profile(fragment) do
    %{
      full: encoded_size(fragment.full),
      stable_reference: encoded_size(fragment.stable),
      changed_with_context: encoded_size(fragment.envelope),
      same_revision_repeat: encoded_size(repeat(fragment.envelope, fragment.envelope.context))
    }
  end

  defp bearing(stock, index, revision),
    do: %{source: stock.spatial_source, geometry: revision, chart: stock.chart, station: index}

  defp locate_all(stock, revision) do
    for {station, index} <- Enum.with_index(stock.stations) do
      %{station: ^index} = bearing(stock, index, revision)
      ^station = Enum.at(stock.stations, index)
    end

    length(stock.stations)
  end

  defp computing_pair(cards) do
    {TwoZeroLocalities.read("computering", "A", cards),
     TwoZeroLocalities.read("computering", "A", cards)}
  end

  defp same_chart_computing(cards) do
    one = TwoZeroLocalities.read("computering", "A", cards)
    {one, one}
  end

  defp fingerprint(value) do
    :crypto.hash(:sha256, :erlang.term_to_binary(value, [:deterministic]))
    |> Base.encode16(case: :lower)
  end

  defp encoded_size(value), do: byte_size(Jason.encode!(value))

  defp series(n, fun) do
    for _ <- 1..4, do: fun.()
    runs = for _ <- 1..n, do: elem(observe(fun), 1)
    summarize(runs)
  end

  defp observe(fun) do
    reductions = info(:reductions)
    memory = info(:memory)
    {microseconds, result} = :timer.tc(fun)

    {result,
     %{
       microseconds: microseconds,
       reductions: info(:reductions) - reductions,
       process_bytes_before: memory,
       process_bytes_after: info(:memory),
       mailbox: info(:message_queue_len)
     }}
  end

  defp info(field), do: elem(Process.info(self(), field), 1)

  defp parallel(fun, callers, each) do
    parent = self()

    jobs =
      for _ <- 1..callers do
        Task.async(fn ->
          send(parent, :ready)

          receive do
            :go -> :ok
          end

          for _ <- 1..each, do: elem(observe(fun), 1)
        end)
      end

    for _ <- jobs,
        do:
          (receive do
             :ready -> :ok
           end)

    {cpu_before, _} = :erlang.statistics(:runtime)
    start = System.monotonic_time(:microsecond)
    Enum.each(jobs, &send(&1.pid, :go))
    samples = jobs |> Task.await_many(30_000) |> List.flatten()
    {cpu_after, _} = :erlang.statistics(:runtime)

    %{
      wall_microseconds: System.monotonic_time(:microsecond) - start,
      vm_cpu_milliseconds: cpu_after - cpu_before,
      callers: callers,
      samples: summarize(samples)
    }
  end

  defp memory(n, value) do
    :persistent_term.put(@shared, value)
    external = :erlang.term_to_binary(value)
    pooled = resident(n, fn -> :persistent_term.get(@shared) end)
    copied = resident(n, fn -> :erlang.binary_to_term(external, [:safe]) end)

    %{
      processes: n,
      shared_process_bytes: pooled,
      copied_process_bytes: copied,
      static_external_term_bytes: byte_size(external),
      flat_term_words: :erts_debug.flat_size(value)
    }
  after
    :persistent_term.erase(@shared)
  end

  defp resident(n, producer) do
    parent = self()

    jobs =
      for _ <- 1..n do
        Task.async(fn ->
          value = producer.()
          :erlang.garbage_collect()
          send(parent, {:resident, info(:memory)})

          receive do
            :done -> :erlang.phash2(value)
          end
        end)
      end

    bytes =
      for _ <- jobs,
          do:
            (receive do
               {:resident, bytes} -> bytes
             end)

    Enum.each(jobs, &send(&1.pid, :done))
    true = jobs |> Task.await_many() |> Enum.uniq() |> length() == 1
    Enum.sum(bytes)
  end

  defp file_reads(fun) do
    parent = self()
    trace = spawn(fn -> collect_reads(parent, []) end)
    :erlang.trace_pattern({:file, :read_file, 1}, true, [:local])
    :erlang.trace(self(), true, [:call, {:tracer, trace}])
    _ = fun.()
    :erlang.trace(self(), false, [:call])
    ref = :erlang.trace_delivered(self())

    receive do
      {:trace_delivered, _, ^ref} -> :ok
    end

    send(trace, :report)

    receive do
      {:files, reads} -> reads
    end
  after
    :erlang.trace_pattern({:file, :read_file, 1}, false, [:local])
  end

  defp collect_reads(parent, rows) do
    receive do
      {:trace, _, :call, {:file, :read_file, [path]}} ->
        collect_reads(parent, [Path.basename(to_string(path)) | rows])

      :report ->
        send(parent, {:files, Enum.frequencies(rows)})
    end
  end

  defp summarize(samples) do
    Map.new(Map.keys(hd(samples)), fn key ->
      values = Enum.sort(Enum.map(samples, &Map.fetch!(&1, key)))
      n = length(values)

      {key,
       %{
         n: n,
         min: hd(values),
         p50: Enum.at(values, ceil(n * 0.5) - 1),
         p95: Enum.at(values, ceil(n * 0.95) - 1),
         max: List.last(values)
       }}
    end)
  end
end

Earline.ProjectioningWitness.run(hd(System.argv()))
