defmodule PublicSituationMachineTurnZero.Architecture.AtRestBendingableOne do
  @moduledoc "Source-bound CR-286 fold of the filed constitutional FOUR about Diagonal B."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CivicInstrument,
    CollarRegistration,
    Computatorium,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @composition Path.expand(
                 "../../../docs/architecture/inspectioning/one-working-machine/composition.json",
                 __DIR__
               )
  @external_resource @composition
  @computers File.read!(@composition)
             |> Jason.decode!()
             |> Map.fetch!("things")
             |> Enum.filter(&(&1["id"] in ["rp-computer", "pp-computer", "table-supports"]))
             |> Map.new(&{&1["id"], &1})
  @source "priv/grounding/twentieth/lawful-relationings.json#/squares/constitutional:HERE"
  @epsilon 1.0e-9
  @stations for(row <- 0..4, column <- 0..4, do: {column, row})
  @outer [{0, 0}, {4, 0}, {4, 4}, {0, 4}]
  @crease for(column <- 0..4, do: {column, 4 - column})

  def fold(chart, degrees)
      when chart in ~w(A B) and is_number(degrees) and degrees >= -90 and degrees <= 90 do
    source = filed_square("constitutional:HERE")
    [left, right, _, upper_left, _] = source["boundary"]
    basis = [source["u"], source["v"], source["normal"]]
    axis = unit([1, -1, 0])
    pivot = [0, 4, 0]
    radians = degrees * :math.pi() / 180
    resolve = &CardThreshold.resolve(&1, left, basis)
    signed = &CardRelationings.point(resolve.(&1), chart)
    original_four = Enum.take(source["boundary"], 4)

    vertices =
      Map.new(@stations, fn {column, row} = address ->
        prior = [column, row, 0]
        moving = column + row > 4
        bent = if moving, do: rotate(prior, pivot, axis, radians), else: prior
        point = signed.(bent)
        back = CardThreshold.chart(CardRelationings.native_point(point, chart), left, basis)
        inverse = if moving, do: rotate(back, pivot, axis, -radians), else: back

        {address,
         %{
           id: vertex_id(address),
           station: [column, row],
           side:
             cond do
               moving -> :moving
               column + row == 4 -> :crease
               true -> :fixed
             end,
           local: prior,
           folded_local: bent,
           before: signed.(prior),
           point: point,
           exact_return: signed.(prior),
           inverse_residual: norm(sub(inverse, prior))
         }}
      end)

    edges = unit_edges(vertices)
    cells = for row <- 0..3, column <- 0..3, do: cell(vertices, signed, column, row)
    before = Enum.map(original_four, &CardRelationings.point(&1, chart))
    folded = Enum.map(@outer, &vertices[&1].point)
    [ll, lr, ur, ul] = folded
    seam_cell = Enum.find(cells, &(&1.side == :split))
    normal = signed_vector(source["normal"], chart)
    seam_probe = cut(seam_cell, add(seam_cell.center, normal), sub(seam_cell.center, normal))
    corner = vertices[{4, 4}]
    {four_error, orthogonality} = source_check(source, basis, left, right, upper_left)

    %{
      source: @source,
      frame: source["id"],
      chart: chart,
      angle: degrees,
      bounds: [-90, 90],
      phase: if(degrees == 0, do: :rigid_regard, else: :bendingable_pretend),
      origin: hd(before),
      basis: Enum.map(basis, &signed_vector(&1, chart)),
      received_frame_residual: four_error,
      basis_residual: orthogonality,
      before: before,
      after: folded,
      exact_return: before,
      vertices: Enum.map(@stations, &vertices[&1]),
      edges: edges,
      cells: cells,
      numbered_wall: numbered_wall(cells, edges, vertices),
      diagonals: %{
        a: %{
          office: "XT TOWARD YT · BENDINGABLE",
          legs: [[ll, vertices[{2, 2}].point], [vertices[{2, 2}].point, ur]]
        },
        b: %{
          office: "reliable S-E-A-M",
          directed: [ul, lr],
          vertices: Enum.map(@crease, &vertex_id/1),
          axis: unit(sub(lr, ul)),
          hit: :one_shared_crease_no_unique_face_normal,
          control: seam_probe
        }
      },
      upper_right: %{
        local: corner.folded_local,
        signed: ur,
        departure: sub(ur, sub(add(lr, ul), ll)),
        local_departure: sub(corner.folded_local, [4, 4, 0])
      },
      inverse_residual: Enum.max(Enum.map(Map.values(vertices), & &1.inverse_residual)),
      unit_edge_error: Enum.max(Enum.map(edges, &abs(&1.length - 1))),
      material_effect: :none,
      mounted_hinge: nil,
      acquired_face: nil
    }
  end

  def fold(_, _), do: nil

  def filed_square(id), do: Enum.find(CardRelationings.source()["squares"], &(&1["id"] == id))

  @doc "Read the actual finite sides of one prepared cell. A crease hit has no elected normal."
  def cut(%{faces: faces, shared_crease: crease}, [x, y, z] = from, [a, b, c] = toward)
      when is_number(x) and is_number(y) and is_number(z) and
             is_number(a) and is_number(b) and is_number(c) do
    direction = sub(toward, from)
    hits = faces |> Enum.map(&intersect(&1, from, direction)) |> Enum.reject(&is_nil/1)

    case Enum.min_by(hits, & &1.parameter, fn -> nil end) do
      %{point: point} = hit ->
        if on_crease?(crease, point) do
          %{
            standing: :shared_crease,
            point: point,
            parameter: hit.parameter,
            normal: nil,
            effect: :none
          }
        else
          Map.merge(hit, %{standing: :finite_face, effect: :none})
        end

      nil ->
        %{standing: :finite_miss, point: nil, effect: :none}
    end
  end

  def cut(_, _, _), do: %{standing: :unavailable, point: nil, effect: :none}

  defp intersect(%{points: [first | rest] = points, normal: normal, side: side}, from, direction) do
    incidence = dot(normal, direction)

    if abs(incidence) > @epsilon do
      t = dot(normal, sub(first, from)) / incidence
      point = add(from, scale(direction, t))
      edges = Enum.zip(points, rest ++ [first])

      margins =
        Enum.map(edges, fn {a, b} -> dot(cross(unit(sub(b, a)), sub(point, a)), normal) end)

      if t > @epsilon and t < 1 - @epsilon and Enum.all?(margins, &(&1 >= -@epsilon)) do
        %{
          side: side,
          point: point,
          parameter: t,
          normal: normal,
          signed_incidence: incidence,
          margins: margins
        }
      end
    end
  end

  defp on_crease?(%{points: [from, toward]}, point) do
    axis = sub(toward, from)
    from_joint = sub(point, from)
    t = dot(from_joint, axis) / dot(axis, axis)
    t >= -@epsilon and t <= 1 + @epsilon and norm(sub(from_joint, scale(axis, t))) < @epsilon
  end

  defp on_crease?(_, _), do: false

  @doc "Compare the filed sections without assigning a shared mount or measured pressure."
  def references(chart) when chart in ~w(A B) do
    sign = &CardRelationings.point(&1, chart)
    stock = Computatorium.native_world()["stock"]
    [[x0, y0, face], [x1, y1, far]] = stock["cb:monitor"]["bounds"]
    [x, y, _] = scale(add([x0, y0, face], [x1, y1, far]), 0.5)
    middle = (face + far) / 2
    face_section = Enum.map(0..4, &sign.([x, y, face + &1 * 0.01]))
    centered_section = Enum.map(0..4, &sign.([x, y, middle - 0.02 + &1 * 0.01]))
    tip = AtRestCenterThrough.fifth_endpoint_comparison(chart)
    [_, _, table_min] = hd(stock["cb:table"]["bounds"])
    [_, _, table_max] = List.last(stock["cb:table"]["bounds"])
    table = @computers["table-supports"]
    radius = (table_max - table_min) / 2
    support_markers = Enum.map(table["paths"], &hd/1)
    [_, table_level, _] = table["anchor"]
    [[_, _, glass_from], [_, _, glass_toward]] = stock["cb:glass"]["bounds"]
    offsets = fn vector -> signed_vector(vector, chart) end

    %{
      chart: chart,
      sections: %{
        monitor: %{
          scope: :opaque_stock,
          source: "source-world.json#/stock/cb:monitor",
          extent: far - face
        },
        glass: %{
          scope: :transparent_stock,
          source: "source-world.json#/stock/cb:glass",
          extent: glass_toward - glass_from
        },
        pretend: %{
          before: centered_section,
          after: face_section,
          joint: Enum.at(face_section, 2),
          offset: offsets.([0, 0, face - (middle - 0.02)]),
          exact_return: centered_section,
          mounted_joint: nil,
          xt: [:actual_elevation_reference, :reliable_joint, :re_referenced_actual_elevation],
          yt: [:toward_actual_elevation, :bendingable_joint, :pretending_elevation]
        },
        optical: optical(chart, [x, y, middle]),
        tip: %{
          first: tip,
          second: %{
            extent: 0.02,
            delta: scale(tip.delta, 2),
            reciprocal: scale(tip.reciprocal, 2),
            magnitude: tip.magnitude * 2
          },
          groundward_remainder: dot(scale(tip.delta, 2), offsets.([0, 1, 0])),
          mounted: nil
        }
      },
      groundward: groundward(support_markers, table["anchor"], radius, sign),
      hips: hips(chart),
      table: %{
        source: "source-world.json#/stock/cb:table",
        comparison: [[1, 2, 0.02], [radius, 3, 0.03], [2, 4, 0.04]],
        structural_level: table_level,
        finished: sign.(Computatorium.registration().optics.finished_table),
        axial_quanta: [3, 2, 3],
        windbag: Map.take(Computatorium.windbag(), ~w(id source anchor)),
        pressure: nil
      },
      valve_order: valve_order(chart)
    }
  end

  defp optical(chart, target) do
    civic = CivicInstrument.source()["registration"]
    medium = TraversalingPurchase.medium()
    eye = civic["eye"]
    light = medium["projectioning"]

    case {eye, light} do
      {[_, _, _], [_, _, _]} ->
        compare =
          ProjectioningManifold.aperture_widths(
            %{
              source: "civic-registration.json#/registration/eye",
              origin: eye,
              direction: sub(target, eye)
            },
            %{
              source: "TraversalingPurchase.medium/0 · registered Projectioning",
              origin: light,
              direction: sub(target, light)
            },
            chart
          )

        readings =
          for name <- [:eye, :light], into: %{} do
            ray = compare.rays[name]

            points =
              Enum.map(compare.faces, fn {face, geometry} ->
                {face,
                 ProjectioningManifold.finite_incidence(
                   geometry.corners,
                   ray.origin,
                   ray.direction
                 )}
              end)

            forward =
              points
              |> Enum.filter(fn {_, cut} ->
                match?(%{inside: true, parameter: t} when t > 0, cut)
              end)
              |> Enum.sort_by(fn {_, cut} -> cut.parameter end)

            {accepted, held} =
              Enum.split_while(forward, fn {face, _} -> face != :monitor_near end)

            {name,
             %{
               source: ray.source,
               hits: Enum.map(accepted, fn {face, cut} -> %{face: face, cut: cut} end),
               opaque_stop: if(held == [], do: nil, else: :monitor_near),
               deferred: Enum.map(Enum.drop(held, 1), &elem(&1, 0)),
               refused_or_missed: for({face, cut} <- points, {face, cut} not in forward, do: face)
             }}
          end

        %{
          mode: :source_aimed_comparison,
          target: CardRelationings.point(target, chart),
          readings: readings,
          installed_bend: nil
        }

      _ ->
        %{mode: :source_held, first_missing: "Filed Eye and Light ray origins."}
    end
  end

  defp groundward(markers, table, radius, sign) do
    ground = Enum.take(filed_square("grounded-HERE")["boundary"], 4)
    hosts = Enum.map(["rp-computer", "pp-computer"], fn id -> lower_perimeter(@computers[id]) end)
    cloth = CollarRegistration.sail_cloth("A")

    Enum.map(ground, fn [x, y, z] = point ->
      [cx, _, cz] = filed_square("grounded-HERE")["center"]
      direction = unit([x - cx, y, z - cz])
      comparison = add(table, scale(direction, radius))

      {marker, index} =
        Enum.with_index(markers, 1) |> Enum.min_by(fn {m, _} -> norm(sub(m, comparison)) end)

      [rp, pp] =
        Enum.map(hosts, fn lower ->
          center = Enum.reduce(lower, [0, 0, 0], &add/2) |> scale(0.25)
          [ox, _, oz] = center
          corner = Enum.max_by(lower, fn [a, _, b] -> dot([a - ox, 0, b - oz], direction) end)

          %{
            point: sign.(corner),
            center: sign.(center),
            offset: sub(sign.(corner), sign.(center)),
            proportional: norm(sub(corner, center)) / norm(sub(point, [cx, 0, cz]))
          }
        end)

      %{
        from: sign.(point),
        real_pretend: rp,
        pretend_pretend: pp,
        cloth_source: cloth.source,
        cloth_attachment: nil,
        table: %{
          marker: index,
          point: sign.(marker),
          comparison: sign.(comparison),
          residual: norm(sub(marker, comparison))
        },
        exact_return: sign.(point)
      }
    end)
  end

  defp lower_perimeter(%{"paths" => paths}) do
    points = List.flatten(paths |> Enum.map(&Enum.map(&1, fn point -> List.to_tuple(point) end)))
    {_, low, _} = Enum.min_by(points, &elem(&1, 1))
    bottom = Enum.filter(points, &(abs(elem(&1, 1) - low) < @epsilon))
    {left, right} = bottom |> Enum.map(&elem(&1, 0)) |> Enum.min_max()
    {near, far} = bottom |> Enum.map(&elem(&1, 2)) |> Enum.min_max()
    for x <- [left, right], z <- [near, far], do: [x, low, z]
  end

  defp hips(chart) do
    medium = CivicInstrument.source()["registration"]
    sign = &CardRelationings.point(&1, chart)
    %{"left" => xt, "right" => yt} = medium["hips"]
    square = filed_square("constitutional:HERE")
    delta = sub(yt, xt)

    %{
      source: "TraversalingPurchase.medium/0 · seat, sacral, hips and Eye",
      seat: sign.(medium["seat"]),
      sacral: sign.(medium["sacral"]),
      eye: sign.(medium["eye"]),
      hip_order: [:xt, :yt],
      points: [sign.(xt), sign.(yt)],
      groundward_delta: signed_vector(delta, chart),
      neutral_up: dot(delta, [0, 1, 0]),
      inclined_v: dot(delta, square["v"]),
      inclined_normal: dot(delta, square["normal"]),
      mounted_strokes: nil
    }
  end

  defp valve_order(chart) do
    medium = TraversalingPurchase.medium()
    [[origin, _]] = get_in(medium, ~w(machinePiece fittings collar))
    cup = medium["soundCup"]
    cloth = CollarRegistration.sail_cloth("A")
    reach = cloth.purchases |> Enum.map(&norm(sub(&1, cup))) |> Enum.max()
    valve = get_in(CardRelationings.source(), ~w(threshold valve site vertices))
    [[x0, y, z0], [x1, _, _], _, [_, _, z1]] = valve
    [x, _, z] = origin
    nearest = [max(x0, min(x1, x)), y, max(min(z0, z1), min(max(z0, z1), z))]
    distance = norm(sub(nearest, origin))
    sign = &CardRelationings.point(&1, chart)
    native = ClaspedSections.valve().route

    %{
      source: cloth.source,
      valve: "operating-witness.json#/route/valve",
      collar: sign.(origin),
      cup: sign.(cup),
      nearest_valve: sign.(nearest),
      maximum_cloth_reach: reach,
      nearest_valve_distance: distance,
      separation: distance - reach,
      disposition:
        if(distance > reach, do: :refused_valve_before_rigid_cloth, else: :unbound_order),
      different_valve_exit: Enum.map(native.closure_rail, sign),
      support: nil
    }
  end

  defp source_check(source, [u, v, n], left, right, upper_left) do
    boundary = Enum.take(source["boundary"], 4)

    reconstructed =
      Enum.map(@outer, fn {i, j} -> CardThreshold.resolve([i, j, 0], left, [u, v, n]) end)

    {Enum.zip_with(boundary, reconstructed, &norm(sub(&1, &2))) |> Enum.max(),
     [
       abs(dot(u, v)),
       norm(sub(unit(sub(right, left)), u)),
       norm(sub(unit(sub(upper_left, left)), v)),
       norm(sub(cross(u, v), n))
     ]
     |> Enum.max()}
  end

  defp rotate(point, pivot, axis, radians),
    do: add(pivot, RoomRibbon.rotate(sub(point, pivot), axis, radians))

  defp signed_vector(vector, chart),
    do: sub(CardRelationings.point(vector, chart), CardRelationings.point([0, 0, 0], chart))

  defp unit_edges(vertices) do
    horizontal = for row <- 0..4, column <- 0..3, do: {{column, row}, {column + 1, row}}
    vertical = for row <- 0..3, column <- 0..4, do: {{column, row}, {column, row + 1}}

    Enum.map(horizontal ++ vertical, fn {from, toward} ->
      a = vertices[from]
      b = vertices[toward]

      %{
        id: edge_id(from, toward),
        vertices: [a.id, b.id],
        points: [a.point, b.point],
        length: norm(sub(b.point, a.point))
      }
    end)
  end

  defp numbered_wall(cells, edges, vertices) do
    by_station = Map.new(cells, &{{&1.column, &1.row}, &1})
    course = Enum.map([{0, 2}, {1, 2}, {1, 3}], &Map.fetch!(by_station, &1))
    [five, six, two] = course
    crossing = Map.fetch!(vertices, {1, 3})

    owners =
      Enum.group_by(
        for(cell <- cells, edge <- cell.edges, do: {edge, cell.id}),
        &elem(&1, 0),
        &elem(&1, 1)
      )

    %{
      scope: :prepared_numbering,
      labels:
        Map.new(
          cells,
          &{&1.id,
           %{upper_left: 4 * (3 - &1.row) + &1.column + 1, lower_left: 4 * &1.row + &1.column + 1}}
        ),
      course: Enum.map(course, & &1.id),
      signed_course: Enum.map(course, & &1.center),
      return: Enum.map(Enum.reverse(course), & &1.id),
      flat_return: Enum.map(Enum.reverse(course), & &1.original_center),
      direct_crossing: %{vertex: crossing.id, local: crossing.local, point: crossing.point},
      crease_center: %{cell: six.id, local: six.local_center, point: six.center},
      reflection: %{from: five.id, toward: two.id, crossing: crossing.id},
      edge_owners: Map.new(edges, &{&1.id, Map.fetch!(owners, &1.id)}),
      first_missing: :authored_wall_numbering,
      passage: %{
        standing: :held,
        first_missing: :same_terminal_tail_and_signed_receiving_yt,
        installed_support: nil
      }
    }
  end

  defp cell(vertices, signed, column, row) do
    ll = {column, row}
    lr = {column + 1, row}
    ur = {column + 1, row + 1}
    ul = {column, row + 1}
    order = [ll, lr, ur, ul]
    [_, p, _, _] = Enum.map(order, &vertices[&1].point)

    center =
      if column + row >= 4,
        do: scale(add(p, vertices[ul].point), 0.5),
        else: signed.([column + 0.5, row + 0.5, 0])

    sum = column + row

    {side, faces} =
      cond do
        sum < 3 ->
          {:fixed, [patch(vertices, :fixed, order)]}

        sum > 3 ->
          {:moving, [patch(vertices, :moving, order)]}

        true ->
          {:split,
           [patch(vertices, :fixed, [ll, lr, ul]), patch(vertices, :moving, [lr, ur, ul])]}
      end

    %{
      id: "square/#{column}/#{row}",
      frame: "constitutional:HERE",
      column: column,
      row: row,
      station: [column, row],
      side: side,
      winding: :positive_u_then_v,
      vertices: Enum.map(order, &vertex_id/1),
      edges: [edge_id(ll, lr), edge_id(lr, ur), edge_id(ur, ul), edge_id(ul, ll)],
      center: center,
      local_center: scale(add(vertices[lr].folded_local, vertices[ul].folded_local), 0.5),
      original_center: signed.([column + 0.5, row + 0.5, 0]),
      ordered_boundary: Enum.map(order, &vertices[&1].point),
      exact_return: Enum.map(order, &vertices[&1].before),
      faces: faces,
      shared_crease:
        if(side == :split,
          do: %{vertices: [vertex_id(ul), vertex_id(lr)], points: [vertices[ul].point, p]}
        )
    }
  end

  defp patch(vertices, side, order) do
    [a, b, c | _] = points = Enum.map(order, &vertices[&1].point)

    %{
      side: side,
      ordered_vertices: Enum.map(order, &vertex_id/1),
      points: points,
      normal: unit(cross(sub(b, a), sub(c, a))),
      finite: norm(cross(sub(b, a), sub(c, a))) > @epsilon
    }
  end

  defp vertex_id({u, v}), do: "vertex/#{u}/#{v}"

  defp edge_id(a, b) do
    [low, high] = Enum.sort([a, b])
    "edge/" <> vertex_id(low) <> "/" <> vertex_id(high)
  end
end
