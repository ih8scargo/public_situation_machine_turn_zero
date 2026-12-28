defmodule PublicSituationMachineTurnZero.Architecture.AtRestHalfPassageway do
  @moduledoc "Detached directed comparisons from a retained parent. No material receiver is assigned."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenteredPurchase,
    AtRestRoundaboutGallery,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ProjectioningManifold,
    SeatBackCap
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @source "twentieth-c-relationings.json#/seam/halfSections/0–1"
  @up [0, 1, 0]
  @epsilon 1.0e-9

  def read(touch, chart, params, choice \\ nil) do
    office = Map.get(params, "line_office", "up")

    case {params["operation"], params["passage"], params["passage_side"]} do
      {operation, true, side}
      when operation in ~w(read preview) and side in ~w(here across) and office in ~w(up under) ->
        {:ok, comparison(touch, chart, side, office, choice && choice.elevation)}

      {_, value, _} when value in [nil, false] ->
        {:ok, nil}

      _ ->
        {:error, "Choose a signed PRETEND passage and a prospective line office."}
    end
  end

  defp comparison(touch, chart, side, office, elevation) do
    [inherited, entering | _] = CardThreshold.source()["seam"]["halfSections"]
    first = inherited["path"]
    second = entering["path"]
    joint = hd(second)
    last = List.last(second)
    tangent = terminal_tangent(second)
    source_path = first ++ tl(second)
    original = hd(source_path)
    signed = &CardRelationings.point(&1, chart)
    seated_joint = get_in(touch, ["chaining", "A", Access.at(1)])
    native_stations = AtRestRoundaboutGallery.stations(chart)
    collar = AtRestRoundaboutGallery.collar(chart)
    planar = collar.comparison["finiteParallel"]

    %{
      source: @source,
      original: signed.(original),
      first_stock: origin_stock(first, chart),
      inherited: half(first, inherited["extent"], chart),
      entering: half(second, entering["extent"] - inherited["extent"], chart),
      shared: signed.(joint),
      source_joint_retained: List.last(first) == joint,
      seated_joint: seated_joint && signed.(seated_joint),
      joint_distance: seated_joint && norm(sub(joint, seated_joint)),
      prepared_developed: entering["extent"],
      chord: norm(sub(last, original)),
      terminal_tangent: ClaspedSections.vector(tangent, chart),
      return: Enum.map(Enum.reverse(source_path), signed),
      stations: Enum.filter(native_stations, &(&1.station in [27, 28])),
      parent_occurred_at: touch["occasion"],
      road_receipt: nil,
      supported_side: nil,
      actual_purchase: nil,
      first_missing:
        "The entering HALF needs a directed finite Road receipt, load support and the same owner’s ordered source occurrence.",
      cloth: %{
        bounds: collar.comparison["collarSection"],
        archived: collar.comparison["standing"],
        separation: collar.comparison["planeSeparation"],
        lateral: planar["signedLateralExcess"],
        vertical: planar["signedVerticalExcess"],
        fixed_shortfall: collar.length_shortfall - 1.0
      },
      succeeding: detached_control(original, last, tangent, chart, side),
      centered: AtRestCenteredPurchase.read(second, tangent, touch, chart, office, elevation)
    }
  end

  def centered_source do
    [_, entering | _] = CardThreshold.source()["seam"]["halfSections"]
    path = entering["path"]

    %{
      point: List.last(path),
      direction: terminal_tangent(path),
      terminal_chord: norm(sub(List.last(path), Enum.at(path, -2)))
    }
  end

  defp terminal_tangent(path), do: unit(sub(List.last(path), Enum.at(path, -2)))

  defp half(path, extent, chart) do
    %{
      path: Enum.map(path, &CardRelationings.point(&1, chart)),
      developed: extent,
      chord: norm(sub(List.last(path), hd(path)))
    }
  end

  defp origin_stock([from, toward | _], chart) do
    case SeatBackCap.read_stock(from, toward, "cb:monitor") do
      %{state: state, charts: charts} ->
        %{
          source: "source-world.json#/stock/cb:monitor",
          state: state,
          events: charts[chart].forward
        }

      nil ->
        nil
    end
  end

  defp detached_control(original, terminal, tangent, chart, side) do
    direction = if side == "across", do: tangent, else: scale(tangent, -1)
    u = unit(cross(@up, direction))
    v = cross(direction, u)
    basis = [u, v, direction]
    end_point = add(terminal, direction)

    boundary =
      Enum.map(
        [[-0.1, -0.1, 0], [0.1, -0.1, 0], [0.1, 0.1, 0], [-0.1, 0.1, 0]],
        &CardThreshold.resolve(&1, end_point, basis)
      )

    local_original = CardThreshold.chart(original, terminal, basis)
    local_end = CardThreshold.chart(end_point, terminal, basis)
    sign = &CardRelationings.point(&1, chart)

    %{
      origin: sign.(terminal),
      parent_in_new_frame: local_original,
      inverse_parent: sign.(CardThreshold.resolve(local_original, terminal, basis)),
      source_end_in_new_frame: local_end,
      returned_start: sign.(sub(end_point, direction)),
      direction: ClaspedSections.vector(direction, chart),
      side: side,
      extent: 1,
      boundary: Enum.map(boundary, sign),
      positive: finite(boundary, terminal, direction, sign),
      wrong_side: finite(Enum.reverse(boundary), terminal, direction, sign),
      fixed_origin: finite(boundary, original, direction, sign),
      receiver: nil
    }
  end

  defp finite(boundary, origin, direction, sign) do
    hit = ProjectioningManifold.finite_incidence(boundary, origin, direction)

    if hit do
      accepted =
        hit.inside and hit.signed > @epsilon and hit.parameter > @epsilon and
          hit.parameter <= 1 + @epsilon

      %{
        parameter: hit.parameter,
        signed: hit.signed,
        inside: hit.inside,
        point: sign.(hit.point),
        allowed: accepted
      }
    end
  end
end
