defmodule PublicSituationMachineTurnZero.Architecture.ProjectioningManifold do
  @moduledoc "Reliable medium registration and particular, non-consequential Projectionings."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    Computatorium
  }

  alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, MaterialRibbon}

  import MaterialRibbon, only: [add: 2, sub: 2, scale: 2, cross: 2, dot: 2, norm: 1, unit: 1]

  @guide [1, 0, 0]
  @up [0, 1, 0]
  @toward_here [0, 0, -1]
  @origin [0, 0, 0]
  @crossing_corners ~w(lower-left lower-right upper-right upper-left)
  @monitor_source "Computatorium.native_world/0#/stock/cb:monitor/bounds"
  defp four, do: Computatorium.measures().contiguous_square

  def bearing_axis, do: @up

  @doc "Compare the held Eye and Light against the distinct registered transverse faces."
  def aperture_widths(eye, light, chart) when chart in ~w(A B) do
    paths = CardThreshold.source()["paths"]

    [slate, near, far] =
      Enum.map(~w(c-slate c-pane-near c-pane-far), &(paths[&1] |> hd() |> Enum.take(4)))

    stock = "Computatorium.native_world/0#/stock/cb:monitor"

    [[left, low, near_z], [right, high, far_z]] =
      Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]

    monitor_face = fn z ->
      [[left, low, z], [right, low, z], [right, high, z], [left, high, z]]
    end

    point = &CardRelationings.point(&1, chart)

    rays =
      Map.new([eye: eye, light: light], fn {name, ray} ->
        origin = point.(ray.origin)

        {name,
         %{
           source: ray.source,
           origin: origin,
           direction: sub(point.(add(ray.origin, ray.direction)), origin)
         }}
      end)

    faces =
      Map.new(
        [
          {:slate, "twentieth-c-relationings.json#/paths/c-slate", slate},
          {:near, "twentieth-c-relationings.json#/paths/c-pane-near", near},
          {:far, "twentieth-c-relationings.json#/paths/c-pane-far", far},
          {:monitor_near, stock, monitor_face.(near_z)},
          {:monitor_far, stock, monitor_face.(far_z)},
          {:reliable_four, "ProjectioningManifold.reliable/0#/monitor",
           reliable()["monitor"]["corners"]}
        ],
        fn {name, source, corners} ->
          [a, b, _, d] = signed = Enum.map(corners, point)

          hits =
            Map.new(rays, fn {office, ray} ->
              {office, incidence(signed, ray.origin, ray.direction)}
            end)

          {name,
           %{
             source: source,
             native_depth: List.last(hd(corners)),
             corners: signed,
             width: norm(sub(b, a)),
             height: norm(sub(d, a)),
             hits: hits,
             signed_ray_span: finite_ray_span(hits, unit(sub(b, a)))
           }}
        end
      )

    %{chart: chart, standing: "registered finite comparison", rays: rays, faces: faces}
  end

  defp finite_ray_span(
         %{
           eye: %{point: eye, inside: true, parameter: t},
           light: %{point: light, inside: true, parameter: s}
         },
         across
       )
       when t > 0 and s > 0,
       do: dot(sub(light, eye), across)

  defp finite_ray_span(_, _), do: nil

  def reliable do
    source = CardThreshold.source()
    [middle | _] = hd(source["seam"]["halfSections"])["path"]
    here = from_seam(middle, @toward_here)
    monitor = from_seam(middle, scale(@up, -1))
    staging = from_seam(middle, source["direction"]["out"]["bearing"])
    historical = source["here"]
    half_excess = (four() - norm(sub(middle, historical["sacral"]))) / 2

    %{
      "guide" => %{"origin" => middle, "axis" => @guide, "degrees" => 0, "width" => 0},
      "seam" => [hd(here["corners"]), Enum.at(here["corners"], 1)],
      "here" => here,
      "monitor" => monitor,
      "staging" => staging,
      "historical" => %{
        "here" => historical,
        "inclinedExcess" => half_excess,
        "inclinedDelta" => scale(Enum.at(historical["basis"], 1), half_excess)
      }
    }
  end

  defp from_seam(middle, inward) do
    basis = [@guide, inward, cross(@guide, inward)]
    center = add(middle, scale(inward, four() / 2))
    square(center, basis, four())
  end

  def square(center, basis, extent) do
    h = extent / 2

    %{
      "center" => center,
      "basis" => basis,
      "extent" => extent,
      "corners" =>
        Enum.map(
          [[-h, -h, 0], [h, -h, 0], [h, h, 0], [-h, h, 0]],
          &CardThreshold.resolve(&1, center, basis)
        )
    }
  end

  @doc "Read an ordered corner through the existing Crossing to the common Regard."
  def corner_regard(%{origin: center, source: source, registration: registration}, corner, chart)
      when corner in @crossing_corners and chart in ~w(A B) do
    extent = registration["extent"]
    basis = registration["basis"]
    points = Map.new(Enum.zip(@crossing_corners, registration["corners"]))
    sign = &CardRelationings.point(&1, chart)
    target = sign.(center)
    signed_basis = Enum.map(basis, &sub(sign.(add(center, &1)), target))

    entrance = fn name ->
      native = Map.fetch!(points, name)
      from = sign.(native)

      %{
        corner: name,
        from: from,
        direction: sub(target, from),
        local: CardThreshold.chart(native, points["lower-left"], basis),
        inverse_residual: norm(sub(CardRelationings.native_point(from, chart), native))
      }
    end

    circuit = ~w(lower-left upper-left upper-right lower-right)
    signed_points = Map.new(points, fn {name, native} -> {name, sign.(native)} end)

    local_registrations =
      for office <- ["FROM HERE", "FOR OVER ACROSS"], level <- ["ON", "UPON"] do
        %{
          office: office,
          level: level,
          extent: extent,
          center: [extent / 2, extent / 2, 0],
          corners: Enum.map(circuit, &entrance.(&1).local),
          reference: source
        }
      end

    %{
      source: source,
      chart: chart,
      selected: entrance.(corner),
      entrances: Enum.map(circuit, entrance),
      circuit: Enum.map(circuit ++ [hd(circuit)], &Map.fetch!(signed_points, &1)),
      legs: ["XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT"],
      diagonals: %{
        a: %{from: signed_points["lower-left"], toward: signed_points["upper-right"]},
        b: %{
          from: signed_points["upper-left"],
          toward: signed_points["lower-right"],
          current_turn: true
        }
      },
      regard: %{office: "OVER ACROSS BEARINGING", target: target, basis: signed_basis},
      render: %{origin: Map.fetch!(points, corner), target: center},
      local_registrations: local_registrations,
      zeroeth:
        Map.put(Bearingings.zeroeth(chart), "source", "ProjectioningManifold.reliable/0#/guide"),
      mounted_registration:
        table_camera_regard(registration["corners"], center, chart)
        |> Map.merge(%{corner: entrance.(corner), target_source: source})
    }
  end

  def corner_regard(_, _, _), do: nil

  @doc "Read the signed Crossing circuit, its two half allocations and the native Square register."
  def crossing_regard(crossing, chart) do
    course = corner_regard(crossing, "lower-left", chart)
    center = course.regard.target

    diagonals =
      for id <- [:a, :b], into: %{} do
        %{from: from, toward: toward} = Map.fetch!(course.diagonals, id)

        {id,
         %{
           chord: norm(sub(toward, from)),
           unit_diagonal: :math.sqrt(2),
           halves: [
             crossing_half("HALF FOR HERE", from, center),
             crossing_half("HALF FOR OVER ACROSS", center, toward)
           ]
         }}
      end

    native_squares =
      Enum.map(CardRelationings.source()["squares"], fn square ->
        basis = square["sourceBoundary"] || square["boundary"]

        %{
          id: square["id"],
          office: square["office"],
          corners: Enum.map(Enum.take(basis, 4), &CardRelationings.point(&1, chart)),
          source: "lawful-relationings.json#/squares"
        }
      end)

    %{
      chart: chart,
      source: course.source,
      center: center,
      circuit: course.circuit,
      entrances: course.entrances,
      legs: course.legs,
      local_squares: course.local_registrations,
      native_squares: native_squares,
      diagonals: diagonals,
      edge_extent: crossing.registration["extent"],
      camera_registration: course.mounted_registration,
      installed_crossing: course.mounted_registration.installation.receipt,
      common_square_binding: common_square_binding(crossing, course, chart)
    }
  end

  defp common_square_binding(crossing, course, chart) do
    %{"center" => center, "basis" => basis, "ground" => ground} = CardThreshold.source()["here"]
    %{"corners" => corners} = square(center, basis, four())
    sign = &CardRelationings.point(&1, chart)
    ordered = Enum.map(corners, sign)
    world_return = Enum.map(ordered, &CardRelationings.native_point(&1, chart))

    reference_match =
      Enum.zip_with(corners, crossing.registration["corners"], &norm(sub(&1, &2)))
      |> Enum.max()

    %{
      source: "twentieth-c-relationings.json#/here",
      selected_source: course.source,
      state: if(reference_match < 1.0e-9, do: :same_registered_square, else: :known_reference),
      chart: chart,
      ordered_four: ordered,
      center: sign.(center),
      ground: sign.(ground),
      from_ground: sub(sign.(center), sign.(ground)),
      basis: Enum.map(basis, &sub(sign.(add(center, &1)), sign.(center))),
      boundary: Enum.zip_with(ordered, tl(ordered) ++ [hd(ordered)], &[&1, &2]),
      diagonals: [
        norm(sub(Enum.at(ordered, 2), hd(ordered))),
        norm(sub(List.last(ordered), Enum.at(ordered, 1)))
      ],
      native_return: world_return,
      inverse_residual: Enum.max(Enum.zip_with(corners, world_return, &norm(sub(&1, &2)))),
      selected_residual: reference_match,
      prepared_receipt: nil,
      installed_crossing: course.mounted_registration.installation.receipt
    }
  end

  @doc "Read a finite target from the invariant TABLE Camera. A computational pose cannot install a joint."
  def table_camera_regard(four, target, chart) when chart in ~w(A B) do
    optics = Computatorium.optics()
    anchor = optics.structural_table
    origin = add(anchor, optics.displacement)
    [foot, top] = post = Computatorium.native_world()["fixed"]["post"]
    vertical = unit(sub(top, foot))
    vertical_forward = scale(vertical, -1)
    sign = &CardRelationings.point(&1, chart)
    signed_vector = &sub(sign.(&1), sign.(@origin))
    inverse = &CardRelationings.native_point(&1, chart)
    parent_axes = Enum.map([@guide, vertical, cross(@guide, vertical)], signed_vector)
    signed_anchor = sign.(anchor)
    signed_origin = sign.(origin)
    local_origin = CardThreshold.chart(signed_origin, signed_anchor, parent_axes)
    reconstructed = CardThreshold.resolve(local_origin, signed_anchor, parent_axes)
    aimed = unit(sub(target, origin))
    side = cross(aimed, vertical)
    right = if norm(side) <= 1.0e-9, do: @guide, else: unit(side)
    up = cross(right, aimed)
    target_face = Enum.map(four, sign)
    measure = &camera_cut(origin, &1, four, chart)

    %{
      id: "invariant-table-camera",
      state: :registered,
      chart: chart,
      source: optics.source,
      revision: CardThreshold.source_revision(),
      owner: "fixed Machine furnishing",
      occasion: "filed AT REST datum",
      units: "EX-TENT",
      parent: %{
        frame: "structural TABLE",
        anchor: signed_anchor,
        finished_anchor: sign.(optics.finished_table),
        axes: parent_axes,
        post: Enum.map(post, sign)
      },
      mount: %{
        origin: signed_origin,
        displacement: signed_vector.(optics.displacement),
        parent_ordinates: local_origin,
        reconstructed: reconstructed,
        returned_origin: inverse.(reconstructed),
        inverse_residual: norm(sub(inverse.(reconstructed), optics.invariant_camera)),
        finished_separation: dot(sub(origin, optics.finished_table), vertical),
        structural_forward: signed_vector.(vertical_forward)
      },
      target: %{
        point: sign.(target),
        four: target_face,
        basis: finite_basis(target_face),
        returned_point: inverse.(sign.(target))
      },
      aimed: %{
        forward: signed_vector.(aimed),
        up: signed_vector.(up),
        from_down_degrees:
          :math.atan2(norm(cross(vertical_forward, aimed)), dot(vertical_forward, aimed)) *
            180 / :math.pi(),
        axes: Enum.map([right, up, scale(aimed, -1)], signed_vector),
        ray: measure.(aimed),
        render: %{origin: origin, target: target}
      },
      vertical: measure.(vertical_forward),
      edges:
        four
        |> Enum.zip(tl(four) ++ [hd(four)])
        |> Enum.map(fn {from, to} -> measure.(unit(sub(scale(add(from, to), 0.5), origin))) end),
      installation: %{
        state: :held,
        receipt: nil,
        first_missing: "measured physical TABLE-to-target support and installed Camera mounting"
      },
      field: :unmeasured,
      motion: :regarding_only
    }
  end

  defp camera_cut(origin, direction, four, chart) do
    sign = &CardRelationings.point(&1, chart)
    cut = finite_incidence(four, origin, direction)

    obstruction = first_monitor_cut(origin, direction, cut)

    returned =
      cut && cut.point |> sub(scale(direction, cut.parameter)) |> sign.()

    state =
      case {cut, obstruction} do
        {_, %{}} -> :occluded
        {nil, _} -> :parallel
        {%{parameter: t}, _} when t <= 0 -> :behind
        {%{inside: true}, _} -> :finite_hit
        {%{}, _} -> :outside
      end

    %{
      state: state,
      cut: cut && %{cut | point: sign.(cut.point)},
      obstruction: obstruction && %{obstruction | point: sign.(obstruction.point)},
      return: returned,
      inverse_residual:
        returned && norm(sub(CardRelationings.native_point(returned, chart), origin))
    }
  end

  @doc "First opaque Monitor cut strictly between a measured origin and target."
  def monitor_between(origin, target) do
    direction = sub(target, origin)
    distance = norm(direction)

    if distance > 1.0e-9 do
      first_monitor_cut(origin, scale(direction, 1 / distance), %{parameter: distance})
    end
  end

  defp first_monitor_cut(origin, direction, target) do
    origin
    |> camera_monitor_cut(direction, target)
    |> Enum.min_by(& &1.distance, fn -> nil end)
  end

  defp camera_monitor_cut(origin, direction, %{parameter: target_distance})
       when target_distance > 0 do
    [low, high] = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]

    for axis <- 0..2,
        speed = Enum.at(direction, axis),
        abs(speed) > 1.0e-9,
        bound <- [Enum.at(low, axis), Enum.at(high, axis)],
        distance = (bound - Enum.at(origin, axis)) / speed,
        distance > 1.0e-9 and distance < target_distance - 1.0e-9,
        point = add(origin, scale(direction, distance)),
        Enum.zip([point, low, high])
        |> Enum.all?(fn {value, min, max} -> value >= min - 1.0e-9 and value <= max + 1.0e-9 end),
        do: %{source: @monitor_source, distance: distance, point: point}
  end

  defp camera_monitor_cut(_, _, _), do: []

  defp crossing_half(office, from, toward) do
    direction = sub(toward, from)
    %{office: office, from: from, toward: toward, direction: direction, extent: norm(direction)}
  end

  @doc "Signed incidence in the finite chart of an ordered rectangular opening."
  def incidence([a, b, _, d], origin, direction) do
    u = sub(b, a)
    v = sub(d, a)
    normal = unit(cross(u, v))
    signed = dot(normal, direction)
    epsilon = 1.0e-9

    if abs(signed) > epsilon do
      parameter = dot(sub(a, origin), normal) / signed
      point = add(origin, scale(direction, parameter))
      local = sub(point, a)
      uv = [dot(local, u) / dot(u, u), dot(local, v) / dot(v, v)]

      %{
        parameter: parameter,
        point: point,
        uv: uv,
        signed: signed,
        inside: Enum.all?(uv, &(&1 > epsilon && &1 < 1 - epsilon))
      }
    end
  end

  @doc "A finite ordered quadrilateral with a nonzero basis and one consistently wound plane."
  def finite_basis([a, b, c, d] = corners) do
    epsilon = 1.0e-9

    with true <- Enum.all?(corners, &point3?/1),
         edge = sub(b, a),
         plane = cross(edge, sub(d, a)),
         true <- norm(plane) > epsilon,
         normal = unit(plane),
         true <- abs(dot(normal, sub(c, a))) < epsilon,
         edges = Enum.zip_with(corners, [b, c, d, a], &sub(&2, &1)),
         turns = Enum.zip_with(edges, tl(edges) ++ [hd(edges)], &dot(cross(&1, &2), normal)),
         true <- Enum.all?(turns, &(&1 > epsilon)) do
      u = unit(edge)
      %{u: u, v: cross(normal, u), normal: normal}
    else
      _ -> nil
    end
  end

  def finite_basis(_), do: nil

  @doc "Signed particular incidence bounded by every edge of the verified four-point source."
  def finite_incidence([a, b, c, d] = corners, origin, direction) do
    with true <- point3?(origin) and point3?(direction),
         %{normal: normal} <- finite_basis(corners),
         %{point: point} = hit <- incidence(corners, origin, direction) do
      bounds = Enum.zip(corners, [b, c, d, a])

      inside =
        Enum.all?(bounds, fn {from, toward} ->
          dot(cross(unit(sub(toward, from)), sub(point, from)), normal) > 1.0e-9
        end)

      u = sub(b, a)
      v = sub(d, a)
      local = sub(point, a)
      area = norm(cross(u, v))

      %{
        hit
        | uv: [dot(cross(local, v), normal) / area, dot(cross(u, local), normal) / area],
          inside: inside
      }
    else
      _ -> nil
    end
  end

  def finite_incidence(_, _, _), do: nil

  defp point3?([x, y, z]), do: is_number(x) and is_number(y) and is_number(z)
  defp point3?(_), do: false

  def receiving(pocket, address, bearing, preceding) do
    native = CardThreshold.pocket_reference(pocket, address, "A")
    [pocket_u, pocket_v, pocket_normal] = pocket["basis"]
    # Choose the signed pocket axes against the Guide, turning both transverse and normal.
    base =
      if dot(pocket_u, @guide) < 0,
        do: [scale(pocket_u, -1), pocket_v, scale(pocket_normal, -1)],
        else: pocket["basis"]

    radians = bearing * :math.pi() / 180
    elected = Enum.map(base, &RoomRibbon.rotate(&1, @up, radians))
    relative = Enum.map(elected, &CardThreshold.chart(&1, @origin, preceding["basis"]))
    basis = Enum.map(relative, &CardThreshold.resolve(&1, @origin, preceding["basis"]))

    square(native["point"], basis, four())
    |> Map.merge(%{
      "bearing" => bearing,
      "guide" => reliable()["guide"],
      "pocket" => native,
      "basisFromPreceding" => relative,
      "from" => preceding["center"],
      "materialTowardHERE" => [native["point"], preceding["center"]]
    })
  end

  def inherited_plane(nil), do: reliable()["here"]

  def inherited_plane(turn),
    do: turn["plane"] || square(turn["origin"], turn["basis"], four())

  def road_aperture(center, size) when size in ["whole", "footing"] do
    measures = Computatorium.measures()
    extent = if size == "footing", do: measures.footing, else: measures.contiguous_square
    square(center, reliable()["monitor"]["basis"], extent)
  end

  def projected_footing(plane) do
    source = CardRelationings.source()
    foot = source["foot"]["coil"]
    measures = Computatorium.measures()

    [u, v, depth] =
      CardThreshold.chart(
        foot["contact"],
        CardRelationings.continuing()["pivot"]["sacral"],
        reliable()["here"]["basis"]
      )

    resolve = &CardThreshold.resolve(&1, plane["center"], plane["basis"])
    receiving = resolve.([u, v, 0])

    %{
      "index" => foot["index"],
      "section" => foot["section"],
      "native" => foot["contact"],
      "localNative" => [u, v, depth],
      "localReceiving" => [u, v, 0],
      "receiving" => receiving,
      "reliable" => %{
        "from" => resolve.([u - measures.footing_here, v, 0]),
        "toward" => resolve.([u + measures.footing_there, v, 0]),
        "purchase" => receiving,
        "basis" => plane["basis"],
        "extent" => measures.footing,
        "turnExtent" => measures.footing_turn
      }
    }
  end

  def one_tenth do
    source = CardThreshold.source()
    [first, last] = projected = source["tongue"]["footing"]
    groundward_origin = [3, 0.94, -3]

    groundward = [
      groundward_origin,
      add(groundward_origin, [0, Computatorium.measures().working_card, 0])
    ]

    rotation = -:math.pi() / 4

    %{
      "projected" => projected,
      "groundward" => groundward,
      "mapped" =>
        Enum.map(
          projected,
          &add(groundward_origin, RoomRibbon.rotate(sub(&1, first), @guide, rotation))
        ),
      "extent" => norm(sub(last, first)),
      "historicalSeparation" => norm(sub(projected_footing(reliable()["here"])["native"], first)),
      "groundwardRefusal" => source["tongue"]["pan"]
    }
  end

  def prospective_tail(material) do
    registration = reliable()
    middle = registration["guide"]["origin"]
    width = RoomRibbon.width()

    %{
      "source" => "room-ribbon:1",
      "width" => width,
      "center" => middle,
      "edge" => Enum.map([-width / 2, width / 2], &add(middle, scale(@guide, &1))),
      "material" => material,
      "actualPinning" => nil
    }
  end

  def wedging(from, target) do
    # Transfer the signed C quarter-trace by a proper chord-to-chord similarity.
    # Each half-section endpoint is a source station. Sizes follow similitude about the target.
    halves = CardThreshold.source()["seam"]["halfSections"]
    stations = [hd(hd(halves)["path"]) | Enum.map(halves, &List.last(&1["path"]))]
    start = from["center"]

    if norm(sub(target, start)) < 1.0e-10 do
      [from]
    else
      native_start = hd(stations)
      native_chord = sub(List.last(stations), native_start)
      chord = sub(target, start)
      native_basis = chord_basis(native_chord)
      basis = chord_basis(chord)
      ratio = norm(chord) / norm(native_chord)

      interior =
        stations
        |> Enum.drop(1)
        |> Enum.drop(-1)
        |> Enum.map(fn station ->
          [u, v, depth] = CardThreshold.chart(station, native_start, native_basis)
          center = CardThreshold.resolve(scale([u, v, depth], ratio), start, basis)
          extent = from["extent"] * (1 - depth / norm(native_chord))
          square(center, basis, extent)
        end)

      [from | interior] ++ [square(target, basis, 0)]
    end
  end

  def chord_basis(chord) do
    normal = unit(chord)
    axis = if abs(dot(@guide, normal)) > 0.999999, do: @up, else: @guide
    u = unit(sub(axis, scale(normal, dot(axis, normal))))
    [u, cross(normal, u), normal]
  end
end
