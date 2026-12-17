defmodule PublicSituationMachineTurnZero.Architecture.AtRestApertureFacing do
  @moduledoc "Prepared reciprocal Facing on the existing FOUR squares and the local saved TWO."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @composition "../../../docs/architecture/inspectioning/one-working-machine/composition.json"
  @composition_file Path.expand(@composition, __DIR__)
  @external_resource @composition_file
  @things @composition_file |> File.read!() |> Jason.decode!() |> Map.fetch!("things")
  @table Enum.find(@things, &(&1["id"] == "table"))
  @pillars Enum.find(@things, &(&1["id"] == "table-supports"))
  @stock_source "composition.json#/things/table"
  @support_source "composition.json#/things/table-supports"

  def read(cards, receiver, road, table, chart) do
    pose = FurnishingSurface.geometry(FurnishingSurface.read(cards)["pivot"])
    medium = TraversalingPurchase.medium()
    standing = face(pose.pivot_upper, chart)
    wall = face(pose.pivot_lower, chart)
    receiving = face(receiver.plane["corners"], chart)

    width_preserved =
      same_extent?(standing.width, wall.width) and same_extent?(wall.width, receiving.width)

    path = road["path"]
    from = receiver.here
    toward = receiver.plane["center"]
    project = &CardRelationings.point(&1, chart)

    aperture =
      aperture_path(
        [from, toward],
        pose.pivot_lower,
        receiver.plane["corners"],
        chart,
        width_preserved
      )

    authored_aperture =
      aperture_path(path, pose.pivot_lower, receiver.plane["corners"], chart, width_preserved)

    %{
      source: "FurnishingSurface.geometry/1 · saved TWO · FurnishingSurface.road_registration/1",
      width: wall.width,
      width_preserved: width_preserved,
      phase: receiver.phase,
      road: road["registration"],
      facing: %{
        seam: Enum.map(pose.seam, project),
        pivot: project.(pose.seam_center),
        axis: vector(pose.axis, chart),
        degrees: pose.pivot,
        road_bearing: road["bearing"]
      },
      order: %{furnishing: ~w(THREE FOUR), receiving: ~w(ONE TWO), office: "THROUGH ALONG"},
      seat: project.(medium["seat"]),
      body: Enum.map(pose.body, project),
      sacral: project.(medium["sacral"]),
      groundward: project.(medium["groundward"]),
      squares: %{standing: standing, wall: wall},
      receiving: receiving,
      horizontal_height_domain: horizontal_height_domain(wall.native, receiving.native),
      stock: stock(cards, table, chart),
      approach: %{
        from: project.(from),
        toward: project.(toward),
        path: Enum.map([from, toward], project),
        extent: norm(sub(toward, from)),
        aperture: aperture,
        upper_monitor: monitor_path([from, toward], standing.native, aperture.two, chart),
        stock: table_path([from, toward], table, chart)
      },
      authored: %{
        path: Enum.map(path, project),
        aperture: authored_aperture,
        upper_monitor: monitor_path(path, standing.native, authored_aperture.two, chart),
        stock: table_path(path, table, chart)
      },
      inter_ship_passage: nil
    }
  end

  defp monitor_path(path, face, receiver_hits, chart) do
    intersections = Enum.map(rectangular_hits(path, face, chart), &monitor_disposition/1)
    entry = Enum.find(intersections, &forward?/1)

    delta =
      if entry do
        Enum.find_value(receiver_hits, fn exit ->
          if forward?(exit) and exit.address > entry.address + @epsilon do
            signed_level(exit.point, chart) - signed_level(entry.point, chart)
          end
        end)
      end

    %{intersections: intersections, entry: entry, seated_up_to_two: delta}
  end

  defp monitor_disposition(%{status: :outside_face, uv: uv} = hit) do
    if Enum.all?(uv, &inside_parameter?/1), do: %{hit | status: :edge}, else: hit
  end

  defp monitor_disposition(%{status: :inside, parameter: t} = hit) when t <= @epsilon,
    do: %{hit | status: :departure}

  defp monitor_disposition(%{status: :inside, signed: signed} = hit) when signed < 0,
    do: %{hit | status: :wrong_direction}

  defp monitor_disposition(hit), do: hit

  defp face([a, b, c, d] = corners, chart) do
    u = unit(sub(b, a))
    v = unit(sub(d, a))
    n = cross(u, v)
    origin = scale(add(a, c), 0.5)
    signed = Enum.map(corners, &CardRelationings.point(&1, chart))

    %{
      origin: CardRelationings.point(origin, chart),
      basis: Enum.map([u, v, n], &vector(&1, chart)),
      corners: signed,
      native: corners,
      width: norm(sub(b, a)),
      height: norm(sub(d, a)),
      inverse_residual:
        Enum.zip_with(signed, corners, fn point, native ->
          norm(sub(CardRelationings.native_point(point, chart), native))
        end)
        |> Enum.max()
    }
  end

  defp stock(cards, table, chart) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    [upper, _, lower, _] = @table["paths"]
    radius = norm(sub(hd(upper), @table["anchor"]))

    placed_anchor = if(table, do: Map.get(table, :placed_anchor))

    supports =
      Enum.map(@pillars["paths"], fn [point] ->
        index = Enum.find_index(lower, &(norm(sub(&1, point)) < @epsilon))

        %{
          rim_vertex: index,
          original: CardRelationings.point(point, chart),
          placed_reference: if(table && index, do: Enum.at(table.exit.outer, index))
        }
      end)

    %{
      source: @stock_source,
      placement_degrees: pose.table_tilt,
      width: 2 * radius,
      diagonal_excess: radius * (:math.sqrt(2) - 1),
      upper_from_seat:
        if(placed_anchor,
          do:
            signed_level(placed_anchor, chart) - Enum.at(TraversalingPurchase.medium()["seat"], 1)
        ),
      upper_anchor: CardRelationings.point(@table["anchor"], chart),
      placed_anchor: placed_anchor,
      supports: %{
        source: @support_source,
        references: supports,
        installed: nil
      }
    }
  end

  defp aperture_path(path, wall, receiver, chart, width_preserved) do
    wall_hits = rectangular_hits(path, wall, chart)
    receiver_hits = rectangular_hits(path, receiver, chart)
    seated_up = vector([0, 1, 0], chart)

    pair =
      if width_preserved do
        Enum.find_value(wall_hits, fn entry ->
          if forward?(entry) do
            Enum.find_value(receiver_hits, fn exit ->
              if forward?(exit) and exit.address > entry.address + @epsilon and
                   horizontal_between?(path, entry, exit, chart) do
                up = dot(sub(exit.point, entry.point), seated_up)

                %{
                  entry: entry,
                  exit: exit,
                  up: up,
                  inverse: %{
                    from: CardRelationings.native_point(exit.point, chart),
                    toward: CardRelationings.native_point(entry.point, chart)
                  }
                }
              end
            end)
          end
        end)
      end

    path_floor = path |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
    wall_top = wall |> Enum.map(&Enum.at(&1, 1)) |> Enum.max()

    %{wall: wall_hits, two: receiver_hits, through_along: pair, above_wall: path_floor - wall_top}
  end

  defp horizontal_between?(path, entry, exit, chart) when exit.segment >= entry.segment do
    height = signed_level(entry.point, chart)
    vertices = Enum.slice(path, entry.segment + 1, exit.segment - entry.segment)

    abs(signed_level(exit.point, chart) - height) < @epsilon and
      Enum.all?(vertices, &(abs(Enum.at(&1, 1) - height) < @epsilon))
  end

  defp horizontal_between?(_, _, _, _), do: false

  defp horizontal_height_domain(wall, [[_, bottom, _], [_, across, _], _, [_, top, _]])
       when abs(across - bottom) < @epsilon and top - bottom > @epsilon do
    {wall_bottom, wall_top} = wall |> Enum.map(&Enum.at(&1, 1)) |> Enum.min_max()
    low = max(0, (wall_bottom - bottom) / (top - bottom))
    high = min(1, (wall_top - bottom) / (top - bottom))

    if high > low do
      %{
        seated_up_u: [max(bottom, wall_bottom), min(top, wall_top)],
        two_normalized_v: [low, high]
      }
    end
  end

  defp horizontal_height_domain(_, _), do: nil

  defp forward?(%{status: :inside, signed: signed, parameter: parameter}),
    do: signed > @epsilon and parameter > @epsilon

  defp forward?(_), do: false

  defp rectangular_hits(path, corners, chart) do
    path
    |> segments()
    |> Enum.map(fn {from, toward, address, index} ->
      case ProjectioningManifold.incidence(corners, from, sub(toward, from)) do
        nil ->
          %{segment: index, status: :parallel}

        hit ->
          status =
            cond do
              not inside_parameter?(hit.parameter) -> :outside_interval
              not hit.inside -> :outside_face
              true -> :inside
            end

          Map.merge(hit, %{
            segment: index,
            status: status,
            point: CardRelationings.point(hit.point, chart),
            address: address + norm(sub(toward, from)) * hit.parameter
          })
      end
    end)
  end

  defp table_path(_path, nil, _chart), do: nil

  defp table_path(path, table, chart) do
    signed = Enum.map(path, &CardRelationings.point(&1, chart))

    entry = annular_hits(signed, table.entry, -1)
    exit = annular_hits(signed, table.exit, 1)

    pair =
      Enum.find_value(entry, fn hit ->
        if hit.status == :inside do
          Enum.find_value(exit, fn departure ->
            if departure.status == :inside and departure.address > hit.address + @epsilon,
              do: %{entry: hit, exit: departure}
          end)
        end
      end)

    %{entry: entry, exit: exit, pair: pair}
  end

  defp annular_hits(path, boundary, sense) do
    [on | _] = boundary.outer

    path
    |> segments()
    |> Enum.map(fn {from, toward, address, index} ->
      ray = sub(toward, from)
      signed = dot(boundary.outward, ray)

      if abs(signed) <= @epsilon do
        %{segment: index, status: :parallel, offset: dot(sub(from, on), boundary.outward)}
      else
        parameter = dot(sub(on, from), boundary.outward) / signed
        point = add(from, scale(ray, parameter))

        status =
          cond do
            not inside_parameter?(parameter) ->
              :outside_interval

            signed * sense <= 0 ->
              :wrong_direction

            not polygon_contains?(boundary.outer, boundary.outward, point, @epsilon) ->
              :outside_face

            polygon_contains?(boundary.inner, boundary.outward, point, -@epsilon) ->
              :bore

            true ->
              :inside
          end

        %{
          segment: index,
          status: status,
          parameter: parameter,
          point: point,
          address: address + norm(ray) * parameter
        }
      end
    end)
  end

  defp polygon_contains?([origin | _] = rim, normal, point, tolerance) do
    edges = segments(rim)

    winding =
      edges
      |> Enum.sum_by(fn {a, b, _, _} -> dot(normal, cross(sub(a, origin), sub(b, origin))) end)
      |> then(&if(&1 >= 0, do: 1, else: -1))

    edges
    |> Enum.reject(fn {a, b, _, _} -> norm(sub(b, a)) <= @epsilon end)
    |> Enum.all?(fn {a, b, _, _} ->
      winding * dot(normal, cross(unit(sub(b, a)), sub(point, a))) > tolerance
    end)
  end

  defp signed_level(point, chart), do: Enum.at(CardRelationings.native_point(point, chart), 1)

  defp vector(direction, chart) do
    sub(CardRelationings.point(direction, chart), CardRelationings.point([0, 0, 0], chart))
  end

  defp segments(path) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.with_index()
    |> Enum.map_reduce(0.0, fn {[from, toward], index}, address ->
      {{from, toward, address, index}, address + norm(sub(toward, from))}
    end)
    |> elem(0)
  end

  defp inside_parameter?(t), do: t >= -@epsilon and t <= 1 + @epsilon
  defp same_extent?(a, b), do: abs(a - b) < @epsilon
end
