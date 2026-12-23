defmodule PublicSituationMachineTurnZero.Architecture.ConditionalCorrespondencing do
  @moduledoc "Read-only own Cupping and bilateral comparison of already received acquired derivatives."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    HornTunneling,
    ProjectioningLaw,
    ReciprocalWedging,
    ResoundingReadiness,
    ResponsiveApproach,
    SameMaterialSource,
    TheatreMotor
  }

  def own(
        %{phase: "prepared", chart: "A"} = story,
        %{token: token, pending_buttoning: ticket},
        request,
        cards
      )
      when is_binary(token) and (is_nil(request) or request == token) do
    buttoned = is_map(ticket)
    requested = not is_nil(request)

    disposition =
      cond do
        not requested ->
          "No RE-SOUNDING request"

        not buttoned ->
          "Gallery floor mixing to particular Pocketing"

        true ->
          "Cupping ALONG THROUGH Tunneling · YT TOWARD YT FROM OVER ACROSS THERE TOWARD HERE · Cup UP OVER Horn"
      end

    twist =
      if requested and buttoned do
        ResoundingReadiness.twist(cards)
        |> Map.take([:degrees, :direction, :reciprocal, :applied, :supported_cup])
      end

    %{
      source: Map.take(story, [:term, :order, :turn, :road]),
      requested: requested,
      buttoned: buttoned,
      disposition: disposition,
      twist: twist
    }
  end

  def own(_, _, _, _), do: nil

  def pending_return(
        %{phase: "prepared", chart: "A", term: term, turn: turn, pocket: pocket, address: address} =
          story,
        %{
          token: lock,
          pending_buttoning: %{"frame" => _, "pending" => _, "election" => _, "pin" => _},
          prepared:
            %{
              draft_revision: term,
              preceding: turn,
              pocket: pocket,
              address: address,
              documented_source: %{"descriptor" => %{"id" => id, "revision" => revision}} = file
            } = prepared
        } = restep,
        lock,
        cards
      )
      when is_binary(lock) and is_binary(id) and is_binary(revision) do
    lanterning =
      case TheatreMotor.stationary_rule(cards) do
        %{"revision" => ^term, "antecedent" => ^turn} = rule ->
          Map.take(
            rule,
            ~w(station source count branch if then revision antecedent status result presence ground throughby entry materialCourse)
          )

        _ ->
          nil
      end

    {:ok,
     %{
       file: file["descriptor"],
       term: term,
       turn: turn,
       pocket: pocket,
       address: address,
       road: story.road,
       head: prepared.head,
       tail: prepared.tail,
       cupping: own(story, restep, lock, cards),
       ear: ResoundingReadiness.cupping(cards, turn),
       direction: "Sail Cloth FROM BEHIND standing TOWARD",
       horn: HornTunneling.read(cards, "A")["staged"],
       lanterning: lanterning,
       released: false,
       out_reading: nil
     }}
  end

  def pending_return(_, _, _, _),
    do: {:error, "Recover View A and the current signed Cross LOCK, File and elected Pocketing."}

  # Each offering Human permits the finite result only in this receiving
  # frame, from this pose. No private pose or LOCK enters the derivative.
  def pair(%{"course" => %{}} = draft, cards, from, toward, true) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

    binding =
      {:paired_eighth, draft["id"], from["identity"], toward["identity"], pose.locality,
       pose.human_pivot, pose.seated_plane}

    id = FurnishingSurface.digest(:erlang.term_to_binary(binding, [:deterministic]))
    Map.merge(draft, %{"id" => id, "paired" => true})
  end

  def pair(draft, _, _, _, false), do: draft
  def pair(_, _, _, _, _), do: nil

  def mutual({a, acards, asaved, ab}, {b, bcards, bsaved, ba}) do
    with %{"paired" => true, "id" => aid} <- ab,
         %{"paired" => true, "id" => bid} <- ba,
         ^ab <- get_in(bsaved, ["pathwayReceipts", aid]),
         ^ba <- get_in(asaved, ["pathwayReceipts", bid]),
         %{optics: %{wedging: %{} = here}} = local <- AtRestStorybooking.visit(acards, a, ba),
         %{optics: %{wedging: %{} = there}} = peer <- AtRestStorybooking.visit(bcards, b, ab) do
      region = %{region: ReciprocalWedging.common(here, there), outward: aid, inward: bid}

      with {:ok, outward} <- retained_line(acards, ab, peer),
           {:ok, inward} <- retained_line(bcards, ba, local) do
        relation =
          [aid, bid]
          |> Enum.sort()
          |> :erlang.term_to_binary([:deterministic])
          |> FurnishingSurface.digest()

        {:ok, Map.put(region, :tuple_ships, %{id: relation, outward: outward, inward: inward})}
      else
        _ -> {:ok, region}
      end
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end

  # Both source-addressed receipts have already passed the existing paired Pathway guard.
  # Carry only the acquired reservation and finite addressed receiver, never a private pose.
  defp retained_line(cards, receipt, visit) do
    with %{binding: binding, turn: turn} <- SameMaterialSource.read(cards),
         %{
           "term" => term,
           "pocket" => pocket,
           "result" => %{"turn" => index, "revision" => term},
           "stringing" => stringing,
           "chaining" => %{"road" => %{"registration" => road}} = chaining
         } <- get_in(turn, ["reciprocalSuccession", "stringingCustody"]),
         true <- term == binding.term and pocket == binding.pocket and index == binding.turn,
         true <- road == binding.road["registration"] and road == visit.road,
         true <- visit.term == term and visit.turn == index,
         %{corners: [_, _, _, _] = corners, axes: axes} <- visit.receiver do
      {:ok,
       %{
         receipt: receipt["id"],
         file: receipt["file"],
         from: receipt["from"],
         toward: receipt["toward"],
         term: term,
         turn: index,
         stringing: Map.take(stringing, ~w(appointment extent)),
         chaining: %{road: road, disposition: chaining["disposition"]},
         station: %{pocketing: pocket, address: visit.address},
         receiving_geometry: %{chart: visit.chart, corners: corners, axes: axes}
       }}
    else
      _ -> :unavailable
    end
  end

  @doc "Select a Motor face within the current already-authorized paired read."
  def motor_view(
        cards,
        %{tuple_ships: %{id: relation} = pair},
        holding,
        %{"ordinal" => ordinal, "chart" => chart} = request
      )
      when chart in ~w(A B) and is_integer(ordinal) and ordinal in 0..9 do
    role = if chart == "A", do: :ft, else: :tf

    with {:ok, direction, line} <- directed_line(pair, Map.get(request, "direction", "inward")),
         true <- Map.get(request, "receipt", line.receipt) == line.receipt,
         true <- Map.get(request, "term", line.term) == line.term,
         {:ok, selection} <- CardMotor.command(cards, role, "card", %{"ordinal" => ordinal}),
         %{card: %{"ordinal" => ^ordinal} = card, counterpart: reciprocal} <-
           CardMotor.view(selection, chart),
         true <- reciprocal["returnTo"] == card["id"] do
      %{
        card:
          Map.take(card, ~w(id ordinal title office standing boundary source register returnTo)),
        chart: chart,
        direction: direction,
        relation: relation,
        resolution: resolve_motor_face(card, chart, line, holding)
      }
    else
      _ -> %{refusal: "Recover the current directed receipt, TERM and reciprocal Motor face."}
    end
  end

  def motor_view(_, _, _, _),
    do: %{refusal: "Elect the chart and ordinal for the current paired Motor read."}

  defp directed_line(
         %{
           inward: %{from: peer, toward: here, receipt: incoming} = inward,
           outward: %{from: here, toward: peer, receipt: outgoing} = outward
         },
         direction
       )
       when here != peer and incoming != outgoing do
    case direction do
      "inward" -> {:ok, direction, inward}
      "outward" -> {:ok, direction, outward}
      _ -> :unavailable
    end
  end

  defp directed_line(_, _), do: :unavailable

  defp resolve_motor_face(
         %{"ordinal" => 6, "object" => "six", "boundary" => [6, 7]} = card,
         chart,
         line,
         holding
       ) do
    [path | _] = card["paths"]
    sign = &CardRelationings.point(&1, chart)
    rail = Enum.map(path, sign)
    %{chart: "B", corners: corners} = line.receiving_geometry
    screen = Enum.map(corners, &sign.(CardRelationings.native_point(&1, "B")))

    case ProjectioningLaw.six_local_projection(rail, screen, chart) do
      {:ok, law} ->
        %{
          law: law,
          finite_receiver: screen,
          occurrence:
            line
            |> Map.take([:receipt, :file, :from, :toward, :turn, :term, :station, :chaining])
            |> Map.put(:holding, holding)
        }

      {:error, reason} ->
        %{refusal: reason}
    end
  end

  defp resolve_motor_face(_, _, _, _),
    do: %{refusal: "This Card still needs its own appointed local receiver and Law."}
end
