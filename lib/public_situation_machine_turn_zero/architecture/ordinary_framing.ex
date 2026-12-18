defmodule PublicSituationMachineTurnZero.Architecture.OrdinaryFraming do
  @moduledoc "Whole-framing evidence bound to an ordinary PRETEND material revision."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    CardMotor,
    ClaspedPassage,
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
      frame = ConjointDiorama.framing(state, "A")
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
         true <- revision(state, turn) == expected,
         [a, b] <- Enum.take(state["traversaling_purchase"]["turns"], -2),
         true <- qualified?(record, state, a, b, state["sequence"] + 1),
         frame = ConjointDiorama.framing(state, "A"),
         true <- record["floor"] == frame.floor and record["ceiling"] == frame.ceiling do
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

  # The event is the existing Motor's actual whole election. A Tail link
  # alone authenticates no choice between ordinary and whole entry.
  def confirmed?(cards, [a, b, turn], floor, ceiling) do
    with %{
           "standing" => "acquired",
           "actualAcquired" => false,
           "receipt" => nil,
           "turn" => index,
           "entryAperture" => pocket,
           "terminal" => pin,
           "floor" => ^floor,
           "ceiling" => ^ceiling
         } = whole <- turn["wholeFraming"],
         true <-
           index == turn["index"] and pocket == turn["aperture"] and
             turn["preceding"] == b["index"],
         %{
           "office" => "new-aperture",
           "pin" => ^pin,
           "tunnel" => %{"openedAt" => ^index, "pocket" => ^pocket}
         } <- turn["succession"],
         true <- turn["ship"] == b["ship"],
         {_, opening} <- occurrence(cards, turn),
         true <- opening["reading"]["wholeFraming"] == whole do
      whole
      |> Map.drop(~w(standing actualAcquired receipt turn entryAperture))
      |> Map.put("stage", "entry eligible")
      |> qualified?(cards, a, b, opening["occasion"])
    else
      _ -> false
    end
  end

  def confirmed?(_, _, _, _), do: false

  defp qualified?(record, cards, a, b, limit) do
    with %{"stage" => stage, "ceilingOccasion" => inspect_at, "door" => door} = r <- record,
         {first, e1} <- occurrence(cards, a),
         {second, e2} <- occurrence(cards, b),
         true <-
           a["index"] + 1 == b["index"] and b["preceding"] == a["index"] and
             a["ship"] == b["ship"] and first["id"] != second["id"],
         %{"office" => "retained-tunnel", "tunnel" => %{"pocket" => pocket} = tunnel} <-
           b["succession"],
         true <-
           tunnel == a["succession"]["tunnel"] and pocket == a["aperture"] and
             pocket == b["aperture"],
         true <- a["address"] == b["address"] and a["plane"] == b["plane"],
         true <-
           e1["occasion"] < e2["occasion"] and e2["occasion"] < inspect_at and inspect_at < limit,
         true <- is_binary(door) and door == second["ordinaryTable"]["door"],
         %{"operation" => "inspect_whole_framing", "reading" => inspection} <-
           event(cards, inspect_at),
         witness = ClosingFraming.read("A")["source"],
         evidence =
           Enum.zip_with(witness["footings"], [first, second], fn slot, piece ->
             Map.put(slot, "ordinaryMaterial", piece["id"])
           end),
         true <-
           inspection == %{
             "stage" => "ceiling inspected",
             "door" => door,
             "source" => witness["closure"]["source"],
             "ceilingOccasion" => inspect_at,
             "floor" => r["floor"],
             "ceiling" => r["ceiling"],
             "revision" => revision(%{"piece" => second}, b),
             "tunnel" => tunnel,
             "terminal" => ConstitutionalAlignment.terminal(b),
             "footingEvidence" => evidence
           },
         true <-
           Map.drop(record, ~w(exitOccasion entryOccasion)) == Map.put(inspection, "stage", stage) do
      passage?(stage, record, cards, door, limit)
    else
      _ -> false
    end
  end

  defp passage?("ceiling inspected", r, _, _, _),
    do: not Map.has_key?(r, "exitOccasion") and not Map.has_key?(r, "entryOccasion")

  defp passage?(stage, r, cards, door, limit) when stage in ["eligible exit", "entry eligible"] do
    exit = r["exitOccasion"]
    entry = r["entryOccasion"]

    with true <- is_integer(exit) and r["ceilingOccasion"] < exit and exit < limit,
         %{
           "operation" => "observe",
           "thing" => "Responsive Gallery · return",
           "reading" => %{"from" => from, "toward" => toward}
         } <- event(cards, exit),
         true <- locality(from) == door and is_nil(locality(toward)) do
      if stage == "eligible exit" do
        not Map.has_key?(r, "entryOccasion")
      else
        with true <- is_integer(entry) and exit < entry and entry < limit,
             %{
               "operation" => "observe",
               "thing" => "Responsive Gallery · arrive",
               "reading" => %{"from" => via, "toward" => pose}
             } <- event(cards, entry) do
          is_nil(locality(via)) and locality(pose) == door and
            Map.get(pose, :phase, pose["phase"]) == "re-seated"
        else
          _ -> false
        end
      end
    else
      _ -> false
    end
  end

  defp passage?(_, _, _, _, _), do: false

  defp event(%{"sequence" => count, "events" => events}, n)
       when is_integer(n) and n > 0 and n <= count do
    case Enum.at(events, count - n) do
      %{"occasion" => ^n, "side" => "A", "toward" => %{"ordinal" => ordinal}} = e
      when ordinal in 0..9 ->
        face = CardMotor.face(ordinal, "A")
        if e["source"] == face["source"] and e["reference"] == face["id"], do: e

      _ ->
        nil
    end
  end

  defp event(_, _), do: nil

  @doc "Read the existing signed ordinary RE-STEP event for this exact acquired TURN."
  def restep_event(cards, turn) do
    case occurrence(cards, turn) do
      {_, opening} -> Map.take(opening, ~w(occasion operation source reference))
      _ -> nil
    end
  end

  @doc "Read the Gallery Door and the Purchase record for this authenticated receiving TURN."
  def receiving_origin(cards, turn, chart) when chart in ~w(A B) do
    with {%{"ordinaryTable" => table}, event} <- occurrence(cards, turn) do
      index = turn["index"]

      inaugural =
        case cards["inaugural_coming_aboard"] do
          %{"phase" => "confirmed", "evidence" => proof} ->
            Map.take(proof, ~w(door bearing pocket address))

          _ ->
            nil
        end

      %{
        turn: index,
        preceding: turn["preceding"],
        door: table["door"],
        bearing: turn["bearing"],
        aperture: turn["aperture"],
        address: turn["address"],
        inaugural: inaugural,
        occurrence: event["occasion"],
        purchase: receiving_angle(cards, turn, chart)
      }
    end
  end

  defp receiving_angle(cards, %{"index" => index} = turn, chart) do
    capture =
      case {turn["claspedPurchaseFrom"], ClaspedPassage.active(cards)} do
        {%{} = filed, _} ->
          %{scope: "carried through the guarded RE-STEP", record: filed}

        {nil, %{"aperture" => %{"index" => ^index}, "receivingPurchase" => %{} = local} = stage} ->
          %{scope: "prepared on the current TURN", record: local, elected: stage["purchaseTaken"]}

        _ ->
          nil
      end

    if capture do
      record = capture.record

      capture
      |> Map.drop([:record])
      |> Map.merge(%{
        preceding: record["preceding"],
        bearing: record["precedingBearing"],
        contact: record["contact"],
        departure: record["departure"],
        through_fit: record["throughFit"],
        signed: get_in(record, ["charts", chart])
      })
    end
  end

  defp occurrence(cards, t) do
    with %{
           "index" => n,
           "ship" => ship,
           "aperture" => pocket,
           "address" => address,
           "plane" => plane,
           "reciprocalSuccession" => %{
             "turn" => n,
             "material" => id,
             "revision" => digest,
             "tailLink" => %{}
           }
         } <- t,
         true <- ship == cards["traversaling_purchase"]["ship"] and is_integer(n) and n > 0,
         prefix = Enum.take(cards["traversaling_purchase"]["turns"], n),
         true <-
           AcquiredTail.valid?(put_in(cards, ["traversaling_purchase", "turns"], prefix), t),
         versions when is_list(versions) <- cards["versions"],
         [
           %{
             "text" => text,
             "ordinaryPlane" => ^plane,
             "ordinaryTable" => %{},
             "occasion" => at,
             "furnishing" => %{"turn" => ^n, "aperture" => ^pocket, "address" => ^address}
           } = v
         ] <- Enum.filter(versions, &(&1["id"] == id)),
         true <- is_binary(text) and FurnishingSurface.digest(text) == digest,
         %{"operation" => "surface_open", "reading" => %{"material" => ^id}} = e <-
           event(cards, at),
         true <- e["reference"] == v["source"] and opening?(cards, t, e, id) do
      {v, e}
    else
      _ -> nil
    end
  end

  def opening?(cards, turn, event, material) do
    # Retaining a Tunnel starts from the earlier TURN. Its event therefore
    # carries that predecessor's succession, before the new link is recorded.
    expected = turn |> Map.delete("reciprocalSuccession") |> Map.put("material", material)

    if get_in(turn, ~w(succession office)) == "retained-tunnel" do
      prior =
        Enum.find(cards["traversaling_purchase"]["turns"], &(&1["index"] == turn["preceding"]))

      match?(%{"reciprocalSuccession" => %{}}, prior) and
        event["reading"] ==
          Map.put(expected, "reciprocalSuccession", prior["reciprocalSuccession"])
    else
      event["reading"] == expected
    end
  end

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
  defp locality(_), do: :invalid
end
