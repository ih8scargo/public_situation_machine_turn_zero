defmodule PublicSituationMachineTurnZero.Architecture.AtRestScore do
  @moduledoc """
  A personal presentation of a signed ON–ON source. Store the election only.
  Resolve words, frequencies and frame boundaries anew under current authority.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    FurnishingSurface,
    TheatreStanding
  }

  defp seal(data),
    do: data |> :erlang.term_to_binary([:deterministic]) |> FurnishingSurface.digest()

  def read(cards, holding, state) do
    subject = state.subject
    station = state.approach.bar_scan
    draft = FurnishingSurface.read(cards)
    current = TheatreStanding.current_turn(cards)
    tone = AtRestOnOn.tone_reference(cards)
    saved = cards["barScore"] || %{}

    key =
      seal(
        {holding, tone.guard, draft["draftRegion"], subject.source, subject.file, subject.pocket,
         subject.address, subject.turn, subject.revision, station,
         current && current["reciprocalSuccession"]}
      )

    %{
      guard: seal({key, saved}),
      key: key,
      station: station,
      chart: state.regarding_side || state.side,
      turn: subject.turn,
      term: current && get_in(current, ["reciprocalSuccession", "revision"]),
      road: subject.source["road"],
      file: subject.file,
      revision: subject.revision,
      text: draft["text"],
      version: saved["version"] || 0,
      occupied: is_map(saved["choice"]),
      earlier: if(get_in(saved, ["prior", "key"]) == key, do: saved["prior"]["choice"]),
      choice: if(saved["key"] == key, do: saved["choice"]),
      elected: is_map(cards["sounding_profile"]),
      hz: tone.hz,
      level: tone.level
    }
  end

  # The state is supplied only by the live signed session, never by a client map.
  def save(cards, %{:bar_session => state, "holding" => holding, "guard" => guard} = data) do
    source = read(cards, holding, state)

    with true <- guard == source.guard,
         :ok <- AtRestOnOn.check_subject(cards, holding, state.subject),
         {:ok, value} <- replacement(source, data["choice"]) do
      # Equality is meaningful only after current subject, key and guard checks.
      if value != nil and value == source.choice do
        {:ok, cards}
      else
        # A single predecessor, no recursive history. Clearing removes both.
        prior =
          if value && source.occupied, do: Map.take(cards["barScore"], ~w(key version choice))

        {:ok,
         Map.put(cards, "barScore", %{
           "prior" => prior,
           "key" => source.key,
           "version" => source.version + 1,
           "choice" => value
         })}
      end
    else
      false -> {:error, "The score, source or Tone changed. Read the signed station again."}
      error -> error
    end
  end

  defp replacement(%{choice: %{}}, "clear"), do: {:ok, nil}

  defp replacement(source, choice) do
    with {:ok, plan} <- compile(source, choice), do: {:ok, plan.choice}
  end

  def compile(
        %{elected: true, station: station} = source,
        %{"pulse" => ms, "pattern" => pattern, "frames" => lines}
      )
      when station != 0 and is_integer(ms) and ms in 100..4000 and
             is_binary(pattern) and byte_size(pattern) in 1..64 and
             is_binary(lines) and byte_size(lines) in 1..4096 do
    rows = String.split(lines, ~r/\R/u, trim: true)

    if length(rows) in 1..32 and Regex.match?(~r/\A[Xx.]+\z/, pattern) do
      rows
      |> Enum.with_index(1)
      |> Enum.reduce_while({[], 0}, fn {row, index}, {events, tick} ->
        case frame(row, source, tick) do
          nil ->
            {:halt,
             {:error,
              "Frame #{index} needs an exact mark range, valid pulse counts and a pitch within 80–880 Hz."}}

          event ->
            {:cont, {[Map.put(event, :frame, index) | events], tick + event.span}}
        end
      end)
      |> case do
        {:error, _} = error ->
          error

        {events, total} ->
          {:ok,
           %{
             events: Enum.reverse(events),
             ticks: total,
             level: source.level,
             choice: %{"pulse" => ms, "pattern" => pattern, "frames" => lines}
           }}
      end
    else
      {:error, "Use 1–32 frames and an X, x or . pattern of 1–64 pulses."}
    end
  end

  def compile(_, _),
    do: {:error, "Elect a Tone, a signed station, 100–4000 ms per pulse and a score."}

  defp frame(row, source, tick) do
    with [start, count, span, words, notes, p, q, octave] <-
           row |> String.split() |> Enum.map(&integer/1),
         true <- start in 1..4096 and count in 1..4096 and span in 1..64,
         true <- words in 0..span and notes in 0..span,
         true <- p in 1..9999 and q in 1..9999 and octave in -6..6,
         true <- start + count - 1 <= String.length(source.text),
         text = String.slice(source.text, start - 1, count),
         true <- words == 0 or String.trim(text) != "",
         hz = source.hz * p / q * :math.pow(2, octave),
         true <- notes == 0 or (hz >= 80 and hz <= 880) do
      %{
        tick: tick,
        span: span,
        marks: [start, start + count - 1],
        words: words,
        text: if(words > 0, do: text, else: ""),
        notes: notes,
        hz: if(notes > 0, do: hz),
        ratio: [p, q],
        octave: octave
      }
    else
      _ -> nil
    end
  end

  defp integer(x) when byte_size(x) <= 5 do
    case Integer.parse(x) do
      {n, ""} -> n
      _ -> nil
    end
  end

  defp integer(_), do: nil
end
