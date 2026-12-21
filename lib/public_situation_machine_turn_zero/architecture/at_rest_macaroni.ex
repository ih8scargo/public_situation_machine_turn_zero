defmodule PublicSituationMachineTurnZero.Architecture.AtRestMacaroni do
  @moduledoc "Read-only Seat, Bellows and Monitor comparisons for the existing Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    Bearingings,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    InauguralComingAboard,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @body_path "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  @external_resource Path.expand("../../../" <> @body_path, __DIR__)
  @landmarks @external_resource |> File.read!() |> Jason.decode!() |> Map.fetch!("landmarks")
  @epsilon 1.0e-9

  def read(cards, sweep, seated, tamping, crossing) do
    pose = ResponsiveApproach.restore(get_in(cards || %{}, ["native", "A"]))
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
    slate = CardThreshold.source()["slate"]
    registered = ProjectioningManifold.reliable()
    monitor = registered["monitor"]
    dz = slate[pose.seated_plane] - slate["monitorPlane"]
    monitor = Enum.map(monitor["corners"], &add(&1, [0, 0, dz]))
    [slate_outline | _] = slate["native"]
    stock_bounds = Computatorium.native_world()["stock"]
    glass = depth_faces(stock_bounds["cb:glass"]["bounds"])
    monitor_stock = depth_faces(stock_bounds["cb:monitor"]["bounds"])
    stop = center(List.last(monitor_stock))
    optics = elected_optics(cards)
    from = body["seat"]
    roll = sweep_registration(sweep.sections)
    stock = AtRestAxleSection.read()
    native_axle = centerline(stock.stock["bounds"])
    perch = NinthPerch.read()
    six = Enum.find(Computatorium.registration().inscriptions, &(&1.id == "yt-to-xt"))
    door = cards && get_in(cards, ["inaugural_coming_aboard", "evidence", "door"])
    room = ResponsiveApproach.rooming(door || InauguralComingAboard.prepared())

    %{
      curve_source: "twentieth-c-relationings.json#/bellows/0–3",
      tube_source: "civic-registration.json#/card/paths/0",
      axle_source: stock.source,
      monitor_source: "ProjectioningManifold.reliable/0 · Monitor",
      monitor_stock_source: "Computatorium.native_world/0 · cb:monitor bounds",
      glass_source: "Computatorium.native_world/0 · cb:glass bounds",
      body_source: "EmbodiedRegarding.read/4 · seated Eye and independent Projectioning Light",
      pose: %{pivot: pose.human_pivot, monitor: pose.seated_plane},
      election: optics && Map.take(optics, ~w(source pocket address target monitorDatum)),
      owner_receiver: cards && get_in(cards, ["pocket", "key"]),
      rooming: Map.take(room, ~w(id floorSource thresholdSource)),
      bend: Map.drop(roll, [:frames, :path]),
      civic: Map.take(Bearingings.arc(sweep.tube, "A"), ~w(developed chord)),
      emergence_gap: norm(sub(hd(roll.path), stop)),
      glass_gap: norm(sub(hd(roll.path), center(List.last(glass)))),
      separate_course_gap: norm(sub(List.last(roll.path), hd(sweep.tube))),
      axle_post_miss:
        norm(sub(body["sacral"], [hd(from), Enum.at(body["sacral"], 1), List.last(from)])),
      mounting: nil,
      mounting_why:
        "The surveyed Seat axle ends in its own stock. A supported Seat-to-Bellows transform and a fitted rear Monitor receiver are still required.",
      charts:
        Map.new(~w(A B), fn chart ->
          point = &CardRelationings.point(&1, chart)
          path = &Enum.map(&1, point)
          face = path.(monitor)
          slate_face = path.(Enum.take(slate_outline, 4))
          glass_planes = Enum.map(glass, path)
          stock_planes = Enum.map(monitor_stock, path)
          frames = frames_in_chart(roll.frames, chart)
          rails = for index <- 0..3, do: Enum.map(frames, &Enum.at(&1.corners, index))
          bellows = path.(roll.path)
          target = optics && point.(optics["target"])
          w = point.(seated.issuing)
          comparison = target || w
          eye = ray(body["eye"], face, chart)
          light = ray(body["light"], face, chart)
          aimed_eye = optics && ray(optics["eye"], face, chart)
          aimed_light = optics && ray(optics["projection"], face, chart)
          inverse = incidence(face, comparison, unit(sub(eye.origin, comparison)))

          {chart,
           %{
             seat: point.(from),
             sacral: point.(body["sacral"]),
             w: w,
             four_c: center(face),
             four_here: path.(registered["here"]["corners"]),
             four_endpoints: [
               opposite_edge(face),
               w,
               opposite_edge(path.(registered["here"]["corners"]))
             ],
             monitor: face,
             monitor_normal: normal(face),
             monitor_stock: stock_planes,
             slate: slate_face,
             glass: glass_planes,
             axle: path.(native_axle),
             candidate: path.([from, stop]),
             candidate_return: path.([stop, from]),
             bellows: bellows,
             bellows_return: Enum.reverse(bellows),
             frames: frames,
             rails: rails,
             tube: path.(sweep.tube),
             eye: eye,
             light: light,
             aimed_eye: aimed_eye,
             aimed_light: aimed_light,
             monitor_stock_incidence: %{
               eye: face_hits(eye, stock_planes),
               light: face_hits(light, stock_planes),
               aimed_eye: face_hits(aimed_eye, stock_planes),
               aimed_light: face_hits(aimed_light, stock_planes)
             },
             ninth_regard: path.([perch.optics.eye.from, perch.optics.eye.toward]),
             target: target,
             comparison_point: comparison,
             eye_return: [comparison, eye.origin],
             reciprocal_monitor: inverse,
             eye_to_reciprocal: plane_separation(eye.hit, inverse),
             eye_to_light: plane_separation(eye.hit, light.hit),
             sampled_glass_cuts: surface_cuts([bellows | rails], glass_planes),
             sampled_monitor_cuts: surface_cuts([bellows | rails], stock_planes),
             outlines: registered_outlines(seated, chart),
             crossing: path.(crossing),
             door: path.(room["points"]),
             floor: path.(room["floor"]),
             six_return: %{source: six.source, points: path.(six.points)},
             hinge: hinge(tamping, card_boundary(cards), chart),
             digiting: digiting(slate_face, chart)
           }}
        end)
    }
  end

  defp elected_optics(nil), do: nil

  defp elected_optics(cards),
    do: FurnishingSurface.ordinary_proposal(cards)["opticalPurchase"]

  defp card_boundary(nil), do: nil
  defp card_boundary(cards), do: InauguralComingAboard.successor_boundary(cards)

  defp center([a, _, c, _]), do: scale(add(a, c), 0.5)

  defp opposite_edge([_, _, c, d]), do: scale(add(c, d), 0.5)

  defp centerline([[x, low, z], [xx, high, zz]]) do
    cx = (x + xx) / 2
    cz = (z + zz) / 2
    [[cx, low, cz], [cx, high, cz]]
  end

  defp depth_faces([[x, y, near], [xx, yy, far]]) do
    for z <- [near, far], do: [[x, yy, z], [xx, yy, z], [xx, y, z], [x, y, z]]
  end

  defp sweep_registration([seed, next | _] = source) do
    coordinates =
      Enum.map(Enum.take(seed.section, 4), &CardThreshold.chart(&1, seed.a, seed.basis))

    step = radians(next.angle - seed.angle)
    chord = norm(sub(next.a, seed.a))
    radius = if abs(step) > @epsilon, do: chord / (2 * :math.sin(abs(step) / 2))
    bend_center = radius && add(seed.a, scale(hd(seed.basis), radius))
    [u0, up, _] = seed.basis

    frames =
      Enum.map(source, fn frame ->
        [u, v, tangent] = frame.basis
        delta = radians(frame.angle - seed.angle)
        unrolled = RoomRibbon.rotate(u0, up, delta)
        corners = Enum.map(coordinates, &CardThreshold.resolve(&1, frame.a, frame.basis))

        returned =
          corners
          |> Enum.map(&CardThreshold.chart(&1, frame.a, frame.basis))
          |> Enum.map(&CardThreshold.resolve(&1, seed.a, seed.basis))

        %{
          index: frame.index,
          angle: frame.angle,
          center: frame.a,
          basis: [tangent, u, v],
          corners: corners,
          sweep_station: radius && radius * abs(delta),
          roll:
            :math.atan2(dot(tangent, cross(unrolled, u)), dot(unrolled, u)) * 180 / :math.pi(),
          determinant: dot(tangent, cross(u, v)),
          radius_residual: radius && norm(sub(add(frame.a, scale(u, radius)), bend_center)),
          source_corner_residual: residual(corners, frame.section),
          inverse_residual: residual(returned, seed.section)
        }
      end)

    path = Enum.map(frames, & &1.center)
    [a, b, _, d] = hd(frames).corners
    bounds = [norm(sub(b, a)), norm(sub(d, a))]
    arc = Bearingings.arc(path, "A")

    %{
      measured_radius: radius,
      curvature: radius && 1 / radius,
      polyline_developed: arc["developed"],
      analytic_developed: List.last(frames).sweep_station,
      chord: arc["chord"],
      bounds: bounds,
      inner_radius: radius && radius - hd(bounds) / 2,
      frames: frames,
      path: path
    }
  end

  defp frames_in_chart(frames, chart) do
    point = &CardRelationings.point(&1, chart)

    Enum.map(frames, fn frame ->
      corners = Enum.map(frame.corners, point)
      recovered = Enum.map(corners, &CardRelationings.native_point(&1, chart))

      %{
        frame
        | center: point.(frame.center),
          basis: Enum.map(frame.basis, &ClaspedSections.vector(&1, chart)),
          corners: corners,
          inverse_residual: max(frame.inverse_residual, residual(recovered, frame.corners))
      }
    end)
  end

  defp radians(degrees), do: degrees * :math.pi() / 180
  defp residual(a, b), do: Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()

  defp ray(%{"origin" => origin, "direction" => direction}, face, chart) do
    signed_origin = CardRelationings.point(origin, chart)
    signed_direction = ClaspedSections.vector(direction, chart)

    %{
      origin: signed_origin,
      direction: signed_direction,
      hit: incidence(face, signed_origin, signed_direction)
    }
  end

  defp face_hits(nil, _faces), do: nil

  defp face_hits(%{origin: origin, direction: direction}, faces),
    do: Enum.map(faces, &incidence(&1, origin, direction))

  defp incidence([a, b, _, d] = face, origin, direction) do
    normal = unit(cross(sub(b, a), sub(d, a)))
    signed = dot(normal, direction)

    case ProjectioningManifold.incidence(face, origin, direction) do
      nil ->
        %{state: "parallel", signed: signed, point: nil, parameter: nil, uv: nil, margins: nil}

      %{parameter: t, inside: inside, uv: uv} = hit ->
        state =
          cond do
            t < 0 -> "behind origin"
            inside -> "finite face"
            true -> "rim or outside"
          end

        margins =
          Enum.zip_with(uv, [norm(sub(b, a)), norm(sub(d, a))], &(min(&1, 1 - &1) * &2))

        Map.merge(hit, %{state: state, margins: margins})
    end
  end

  defp plane_separation(%{point: a}, %{point: b}) when is_list(a) and is_list(b),
    do: norm(sub(b, a))

  defp plane_separation(_, _), do: nil

  defp normal([a, b, _, d]), do: unit(cross(sub(b, a), sub(d, a)))

  defp surface_cuts(paths, faces) do
    for {path, trace} <- Enum.with_index(paths),
        {[from, to], segment} <- Enum.with_index(Enum.chunk_every(path, 2, 1, :discard)),
        {plane, face} <- Enum.with_index(faces),
        %{inside: true, parameter: t, point: point} <-
          [incidence(plane, from, sub(to, from))],
        t >= 0 and t <= 1 do
      %{trace: trace, segment: segment, face: face, parameter: t, point: point}
    end
  end

  defp registered_outlines(seated, chart) do
    for %{id: id, placed: placed} <- seated.binding.squares,
        id in ["grounded-HERE", "monitor-FOUR-projected-HERE", "field-side"] do
      [a, b, _, d] = corners = Enum.map(placed, &CardRelationings.point(&1, chart))
      %{source: id, corners: corners, extents: [norm(sub(b, a)), norm(sub(d, a))]}
    end
  end

  defp hinge(tamping, boundary, chart) do
    planes =
      Map.new(tamping.planes, fn {id, plane} ->
        %{from: from, to: to, delta: delta} = plane.charts[chart]

        {id,
         %{
           source: plane.source,
           points: [from, to],
           return: [to, from],
           delta: delta,
           extent: plane.extent,
           inverse_residual: plane.inverse_error
         }}
      end)

    %{
      planes: planes,
      native_boundary: boundary,
      supported_next: nil,
      why:
        "The prepared hinge and Tamping offsets have no signed receiving basis tied to the retained ordinary predecessor."
    }
  end

  defp digiting(slate, chart) do
    point = &CardRelationings.point(&1, chart)
    [a, b, _, d] = slate
    normal = unit(cross(sub(b, a), sub(d, a)))
    pointer = ResponsiveApproach.source()["pointer"]["extent"]

    hands =
      for {prefix, office} <- [{"L", "XT"}, {"R", "YT"}] do
        [_, _, tip] =
          landmarks =
          Enum.map(["elbow", "wrist", "fingers"], &point.(@landmarks[prefix <> &1]))

        distance = dot(sub(a, tip), normal)

        %{
          office: office,
          candidate_digits: 5,
          landmarks: landmarks,
          slate_normal_distance: distance,
          pointer_shortfall: max(abs(distance) - pointer, 0),
          contact: nil
        }
      end

    %{
      source: @body_path <> "#/landmarks",
      pointer_comparison: pointer,
      hands: hands,
      anchor_separation:
        hands |> Enum.map(&List.last(&1.landmarks)) |> then(fn [l, r] -> norm(sub(l, r)) end),
      mapping: nil,
      holding: nil,
      why:
        "The paired landmarks bound reach. Individual joints, collision volumes and shared contact authority are unregistered."
    }
  end
end
