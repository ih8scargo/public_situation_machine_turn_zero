# Run only with the documented isolated dev database and Cabinet.
defmodule Earline.RecursiveWitness do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    BoundedStageOne,
    CardMotor,
    FurnishingSurface,
    OperativeAtRest,
    RoundaboutGallery,
    RoundaboutRegarding
  }

  alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, Resources, Standing}
  @build "31ed0c90e4cab4352eebc813abe646a7154f5aad"

  def run(output) do
    Logger.configure(level: :warning)
    "earline_recursive_dev" = Repo.config()[:database]
    55439 = Repo.config()[:port]
    root = System.fetch_env!("PSM_GROUNDWARD_CABINET_ROOT")
    true = Path.basename(root) == "cabinet"
    true = String.starts_with?(Path.dirname(root), "/tmp/psm-earline-recursive.")
    "earline_recursive_dev" = System.fetch_env!("PSM_COMPOSITION_FIXTURE_DB")

    :ok =
      :telemetry.attach(
        "earline-isolated-measurement",
        [:public_situation_machine_turn_zero, :repo, :query],
        &__MODULE__.query/4,
        nil
      )

    stock = OperativeAtRest.prepare(@build)
    basis = stock.invariant_basis.helical
    gallery = RoundaboutGallery.initial()
    owner = new_owner()
    %{standing: standing} = Repo.get!(Standing, owner)
    {:ok, _} = Resources.select("personal", "personal", "personal")

    true =
      RoundaboutRegarding.read(basis.roundabout, "B") ==
        RoundaboutRegarding.read(basis.roundabout, "B")

    cards = CardMotor.initial()

    phase =
      BoundedStageOne.context(@build, stock.scene.geometry_revision, owner, %{turn: 0}, cards)

    ground = %{standing: "Synthetic read", file: nil, acquired_file: nil}

    reading = fn ->
      %{} = AtRestConjoint.read(cards, stock.sources, "A", ground, basis, phase)
    end

    first = selected(owner, ["garden"], "garden-notes")
    second = selected(owner, ["garden", "plans"], "garden-log")

    paths = %{
      "manifest_root_descriptor" =>
        series(100, fn -> Resources.select("personal", "personal", "personal") end),
      "owner_root_folder" =>
        series(100, fn -> Grounding.ordinary_resources(owner, "personal", [], nil, 0) end),
      "owner_depth_1_file" => series(100, fn -> selected(owner, ["garden"], "garden-notes") end),
      "owner_depth_2_file" =>
        series(100, fn -> selected(owner, ["garden", "plans"], "garden-log") end),
      "owner_depth_2_same_parent_other_branch" =>
        series(100, fn -> selected(owner, ["garden", "plans"], "garden-bed-a") end),
      "owner_depth_2_rejected_skip" =>
        series(100, fn ->
          {:error, :resource} = Grounding.ordinary_resources(owner, "personal", ["plans"], nil, 0)
        end),
      "roundabout_signed_spatial" =>
        series(100, fn -> RoundaboutRegarding.read(basis.roundabout, "B") end),
      "roundabout_archive_listing" => series(100, fn -> RoundaboutGallery.view(gallery) end),
      "conjoint_geometry_A" => series(30, reading),
      "conjoint_geometry_A_and_jason" => series(30, fn -> Jason.encode!(reading.()) end)
    }

    %{standing: ^standing} = Repo.get!(Standing, owner)
    {:ok, %{files: []}} = Grounding.cabinet(owner, :tf)
    assert_forbidden_paths(owner)

    warm_owner = new_owner()
    selection = selected(warm_owner, ["garden"], "garden-notes")
    _ = issue(warm_owner, prepare(warm_owner, selection, 0), 0.0)

    acquisitions =
      for _ <- 1..16 do
        holder = new_owner()
        draft_one = selected(holder, ["garden"], "garden-notes")
        draft_two = selected(holder, ["garden", "plans"], "garden-log")
        initial = prepare(holder, draft_one, 0)
        {one, first_sample} = measure(fn -> issue(holder, initial, 0.0) end)
        authored_one = AuthoredOrigin.read(one)["record"]
        true = authored_one["descriptor"] == first["descriptor"]
        {replayed, retry_sample} = measure(fn -> issue(holder, initial, 0.0) end)
        {:ok, %{"cardMotor" => ^replayed}} = Grounding.read(holder)
        next = prepare(holder, draft_two, 1)
        {two, second_sample} = measure(fn -> issue(holder, next, -1.25) end)
        authored_two = AuthoredOrigin.read(two)["record"]
        true = authored_two["descriptor"] == second["descriptor"]
        true = authored_two["predecessor"]["turn"] == 1
        {:ok, %{files: files}} = Grounding.cabinet(holder, :tf)
        [1, 2] = Enum.sort(Enum.map(files, & &1.entry["turn"]))
        {first_sample, second_sample, retry_sample}
      end

    pairs =
      for _ <- 1..8 do
        holder = new_owner()
        prior = prepare(holder, selected(holder, ["garden"], "garden-notes"), 0)
        parent = self()

        tasks =
          for _ <- 1..2 do
            Task.async(fn ->
              send(parent, :ready)

              receive do
                :start -> measure(fn -> issue(holder, prior, 0.0) end)
              end
            end)
          end

        for _ <- tasks,
            do:
              (receive do
                 :ready -> :ok
               end)

        Enum.each(tasks, &send(&1.pid, :start))
        [{one, first_sample}, {two, second_sample}] = Task.await_many(tasks, 15_000)
        true = AuthoredOrigin.read(one) == AuthoredOrigin.read(two)

        {:ok, %{files: [%{status: :verified, entry: %{"turn" => 1}}]}} =
          Grounding.cabinet(holder, :tf)

        [first_sample, second_sample]
      end

    parallel_fashioning =
      for _ <- 1..12 do
        holder = new_owner()
        source = selected(holder, ["garden"], "garden-notes")
        prior = prepare(holder, source, 0)
        sibling = new_owner()

        writer =
          Task.async(fn ->
            measure(fn ->
              {:ok, result} =
                operate(holder, "ordinary_text", %{
                  "text" => "Earline concurrent Fashioning",
                  "turn" => "0",
                  "draft_source" => source
                })

              result
            end)
          end)

        {_, regard} = measure(fn -> selected(sibling, ["garden", "plans"], "garden-log") end)
        {draft, fashion} = Task.await(writer)
        true = FurnishingSurface.read(draft)["draftSource"] == source
        true = prior["piece"] == draft["piece"]
        {:ok, %{files: []}} = Grounding.cabinet(holder, :tf)
        {fashion, regard}
      end

    contention = Enum.map(pairs, &Enum.sort_by(&1, fn sample -> sample.writes end))

    measurements = %{
      "existing_first_turn" => summarize(Enum.map(acquisitions, &elem(&1, 0))),
      "existing_second_turn" => summarize(Enum.map(acquisitions, &elem(&1, 1))),
      "exact_committed_retry" => summarize(Enum.map(acquisitions, &elem(&1, 2))),
      "simultaneous_same_owner_writer" => summarize(Enum.map(contention, &List.last/1)),
      "simultaneous_same_owner_replay" => summarize(Enum.map(contention, &hd/1))
    }

    result = %{
      "parallel_fashioning_and_read" => %{
        "fashioning" => summarize(Enum.map(parallel_fashioning, &elem(&1, 0))),
        "other_owner_regard" => summarize(Enum.map(parallel_fashioning, &elem(&1, 1)))
      },
      "executable" => @build,
      "geometry" => stock.scene.geometry_revision,
      "runtime" => %{
        "elixir" => System.version(),
        "otp" => System.otp_release(),
        "schedulers" => System.schedulers_online(),
        "word_size" => :erlang.system_info(:wordsize)
      },
      "ordinary_stock" => %{
        "scene_json_bytes" => byte_size(stock.json),
        "spatial_stations" => length(basis.roundabout.spatial),
        "conjoint_A_json_bytes" => byte_size(Jason.encode!(reading.()))
      },
      "read_workloads" => paths,
      "acquisition_workloads" => measurements,
      "controls" => %{
        "held_row_and_empty_cabinet_after_reads" => true,
        "two_acquired_turns_bind_different_stock_file_depths" => true,
        "eight_concurrent_pairs_have_one_receipt_each" => true,
        "scope_skip_and_invalid_revision_refused" => true,
        "dynamic_recursive_writer" => "absent"
      }
    }

    File.write!(output, Jason.encode!(result, pretty: true) <> "\n")
  after
    :telemetry.detach("earline-isolated-measurement")
  end

  def query(_, timings, metadata, _) do
    if rows = Process.get(:earline_samples) do
      type = metadata.query |> String.trim_leading() |> String.split(" ", parts: 2) |> hd()
      lock = String.contains?(metadata.query, "FOR UPDATE")
      queue = System.convert_time_unit(timings[:queue_time] || 0, :native, :microsecond)
      query = System.convert_time_unit(timings[:query_time] || 0, :native, :microsecond)
      Process.put(:earline_samples, [{type, lock, queue, query} | rows])
    end
  end

  defp new_owner do
    owner = Ecto.UUID.generate()
    {:ok, %{"id" => "personal"}} = Grounding.open_personal(owner, :ft)
    {:ok, _} = operate(owner, "ordinary_aboard", %{})
    owner
  end

  defp assert_forbidden_paths(owner) do
    {:error, :resource} = Grounding.ordinary_resources(owner, "work", ["accounting"], nil, 0)

    {:error, :resource} =
      Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0,
        revision: "sha256:stale"
      )
  end

  defp selected(owner, path, file) do
    {:ok, _, resource} = Grounding.ordinary_resources(owner, "personal", path, file, 0)
    %{"descriptor" => resource, "path" => path}
  end

  defp prepare(owner, source, turn) do
    {:ok, _} =
      operate(owner, "ordinary_text", %{
        "text" => "Earline isolated measurement",
        "turn" => to_string(turn),
        "draft_source" => source
      })

    {:ok, prepared} = operate(owner, "ordinary_square", %{"index" => 3})
    prepared
  end

  defp issue(owner, cards, bearing) do
    {:ok, result} =
      operate(owner, "surface_open", %{
        "bearing" => bearing,
        "token" =>
          FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards, bearing)),
        "expected_holding" => "personal",
        "expected_sequence" => cards["sequence"]
      })

    result
  end

  defp operate(owner, operation, params),
    do: Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())

  defp series(n, fun) do
    for _ <- 1..5, do: fun.()
    summarize(for _ <- 1..n, do: elem(measure(fun), 1))
  end

  defp measure(fun) do
    Process.put(:earline_samples, [])
    before_memory = info(:memory)
    before_reductions = info(:reductions)
    {time, result} = :timer.tc(fun)
    reductions = info(:reductions) - before_reductions
    memory = info(:memory)
    rows = Process.delete(:earline_samples)

    {result,
     %{
       microseconds: time,
       reductions: reductions,
       process_memory_bytes_before: before_memory,
       process_memory_bytes_after: memory,
       queries: length(rows),
       reads: Enum.count(rows, fn {type, _, _, _} -> type == "SELECT" end),
       writes: Enum.count(rows, fn {type, _, _, _} -> type in ["UPDATE", "INSERT", "DELETE"] end),
       locks: Enum.count(rows, fn {_, lock, _, _} -> lock end),
       lock_query_us: Enum.sum(for {_, true, _, query} <- rows, do: query),
       pool_queue_us: Enum.sum(for {_, _, queue, _} <- rows, do: queue)
     }}
  end

  defp info(key), do: elem(Process.info(self(), key), 1)

  defp summarize(rows) do
    Map.new(Map.keys(hd(rows)), fn key ->
      values = rows |> Enum.map(&Map.fetch!(&1, key)) |> Enum.sort()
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

Earline.RecursiveWitness.run(hd(System.argv()))
