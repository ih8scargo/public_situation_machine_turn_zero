defmodule PublicSituationMachineTurnZero.Architecture.ConditionalCorrespondencing do
  @moduledoc "Read-only own Cupping and bilateral comparison of already received acquired derivatives."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    FurnishingSurface,
    HornTunneling,
    ReciprocalWedging,
    ResoundingReadiness,
    ResponsiveApproach,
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
        ResoundingReadiness.read(cards).twist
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
         %{optics: %{wedging: %{} = here}} <- AtRestStorybooking.visit(acards, a, ba),
         %{optics: %{wedging: %{} = there}} <- AtRestStorybooking.visit(bcards, b, ab) do
      {:ok, %{region: ReciprocalWedging.common(here, there), outward: aid, inward: bid}}
    else
      _ -> {:error, :unauthorized_pathway}
    end
  end
end
