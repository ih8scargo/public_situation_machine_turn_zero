defmodule PublicSituationMachineTurnZero.Architecture.TheatreMotor do
  @moduledoc "Bounded Navigationing and Wall furnishmenting through the existing signed Card Motor."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardThreshold,
    ClaspedPassage,
    ConjointDiorama,
    SeatEqualization,
    FurnishingSurface,
    SeventhStaging,
    SheetAugmentation,
    TheatreStanding
  }

  @regarding ~w(theatre_nav theatre_lock theatre_unlock theatre_present theatre_regarding conjoint_reference)
  @operations (@regarding -- ["conjoint_reference"]) ++ ~w(theatre_elect theatre_rule)
  @conditions ~w(seated purchase)
  @effects ~w(footing return)
  @station_branches ~w(single presence and or through)
  @station_effects ~w(return unbutton)

  def operations, do: @operations
  def regarding?(operation), do: operation in @regarding

  def command(%{"developed_pretend" => true} = cards, side, operation, %{"holding" => _} = data) do
    standing = cards["theatre_standing"] || %{}
    turn = TheatreStanding.current_turn(cards)
    change(cards, standing, turn, side, operation, data)
  end

  def command(_, _, _, _),
    do: {:error, "Recover a signed developed PRETEND Holding before operating this Diorama."}

  defp change(cards, standing, turn, side, "theatre_nav", %{"delta" => direction})
       when direction in [-1, 1] do
    nav = standing["nav"] || %{}
    toward = Map.get(nav, side, 0) + direction

    case Enum.fetch(TheatreStanding.stations(), toward) do
      {:ok, station} when toward >= 0 ->
        next = Map.put(standing, "nav", Map.put(nav, side, toward))
        put(cards, next, "NAV-STEP THROUGHBY the COB", Map.put(station, "turn", turn["index"]))

      _ ->
        {:error, "The COB stands at the end of this appointed Chaining."}
    end
  end

  defp change(cards, standing, turn, side, "theatre_lock", %{"id" => id}) do
    if id in TheatreStanding.subjects() do
      held = %{"thing" => id, "point" => TheatreStanding.referent(id), "turn" => turn["index"]}
      locks = Map.put(standing["lock"] || %{}, side, held)
      put(cards, Map.put(standing, "lock", locks), "LOCKING FOR RE-Referencing", held)
    else
      {:error, "Elect an appointed Thing to retain as a reference."}
    end
  end

  defp change(cards, standing, _, side, "theatre_unlock", _) do
    next = Map.update(standing, "lock", %{}, &Map.delete(&1, side))
    put(cards, next, "Relinquish a Regarding reference", %{"face" => side})
  end

  defp change(cards, standing, _, side, "theatre_regarding", %{"office" => office})
       when office in ["ninth", "eleventh", "ordinary"] do
    view = Map.put(standing["regarding"] || %{}, side, office)

    put(cards, Map.put(standing, "regarding", view), "Regard FROM the appointed locality", %{
      "office" => office
    })
  end

  defp change(cards, standing, _, side, "theatre_present", %{"office" => office})
       when office in ["table", "standing", "tail"] do
    present = Map.put(standing["presentation"] || %{}, side, office)

    put(cards, Map.put(standing, "presentation", present), "Regarding the same Surfacing", %{
      "office" => office
    })
  end

  defp change(cards, standing, turn, "A", "theatre_elect", %{"u" => u, "v" => v, "index" => step})
       when step in 0..4 do
    with %{} = pocket <- List.first(ClaspedPassage.elected_pockets(cards)),
         {:ok, elected, _, _} <-
           CardThreshold.change(cards, "A", "elect_pocket", %{"id" => pocket["key"]}),
         {:ok, particular, _, reading} <-
           CardThreshold.change(elected, "A", "particularize", %{"u" => u, "v" => v}),
         {:ok, selected, _, comparison} <-
           CardThreshold.change(particular, "A", "interpolate", %{"index" => step}) do
      record = %{
        "from" => turn["index"],
        "preceding" => get_in(turn, ["anchored", "index"]),
        "pocket" => pocket["key"],
        "address" => reading["sourceAddress"],
        "origin" => reading["point"],
        "fraction" => comparison["fraction"],
        "surface" => "table",
        "wall" => "wall"
      }

      record =
        if ConjointDiorama.held?(cards) do
          index = get_in(cards, ["augmentation", "panel"]) || 0
          Map.put(record, "waistband", Enum.at(SheetAugmentation.panels("A"), index))
        else
          record
        end

      put(
        selected,
        Map.put(standing, "election", record),
        "Particular HERE HERE on the Wall",
        record
      )
    else
      nil -> {:error, "Recover the next appointed Pocketing."}
      error -> error
    end
  end

  defp change(cards, standing, turn, "A", "theatre_rule", %{
         "condition" => condition,
         "effect" => effect
       })
       when condition in @conditions and effect in @effects do
    turn_index = turn["index"]

    case standing["election"] do
      %{"from" => ^turn_index} = elected ->
        rule = %{"from" => turn_index, "election" => elected, "if" => condition, "then" => effect}
        put(cards, Map.put(standing, "rule", rule), "Two Lanterning Bugs · IF–THEN", rule)

      _ ->
        {:error, "Furnish a particular Wall election for these two Lanterning Bugs first."}
    end
  end

  defp change(_, _, _, _, _, _),
    do:
      {:error,
       "The elected office affords Regarding or requires an exact signed Wall appointment."}

  defp put(cards, standing, thing, reading),
    do: {:ok, Map.put(cards, "theatre_standing", standing), thing, reading}

  def read_rule(cards) do
    standing = cards["theatre_standing"] || %{}
    seat = SeatEqualization.read(cards)

    turn_index = seat["turn"]
    election = standing["election"]

    case standing["rule"] do
      %{"from" => ^turn_index, "election" => ^election} = rule ->
        material = ClaspedPassage.active(cards)
        ready = condition(rule["if"], seat, material)
        Map.merge(rule, %{"ready" => ready, "result" => if(ready, do: rule["then"])})

      _ ->
        nil
    end
  end

  def appoint_station(
        cards,
        %{"count" => count, "predicate" => predicate, "revision" => revision} = data
      )
      when count in 1..3 and predicate in @conditions and is_binary(revision) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    branch = Map.get(data, "branch", "single")
    effect = Map.get(data, "effect", "return")

    if cards["ordinary_aboard"] && proposal["draftDigest"] == revision &&
         branch in @station_branches && effect in @station_effects do
      rule = %{
        "station" => "projectioning-cross",
        "source" => "civic-registration.json#/cross",
        "count" => count,
        "if" => predicate,
        "branch" => branch,
        "then" => effect,
        "revision" => revision,
        "fileBinding" => station_file_binding(cards),
        "antecedent" => proposal["from"]
      }

      reading = station_reading(cards, rule)
      standing = cards["theatre_standing"] || %{}
      previous = standing["ordinary_rule"] || %{}
      attention = standing["sensory_attention"]

      standing =
        if is_map(attention) and Map.take(previous, Map.keys(rule)) != rule do
          Map.put(standing, "sensory_attention", Map.delete(attention, "selected"))
        else
          standing
        end

      next = Map.put(cards, "theatre_standing", Map.put(standing, "ordinary_rule", reading))
      {:ok, next, "Ordinary Stationing · prospective IF–THEN", reading}
    else
      {:error,
       "Appoint the exact current String and conditional office FROM the Projectioning Cross."}
    end
  end

  def appoint_station(_, _),
    do: {:error, "Elect ONE, TWO or THREE Lanterning Bugs and a predicate."}

  def stationary_rule(cards) do
    case stationed_rule(cards) do
      {rule, true, file_current} ->
        cards
        |> station_reading(rule, file_current)
        |> Map.delete("fileBinding")

      {rule, false, _} ->
        rule
        |> Map.drop(~w(fileBinding presence ground throughby entry materialCourse))
        |> Map.merge(%{"result" => nil, "status" => "preceding STAGING"})

      nil ->
        nil
    end
  end

  def material_station_rule(cards) do
    case stationed_rule(cards) do
      {rule, true, true} -> station_reading(cards, rule)
      _ -> nil
    end
  end

  defp stationed_rule(cards) do
    if rule = get_in(cards, ["theatre_standing", "ordinary_rule"]) do
      proposal = FurnishingSurface.ordinary_proposal(cards)

      current =
        rule["revision"] == proposal["draftDigest"] &&
          rule["antecedent"] == proposal["from"]

      {rule, current, rule["fileBinding"] == station_file_binding(cards)}
    end
  end

  defp station_file_binding(cards) do
    if source = FurnishingSurface.read(cards)["draftSource"] do
      owner = get_in(cards, ["traversaling_purchase", "ship"])
      FurnishingSurface.digest(:erlang.term_to_binary({owner, source}, [:deterministic]))
    end
  end

  defp station_reading(cards, rule, file_current \\ true) do
    staged = ClaspedPassage.active(cards) || %{"revision" => rule["revision"]}
    seat = SeatEqualization.read(cards)
    stage = SeventhStaging.current(cards)

    tail =
      if file_current && get_in(stage, ["from", "from"]) == rule["antecedent"],
        do: get_in(stage, ["horn", "tail"])

    present =
      case tail do
        %{"incidence" => %{"forwardInsideSection" => true}, "neighborDepths" => [near, far]} ->
          near < 0 && far > 0

        _ ->
          false
      end

    ground =
      if rule["branch"] != "through" || present, do: condition(rule["if"], seat, staged)

    {ready, subsequent} = station_branch(rule["branch"], present, ground)

    Map.merge(rule, %{
      "status" => if(file_current && ready, do: "satisfied", else: "unsatisfied"),
      "result" => if(file_current && ready, do: rule["then"]),
      "presence" => present,
      "ground" => ground,
      "throughby" => subsequent,
      "entry" => if(present, do: get_in(tail, ["incidence", "intersection"])),
      "materialCourse" => if(present, do: tail["address"])
    })
  end

  defp station_branch("presence", present, _), do: {present, nil}
  defp station_branch("and", present, ground), do: {present && ground, nil}
  defp station_branch("or", present, ground), do: {present || ground, nil}
  defp station_branch("through", false, _), do: {false, "withheld before presence"}
  defp station_branch("through", true, ground), do: {ground, "evaluated THROUGHBY presence"}
  defp station_branch(_, _, ground), do: {ground, nil}

  defp condition("seated", seat, material),
    do: seat["prepared"] != nil and not is_nil(material)

  defp condition("purchase", _seat, material),
    do: get_in(material, ["purchaseTaken"]) == true

  def qualify(cards, %{"id" => id}) do
    seat = SeatEqualization.read(cards)

    turn_index = seat["turn"]

    case get_in(cards, ["theatre_standing", "election"]) do
      %{"from" => ^turn_index, "pocket" => ^id} = election ->
        cond do
          get_in(cards, ["pocket_reference", "address"]) != election["address"] or
              get_in(cards, ["views", "A", "interpolation"]) != election["fraction"] ->
            {:error,
             "The Wall election and SEVEN must retain the same registered address and fraction."}

          match?(%{"ready" => true}, read_rule(cards)) ->
            :ok

          true ->
            {:error, "Furnish and satisfy the two Lanterning Bugs for this Wall election."}
        end

      _ ->
        :ok
    end
  end

  def qualify(_, _), do: :ok

  def qualify_surface(cards, proposal, holding) do
    [u, v] = proposal["address"]
    condition = if ClaspedPassage.active(cards)["purchaseTaken"], do: "purchase", else: "seated"

    with {:ok, elected, _, _} <-
           command(cards, "A", "theatre_elect", %{
             "holding" => holding,
             "u" => u,
             "v" => v,
             "index" => proposal["step"]
           }) do
      issued = put_in(elected, ["theatre_standing", "election", "surfacing"], proposal)

      command(issued, "A", "theatre_rule", %{
        "holding" => holding,
        "condition" => condition,
        "effect" => "return"
      })
    end
  end

  def bind_opening(cards, turn) do
    id = turn["aperture"]

    case read_rule(cards) do
      %{"ready" => true, "election" => %{"pocket" => ^id}} = rule ->
        Map.put(turn, "theatreElection", rule)

      _ ->
        turn
    end
  end
end
