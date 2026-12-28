defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryNav do
  @moduledoc "Reversible ceiling-to-Floor and HALF comparisons in the current Gallery framing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilyReadiness,
    CardRelationings,
    ClaspedSections,
    FurnishingSurface
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, sub: 2]

  def read(cards, frame, file, mode, turn) do
    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    chart = frame.chart
    preceding = frame.closure.prospective
    retained = reheight(frame.first.footprint.corners, frame.closure.elevation, chart)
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
      first_refusal: refusal(file),
      receiving_support: nil,
      carried_loop: nil,
      actual_debit: nil,
      material_turn: turn
    }
  end

  def ordered_marks(cards, exact, holding, pocket) do
    draft = FurnishingSurface.read(cards)

    with %{
           "source" => ^exact,
           "region" => %{"holding" => ^holding, "pocket" => ^pocket},
           "marks" => marks,
           "revision" => term,
           "count" => count
         } <- draft["authoredMarks"],
         true <- is_list(marks) and is_integer(count) and count > 0 and count == length(marks),
         true <-
           Enum.with_index(marks, 1)
           |> Enum.all?(fn
             {%{"address" => index, "cumulativeCount" => index, "identity" => id, "mark" => ch},
              index}
             when is_binary(id) and is_binary(ch) ->
               String.length(ch) == 1

             _ ->
               false
           end),
         true <- length(Enum.uniq_by(marks, & &1["identity"])) == count,
         ^term <- FurnishingSurface.digest(Enum.map_join(marks, & &1["mark"])) do
      %{count: count, term: term, ordered_addresses: Enum.map(marks, & &1["address"])}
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
      available: if(length(halves) == 2, do: Enum.sum(Enum.map(halves, & &1.extent))),
      chord: if(chain, do: norm(sub(List.last(chain), hd(chain)))),
      inverse: if(chain, do: Enum.reverse(chain)),
      reservation_per_new_pocketing: 1.5,
      loaded: nil
    }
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
