Code.require_file("scripts/thirtieth-at-rest.exs")
path = System.get_env("EARLINE_TELEMETRY_PATH") || "/tmp/earline-econ-server.jsonl"
# Anonymous live handler timing and query count. No query text, owners or arguments are retained.
events = [
  [:phoenix, :live_view, :handle_event, :start],
  [:phoenix, :live_view, :handle_event, :stop],
  [:public_situation_machine_turn_zero, :repo, :query]
]
:ok = :telemetry.attach_many("earline-held-local-observer", events, fn
  [:phoenix, :live_view, :handle_event, :start], _, meta, _ ->
    if meta.event in ["at-rest-conjoint", "at-rest-encompassing-read"] do
      Process.put(:earline_economy, {meta.event, meta.params["action"], 0, 0})
    end

  [:public_situation_machine_turn_zero, :repo, :query], measure, _, _ ->
    case Process.get(:earline_economy) do
      {event, action, n, us} ->
        Process.put(:earline_economy, {event, action, n + 1,
          us + System.convert_time_unit(measure.query_time || 0, :native, :microsecond)})
      nil -> :ok
    end

  [:phoenix, :live_view, :handle_event, :stop], measure, _, _ ->
    case Process.delete(:earline_economy) do
      {event, action, n, us} ->
        observation = %{event: event, action: action, sql_queries: n, sql_query_microseconds: us,
          handler_microseconds: System.convert_time_unit(measure.duration, :native, :microsecond)}
        File.write!(path, Jason.encode!(observation) <> "\n", [:append])
      nil -> :ok
    end
end, nil)
