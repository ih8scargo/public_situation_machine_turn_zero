defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryNav do
  @moduledoc "Reversible ceiling-to-Floor and HALF comparisons in the current Gallery framing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilyReadiness,
    CardRelationings,
    ClaspedSections,
    FurnishingSurface,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, sub: 2]

  def read(cards, frame, file, mode, turn) do
    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    chart = frame.chart
    preceding = frame.closure.prospective
    [foot_origin] = reheight([frame.first.footprint.point], frame.closure.elevation, chart)
    at_ceiling = sub(preceding, foot_origin)

    retained =
      frame.first.footprint.corners
      |> reheight(frame.closure.elevation, chart)
      |> Enum.map(&add(&1, at_ceiling))

    [next | _] = frame.opening.next_centers
    [floor] = reheight([next], frame.opening.elevation, chart)
    offset = sub(floor, preceding)
    inverse = sub(preceding, floor)
    successive = Enum.map(retained, &add(&1, offset))
    halves = prepared_purchase(touch, chart)
    mode = if(mode in ~w(within along), do: mode, else: "zero")
    {:ok, readiness} = AtRestBodilyReadiness.read(touch, chart, nil, mode)

    %{
      mode: mode,
      preceding: %{origin: preceding, normal: vertical(-1, chart), surface: retained},
      floor: %{origin: floor, normal: vertical(1, chart), surface: successive},
      offset: offset,
      vertical_offset: frame.opening.gap,
      inverse: inverse,
      inverse_residual:
        Enum.zip_with(successive, retained, fn moved, old ->
          norm(sub(add(moved, inverse), old))
        end)
        |> Enum.max(),
      pointing: frame.mark,
      purchase: halves,
      readiness: readiness.ready,
      landings: directed_landings(chart),
      first_refusal: refusal(file),
      receiving_support: nil,
      carried_loop: nil,
      actual_debit: nil,
      material_turn: turn
    }
  end

  # A pose-only update can advance the UI generation. Compare consecutive
  # observations, so a clear followed by an identical reopen still breaks custody.
  def observe(epoch, previous, current, old_cards, cards) do
    view = [:frame, :geometry_revision, :generation]

    cond do
      is_nil(previous) ->
        0

      old_cards !== cards ->
        epoch + 1

      previous === current ->
        epoch

      current.generation == previous.generation + 1 and
        Map.drop(previous, view) === Map.drop(current, view) and
          Map.take(previous, [:frame, :geometry_revision]) !==
            Map.take(current, [:frame, :geometry_revision]) ->
        epoch

      true ->
        epoch + 1
    end
  end

  def mark_binding(cards, source, holding, frame, placement, context) do
    {binding, _} = inspect_marks(cards, source, holding, frame, placement, context)
    binding
  end

  def inspect_marks(cards, source, holding, frame, placement, context) do
    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    turn = get_in(TheatreStanding.current_turn(cards), ["index"]) || 0
    parent = get_in(cards, ~w(piece id))

    region = %{
      "holding" => holding,
      "pocket" => frame.first.source,
      "predecessor" => parent,
      "turn" => turn
    }

    draft = FurnishingSurface.read(cards)

    with %{generation: generation, scope: scope, receiver_revision: [_, _, sequence, _]}
         when is_integer(generation) and not is_nil(scope) <- context,
         true <- sequence == cards["sequence"],
         %{"descriptor" => %{"revision" => revision}, "path" => path}
         when not is_nil(revision) and is_list(path) <- source,
         %{status: "registered", revision: ^revision} <- placement.source,
         %{"holding" => ^holding, "occasion" => occasion} when not is_nil(occasion) <- touch,
         true <- occasion == frame.occasion and context.standing.turn == turn,
         nil <- get_in(cards, ~w(inaugural_coming_aboard firstTouchRelease)),
         true <- placement.original_point == frame.first.center,
         true <- placement.original_chart == frame.chart,
         :ok <- draft_check(draft, source, region),
         %{} = record <- ordered_marks(cards, source, region) do
      {%{
         record: record,
         road: proposed_road(cards, holding, region, record.term, frame.chart),
         first: touch,
         door: frame.door,
         source: source,
         placement:
           Map.take(placement, [:source, :original_chart, :original_point, :original_outline]),
         region: region,
         sequence: cards["sequence"],
         session: %{
           scope: scope,
           receiver_revision: context.receiver_revision,
           generation: Map.get(context, :gallery_epoch, generation)
         }
       }, nil}
    else
      {:held, reason} ->
        {nil, reason}

      _ ->
        {nil, "Current FIRST, receiver, TURN, signed placement or ordered ledger is unverified."}
    end
  end

  defp draft_check(draft, source, region) do
    actual = draft["draftRegion"]

    cond do
      draft["text"] in ["", nil] ->
        {:held, "Empty draft. Prepare the authorized File before binding ONE."}

      draft["draftSource"] != source ->
        {:held, "Draft File, revision or authorized path differs."}

      !is_map(actual) ->
        {:held, "Missing draft region."}

      actual["holding"] != region["holding"] ->
        {:held, "Draft Holding differs."}

      actual["turn"] != region["turn"] ->
        {:held, "Draft TURN differs."}

      actual["predecessor"] != region["predecessor"] ->
        {:held, "Draft predecessor differs."}

      actual["pocket"] != region["pocket"] ->
        {:held, "Draft Pocketing differs."}

      get_in(draft, ~w(authoredMarks region turn)) != region["turn"] ->
        {:held, "Authored TURN is absent or stale."}

      true ->
        :ok
    end
  end

  def divergence(nil, _, reason), do: reason

  def divergence(_, nil, _),
    do: "No authored occurrence at original binding. Clear and bind explicitly."

  def divergence(current, retained, _) do
    cond do
      current.first !== retained.first ->
        "Original FIRST changed."

      current.region !== retained.region ->
        "Holding, predecessor, Pocketing or TURN changed."

      current.placement !== retained.placement ->
        "Signed ONE placement or chart changed."

      current.record.term !== retained.record.term ->
        "TERM changed."

      current.record.forward !== retained.record.forward ->
        "Ordered occurrence identities or addresses changed."

      current.record.order !== retained.record.order ->
        "Draft order digest changed."

      current.session !== retained.session ->
        "Observed continuity lost. Source, receiver or generation changed."

      current.road !== retained.road ->
        "Proposed Road registration changed."

      current !== retained ->
        "Original occurrence no longer matches."

      true ->
        nil
    end
  end

  def recover_marks(%{record: record} = current, retained) when current === retained do
    Map.merge(record, %{
      wrist: %{
        holding: current.region["holding"],
        pocket: current.region["pocket"],
        predecessor: current.region["predecessor"],
        revision: current.source["descriptor"]["revision"],
        ancestry: FurnishingSurface.digest(:erlang.term_to_binary(current.source["path"], [:deterministic]))
      },
      back: Enum.reverse(record.forward),
      positions: nil,
      road: current.road,
      binding: FurnishingSurface.digest(:erlang.term_to_binary(current, [:deterministic]))
    })
  end

  def recover_marks(_, _), do: nil

  defp proposed_road(cards, holding, region, term, chart) do
    with true <-
           PublicSituationMachineTurnZero.Architecture.AtRestStringing.authorized?(cards, holding),
         %{"draftDigest" => ^term, "from" => turn, "pocket" => pocket} = proposal <-
           FurnishingSurface.ordinary_proposal(cards),
         true <- turn == region["turn"] and pocket == region["pocket"],
         %{"registration" => id, "path" => path} <- FurnishingSurface.road_registration(proposal) do
      road_visits(path, chart, id)
    else
      _ -> nil
    end
  end

  def road_visits([_, _ | _] = path, chart, id) when is_binary(id) and chart in ~w(A B) do
    visits =
      Enum.with_index(path, 1)
      |> Enum.map(fn {p, index} ->
        signed = CardRelationings.point(p, chart)

        %{
          visit: index,
          point: signed,
          inverse_error: norm(sub(CardRelationings.native_point(signed, chart), p))
        }
      end)

    %{registration: id, visits: visits, positions: nil}
  end

  defp ordered_marks(cards, exact, region) do
    draft = FurnishingSurface.read(cards)

    with %{
           "source" => ^exact,
           "region" => ^region,
           "termOrder" => %{"count" => serial, "digest" => digest} = order,
           "marks" => marks,
           "revision" => term,
           "count" => count
         } <- draft["authoredMarks"],
         true <- draft["draftRegion"] == region and draft["draftSource"] == exact,
         true <- is_integer(serial) and serial > 0 and is_binary(digest) and digest != "",
         true <- is_list(marks) and is_integer(count) and count > 0 and count == length(marks),
         true <-
           Enum.with_index(marks, 1)
           |> Enum.all?(fn
             {%{"address" => index, "cumulativeCount" => index, "identity" => id, "mark" => ch},
              index}
             when is_binary(id) and is_binary(ch) ->
               id != "" and String.length(ch) == 1

             _ ->
               false
           end),
         true <- length(Enum.uniq_by(marks, & &1["identity"])) == count,
         true <-
           is_binary(draft["text"]) and
             Enum.map(marks, & &1["mark"]) == String.graphemes(draft["text"]),
         ^term <- FurnishingSurface.digest(draft["text"]) do
      %{
        count: count,
        term: term,
        order: order,
        forward: Enum.map(marks, &Map.take(&1, ~w(identity address cumulativeCount mark))),
        ordered_addresses: Enum.map(marks, & &1["address"])
      }
    else
      _ -> nil
    end
  end

  defp reheight(points, y, chart) do
    Enum.map(points, fn point ->
      [x, _, z] = CardRelationings.native_point(point, chart)
      CardRelationings.point([x, y, z], chart)
    end)
  end

  defp vertical(sense, chart), do: ClaspedSections.vector([0, sense, 0], chart)

  defp prepared_purchase(touch, chart) do
    chain = get_in(touch, ["chaining", chart])

    halves =
      Enum.map(touch["halves"] || [], fn row ->
        %{
          office: row["id"],
          extent: row["extent"],
          endpoints: row["preparedReference"][chart],
          source: row["preparedReference"]["source"],
          actual: row["actualEndpoint"]
        }
      end)

    %{
      halves: halves,
      forward: chain,
      available: if(chain, do: Enum.sum(Enum.map(halves, & &1.extent))),
      bend: bend(chain),
      chord: if(chain, do: norm(sub(List.last(chain), hd(chain)))),
      inverse: if(chain, do: Enum.reverse(chain)),
      reservation_per_new_pocketing: 1.5,
      loaded: nil
    }
  end

  defp bend([first, joint, last]) do
    here = sub(joint, first)
    across = sub(last, joint)
    :math.acos(dot(here, across) / (norm(here) * norm(across))) * 180 / :math.pi()
  end

  defp bend(_), do: nil

  defp directed_landings(chart) do
    filed = TheatreStanding.underside_lines()
    sign = &CardRelationings.point(&1, chart)

    for landing <- ~w(here-approaching next-approaching) do
      datum = filed[landing]
      %{name: datum["name"], outline: Enum.map(hd(datum["paths"]), sign)}
    end
  end

  defp refusal(%{refusal: text}), do: text

  defp refusal(%{placement: %{outline_incidence: %{segment_receives: false}}, marks: nil}),
    do:
      "Ordered authored Ribbon marks are missing for this exact File and ONE. The finite outline also misses."

  defp refusal(%{marks: nil}),
    do: "Ordered authored Ribbon marks are missing for this exact File and ONE."

  defp refusal(_),
    do:
      "The ordered marks still require a fitted receiving face and a supported preceding Loop for ONWARD."
end
