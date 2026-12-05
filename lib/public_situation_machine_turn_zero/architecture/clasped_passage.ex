defmodule PublicSituationMachineTurnZero.Architecture.ClaspedPassage do
  @moduledoc "The exact authored material held across two qualified PRETEND Motor successors."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardThreshold,
    ClaspedSections,
    ConjointDiorama,
    ProjectioningManifold,
    SeatEqualization,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

  def records(cards), do: cards["clasped_passage"] || []
  def active(cards), do: Enum.find(records(cards), &(&1["standing"] != "RE-ZIPPERED"))

  def stage(cards, %{"holding" => holding, "id" => id}) do
    course = TraversalingPurchase.course(cards)
    turn = TraversalingPurchase.current(course)
    piece = Enum.find(cards["versions"], &(&1["id"] == id))

    with :ok <- clasped(cards),
         true <- course["ship"] == holding && turn && turn["index"] >= 3,
         nil <- active(cards),
         true <- piece && get_in(piece, ["furnishing", "turn"]) == turn["index"],
         true <- !piece["conjoint"] || SeatEqualization.read(cards)["equalized"],
         false <- Enum.any?(records(cards), &(&1["material"] == id)) do
      content = if piece["sheet"], do: Jason.encode!(piece["sheet"]), else: piece["text"]

      record = %{
        "material" => id,
        "digest" => Base.encode16(:crypto.hash(:sha256, content), case: :lower),
        "source" => piece["source"],
        "head" => piece["head"],
        "tail" => String.last(piece["text"]),
        "graphemes" => String.length(piece["text"]),
        "from" => turn["index"],
        "frame" => frame(turn),
        "standing" => "STAGING FOR STANDING",
        "aperture" => nil,
        "interimInterimTail" => nil,
        "confirmation" => nil,
        "receivingPurchase" => nil,
        "purchaseTaken" => false,
        "finiteSecuring" => nil,
        "receipt" => nil
      }

      {:ok, Map.put(cards, "clasped_passage", [record | records(cards)]), record}
    else
      {:error, _} = error ->
        error

      _ ->
        {:error,
         "Elect a fresh exact String authored at this TURN after the prior occasion is confirmed."}
    end
  end

  def stage(_, _), do: {:error, "An exact authored String in the signed Holding is required."}

  def qualify(cards, data) do
    case active(cards) do
      nil ->
        :ok

      record ->
        turn = SeatEqualization.read(cards)["turn"]

        expected =
          if record["standing"] == "STAGING FOR STANDING",
            do: record["from"],
            else: record["from"] + 1

        current = TraversalingPurchase.current(TraversalingPurchase.course(cards))

        with :ok <- clasped(cards) do
          cond do
            turn != expected or current["aperture"] == data["id"] ->
              {:error,
               "The held Tail requires the exact next TURN at the other appointed Pocketing."}

            record["standing"] == "PROVISIONALLY PINNED" && record["purchaseTaken"] != true &&
                SeatEqualization.read(cards)["prepared"] != nil ->
              {:error, "Take up this exact receiving Purchase Angle before the second RE-STEP."}

            true ->
              :ok
          end
        end
    end
  end

  def take_receiving(cards, %{"id" => id, "holding" => holding}) do
    course = TraversalingPurchase.course(cards)
    seat = SeatEqualization.read(cards)

    with :ok <- clasped(cards),
         true <- seat["taken"] && course["ship"] == holding,
         [
           %{"material" => ^id, "standing" => "PROVISIONALLY PINNED", "purchaseTaken" => false} =
             record
           | rest
         ] <-
           records(cards),
         true <- record["aperture"]["index"] == seat["turn"] do
      next = %{record | "purchaseTaken" => true}
      {:ok, Map.put(cards, "clasped_passage", [next | rest]), next["receivingPurchase"]}
    else
      {:error, _} = error ->
        error

      _ ->
        {:error,
         "Take the Seat and recover the exact provisionally held material and receiving TURN."}
    end
  end

  def take_receiving(_, _), do: {:error, "An exact signed receiving material is required."}

  def advance(cards, prior, turn) do
    case records(cards) do
      [%{"standing" => "STAGING FOR STANDING"} = record | rest] ->
        pin = get_in(turn, ["plane", "needle", "toward"]) || record["frame"]["yt"]
        address = CardThreshold.chart(pin, turn["plane"]["center"], turn["plane"]["basis"])

        next = %{
          record
          | "standing" => "PROVISIONALLY PINNED",
            "aperture" => Map.take(turn, ~w(index aperture origin address)),
            "receivingPurchase" => receiving_purchase(prior, turn),
            "interimInterimTail" => %{
              "point" => pin,
              "office" => "YT TOWARD YT · PRETEND appointment",
              "referenceLine" => reference_line(turn, pin),
              "four" => four(turn),
              "apertureLocal" => address,
              "distanceFromApertureCenter" => norm(sub(pin, turn["origin"]))
            }
        }

        {Map.put(cards, "clasped_passage", [next | rest]), next}

      [%{"standing" => "PROVISIONALLY PINNED"} = record | rest] ->
        next = %{
          record
          | "standing" => "RE-ZIPPERED",
            "confirmation" => %{
              "turn" => turn["index"],
              "preceding" => turn["preceding"],
              "point" => record["interimInterimTail"]["point"],
              "extent" => record["frame"]["extent"],
              "nextPin" => next_pin(turn),
              "purchaseFrom" => turn["claspedPurchaseFrom"]
            }
        }

        {Map.put(cards, "clasped_passage", [next | rest]), next}

      _ ->
        {cards, nil}
    end
  end

  defp next_pin(turn) do
    if point = get_in(turn, ["plane", "needle", "toward"]),
      do: %{
        "point" => point,
        "referenceLine" => reference_line(turn, point),
        "four" => four(turn)
      }
  end

  defp four(turn) do
    if surface = turn["surface"],
      do: Map.take(surface, ~w(four five line bearing order material))
  end

  defp reference_line(turn, point) do
    get_in(turn, ["surface", "line"]) ||
      if(get_in(turn, ["plane", "needle"]), do: [point, add(point, frame(turn)["along"])])
  end

  defp receiving_purchase(prior, turn) do
    purchase = ClaspedSections.receiving_purchase(prior)

    if election = turn["theatreElection"] do
      Map.put(purchase, "resolutioning", %{
        "wallElection" => election["election"],
        "lanterning" => Map.take(election, ~w(if then result)),
        "interpolation" => get_in(turn, ["anchored", "seven"]),
        "receivingFooting" => turn["footingCorrespondence"],
        "receivingTurn" => turn["index"]
      })
    else
      purchase
    end
  end

  def frame(turn) do
    plane = ProjectioningManifold.inherited_plane(turn)
    [xt, _, yt, _] = plane["corners"]

    %{
      "center" => plane["center"],
      "extent" => plane["extent"],
      "xt" => xt,
      "yt" => yt,
      "along" => sub(yt, xt),
      "atRest" => CardThreshold.source()["material"] |> hd() |> Map.fetch!("corners")
    }
  end

  def elected_pockets(cards) do
    case TraversalingPurchase.current(TraversalingPurchase.course(cards)) do
      nil -> []
      turn -> Enum.reject(CardThreshold.source()["pockets"], &(&1["key"] == turn["aperture"]))
    end
  end

  def clasped(cards) do
    cond do
      cards["developed_pretend"] != true ->
        {:error, "Board the developed PRETEND Holding for the CLASPED passage."}

      ConjointDiorama.available?(cards) ->
        :ok

      get_in(cards, ["views", "A", "posture"]) != "CLASPING" ->
        {:error, "CLASPING is required to stage material and advance its held Tail."}

      true ->
        :ok
    end
  end
end
