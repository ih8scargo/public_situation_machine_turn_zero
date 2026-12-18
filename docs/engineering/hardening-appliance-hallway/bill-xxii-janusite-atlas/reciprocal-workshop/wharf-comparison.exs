# Run from the sealed executable worktree with the isolated cr130 fixture.
# Call WharfComparison.run/3 with its two synthetic profiles and authorized Holding.
defmodule WharfComparison do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ConditionalCorrespondencing,
    HarborMouthing,
    ProjectioningLaw,
    ResoundingReadiness,
    TerminalBearinging,
    TheatreStanding,
    TraversalingPurchase,
    VolumetricStanding
  }

  @twist_keys [:degrees, :direction, :reciprocal, :applied, :supported_cup]
  @sample_count 120
  @bench_turns 20

  def run(issuer, other, holding) do
    cards = fn profile -> Grounding.diorama_standing(profile.token).cards end
    a = cards.(issuer)
    b = cards.(other)
    own_read = fn profile -> Grounding.rooming_fashion(profile.token, holding, "read", nil) end
    {:ok, a_before} = own_read.(issuer)
    {:ok, b_before} = own_read.(other)
    true = a_before["frame"]["identity"] != b_before["frame"]["identity"]
    caller = self()

    :ok =
      :telemetry.attach(
        :wharf_comparison,
        Repo.config()[:telemetry_prefix] ++ [:query],
        fn _, _, data, parent ->
          if self() == parent, do: send(parent, {:wharf_query, data.query})
        end,
        caller
      )

    {query_samples, zero_writes} =
      try do
        samples =
          for profile <- [issuer, other], _ <- 1..12 do
            {{:ok, _}, call} = measure(fn -> own_read.(profile) end)
            sql = fetch_queries([])

            Map.merge(call, %{
              statements: length(sql),
              locks: Enum.count(sql, &String.contains?(String.upcase(&1), "FOR UPDATE")),
              writes: Enum.count(sql, &Regex.match?(~r/^\s*(UPDATE|INSERT|DELETE)\b/i, &1))
            })
          end

        {samples, Enum.all?(samples, &(&1.writes == 0))}
      after
        :telemetry.detach(:wharf_comparison)
      end

    true = zero_writes

    # The two existing consumers share public prepared facts; compute the five fields once.
    summary = Map.take(ResoundingReadiness.read(%{}).twist, @twist_keys)

    story = %{
      phase: "prepared",
      chart: "A",
      term: "synthetic-source",
      turn: 2,
      order: 2,
      road: nil
    }

    restep = %{token: "fixture", pending_buttoning: %{}}

    baseline = fn snapshot, message ->
      ConditionalCorrespondencing.own(story, restep, message, snapshot)
    end

    candidate = fn snapshot, message ->
      # The probe substitutes the projection only. The LiveView's authorization and
      # the actual PENDING UN-BUTTONING and release paths remain outside this probe.
      case ConditionalCorrespondencing.own(story, restep, nil, snapshot) do
        prepared when message == "fixture" ->
          %{
            prepared
            | requested: true,
              disposition:
                "Cupping ALONG THROUGH Tunneling · YT TOWARD YT FROM OVER ACROSS THERE TOWARD HERE · Cup UP OVER Horn",
              twist: summary
          }

        prepared when is_nil(message) ->
          prepared

        _ ->
          nil
      end
    end

    true =
      Enum.all?([%{}, a, b], fn snapshot ->
        Enum.all?(
          [nil, "fixture", "foreign"],
          &(baseline.(snapshot, &1) === candidate.(snapshot, &1))
        )
      end)

    {:error, _} = ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})
    {:error, _} = ProjectioningLaw.horn_release(%{receiver: "local"}, %{"receiver" => "foreign"})

    {:error, _} =
      ProjectioningLaw.horn_release(
        %{receiver: "local"},
        %{"receiver" => "local", "ship" => "approaching", "hand" => 1}
      )

    fixture = [a, b]
    jobs = [baseline: baseline, candidate: candidate]
    for {_, call} <- jobs, snapshot <- fixture, _ <- 1..10, do: call.(snapshot, "fixture")

    paired =
      Enum.reduce(1..@sample_count, %{baseline: [], candidate: []}, fn i, acc ->
        snapshot = Enum.at(fixture, rem(i, 2))
        order = if rem(i, 2) == 0, do: jobs, else: Enum.reverse(jobs)

        Enum.reduce(order, acc, fn {name, call}, rows ->
          {_, data} = measure(fn -> repeat(call, snapshot, @bench_turns) end)
          Map.update!(rows, name, &[data | &1])
        end)
      end)

    concurrent =
      Map.new(jobs, fn {name, call} ->
        rounds =
          for _ <- 1..16 do
            for i <- 1..4 do
              Task.async(fn ->
                measure(fn -> repeat(call, Enum.at(fixture, rem(i, 2)), @bench_turns) end)
                |> elem(1)
              end)
            end
            |> Task.await_many(10_000)
          end

        {name, report(List.flatten(rounds))}
      end)

    a = cards.(issuer)
    b = cards.(other)
    {:ok, ^a_before} = own_read.(issuer)
    {:ok, ^b_before} = own_read.(other)
    native = TraversalingPurchase.medium()
    {harbor, wheel, inlet} = HarborMouthing.inlet_mark()
    read_a = ResoundingReadiness.read(a)
    carry = TerminalBearinging.read(a)
    cylinder = VolumetricStanding.registration() |> Map.get("groundward_cylinder")

    data = %{
      fixture: "isolated ordinary cr130 native profiles, acknowledged distinct own ROOMINGs",
      environment: %{
        otp: System.otp_release(),
        elixir: System.version(),
        schedulers: System.schedulers_online()
      },
      projection: %{
        iterations_per_sample: @bench_turns,
        paired_samples: @sample_count,
        concurrent_workers: 4,
        concurrent_batches: 16,
        serial: Map.new(paired, fn {k, rows} -> {k, report(rows)} end),
        concurrent: concurrent,
        exact_paired_return: true,
        identical_json_bytes: byte_size(Jason.encode!(baseline.(a, "fixture"))),
        messages: "caller mailbox snapshots; no spawned processes per serial operation",
        summary_term_words: :erts_debug.size(summary)
      },
      native_read: %{
        each_owner_samples: 12,
        statistics: report(query_samples),
        sql_statement_counts: Enum.frequencies_by(query_samples, & &1.statements),
        lock_counts: Enum.frequencies_by(query_samples, & &1.locks),
        write_counts: Enum.frequencies_by(query_samples, & &1.writes),
        exact_reread: true,
        a_turn: turn(a),
        b_turn: turn(b)
      },
      sources: %{
        body: Map.take(native, ~w(seat sacral groundward soundCup hips)),
        cup_B_chart: CardRelationings.point(native["soundCup"], "B"),
        harbor: %{
          source: harbor,
          survey_from: wheel,
          inlet: inlet,
          final_direction: HarborMouthing.inlet_direction(),
          inlet_B_chart: CardRelationings.point(inlet, "B")
        },
        cylinder: cylinder,
        cloth: Map.take(read_a.cloth, [:seat_pan_margin, :native_through, :fitted_support]),
        twist: read_a.twist,
        continuity: carry && Map.take(carry, [:terminal, :head]),
        unbuilt_public_transform: nil
      }
    }

    File.write!(System.fetch_env!("PSM_WHARF_RESULT"), Jason.encode!(data, pretty: true))
  end

  defp turn(cards) do
    case TheatreStanding.current_turn(cards) do
      nil -> nil
      turn -> turn["index"]
    end
  end

  defp fetch_queries(rows) do
    receive do
      {:wharf_query, query} -> fetch_queries([query | rows])
    after
      0 -> rows
    end
  end

  defp repeat(call, snapshot, count) do
    Enum.reduce(1..count, nil, fn _, _ -> call.(snapshot, "fixture") end)
  end

  defp measure(call) do
    before = info()
    then = System.monotonic_time()
    value = call.()
    elapsed = System.convert_time_unit(System.monotonic_time() - then, :native, :nanosecond)
    later = info()

    {value,
     %{
       ns: elapsed,
       reductions: later.reductions - before.reductions,
       before_memory: before.memory,
       after_memory: later.memory,
       queue_before: before.message_queue_len,
       queue_after: later.message_queue_len
     }}
  end

  defp info do
    self() |> Process.info([:reductions, :memory, :message_queue_len]) |> Map.new()
  end

  defp report(rows) do
    for key <- [:ns, :reductions, :before_memory, :after_memory, :queue_before, :queue_after],
        into: %{} do
      values = Enum.map(rows, &Map.fetch!(&1, key)) |> Enum.sort()
      n = length(values)

      {key,
       %{
         p50: Enum.at(values, div(n - 1, 2)),
         p95: Enum.at(values, ceil(n * 0.95) - 1),
         max: List.last(values)
       }}
    end
  end
end
