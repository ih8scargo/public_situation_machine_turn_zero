defmodule PublicSituationMachineTurnZero.Architecture.Undertaking do
  @moduledoc "An optional ordered grapheme interval in the existing locality TWO String."
  alias PublicSituationMachineTurnZero.Architecture.DirectedHarbor

  def guard(source, saved), do: DirectedHarbor.seal({:next, source, saved})
  def elect(_, _, saved, nil), do: {:ok, saved}

  def elect(text, source, saved, command) do
    with %{"guard" => guard} <- command, true <- guard == guard(source, saved) do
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
    else
      _ -> {:error, "The saved File or NEXT election changed. Read locality TWO again."}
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
