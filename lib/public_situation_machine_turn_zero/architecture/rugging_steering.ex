defmodule PublicSituationMachineTurnZero.Architecture.RuggingSteering do
  @moduledoc "Filed Groundward and NINTH bearings for reversible ordinary Regarding."

  alias PublicSituationMachineTurnZero.Architecture

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestAxleRegarding,
    AtRestRibbonRegistration,
    CapClosure,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EighteenthFiling,
    GroundwardUpstanding,
    NinthPerch,
    ProjectioningLaw,
    ProjectioningManifold,
    ResponsiveApproach,
    RibbonSection,
    Rugging,
    TheatreStanding,
    TwoZeroLocalities
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @wall_path "docs/architecture/inspectioning/machine-atlas/third/joints-witness.json"
  @wall_absolute Path.expand("../../../" <> @wall_path, __DIR__)
  @external_resource @wall_absolute
  @wall @wall_absolute |> File.read!() |> Jason.decode!() |> get_in(~w(exchange longhouse))
  @course_path "docs/visual-witnesses/appliance-cutaway-nav/shared-course.json"
  @course_absolute Path.expand("../../../" <> @course_path, __DIR__)
  @external_resource @course_absolute
  @course @course_absolute |> File.read!() |> Jason.decode!()
  @pose_names ~w(standing seated table underside)
  @targets [
    {"ground", "Groundward Rugging"},
    {"seat", "Seat"},
    {"apron", "Apron"},
    {"crossing", "Projectioning Crossing"},
    {"table", "TABLE"},
    {"wall", "LONGHOUSE Wall"},
    {"understage", "Understage"},
    {"bar", "Regarding Bar"},
    {"ninth", "NINTH Flat"}
  ]

  def pose_names, do: @pose_names
  def target_ids, do: Enum.map(@targets, &elem(&1, 0))

  def reference do
    world = Computatorium.native_world()
    [_, ground, seat] = world["fixed"]["zero_one"]
    up = Computatorium.axes().up
    square = square("grounded-HERE")
    [a, b, c, d] = Enum.take(square["boundary"], 4)
    foot_circle = GroundwardUpstanding.plate("A").circle
    landing = CapClosure.ninth_reference().landing
    %{fore_edge: edge} = AtRestAxleRegarding.foot_restinging("A")
    perch = NinthPerch.read()
    eye = perch.groundward.eye
    sacral = landing.sacral
    monitor = ProjectioningManifold.reliable()["monitor"]
    field = square("field-side")
    midpoints = Enum.zip_with([a, b, c, d], [b, c, d, a], &mid/2)

    transform = fn p ->
      [x, _, z] = sub(p, ground)
      add(landing.center, [x, -z, 0])
    end

    unroll = unrolling(ground, monitor, world)
    wheel = wheel(perch, eye)
    body = body(sacral, seat, eye, ground, world)
    filed = EighteenthFiling.fetch()
    computers = TwoZeroLocalities.computering("A", filed)
    cabinet = Enum.at(ResponsiveApproach.source()["screens"]["cabinet"], 4)
    underside = mid(hd(cabinet), Enum.at(cabinet, 2))
    bar = eye_bar(eye, monitor, world, filed)
    opening = Rugging.presentation(Architecture.new())
    rp_underside = computer_clearance(filed, ground, foot_circle.radius)
    points = %{"ground" => ground, "seat" => seat, "ninth" => perch.origin}

    %{
      ground: %{
        source: "lawful-relationings.json#/squares/grounded-HERE",
        center: ground,
        four: [a, b, c, d],
        basis: [square["u"], square["v"], square["normal"]],
        midpoints: midpoints,
        corners: [a, b, c, d],
        foot_circle: foot_circle,
        opening_circle: Map.take(opening, ~w(pivot radius source circle_identity)),
        radius: landing.radius,
        corner_radius: norm(sub(a, ground)),
        fore_edge: edge.forward,
        unrolling: unroll,
        field: Enum.take(field["boundary"], 4),
        attachment: nil
      },
      upright: %{
        center: landing.center,
        radius: landing.radius,
        contacts: Enum.map(midpoints, transform),
        basis: [[1, 0, 0], up, [0, 0, 1]],
        inverse_residual: planar_error(midpoints, ground, landing.center, transform),
        foot_to_upright_scale: landing.radius / foot_circle.radius,
        parent_clipping: upright_clipping(landing, wheel.parent_corners, perch.readable.corners),
        supported_mount: nil
      },
      body: body,
      wheel: wheel,
      eye_bar: bar,
      wall: wall(),
      computer: %{
        offices: computers,
        native_underside: underside,
        panel: "Groundward cabinet · native underside",
        cabinet: cabinet,
        real_pretend_underside: rp_underside,
        rugging_contacts: circle_cuts(foot_circle.center, foot_circle.radius, cabinet),
        side_middle_trial: circle_cuts(ground, landing.radius, cabinet),
        first_missing: :groundward_rugging_to_computer_fore_four
      },
      charts:
        Map.new(~w(A B), fn chart ->
          point = &CardRelationings.point(&1, chart)

          {chart,
           %{
             ground: point.(ground),
             four: Enum.map([a, b, c, d], point),
             seat: point.(seat),
             sacral: point.(sacral),
             eye: point.(eye),
             up: ClaspedSections.vector(up, chart),
             wheel: point.(wheel.projected),
             zeroeth: PublicSituationMachineTurnZero.Architecture.Bearingings.zeroeth(chart)
           }}
        end),
      targets:
        Enum.map(@targets, fn {id, label} ->
          target = Map.get_lazy(points, id, fn -> TheatreStanding.referent(id) end)
          %{id: id, label: label, target: target, bearing: bearing(eye, target)}
        end),
      string_offices: AtRestRibbonRegistration.offices(),
      tenth: tenth(),
      course_sample: sample(),
      effect: :none
    }
  end

  defp unrolling(ground, monitor, world) do
    [_, _, z] = monitor["center"]
    [x, y, _] = ground
    through_plane = [x, y, z]
    endpoint = add(through_plane, [0, 0, 1])

    %{
      start: ground,
      monitor_plane: through_plane,
      floor_trial: endpoint,
      registered_plane_hit:
        ProjectioningManifold.finite_incidence(monitor["corners"], ground, sub(endpoint, ground)),
      opaque_monitor_hit: ProjectioningManifold.monitor_between(ground, endpoint),
      floor_supported: foot_inside?(endpoint, world["eight"]),
      source: "Rugging instruction · Groundward native Floor and reliable Monitor face",
      mounted_join: nil
    }
  end

  defp wheel(perch, eye) do
    column = ProjectioningLaw.steering_column("A")
    [center | _] = column.endpoints
    parent = Computatorium.reference().perch
    [x, y, z] = center
    front = parent |> hd() |> List.last()
    projected = [x, y, front]
    ray = [0, 0, 1]
    cut = fn face -> ProjectioningManifold.finite_incidence(face, center, ray) end

    rim =
      for step <- 0..31 do
        angle = step * :math.pi() / 16
        offset = [column.bore_radius * :math.cos(angle), column.bore_radius * :math.sin(angle), 0]
        add(center, offset)
      end

    rim_count = fn face ->
      Enum.count(
        rim,
        &match?(%{inside: true}, ProjectioningManifold.finite_incidence(face, &1, ray))
      )
    end

    %{
      source: column.source,
      center: center,
      projected: projected,
      radius: column.bore_radius,
      inverse: sub(projected, [0, 0, front - z]),
      parent_normal: ProjectioningManifold.finite_basis(parent).normal,
      parent_corners: parent,
      parent_hit: cut.(parent),
      parent_rim_hits: rim_count.(parent),
      readable: %{
        id: perch.readable.id,
        corners: perch.readable.corners,
        hit: cut.(perch.readable.corners),
        rim_hits: rim_count.(perch.readable.corners)
      },
      openings:
        Enum.map(perch.aperture, &%{corners: &1, hit: cut.(&1), rim_hits: rim_count.(&1)}),
      eye: eye,
      mount: column.mount,
      outgoing_course: nil
    }
  end

  defp upright_clipping(landing, parent, readable) do
    [x, y, z] = landing.center
    cut = parent |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
    flat_bottom = readable |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
    half_chord = :math.sqrt(landing.radius * landing.radius - (cut - y) ** 2)
    upper = y + landing.radius
    lower = y - landing.radius

    %{
      parent_lower_hits: [[x - half_chord, cut, z], [x + half_chord, cut, z]],
      below_parent: cut - lower,
      below_flat: flat_bottom - upper
    }
  end

  defp tenth do
    four = [[0, 0], [4, 0], [4, 4], [0, 4]]
    reverse = fn [x, y] -> [8 - x, 4 - y] end
    other = Enum.map(four, reverse)

    %{
      four: four,
      fixed: [4, 2],
      reciprocal: other,
      returned: Enum.map(other, reverse),
      mounted_seam: nil
    }
  end

  defp circle_cuts(center, radius, closed) do
    for [a, b] <- Enum.chunk_every(closed, 2, 1, :discard),
        d = sub(b, a),
        v = sub(a, center),
        length_squared = dot(d, d),
        length_squared > 0,
        projection = dot(v, d),
        discriminant = projection * projection - length_squared * (dot(v, v) - radius * radius),
        discriminant >= 0,
        root <- circle_roots(discriminant),
        portion = (root - projection) / length_squared,
        portion >= 0 and portion <= 1 do
      %{edge: [a, b], parameter: portion, point: add(a, scale(d, portion))}
    end
  end

  defp circle_roots(discriminant) when discriminant == 0, do: [0]

  defp circle_roots(discriminant) do
    root = :math.sqrt(discriminant)
    [-root, root]
  end

  defp body(sacral, seat, eye, ground, world) do
    [table, cob] = AtRestBodilySection.read().chord
    up = [0, 1, 0]
    offset = sub(sacral, seat)
    axial = [0, Enum.at(offset, 1), 0]
    radial = sub(offset, axial)
    pivot = add(seat, axial)
    stock = Map.take(world["stock"], ~w(cb:seat cb:seat-back cb:square-axle))

    orbit =
      for step <- 0..4 do
        angle = step * :math.pi() / 2
        point = add(pivot, RoomRibbon.rotate(radial, up, angle))
        inverse = add(pivot, RoomRibbon.rotate(sub(point, pivot), up, -angle))

        %{
          quarter: step,
          point: point,
          inverse: inverse,
          residual: norm(sub(inverse, sacral)),
          stock: for({id, %{"bounds" => bounds}} <- stock, foot_inside?(point, bounds), do: id)
        }
      end

    %{
      identity: "bodily-cob",
      ground: ground,
      seat: seat,
      eye: eye,
      sacral: sacral,
      orbit: orbit,
      radius: norm(radial),
      diameter: 2 * norm(radial),
      table: table,
      table_up: cob,
      finished_table: TheatreStanding.referent("table"),
      seated_mount: nil
    }
  end

  defp computer_clearance({:ok, file}, ground, radius) do
    points = Enum.concat(file["things"]["rp-computer"]["paths"])
    lowest = points |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
    [_, ground_y, _] = ground

    maximum =
      points
      |> Enum.map(fn [x, _, z] -> norm(sub([x, ground_y, z], ground)) end)
      |> Enum.max()

    %{
      source: "configurationings.json#/things/rp-computer/paths",
      lowest_y: lowest,
      projected_maximum: maximum,
      rim_clearance: radius - maximum
    }
  end

  defp computer_clearance(_, _, _), do: nil

  defp eye_bar([x, y, z] = eye, monitor, world, {:ok, filed}) do
    [_, _, monitor_z] = monitor["center"]
    [[_, _, stock_z], _] = world["stock"]["cb:monitor"]["bounds"]
    at_monitor = [x, y, monitor_z]
    at_stock = [x, y, stock_z]
    half_width = filed["optical"]["barLength"] / 2
    [left, right] = ordered = [[x - half_width, y, z], [x + half_width, y, z]]

    head =
      RibbonSection.head(AtRestRibbonRegistration.crossing("A").point, nil)["needle"]["point"]

    run = sub(right, left)
    at_head = dot(sub(head, left), run) / dot(run, run)
    nearest = add(left, scale(run, min(1, max(0, at_head))))

    %{
      head: head,
      eye: eye,
      from_monitor: at_monitor,
      from_stock: at_stock,
      offset: sub(eye, at_monitor),
      stock_offset: sub(eye, at_stock),
      ordered_bar: ordered,
      finite_head_miss: norm(sub(head, nearest)),
      source: "Reliable Monitor, native stock, Eighteenth bar width and prepared Ribbon Head",
      mounted_ribbon_joint: nil
    }
  end

  defp eye_bar(_, _, _, _), do: nil

  defp wall do
    [u, v, n] = Enum.map(~w(u v n), &Map.fetch!(@wall, &1))

    %{
      source: @wall_path <> "#/exchange/longhouse",
      center: @wall["origin"],
      ordered_four: @wall["points"],
      gallery: [u, v, n],
      restep: [scale(u, -1), v, scale(n, -1)],
      mounting: nil
    }
  end

  defp sample do
    samples = @course["samples"] || @course["course"]
    if is_list(samples), do: Map.take(Enum.at(samples, 33) || %{}, ~w(point tangent up bank))
  end

  defp square(id), do: Enum.find(CardRelationings.source()["squares"], &(&1["id"] == id))
  defp mid(a, b), do: scale(add(a, b), 0.5)

  defp planar_error(points, ground, upright, transform) do
    Enum.map(points, fn point ->
      [x, y, _] = sub(transform.(point), upright)
      norm(sub(point, add(ground, [x, 0, -y])))
    end)
    |> Enum.max()
  end

  defp foot_inside?(p, [min, max]) do
    Enum.zip([p, min, max]) |> Enum.all?(fn {v, a, b} -> v >= a - 1.0e-9 and v <= b + 1.0e-9 end)
  end

  defp bearing(eye, target) do
    [x, y, z] = unit(sub(target, eye))
    %{degrees: :math.atan2(x, -z) * 180 / :math.pi(), up: y}
  end
end
