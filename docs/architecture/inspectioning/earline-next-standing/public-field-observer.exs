# Private synthetic fixtures only. Keep no owner, source, query text, identity or packet.
Code.require_file("scripts/thirtieth-at-rest.exs")
path = System.fetch_env!("EARLINE_METRICS")
observe = fn -> Process.info(self(), [:reductions, :memory, :total_heap_size, :message_queue_len]) |> Map.new() end
events = [
  [:phoenix, :live_view, :handle_event, :start],
  [:phoenix, :live_view, :handle_event, :stop],
  [:public_situation_machine_turn_zero, :repo, :query]
]
us = fn time -> System.convert_time_unit(time, :native, :microsecond) end
:ok = :telemetry.attach_many("earline-cr011-local-measurement", events, fn
  [:phoenix, :live_view, :handle_event, :start], _, %{event: "at-rest-conjoint", params: %{"action" => action} = params}, _ ->
    if action in ["A", "B", "elect", "return"] do
      Process.put(:earline_cr011, {action, is_binary(params["reference"]), observe.(), 0, 0, 0})
    end
  [:public_situation_machine_turn_zero, :repo, :query], duration, _, _ ->
    case Process.get(:earline_cr011) do
      {action, reference, before, count, query, queue} ->
        Process.put(:earline_cr011, {action, reference, before, count + 1,
          query + us.(duration[:query_time] || 0), queue + us.(duration[:queue_time] || 0)})
      nil -> :ok
    end
  [:phoenix, :live_view, :handle_event, :stop], duration, %{event: "at-rest-conjoint"}, _ ->
    case Process.delete(:earline_cr011) do
      {action, reference, before, count, query, queue} ->
        after_read = observe.()
        result = %{
          action: action, reference: reference, wall_us: us.(duration.duration),
          sql_count: count, sql_query_us: query, sql_queue_us: queue,
          reductions: after_read.reductions - before.reductions,
          memory_delta_bytes: after_read.memory - before.memory,
          heap_delta_words: after_read.total_heap_size - before.total_heap_size,
          mailbox_before: before.message_queue_len, mailbox_after: after_read.message_queue_len
        }
        File.write!(path, Jason.encode!(result) <> "\n", [:append])
      nil -> :ok
    end
  _, _, _, _ -> :ok
end, nil)
