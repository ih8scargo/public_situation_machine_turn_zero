# Run only with the isolated synthetic fixture. Persist counts, never message arguments.
Code.require_file("scripts/thirtieth-at-rest.exs")

alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Repo
alias PublicSituationMachineTurnZeroWeb.AtRestLive

true = String.starts_with?(Repo.config()[:database], "psm_thirtieth_restep_")

true =
  Application.fetch_env!(:public_situation_machine_turn_zero, :private_machine)[:synthetic_restep]

output = System.fetch_env!("PSM_CR018_TRACE")

trace = fn trace, active, last ->
  receive do
    {:trace_ts, pid, :call, {AtRestLive, :handle_event, [_, _, _]}, started} ->
      report = %{office: "sweep", reads: 0, sql: 0, started: started}
      trace.(trace, Map.put(active, pid, report), last)

    {:trace_ts, pid, :call, {AtRestLive, :handle_info, [message, _]}, started} ->
      office =
        case message do
          {:card_motor_changed, {^pid, _, _}} -> "origin"
          {:card_motor_changed, _} -> "peer"
          :card_motor_changed -> "legacy"
          :grounding_changed -> "grounding"
        end

      report = %{office: office, reads: 0, sql: 0, started: started, message: message}
      trace.(trace, Map.put(active, pid, report), last)

    {:trace_ts, pid, :call, {Grounding, :read, [_]}, :read, _} ->
      if Map.has_key?(active, pid) do
        trace.(trace, update_in(active[pid].reads, &(&1 + 1)), last)
      else
        trace.(trace, active, last)
      end

    {:sql, pid} ->
      if Map.has_key?(active, pid) do
        trace.(trace, update_in(active[pid].sql, &(&1 + 1)), last)
      else
        trace.(trace, active, last)
      end

    {:trace_ts, pid, :return_from, {AtRestLive, _, _}, result, finished} ->
      {report, active} = Map.pop(active, pid)

      last =
        if report do
          socket = elem(result, tuple_size(result) - 1)
          turn = get_in(socket.assigns.context, [:standing, :turn])
          info = Map.take(report, [:office, :reads, :sql])
          duration = System.convert_time_unit(finished - report.started, :native, :microsecond)
          refusal = elem(result, 0) == :reply and Map.has_key?(elem(result, 1), :refusal)

          File.write!(
            output,
            Jason.encode!(
              Map.merge(info, %{
                socket: :erlang.pid_to_list(pid) |> to_string(),
                turn: turn,
                refused: refusal,
                elapsed_us: duration
              })
            ) <> "\n",
            [:append]
          )

          # Exercise the same real notification twice, along with the retained
          # legacy path and an old notification delivered after a newer sweep.
          if report.office == "origin" and report.message != last[pid] and report.reads == 0 do
            send(pid, report.message)
            send(pid, :card_motor_changed)
            if last[pid], do: send(pid, last[pid])
            Map.put(last, pid, report.message)
          else
            last
          end
        else
          last
        end

      trace.(trace, active, last)

    _ ->
      trace.(trace, active, last)
  end
end

collector = spawn(fn -> trace.(trace, %{}, %{}) end)

:ok =
  :telemetry.attach(
    "cr018-echo-trace",
    Repo.config()[:telemetry_prefix] ++ [:query],
    fn _, _, _, destination -> send(destination, {:sql, self()}) end,
    collector
  )

for {mfa, spec} <- [
      {{AtRestLive, :handle_event, 3},
       [{["at-rest-native-iii", %{"action" => "restep-sweep"}, :_], [], [{:return_trace}]}]},
      {{AtRestLive, :handle_info, 2},
       [
         {[{:card_motor_changed, :_}, :_], [], [{:return_trace}]},
         {[:card_motor_changed, :_], [], [{:return_trace}]},
         {[:grounding_changed, :_], [], [{:return_trace}]}
       ]},
      {{Grounding, :read, 1}, [{[:_], [], [{:message, :read}]}]}
    ] do
  1 = :erlang.trace_pattern(mfa, spec, [:local])
end

# Call arity alone would hide the server-owned origin from the observer.
:erlang.trace(:all, true, [:call, :monotonic_timestamp, {:tracer, collector}])
