defmodule PublicSituationMachineTurnZero.Architecture.SeventhStaging do
  @moduledoc "The signed TOWARD election of the existing Transverse Bar in the ordinary Card Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AnchoredProjectioning,
    AtRestStorybooking,
    Bearingings,
    ClaspedSections,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface,
    HarborMouthing,
    HornTunneling,
    ResponsiveApproach,
    SeatEqualization,
    TransverseRegarding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def token(
        cards,
        %{yaw: yaw, bar_scan: station, human_pivot: pivot, seated_plane: datum} = responsive
      )
      when is_number(yaw) and abs(yaw) <= 180 and is_integer(station) and is_number(pivot) and
             pivot >= 0 and pivot <= 90 and datum in ~w(nearPlane monitorPlane farPlane) do
    with %{} = inherited <- inherited(cards),
         true <- abs(station) <= TransverseRegarding.limit(),
         true <- FurnishingSurface.read(cards)["text"] == "",
         true <- SeatEqualization.read(cards)["taken"],
         %{} = location <- get_in(cards, ["native", "A"]),
         "ROOMING/01" <- location[:locality] || location["locality"] do
      prospect = FurnishingSurface.ordinary_proposal(cards, responsive.yaw)
      inputs = {inherited, cards["sequence"], prospect, regard(responsive)}
      :crypto.hash(:sha256, :erlang.term_to_binary(inputs)) |> Base.url_encode64(padding: false)
    else
      _ -> nil
    end
  end

  def token(_, _), do: nil

  def stage(cards, %{"holding" => holding, "token" => elected, "regarding" => responsive})
      when is_binary(elected) do
    with %{"holding" => ^holding} = inherited <- inherited(cards),
         ^elected <- token(cards, responsive),
         proposal = FurnishingSurface.ordinary_proposal(cards, responsive.yaw),
         {:ok, horn} <- HornTunneling.prospect(cards, proposal, responsive) do
      reference = reference()
      a = TransverseRegarding.read(reference, responsive, proposal, "A")
      b = TransverseRegarding.read(reference, responsive, proposal, "B")
      fraction = abs(a["position"]) / TransverseRegarding.limit()
      path = Enum.map(proposal["wedgings"], & &1["center"])
      arc = Bearingings.arc(path, "A")

      collar =
        CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "A"), "A")

      reverse_collar =
        CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "B"), "B")

      ordered = get_in(collar, ["cupToCollar", "transported"])

      reading = %{
        "occasion" => cards["sequence"] + 1,
        "standing" => "AT REST FOR STAGING",
        "inherited" => inherited,
        "from" => Map.take(proposal, ~w(from pocket address bearing plane)),
        "station" => a["position"],
        "fraction" => fraction,
        "foldDegrees" => a["foldDegrees"],
        "horn" => horn,
        "seven" => AnchoredProjectioning.variance(arc["developed"], arc["chord"], fraction),
        "readings" => %{
          "A" => witness(reference, path, a, a, ordered, collar, "A"),
          "B" => witness(reference, path, b, a, ordered, reverse_collar, "B")
        }
      }

      {:ok, Map.put(cards, "seventh_staging", reading), "Transverse Bar TOWARD · STAGING",
       reading}
    else
      {:error, _} = error ->
        error

      _ ->
        {:error,
         "Recover this exact acquired TURN and the current signed Bar election while AT REST."}
    end
  end

  def stage(_, _),
    do: {:error, "Draw the existing Transverse Bar from its current signed position."}

  def release(cards, %{"holding" => holding, "staging" => id}) do
    case pending(cards, id) do
      %{"inherited" => %{"holding" => ^holding}} = staged ->
        {:ok, Map.delete(cards, "seventh_staging"), "Relinquish STAGING",
         Map.take(staged, ~w(occasion inherited station))}

      _ ->
        {:error, "Only the current signed STAGING may be relinquished."}
    end
  end

  def release(_, _), do: {:error, "Recover the exact STAGING before relinquishment."}

  def admit(%{"seventh_staging" => nil}, nil, _), do: {:ok, nil}
  def admit(cards, nil, _) when not is_map_key(cards, "seventh_staging"), do: {:ok, nil}

  def admit(cards, id, proposal) do
    with %{"from" => saved} = staged <- pending(cards, id),
         true <- saved == Map.take(proposal, ~w(from pocket address bearing plane)) do
      {:ok, staged}
    else
      _ ->
        {:error,
         "RE-STEP requires the exact staged Bar election and its unchanged receiving prospect."}
    end
  end

  def id(nil), do: nil
  def id(staged), do: Integer.to_string(staged["occasion"])

  def current(cards), do: cards["seventh_staging"]

  def acquired(cards) do
    turn = TraversalingPurchase.current(TraversalingPurchase.course(cards))
    turn && turn["seventhStaging"]
  end

  @doc "Read an elected Bar occasion and a filed one beside the actual carried SEVENTH."
  def observation(cards, holding) when is_binary(holding) do
    with %{"ship" => ^holding, "index" => index, "preceding" => previous} = turn <-
           TraversalingPurchase.current(TraversalingPurchase.course(cards)),
         true <- AcquiredTail.valid?(cards, turn),
         %{carried: carried} <- AtRestStorybooking.phase(turn) do
      prepared = staged_event(cards, pending(cards, id(current(cards))))
      filed = filed_event(cards, turn, previous, holding)

      if prepared || filed do
        %{
          turn: index,
          carried_fraction: carried,
          prepared: selected_measure(prepared),
          filed: selected_measure(filed)
        }
      end
    else
      _ -> nil
    end
  end

  def observation(_, _), do: nil

  defp filed_event(
         cards,
         %{"index" => index, "seventhStaging" => filed} = turn,
         previous,
         holding
       ) do
    material = get_in(turn, ~w(reciprocalSuccession material))

    with %{"id" => ^material, "occasion" => occasion} <- cards["piece"],
         %{"turn" => ^index, "staged" => %{"inherited" => inherited} = stage} <- filed,
         %{"turn" => ^previous, "holding" => ^holding} <- inherited,
         %{
           "side" => "A",
           "operation" => "surface_open",
           "reading" => %{"index" => ^index, "material" => ^material, "seventhStaging" => ^filed}
         } <- event(cards, occasion) do
      staged_event(cards, stage)
    else
      _ -> nil
    end
  end

  defp filed_event(_, _, _, _), do: nil

  defp staged_event(cards, %{"occasion" => occasion} = stage) do
    case event(cards, occasion) do
      %{"side" => "A", "operation" => "stage_seventh", "reading" => ^stage} -> stage
      _ -> nil
    end
  end

  defp staged_event(_, _), do: nil

  defp event(%{"sequence" => sequence, "events" => events}, occasion)
       when is_integer(occasion) and occasion > 0 and occasion <= sequence do
    Enum.at(events, sequence - occasion)
  end

  defp event(_, _), do: nil

  defp selected_measure(nil), do: nil

  defp selected_measure(stage) do
    %{
      occasion: stage["occasion"],
      station: stage["station"],
      fraction: stage["fraction"],
      charts:
        Map.new(~w(A B), fn chart ->
          seam = get_in(stage, ["readings", chart, "seam"]) || %{}

          {chart,
           case get_in(seam, ["nativeFold", "bar"]) do
             [from, toward] ->
               %{
                 endpoints: [from, toward],
                 direction: sub(toward, from),
                 extent: norm(sub(toward, from)),
                 nearest: seam["prospectiveNearest"]
               }

             _ ->
               nil
           end}
        end)
    }
  end

  defp pending(cards, elected) when is_binary(elected) do
    case current(cards) do
      %{"inherited" => held} = staged ->
        if id(staged) == elected && inherited(cards) == held, do: staged

      _ ->
        nil
    end
  end

  defp pending(_, _), do: nil

  defp inherited(cards) do
    course = TraversalingPurchase.course(cards)
    turn = TraversalingPurchase.current(course)

    with true <- FurnishingSurface.ordinary?(cards),
         %{"index" => index, "bearing" => bearing, "succession" => %{"pin" => pin}} <- turn,
         %{"ordinaryTable" => %{}, "id" => id, "furnishing" => %{"turn" => ^index}} = piece <-
           cards["piece"] do
      mouth = HarborMouthing.read(cards, "A")
      pointed_out = get_in(mouth, ["appointment", "material"]) == id

      %{
        "holding" => course["ship"],
        "turn" => index,
        "material" => id,
        "digest" => FurnishingSurface.digest(piece["text"]),
        "head" => piece["head"],
        "aperture" => turn["aperture"],
        "needle" => %{
          "from" => pin,
          "toward" => ConstitutionalAlignment.terminal(turn),
          "bearing" => bearing
        },
        "mouthingOccasion" => if(pointed_out, do: mouth["occasion"]),
        "mouthingFile" => if(pointed_out, do: mouth["appointment"]["file"])
      }
    else
      _ -> nil
    end
  end

  defp regard(state), do: Map.take(state, [:yaw, :bar_scan, :human_pivot, :seated_plane])

  defp reference do
    frame = FurnishingSurface.geometry(0)
    %{seam: frame.seam, bar: frame.bar, perch: ResponsiveApproach.source()["screens"]["perch"]}
  end

  defp witness(reference, path, chart, a, ordered, collar, face) do
    valve = chart["valve"]
    ray = a["valve"]["embodiedComparison"]
    reception = ClaspedSections.incidence(ordered, ray["origin"], ray["direction"], face)
    entry = valve["embodiedComparison"]

    matched =
      entry["forwardInsideSection"] && reception["forwardInsideSection"] &&
        entry["parameter"] < reception["parameter"]

    %{
      "bar" => Map.take(chart, ~w(grip signedNormal order lockings)),
      "seam" =>
        TransverseRegarding.elected_incidence(
          reference,
          chart["position"],
          chart["foldDegrees"],
          path,
          face
        ),
      "valve" => %{
        "flapSource" => "/route/ribbon/16/vertices",
        "collarSource" => "/piece/fittings/sail/0/0–3",
        "eyeElected" => entry,
        "orderedCollar" => reception,
        "nativeNeedle" => valve["nativeNeedle"],
        "nativeThrough" => collar["valve"]["nativeThrough"],
        "flapComparison" => valve["preview"],
        "matched" => matched
      }
    }
  end
end
