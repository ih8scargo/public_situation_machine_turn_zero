defmodule PublicSituationMachineTurnZero.Architecture.Undertaking do
  @moduledoc "An optional ordered grapheme interval in the existing locality TWO String."
  alias PublicSituationMachineTurnZero.Architecture.DirectedHarbor

  # A→empty→A must never authorize a superseded write. Keep the action
  # counter out of the source seal so a clear leaves the File unchanged.
  def guard(source, room) do
    DirectedHarbor.seal({:next, source, room["undertakingNext"], room["nextRevision"] || 0})
  end

  def elect(_, _, room, nil), do: {:ok, room}

  def elect(text, source, room, command) do
    with %{"guard" => guard} <- command,
         true <- guard == guard(source, room),
         {:ok, election} <- selection(text, source, command) do
      if election == room["undertakingNext"] do
        {:ok, room}
      else
        next = Map.put(room, "nextRevision", (room["nextRevision"] || 0) + 1)

        if election,
          do: {:ok, Map.put(next, "undertakingNext", election)},
          else: {:ok, Map.delete(next, "undertakingNext")}
      end
    else
      {:error, _} = error -> error
      _ -> {:error, "The saved File or NEXT election changed. Read locality TWO again."}
    end
  end

  defp selection(text, source, command) do
    case command do
      %{"action" => "clear-next"} ->
        {:ok, nil}

      %{"action" => "elect-next", "start" => first, "count" => n} ->
        entry = %{"source" => source, "start" => first, "count" => n}

        if read(text, source, entry),
          do: {:ok, entry},
          else: {:error, "Choose a nonblank interval in this saved String."}

      _ ->
        {:error, "Elect an ordered NEXT excerpt."}
    end
  end

  def read(text, source, %{"source" => source, "start" => first, "count" => n})
      when is_integer(first) and first > 0 and is_integer(n) and n > 0 do
    last = first + n - 1

    if last <= String.length(text) do
      part = String.slice(text, first - 1, n)
      if String.trim(part) != "", do: %{extent: [first, last], text: part}
    end
  end

  def read(_, _, _), do: nil
end
