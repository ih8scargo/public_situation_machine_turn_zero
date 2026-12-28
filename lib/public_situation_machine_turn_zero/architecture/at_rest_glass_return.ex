defmodule PublicSituationMachineTurnZero.Architecture.AtRestGlassReturn do
  @moduledoc "Signed Regarding, finite detached Glass return, and the split-display camera plate."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestStanchion,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    EmergingLine,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-8
  @appointment "The Groundward PITTONING File stands FROM HERE."

  def appointment, do: @appointment

  def read(chart) when chart in ~w(A B) do
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    [ground, seat] = AtRestStanchion.reference_line("A")
    eye_bar = body["eyeBar"]
    eye = eye_bar["origin"]
    sacral = body["sacral"]
    stock = Computatorium.native_world()["stock"]
    glass = stock["cb:glass"]["bounds"]
    monitor = stock["cb:monitor"]["bounds"]
    pan = stock["cb:seat"]["bounds"]
    [[_, _, near], [_, _, rear]] = glass
    [[_, _, front], _] = monitor
    monitor_face = vertical_face(monitor, front)
    center = average(monitor_face)
    [a, b | _] = monitor_face
    across = unit(sub(b, a))
    mark = add(center, scale(across, 0.25))
    outside = add(b, [0.25, 0.35, 0])
    plane = horizontal_face(pan, 1)
    ground_face = [[1, 0, -5], [5, 0, -5], [5, 0, -1], [1, 0, -1]]
    hip_face = [body["hips"]["left"], sacral, body["hips"]["right"]]

    receivers = [
      {"Sacral CENTER", sacral, hip_face},
      {"Traversaling Seat CENTER", seat, plane},
      {"Groundward FROM HERE", ground, ground_face}
    ]

    faces = [
      {"NEAR Glass", vertical_face(glass, near)},
      {"REAR Glass", vertical_face(glass, rear)},
      {"front Monitor", monitor_face}
    ]

    courses =
      for {name, point} <- [
            {"EYE BAR", eye_bar["tip"]},
            {"CENTER", center},
            {"off-center Mark", mark},
            {"finite miss", outside}
          ] do
        course(name, eye, point, faces, monitor_face, receivers, chart)
      end

    [fixed | _] = courses
    sign = &CardRelationings.point(&1, chart)

    [here, across] = [
      [seat, [3, 1, -3.5]],
      [[3, 1, -3.5], [3.5, 1, -3.5]]
    ]

    %{
      chart: chart,
      appointment: @appointment,
      alcove:
        "Quiet Alcove within Observationing Annex · FROM TURN ZERO · deliberate FIRST TOUCH",
      eye_bar: %{
        source: eye_bar["source"],
        origin: sign.(eye),
        tip: sign.(eye_bar["tip"]),
        length: eye_bar["length"],
        direction: ClaspedSections.vector(eye_bar["direction"], chart),
        installed_return: nil
      },
      monitor: signed_face(monitor_face, chart),
      receivers:
        for(
          {name, point, face} <- receivers,
          do: %{name: name, center: sign.(point), face: signed_face(face, chart)}
        ),
      courses: courses,
      fixed_control: fixed.name,
      wedges: %{
        eye: wedge(eye, center, mark, chart),
        seat: wedge(seat, center, mark, chart),
        half_paths: Enum.map([here, across], &Enum.map(&1, sign)),
        half_order: ["human-retained HALF FOR HERE", "COB-toward-Finger HALF FOR OVER ACROSS"],
        developed: 1.0,
        chord: :math.sqrt(0.5),
        degrees: 90.0,
        eye_above_seat: Enum.at(eye, 1) - Enum.at(seat, 1),
        separate_slope: %{rise: 0.770, plan: 2, degrees: :math.atan2(0.770, 2) * 180 / :math.pi()},
        actual_finger: nil,
        loaded_support: nil
      },
      glass: %{
        stock: rear - near,
        control_intervals: [0.02, 0.02, -0.02, -0.02],
        developed: 0.080,
        net: 0,
        prior_direct_misses: [0.041360, 0.041000]
      },
      crisp: crisp(chart)
    }
  end

  def plan(chart) when chart in ~w(A B) do
    lattice = AtRestBendingableOne.fold("A", 0)
    [foot, seat] = AtRestStanchion.reference_line("A")
    stock = Computatorium.native_world()["stock"]
    axis = unit(sub(seat, foot))
    horse_cut = positive_hit(lattice.before, foot, axis)
    sign = &CardRelationings.point(&1, chart)

    %{
      chart: chart,
      lattice_source: lattice.source,
      lattice_frame: lattice.frame,
      squares:
        Enum.map(lattice.cells, fn cell ->
          %{
            id: cell.id,
            number: lattice.numbered_wall.labels[cell.id].lower_left,
            boundary: Enum.map(cell.ordered_boundary, sign),
            center: sign.(cell.center),
            face: cell.side
          }
        end),
      corner_vertices:
        Enum.map(lattice.vertices, &%{id: &1.id, signed: sign.(&1.point), station: &1.station}),
      horse: %{
        origin: sign.(foot),
        end_at_seat: sign.(seat),
        axis: ClaspedSections.vector(axis, chart),
        candidate_cut: signed_hit(horse_cut, chart),
        reaches_finite_face: horse_cut && horse_cut.parameter <= norm(sub(seat, foot)),
        mounted: nil
      },
      comparison_level: 1.75,
      square_center: sign.(average(lattice.before)),
      inverse_residual: lattice.inverse_residual,
      cameras:
        Enum.with_index(ResponsiveApproach.source()["doors"], fn door, index ->
          camera_row(door, index, lattice, stock, chart)
        end)
    }
  end

  defp camera_row(door, index, lattice, stock, chart) do
    corners = door["points"]
    target = average(corners)
    camera = ProjectioningManifold.table_camera_regard(corners, target, "A")
    origin = camera.aimed.render.origin
    direction = camera.aimed.forward
    depth = norm(sub(target, origin))
    {vertex, clearance, along} = closest_vertex(lattice.vertices, origin, direction, depth)
    cut = positive_hit(lattice.before, origin, direction)
    sign = &CardRelationings.point(&1, chart)

    %{
      id: door["id"],
      source:
        "responsive-registration.json#/doors/#{index}/points · ProjectioningManifold.table_camera_regard/3",
      owner: camera.owner,
      origin: sign.(origin),
      target: sign.(target),
      axis: ClaspedSections.vector(direction, chart),
      axes: Enum.map(camera.aimed.axes, &ClaspedSections.vector(&1, chart)),
      bearing: :math.atan2(Enum.at(direction, 0), Enum.at(direction, 2)) * 180 / :math.pi(),
      depth: depth,
      target_hit: signed_hit(camera.aimed.ray.cut, chart),
      first_solid: first_solid(stock, origin, direction, depth, chart),
      square_cut: signed_hit(cut, chart),
      square_before_target: cut && cut.parameter < depth,
      corner: %{
        id: vertex.id,
        point: sign.(vertex.point),
        station: vertex.station,
        depth: along,
        clearance: clearance,
        cells: for(cell <- lattice.cells, vertex.id in cell.vertices, do: cell.id)
      },
      inverse_residual: camera.aimed.ray.inverse_residual
    }
  end

  defp closest_vertex(vertices, from, axis, length) do
    vertices
    |> Enum.map(fn vertex ->
      t = dot(sub(vertex.point, from), axis) |> max(0) |> min(length)
      {vertex, norm(sub(vertex.point, add(from, scale(axis, t)))), t}
    end)
    |> Enum.min_by(&elem(&1, 1))
  end

  defp first_solid(stock, from, direction, depth, chart) do
    stock
    |> Enum.flat_map(fn {id, value} ->
      case bounded_entry(value["bounds"], from, direction, depth) do
        nil ->
          []

        t ->
          [
            %{
              id: id,
              depth: t,
              point: CardRelationings.point(add(from, scale(direction, t)), chart)
            }
          ]
      end
    end)
    |> Enum.min_by(& &1.depth, fn -> nil end)
  end

  defp bounded_entry([low, high], from, direction, depth) do
    intervals =
      Enum.zip([low, high, from, direction])
      |> Enum.map(fn {l, h, p, v} ->
        cond do
          abs(v) > @epsilon -> Enum.min_max([(l - p) / v, (h - p) / v])
          p >= l && p <= h -> {0, depth}
          true -> {depth, 0}
        end
      end)

    entry = Enum.max([0 | Enum.map(intervals, &elem(&1, 0))])
    exit = Enum.min([depth | Enum.map(intervals, &elem(&1, 1))])
    if entry < depth && entry <= exit, do: entry
  end

  defp bounded_entry(_, _, _, _), do: nil

  defp course(name, origin, mark, faces, monitor_face, receivers, chart) do
    incident = unit(sub(mark, origin))

    hits =
      faces
      |> Enum.flat_map(fn {id, points} ->
        case positive_hit(points, origin, incident) do
          nil ->
            []

          hit ->
            [
              Map.merge(signed_hit(hit, chart), %{
                face: id,
                normal: signed_face(points, chart).normal
              })
            ]
        end
      end)
      |> Enum.sort_by(& &1.parameter)

    monitor = positive_hit(monitor_face, origin, incident)
    normal = ProjectioningManifold.finite_basis(monitor_face).normal

    result =
      if monitor do
        [first | _] = receivers
        {_, sacral, _} = first
        reflected = sub(incident, scale(normal, 2 * dot(incident, normal)))
        appointed = unit(sub(sacral, monitor.point))

        %{
          mirror: return_trace(monitor.point, reflected, receivers, chart),
          appointed: return_trace(monitor.point, appointed, receivers, chart),
          angular_difference: angle(appointed, reflected),
          mirror_inverse_residual:
            norm(sub(sub(reflected, scale(normal, 2 * dot(reflected, normal))), incident)),
          incoming_inverse_residual:
            norm(sub(sub(monitor.point, scale(incident, monitor.parameter)), origin)),
          mechanism: nil,
          actual_returning_light: nil
        }
      end

    %{
      name: name,
      origin: CardRelationings.point(origin, chart),
      direction: ClaspedSections.vector(incident, chart),
      first: List.first(hits),
      hits: hits,
      monitor: signed_hit(monitor, chart),
      result: result,
      first_missing:
        if(monitor,
          do:
            "Supported Glass deflection, finite same-owner receiving faces and a separately directed continuation from Sacral.",
          else: "First forward finite Monitor receiver."
        )
    }
  end

  defp return_trace(origin, direction, receivers, chart) do
    # Glass needs its own optical witness. A contact at the issuing Monitor
    # face is the origin of this trial, rather than a new positive-depth cut.
    opaque = Map.drop(Computatorium.native_world()["stock"], ["cb:glass", "cb:monitor"])

    %{
      direction: ClaspedSections.vector(direction, chart),
      receivers:
        Enum.map(receivers, fn {name, center, face} ->
          t = dot(sub(center, origin), direction)
          closest = add(origin, scale(direction, max(0, t)))
          delta = sub(center, closest)

          monitor = ProjectioningManifold.monitor_between(origin, closest)

          monitor =
            monitor &&
              %{
                id: "cb:monitor",
                depth: monitor.distance,
                point: CardRelationings.point(monitor.point, chart)
              }

          solid = first_solid(opaque, origin, direction, max(t, 0), chart)

          obstruction =
            Enum.reject([monitor, solid], &is_nil/1) |> Enum.min_by(& &1.depth, fn -> nil end)

          %{
            name: name,
            depth: t,
            signed_miss: ClaspedSections.vector(delta, chart),
            miss: norm(delta),
            finite: signed_hit(positive_hit(face, origin, direction), chart),
            obstruction: obstruction
          }
        end)
    }
  end

  defp wedge(from, center, mark, chart) do
    u = sub(center, from)
    v = sub(mark, from)
    sign = &CardRelationings.point(&1, chart)

    %{
      vertex: sign.(from),
      arms: Enum.map([center, mark], sign),
      normal: ClaspedSections.vector(unit(cross(u, v)), chart),
      depths: [norm(u), norm(v)],
      degrees: angle(u, v),
      inverse: Enum.map([mark, from, center], sign)
    }
  end

  defp crisp(chart) do
    rows = InscriptionResolution.letters()
    emerging = EmergingLine.reference().charts[chart].rows[8]

    Map.new(~w(J E), fn glyph ->
      letter = Enum.find(rows, &(&1["letter"] == glyph))
      placed = letter && Enum.find(emerging, &(&1.id == letter["id"]))

      {glyph,
       if(letter,
         do: %{
           occurrence: Map.take(letter, ~w(id letter word index)),
           points: Enum.map(letter["samples"], &CardRelationings.point(&1["point"], chart)),
           source: "InscriptionResolution.letters/0 · ordered filed letter samples",
           emerging_line: placed && Map.take(placed, [:id, :point, :basis, :interval, :inverse]),
           mounted: nil
         }
       )}
    end)
  end

  defp positive_hit([_, _, _] = points, origin, direction),
    do: triangle_hit(points, origin, direction)

  defp positive_hit(points, origin, direction) do
    case ProjectioningManifold.finite_incidence(points, origin, direction) do
      %{inside: true, parameter: t} = hit when t > @epsilon -> hit
      _ -> nil
    end
  end

  defp triangle_hit([a, b, c], origin, direction) do
    u = sub(b, a)
    v = sub(c, a)
    normal = cross(u, v)
    denominator = dot(normal, direction)

    if abs(denominator) > @epsilon do
      t = dot(normal, sub(a, origin)) / denominator
      point = add(origin, scale(direction, t))
      r = sub(point, a)
      area = dot(normal, normal)
      x = dot(cross(r, v), normal) / area
      y = dot(cross(u, r), normal) / area

      if t > @epsilon && x >= -@epsilon && y >= -@epsilon && x + y <= 1 + @epsilon,
        do: %{point: point, parameter: t, uv: [x, y], inside: true}
    end
  end

  defp signed_hit(nil, _), do: nil
  defp signed_hit(hit, chart), do: Map.update!(hit, :point, &CardRelationings.point(&1, chart))

  defp signed_face([a, b, c | _] = corners, chart) do
    %{
      corners: Enum.map(corners, &CardRelationings.point(&1, chart)),
      normal: ClaspedSections.vector(unit(cross(sub(b, a), sub(c, a))), chart)
    }
  end

  defp vertical_face([[x, y, _], [u, v, _]], z), do: [[x, y, z], [u, y, z], [u, v, z], [x, v, z]]

  defp horizontal_face([[x, _, z], [u, _, v]], y),
    do: [[x, y, z], [u, y, z], [u, y, v], [x, y, v]]

  defp average(values), do: scale(Enum.reduce(values, &add/2), 1 / length(values))
  defp angle(u, v), do: :math.atan2(norm(cross(u, v)), dot(u, v)) * 180 / :math.pi()
end
