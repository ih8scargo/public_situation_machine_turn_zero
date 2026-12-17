defmodule PublicSituationMachineTurnZero.Architecture.FootingPassage do
  @moduledoc "Finite local passage checks at the elected Closure boundary."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def boundary(survey, fit, light) do
    [up | _] = fit.basis
    [lower, shared, upper] = fit.interfaces
    stock = Computatorium.native_world()["stock"]

    %{
      survey: %{
        threshold: survey["threshold"],
        face: survey["points"],
        inlet_rise: dot(sub(fit.a, survey["threshold"]), up),
        inlet_axis_incidence: ProjectioningManifold.incidence(survey["points"], fit.a, up)
      },
      support: %{
        collar_span: fit.contact_area,
        stock_candidates:
          Enum.map(stock, fn {id, %{"bounds" => bounds, "revision" => revision}} ->
            %{
              id: id,
              revision: revision,
              bound_separation: separation(lower.outside ++ upper.outside, bounds)
            }
          end)
          |> Enum.sort_by(&{&1.bound_separation, &1.id}),
        installed_face: nil
      },
      light: %{
        source: light.source,
        fixed: ordered_light(lower, upper, light.origin, light.direction),
        aimed: ordered_light(lower, upper, light.origin, unit(sub(fit.a, light.origin))),
        shared: ProjectioningManifold.incidence(shared.opening, light.origin, light.direction),
        installed_scan: nil
      }
    }
  end

  def neighbour(arrangement, standing, incoming, fit, travel, pocket, adjacent) do
    [up | _] = fit.basis
    offset = sub(pocket["center"], adjacent["center"])
    lateral = sub(offset, scale(up, dot(offset, up)))

    {offset, parent} =
      case arrangement do
        "alongside" -> {lateral, nil}
        "within" -> {[0, 0, 0], pocket["key"]}
      end

    retained = standing.section |> Enum.concat() |> Enum.map(&add(&1, offset))
    moving = Enum.concat(incoming.section)
    interval = contact_interval(moving, retained, up, travel)

    %{
      standing_pocket: pocket["key"],
      incoming_pocket: if(parent, do: nil, else: adjacent["key"]),
      parent: parent,
      offset: offset,
      poses: %{
        standing: pose(standing, offset, fit),
        incoming: pose(incoming, [0, 0, 0], fit)
      },
      contact_interval: interval,
      translation_clear: is_nil(interval),
      installed_clear: nil
    }
  end

  defp pose(carrier, offset, fit) do
    placed = Enum.map(carrier.section, fn face -> Enum.map(face, &add(&1, offset)) end)
    reciprocal = Enum.map(placed, fn face -> Enum.map(face, &CardRelationings.point(&1, "B")) end)

    inverse =
      Enum.zip_with(Enum.concat(placed), Enum.concat(reciprocal), fn a, b ->
        norm(sub(a, CardRelationings.native_point(b, "B")))
      end)
      |> Enum.max()

    %{
      address: carrier.address,
      source: carrier.source,
      interval: carrier.interval,
      closure: fit.a,
      a: placed,
      b: reciprocal,
      inverse_residual: inverse,
      centered_carrier_margins: carrier.margins
    }
  end

  # The hull of two finite end sections translates along a fixed axis. Every
  # separating-axis overlap contributes a closed interval of travel.
  def contact_interval(moving, retained, direction, [start, finish]) do
    moving_edges = edges(moving)
    retained_edges = edges(retained)
    edge_axes = for a <- moving_edges, b <- retained_edges, do: cross(a, b)

    (normals(moving) ++ normals(retained) ++ edge_axes)
    |> Enum.reduce_while([start, finish], fn axis, interval ->
      if norm(axis) < @epsilon do
        {:cont, interval}
      else
        case axis_interval(unit(axis), moving, retained, direction, interval) do
          nil -> {:halt, nil}
          next -> {:cont, next}
        end
      end
    end)
  end

  defp ordered_light(lower, upper, origin, direction) do
    from = ProjectioningManifold.incidence(lower.opening, origin, direction)
    toward = ProjectioningManifold.incidence(upper.opening, origin, direction)

    %{
      origin: origin,
      direction: direction,
      lower: from,
      upper: toward,
      forward_inside:
        match?(%{parameter: t, inside: true} when t > @epsilon, from) and
          match?(%{parameter: t, inside: true} when t > from.parameter, toward)
    }
  end

  defp separation(points, [low, high]) do
    axes = Enum.zip_with(points, &Enum.min_max/1)

    distances =
      Enum.zip_with([axes, low, high], fn [{a, b}, lo, hi] -> max(0, max(lo - b, a - hi)) end)

    norm(distances)
  end

  defp edges(points), do: for(a <- points, b <- points, a < b, do: sub(b, a))

  defp normals(points) do
    for a <- points, b <- points, c <- points, a < b and b < c, do: cross(sub(b, a), sub(c, a))
  end

  defp axis_interval(axis, moving, retained, direction, [first, last] = interval) do
    {lo, hi} = moving |> Enum.map(&dot(&1, axis)) |> Enum.min_max()
    {a, b} = retained |> Enum.map(&dot(&1, axis)) |> Enum.min_max()
    velocity = dot(direction, axis)

    if abs(velocity) < @epsilon do
      if hi + @epsilon >= a and b + @epsilon >= lo, do: interval
    else
      {enter, leave} =
        Enum.min_max([(a - hi - @epsilon) / velocity, (b - lo + @epsilon) / velocity])

      start = max(first, enter)
      finish = min(last, leave)
      if start <= finish, do: [start, finish]
    end
  end
end
