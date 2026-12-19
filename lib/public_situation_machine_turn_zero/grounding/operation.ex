defmodule PublicSituationMachineTurnZero.Grounding.Operation do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Architecture.FifteenthContraption

  alias PublicSituationMachineTurnZero.Grounding.{
    FourAReturn,
    Program,
    Resources,
    SeventeenthReference,
    SixteenthApproach
  }

  @period 1_250
  @empty %{
    "fountain" => nil,
    "folder" => nil,
    "poofed" => false,
    "lockings" => %{"incoming" => false, "outgoing" => false, "mixing" => nil},
    "harbor" => [],
    "gauge" => nil,
    "alongside" => nil,
    "holding" => nil,
    "earlierHoldings" => [],
    "trace" => [],
    "nextRead" => 1
  }

  def initial, do: %{"scope" => nil, "lanes" => %{"personal" => @empty, "work" => @empty}}

  def readback(%{"scope" => scope, "lanes" => lanes} = data, revision) do
    lane = Map.get(lanes, scope, @empty)

    lane
    |> Map.delete("nextRead")
    |> Map.put("revision", revision)
    |> Map.put("scope", scope)
    |> Map.put("scopes", Resources.scopes())
    |> Map.put("pedalClosure", if(scope, do: lane["pedalClosure"], else: data["pedalClosure"]))
    |> Map.put("approach", SixteenthApproach.approach())
    |> Map.put("pittoning", lane["pittoning"])
    |> Map.put("earlierPittonings", Map.get(lane, "earlierPittonings", []))
    |> Map.put("fileChoices", SixteenthApproach.file_choices(lane["folder"]))
    |> Map.put("particularReference", lane["particularReference"])
    |> Map.put("earlierReferences", Map.get(lane, "earlierReferences", []))
    |> Map.put(
      "referenceUsable",
      SeventeenthReference.current?(lane["particularReference"], lane["pittoning"])
    )
  end

  def advance(data, %{"action" => "ground", "scope" => scope}, _now) do
    if Resources.scope?(scope) do
      lane = data["lanes"][scope]
      folder = lane["folder"] || Resources.folder(scope, scope)
      next = put_in(data, ["lanes", scope], %{lane | "folder" => folder})
      {:ok, %{next | "scope" => scope}}
    else
      {:error, :scope}
    end
  end

  def advance(%{"scope" => nil}, _command, _now), do: {:error, :scope}

  def advance(%{"scope" => scope} = data, command, now) do
    with {:ok, lane} <- change(data["lanes"][scope], scope, command, now) do
      {:ok, put_in(data, ["lanes", scope], lane)}
    end
  end

  def elect_four_a(%{"scope" => scope} = data, binding, steps, now) do
    command = %{
      "action" => "hold",
      "steps" => steps,
      "threshold" => binding["condition"]["threshold"]
    }

    with {:ok, next} <- advance(data, command, now) do
      {:ok, put_in(next, ["lanes", scope, "holding", "fourA"], binding)}
    end
  end

  def close_from_restep(
        %{"scope" => scope} = data,
        %{"appointedContact" => contact, "originatingTerm" => term, "originatingSource" => source}
      )
      when is_binary(term) and byte_size(term) > 0 and is_binary(source) and byte_size(source) > 0 do
    case FifteenthContraption.terminal_contact(FifteenthContraption.authority()) do
      {:ok, %{"appointedContact" => ^contact}} ->
        record_closure(data, scope, contact, term, source)

      _ ->
        {:error, :pedal_contact}
    end
  end

  def close_from_restep(_data, _witness), do: {:error, :pedal_contact}

  defp record_closure(data, scope, contact, term, source) do
    lane = if scope, do: get_in(data, ["lanes", scope]), else: @empty
    lockings = lane["lockings"]

    record = %{
      "term" => term,
      "source" => source,
      "contact" => contact,
      "valve" => "groundward:selectioning-valve",
      "scope" => scope,
      "incomingBefore" => lockings["incoming"],
      "incomingAfter" => false,
      "outgoing" => lockings["outgoing"],
      "receipt" => nil
    }

    if scope do
      next = lane |> Map.put("pedalClosure", record) |> put_in(["lockings", "incoming"], false)
      {:ok, put_in(data, ["lanes", scope], next), record}
    else
      {:ok, Map.put(data, "pedalClosure", record), record}
    end
  end

  def next_due(%{"lanes" => lanes}) do
    lanes
    |> Map.values()
    |> Enum.flat_map(fn lane -> List.wrap(due(lane)) end)
    |> Enum.min(DateTime, fn -> nil end)
  end

  def tick(%{"lanes" => lanes} = data, now) do
    next = Map.new(lanes, fn {scope, lane} -> {scope, tick_lane(lane, now)} end)
    %{data | "lanes" => next}
  end

  defp change(lane, scope, %{"action" => "navigate", "folder" => desired}, _now) do
    with {:ok, folder} <- Resources.navigate(scope, lane["folder"]["id"], desired) do
      {:ok, %{lane | "folder" => folder}}
    end
  end

  defp change(lane, scope, %{"action" => "appoint_pittoning"} = command, _now),
    do: SixteenthApproach.appoint(lane, scope, command)

  defp change(lane, scope, %{"action" => "appoint_reference"} = command, _now),
    do: SeventeenthReference.appoint(lane, scope, command)

  defp change(lane, _scope, %{"action" => "poof"}, _now) do
    {:ok, %{lane | "poofed" => true}}
  end

  defp change(lane, scope, %{"action" => "appoint_fountain", "resource" => id} = cmd, _now) do
    with {:ok, resource} <- Resources.select(scope, lane["folder"]["id"], id),
         {:ok, name} <- text_field(cmd, "name", resource["label"], 80),
         {:ok, toward} <- text_field(cmd, "toward", "Observationing Harbor", 90),
         {:ok, what_for} <-
           text_field(cmd, "whatFor", "Regard actual computational material", 140),
         {:ok, bearing} <- bearing(cmd["bearing"]) do
      exact = %{
        "name" => name,
        "resource" => resource,
        "toward" => toward,
        "bearing" => bearing,
        "whatFor" => what_for,
        "relation" => ["FROM OUT OF", "ALONG THROUGH", "TOWARD HERE"],
        "folder" => lane["folder"]["id"]
      }

      lockings =
        if exact == lane["fountain"],
          do: lane["lockings"],
          else: %{lane["lockings"] | "incoming" => false, "outgoing" => false}

      {:ok, %{lane | "fountain" => exact, "lockings" => lockings}}
    end
  end

  defp change(%{"fountain" => fountain} = lane, _scope, %{"action" => gate, "open" => flag}, _now)
       when gate in ["incoming", "outgoing"] and flag in [true, false, "true", "false"] do
    open = flag in [true, "true"]
    opposite = if gate == "incoming", do: "outgoing", else: "incoming"

    cond do
      is_nil(fountain) -> {:error, :fountain}
      open and lane["lockings"][opposite] -> {:error, :opposite_open}
      true -> {:ok, put_in(lane, ["lockings", gate], open)}
    end
  end

  defp change(lane, _scope, %{"action" => "receive"}, _now) do
    with %{"resource" => resource} = fountain <- lane["fountain"],
         %{"incoming" => true} <- lane["lockings"],
         :ok <- available_mixing(lane),
         {:ok, result} <- Resources.read(resource, 1) do
      {record, next} = receipt(lane, fountain, result, "retained in Mixing Region")
      {:ok, put_in(next, ["lockings", "mixing"], record)}
    else
      nil -> {:error, :fountain}
      %{"incoming" => false} -> {:error, :incoming_closed}
      {:error, _} = error -> error
    end
  end

  defp change(lane, _scope, %{"action" => "furnish"}, _now) do
    case lane["lockings"] do
      %{"outgoing" => false} ->
        {:error, :outgoing_closed}

      %{"incoming" => true} ->
        {:error, :opposite_open}

      %{"mixing" => nil} ->
        {:error, :mixing_empty}

      %{"mixing" => record} ->
        {:ok, lane |> put_in(["lockings", "mixing"], nil) |> harbor(record)}
    end
  end

  defp change(lane, _scope, %{"action" => "regard_harbor", "receipt" => id}, _now) do
    case retained(lane, id) do
      nil -> {:error, :receipt}
      exact -> {:ok, %{lane | "alongside" => exact}}
    end
  end

  defp change(
         lane,
         _scope,
         %{"action" => "gauge", "receipt" => id, "reference" => reference},
         _now
       ) do
    with %{"value" => current, "resource" => resource} when is_integer(current) <-
           retained(lane, id),
         {:ok, reference} <- integer(reference, -100..100) do
      series =
        Enum.filter(lane["harbor"], &(&1["resource"] == resource and is_integer(&1["value"])))

      at = Enum.find_index(series, &(&1["id"] == id))
      previous = if at > 0, do: Enum.at(series, at - 1)["value"]

      gauge = %{
        "receipt" => id,
        "reference" => reference,
        "value" => current,
        "delta" => current - reference,
        "previous" => previous,
        "successiveDelta" => if(is_integer(previous), do: current - previous),
        "reading" => compare(current, reference),
        "referenceArc" => "Reliable Reference Arc · explicitly appointed"
      }

      {:ok, %{lane | "gauge" => gauge}}
    else
      _ -> {:error, :gauge}
    end
  end

  defp change(
         lane,
         _scope,
         %{"action" => "hold", "steps" => steps, "threshold" => threshold},
         now
       ) do
    with nil <- due(lane),
         %{"resource" => %{"kind" => "callable"}} = fountain <- lane["fountain"],
         {:ok, steps} <- integer(steps, Program.turns()),
         {:ok, threshold} <- integer(threshold, -100..100) do
      appointment = %{
        "status" => "running",
        "name" => "A CONCURRENTING HOLDING",
        "fountain" => fountain,
        "threshold" => threshold,
        "condition" =>
          "IF value is at or above the reference AND the incoming Locking is closed AND the outgoing Locking is open THEN furnish to the Harbor",
        "remaining" => steps,
        "step" => 1,
        "dueAt" => next_time(now),
        "trace" => []
      }

      earlier = Map.get(lane, "earlierHoldings", []) ++ List.wrap(lane["holding"])
      {:ok, Map.merge(lane, %{"holding" => appointment, "earlierHoldings" => earlier})}
    else
      %DateTime{} -> {:error, :holding_active}
      {:error, _} = error -> error
      _ -> {:error, :not_callable}
    end
  end

  defp change(
         %{"holding" => %{"status" => "running"} = holding} = lane,
         _scope,
         %{"action" => "cancel_holding"},
         _now
       ) do
    {:ok, %{lane | "holding" => %{holding | "status" => "withdrawn", "dueAt" => nil}}}
  end

  defp change(_lane, _scope, _command, _now), do: {:error, :operation}

  defp tick_lane(lane, now) do
    case due(lane) do
      nil ->
        lane

      scheduled ->
        if DateTime.compare(scheduled, now) in [:lt, :eq], do: run_turn(lane, now), else: lane
    end
  end

  defp run_turn(%{"holding" => holding} = lane, now) do
    {entry, next} = adjudicate(lane, holding)
    remaining = holding["remaining"] - 1

    standing = %{
      holding
      | "trace" => holding["trace"] ++ [entry],
        "step" => holding["step"] + 1,
        "remaining" => remaining,
        "status" => if(remaining == 0, do: "completed", else: "running"),
        "dueAt" => if(remaining == 0, do: nil, else: next_time(now))
    }

    %{next | "holding" => standing}
  end

  defp adjudicate(%{"fountain" => fountain} = lane, %{"fountain" => appointed} = holding)
       when fountain != appointed do
    {%{"turn" => holding["step"], "decision" => "source-reappointed", "receipt" => nil}, lane}
  end

  defp adjudicate(lane, %{"fourA" => binding} = holding) do
    if FourAReturn.current?(binding, lane) do
      evaluate(lane, holding, binding)
    else
      {%{"turn" => holding["step"], "decision" => "pinning-reappointed", "receipt" => nil}, lane}
    end
  end

  defp adjudicate(lane, holding), do: evaluate(lane, holding, nil)

  defp evaluate(lane, holding, binding) do
    from = holding["fountain"]
    step = holding["step"]

    case Resources.read(from["resource"], step) do
      {:ok, result} ->
        decision = decision(result["value"], holding["threshold"], lane["lockings"])
        result = if binding, do: Map.put(result, "fourA", binding), else: result
        {record, next} = receipt(lane, from, result, decision)
        trail = %{"turn" => step, "decision" => decision, "receipt" => record}
        {trail, if(decision == "furnished", do: harbor(next, record), else: next)}

      {:error, _} ->
        {%{"turn" => step, "decision" => "source-refused", "receipt" => nil}, lane}
    end
  end

  defp decision(value, threshold, _lockings) when value < threshold, do: "condition-withheld"
  defp decision(_value, _threshold, %{"incoming" => false, "outgoing" => true}), do: "furnished"
  defp decision(_value, _threshold, _lockings), do: "outgoing-closed"

  defp receipt(lane, fountain, result, disposition) do
    address = lane["nextRead"]
    resource = fountain["resource"]

    record =
      Map.merge(result, %{
        "id" => resource["scope"] <> "/read/" <> Integer.to_string(address),
        "resource" => resource,
        "fountain" => fountain,
        "disposition" => disposition,
        "actualAcquisitionDelta" => 0,
        "upstaged" => false
      })

    {record, %{lane | "nextRead" => address + 1, "trace" => lane["trace"] ++ [record]}}
  end

  defp harbor(lane, record) do
    entry = %{record | "disposition" => "retained at Observationing Harbor"}
    %{lane | "harbor" => lane["harbor"] ++ [entry]}
  end

  defp retained(lane, id), do: Enum.find(lane["harbor"], &(&1["id"] == id))
  defp available_mixing(%{"lockings" => %{"mixing" => nil}}), do: :ok
  defp available_mixing(_), do: {:error, :mixing_full}

  defp due(%{"holding" => %{"status" => "running", "dueAt" => time}}) do
    {:ok, next, _} = DateTime.from_iso8601(time)
    next
  end

  defp due(_), do: nil
  defp next_time(now), do: now |> DateTime.add(@period, :millisecond) |> DateTime.to_iso8601()

  defp compare(value, reference) when value > reference, do: "above"
  defp compare(value, reference) when value < reference, do: "below"
  defp compare(_, _), do: "at"

  defp bearing(nil), do: {:ok, "XT TOWARD YT"}

  defp bearing(value)
       when value in ["XT TOWARD YT", "ALONG THROUGH", "THROUGH ALONG", "OVER ACROSS"],
       do: {:ok, value}

  defp bearing(_), do: {:error, :bearing}

  defp text_field(command, field, fallback, length) do
    value = command[field] || fallback

    if is_binary(value) and byte_size(value) <= 4 * length and String.valid?(value) and
         String.trim(value) != "" and String.length(value) <= length do
      {:ok, value}
    else
      {:error, :fields}
    end
  end

  defp integer(input, limits) when is_integer(input),
    do: if(input in limits, do: {:ok, input}, else: {:error, :condition})

  defp integer(input, limits) when is_binary(input) and byte_size(input) <= 5 do
    case Integer.parse(input) do
      {number, ""} -> integer(number, limits)
      _ -> {:error, :condition}
    end
  end

  defp integer(_, _), do: {:error, :condition}
end
