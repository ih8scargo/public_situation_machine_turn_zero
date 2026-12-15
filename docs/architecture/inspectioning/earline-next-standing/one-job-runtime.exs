# Private CR-013 fixture only. Keep trace arguments and reply contents out of evidence.
Code.require_file("scripts/thirtieth-at-rest.exs")

alias PublicSituationMachineTurnZero.{Grounding, Repo, Supervisor, Refolding.MemoryStore}
alias PublicSituationMachineTurnZero.Grounding.Continuing
alias PublicSituationMachineTurnZeroWeb.{AtRestLive, Endpoint}

root = System.fetch_env!("EARLINE_CR013_ROOT")
expected = "cd260779fb16940173cfbdb7a62874ecf84a407d"
launch = Application.fetch_env!(:public_situation_machine_turn_zero, :private_machine)
^expected = launch[:build]
true = String.starts_with?(Repo.config()[:database], "psm_thirtieth_")
true = Repo.config()[:hostname] == "127.0.0.1"
true = Path.dirname(launch[:database]) == "."
true = launch[:port] in [14764, 14765]

collector = spawn(fn ->
  loop = fn recurse, active ->
    receive do
      {:trace, pid, :call, {AtRestLive, fun, _}}
      when fun in [:handle_info, :handle_event] ->
        recurse.(recurse, Map.put(active, pid, %{office: to_string(fun), context_reads: 0, grounding_reads: 0}))
      {:trace, pid, :call, {AtRestLive, :refresh_context, 1}} ->
        next = if Map.has_key?(active, pid),
          do: update_in(active[pid].context_reads, &(&1 + 1)), else: active
        recurse.(recurse, next)
      {:trace, pid, :call, {Grounding, :read, 1}} ->
        next = if Map.has_key?(active, pid),
          do: update_in(active[pid].grounding_reads, &(&1 + 1)), else: active
        recurse.(recurse, next)
      {:trace, pid, :return_from, {AtRestLive, _fun, _}, answer} ->
        {observed, next} = Map.pop(active, pid)
        if observed do
          readback =
            case answer do
              {reply_kind, reply, socket} when is_map(reply) ->
                %{reply_kind: reply_kind, refusal: Map.has_key?(reply, :refusal),
                  generation: get_in(socket.assigns, [:context, :generation]),
                  turn: get_in(socket.assigns, [:context, :standing, :turn])}
              {reply_kind, socket} when is_map(socket) ->
                %{reply_kind: reply_kind, pushed_context: Enum.any?(get_in(socket.private, [:live_temp, :push_events]) || [], fn [name | _] -> name == "at-rest:context" end),
                  generation: get_in(socket.assigns, [:context, :generation]),
                  turn: get_in(socket.assigns, [:context, :standing, :turn])}
              _ -> %{}
            end
          File.write!(Path.join(root, "jobs.jsonl"), Jason.encode!(Map.merge(observed,readback)) <> "\n", [:append])
        end
        recurse.(recurse, next)
      _ -> recurse.(recurse, active)
    end
  end
  loop.(loop, %{})
end)

for {mfa, spec} <- [
  {{AtRestLive, :handle_info, 2}, [{[:card_motor_changed, :_], [], [{:return_trace}]}]},
  {{AtRestLive, :handle_event, 3}, [{["at-rest-native-iii", %{"action" => "restep-sweep"}, :_], [], [{:return_trace}]}]},
  {{AtRestLive, :refresh_context, 1}, true},
  {{Grounding, :read, 1}, true}
] do
  1 = :erlang.trace_pattern(mfa, spec, [:local])
end
:erlang.trace(:all, true, [:call, :arity, {:tracer, collector}])
1 = :erlang.trace_pattern({Grounding, :run_due, 1}, true, [:local, :call_count])

children = Elixir.Supervisor.which_children(Supervisor)
processes = Map.new(children, fn {id,pid,kind,modules} ->
  links = if is_pid(pid), do: elem(Process.info(pid, :links),1), else: []
  parent = Process.whereis(Supervisor)
  {to_string(id), %{kind: kind, alive: is_pid(pid) and Process.alive?(pid), modules: Enum.map(modules,&to_string/1), linked_to_root: parent in links}}
end)
state = :sys.get_state(Supervisor)
:state = elem(state,0)
:one_for_one = elem(state,2)
root_start = Process.whereis(Supervisor)
endpoint_start = Process.whereis(Endpoint)
repo_start = Process.whereis(Repo)
original_worker = Process.whereis(Continuing)
memory_start = Process.whereis(MemoryStore)
%{rows: [[1]]} = Ecto.Adapters.SQL.query!(Repo, "SELECT 1", [])
true = Process.alive?(endpoint_start)
ready = %{build: expected, children: processes, declared_count: length(children), running_count: Enum.count(children,fn {_,pid,_,_}->is_pid(pid) end), strategy: elem(state,2),
  max_restarts: elem(state,5), interval_seconds: elem(state,6), port: launch[:port],
  select_one: true, configured_pool_size: Repo.config()[:pool_size],
  authorized_isolated_profile: launch[:synthetic_restep],
  scheduler_count: System.schedulers_online(),
  ground_polling_enabled: Grounding.enabled?()}
File.write!(Path.join(root,"ready.json"), Jason.encode!(ready, pretty: true))

if launch[:port] == 14764 do
  action = Task.start(fn ->
    calls = fn ->
      {:call_count,n} = :erlang.trace_info({Grounding,:run_due,1},:call_count)
      n
    end
    wait = fn recurse, predicate, attempts ->
      if predicate.(), do: true, else: (
        if attempts == 0, do: false, else: (
          Process.sleep(25)
          recurse.(recurse,predicate,attempts-1)
        )
      )
    end
    trigger = Path.join(root,"restart-request")
    true = wait.(wait, fn -> File.exists?(trigger) end, 7200)
    initial_calls = calls.()
    true = Process.whereis(Continuing)==original_worker
    start = System.monotonic_time(:microsecond)
    ref = Process.monitor(original_worker)
    Process.exit(original_worker, :kill)
    receive do {:DOWN,^ref,:process,^original_worker,:killed} -> :ok after 3_000 -> raise "missing DOWN" end
    true = wait.(wait, fn ->
      case Process.whereis(Continuing) do
        pid when is_pid(pid) -> pid != original_worker
        _ -> false
      end
    end, 120)
    registered_us = System.monotonic_time(:microsecond)-start
    true = wait.(wait, fn -> calls.() > initial_calls end, 120)
    %{:rows => [[1]]} = Ecto.Adapters.SQL.query!(Repo, "SELECT 1", [])
    result = %{descendant: "Grounding.Continuing", old_worker_down: true, appeared_with_new_pid: true,
      due_call_resumed: true, registration_observed_us: registered_us,
      first_due_observed_us: System.monotonic_time(:microsecond)-start,
      supervisor_unchanged: Process.whereis(Supervisor)==root_start,
      repo_unchanged: Process.whereis(Repo)==repo_start,
      endpoint_unchanged: Process.whereis(Endpoint)==endpoint_start,
      memory_store_unchanged: Process.whereis(MemoryStore)==memory_start,
      query_after_restart: true}
    File.write!(Path.join(root,"restart.json"),Jason.encode!(result, pretty: true))
  end)
  {:ok,_} = action
end
