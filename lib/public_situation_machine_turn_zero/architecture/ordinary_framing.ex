defmodule PublicSituationMachineTurnZero.Architecture.OrdinaryFraming do
  @moduledoc "Whole-framing evidence bound to an ordinary PRETEND material revision."

  alias PublicSituationMachineTurnZero.Architecture.{
    ClosingFraming,
    ConjointDiorama,
    ConstitutionalAlignment,
    FurnishingSurface,
    SeatEqualization,
    TraversalingPurchase
  }

  def inspect(state, holding) do
    with true <- is_binary(holding) && FurnishingSurface.ordinary?(state),
         true <- SeatEqualization.read(state)["taken"] && resting?(state),
         %{"ship" => ^holding, "turns" => turns} <- TraversalingPurchase.course(state),
         [prior, current] <- Enum.take(turns, -2),
         %{"office" => "retained-tunnel", "tunnel" => tunnel} <- current["succession"],
         ^tunnel <- get_in(prior, ["succession", "tunnel"]),
         %{} = earlier_material <- ordinary_material(state, prior),
         %{} = material <- ordinary_material(state, current),
         true <-
           earlier_material["id"] != material["id"] && state["piece"]["id"] == material["id"],
         door when is_binary(door) <- get_in(material, ["ordinaryTable", "door"]),
         ^door <- locality(get_in(state, ["native", "A"])),
         nil <- read(state) do
      frame = ConjointDiorama.framing(turns, "A")
      witness = ClosingFraming.read("A")["source"]

      record = %{
        "stage" => "ceiling inspected",
        "revision" => revision(state, current),
        "door" => door,
        "floor" => frame.floor,
        "ceiling" => frame.ceiling,
        "ceilingOccasion" => state["sequence"] + 1,
        "source" => witness["closure"]["source"],
        "footingEvidence" =>
          Enum.zip_with(witness["footings"], [earlier_material, material], fn footing, piece ->
            Map.put(footing, "ordinaryMaterial", piece["id"])
          end),
        "tunnel" => tunnel,
        "terminal" => ConstitutionalAlignment.terminal(current)
      }

      {:ok, Map.put(state, "ordinary_framing", record), "Whole PRETEND ceiling inspected", record}
    else
      _ ->
        {:error,
         "At the occupied Table, finish two authored occasions in one tunnel before inspecting the whole PRETEND ceiling."}
    end
  end

  def read(state) do
    turn = TraversalingPurchase.current(TraversalingPurchase.course(state))

    with %{"revision" => expected} = record <- state["ordinary_framing"],
         true <- revision(state, turn) == expected do
      record
    else
      _ -> nil
    end
  end

  def observe(state, "A", "Responsive Gallery · return", %{"from" => from, "toward" => toward}) do
    with %{"stage" => "ceiling inspected", "door" => door} = record <- read(state),
         true <- resting?(state),
         ^door <- locality(from),
         nil <- locality(toward) do
      record =
        Map.merge(record, %{"stage" => "eligible exit", "exitOccasion" => state["sequence"] + 1})

      Map.put(state, "ordinary_framing", record)
    else
      _ -> state
    end
  end

  def observe(state, "A", "Responsive Gallery · arrive", %{"from" => from, "toward" => toward}) do
    with %{"stage" => "eligible exit", "door" => door} = record <- read(state),
         true <- resting?(state),
         nil <- locality(from),
         ^door <- locality(toward),
         "re-seated" <- Map.get(toward, :phase, toward["phase"]) do
      record =
        Map.merge(record, %{"stage" => "entry eligible", "entryOccasion" => state["sequence"] + 1})

      Map.put(state, "ordinary_framing", record)
    else
      _ -> state
    end
  end

  def observe(state, _, _, _), do: state

  def available?(state) do
    FurnishingSurface.ordinary?(state) &&
      match?(%{"succession" => %{"road" => road}} when road >= 2, current(state)) &&
      is_nil(read(state))
  end

  def admit(_state, nil), do: {:ok, nil}

  def admit(state, "whole") do
    with %{"stage" => "entry eligible", "door" => door} = record <- read(state),
         ^door <- locality(get_in(state, ["native", "A"])) do
      {:ok, record}
    else
      _ ->
        {:error,
         "Inspect this revision's ceiling, complete its Gallery exit and return for entry."}
    end
  end

  def admit(_, _), do: {:error, "Recover the appointed ordinary PRETEND entry."}

  def acquire(cards, turn, nil), do: {:ok, cards, turn}

  def acquire(
        cards,
        %{"succession" => %{"office" => "new-aperture", "pin" => pin}} = turn,
        %{
          "terminal" => pin
        } = record
      ) do
    acquired =
      record
      |> Map.delete("stage")
      |> Map.merge(%{
        "standing" => "acquired",
        "turn" => turn["index"],
        "entryAperture" => turn["aperture"],
        "receipt" => nil,
        "actualAcquired" => false
      })

    next = Map.put(turn, "wholeFraming", acquired)
    cards = update_in(cards, ["traversaling_purchase", "turns"], &List.replace_at(&1, -1, next))

    {:ok, cards, next}
  end

  def acquire(_, _, _),
    do:
      {:error,
       "The whole framing requires a qualified new aperture departing from the eligible terminal."}

  defp current(state), do: TraversalingPurchase.current(TraversalingPurchase.course(state))

  defp revision(state, %{"index" => index, "ship" => holding}) do
    case state["piece"] do
      %{"id" => id, "text" => text, "ordinaryTable" => %{}, "furnishing" => %{"turn" => ^index}} ->
        %{
          "holding" => holding,
          "turn" => index,
          "material" => id,
          "digest" => FurnishingSurface.digest(text)
        }

      _ ->
        nil
    end
  end

  defp revision(_, _), do: nil

  defp ordinary_material(state, turn) do
    Enum.find(state["versions"], fn piece ->
      is_map(piece["ordinaryTable"]) && get_in(piece, ["furnishing", "turn"]) == turn["index"]
    end)
  end

  defp resting?(state), do: String.trim(FurnishingSurface.read(state)["text"]) == ""
  defp locality(view) when is_map(view), do: Map.get(view, :locality, view["locality"])
  defp locality(_), do: nil
end
