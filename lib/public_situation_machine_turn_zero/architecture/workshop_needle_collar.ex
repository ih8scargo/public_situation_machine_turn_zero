defmodule PublicSituationMachineTurnZero.Architecture.WorkshopNeedleCollar do
  @moduledoc "Signed Workshop comparisons and the first finite dependency in the conjoint material course."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFitment,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ConjointZero,
    InauguralComingAboard,
    SeatEqualization,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @inspection "../../../docs/architecture/inspectioning/one-working-machine/"
  @motor Path.expand(@inspection <> "motor-witness.json", __DIR__)
  @operating Path.expand(@inspection <> "operating-witness.json", __DIR__)
  @external_resource @motor
  @external_resource @operating

  @body @motor |> File.read!() |> Jason.decode!() |> Map.fetch!("composition")
  @stock @operating |> File.read!() |> Jason.decode!() |> Map.fetch!("assembly")
  @appointment "THIS ONE CONSTITUTIONING HUMAN–MACHINE PIECE"
  @resolutioned 35.264389683
  @prepared 45
  @fitment_authority "3139a57d7fb2c8dc515a17e4caffca5251b5becf"
  @tolerance 1.0e-9

  def read(cards, chart, needle) when chart in ["A", "B"] do
    seat = SeatEqualization.read(cards)
    [from, toward] = needle.chains.needle.path
    axis = needle.chains.needle.axis

    %{
      attachment: @appointment,
      chart: chart,
      cushion:
        Map.merge(needle.cushion, %{
          seat_taken: seat["taken"],
          occupied_travel: seat["airCourse"]["occupiedDisplacement"],
          transmission_ratio: seat["airCourse"]["transmissionRatio"],
          actual_transmission: seat["physicalTransmission"],
          loaded_center: nil,
          signed_loaded_axis: nil,
          comparisons: [
            comparison("Posterior at Cushion–Pan face", @body["contact"], from, toward, chart),
            comparison("Sacral PITTONING", @body["sacral"], from, toward, chart),
            comparison("Groundward axis foot", needle.origin.groundward, from, toward, chart)
          ]
        }),
      directed_extent: %{
        source: "Seat Cushion · paired HALF–HALF and elected ONE",
        basis: "Relative to the actual C when qualified",
        half: 0.5,
        plus: [scale(axis, -0.5), scale(axis, 0.5)],
        minus: [scale(axis, 0.5), scale(axis, -0.5)],
        one: norm(axis),
        loaded_center: nil
      },
      xt: %{
        first: needle.origin.first_xt,
        second: needle.origin.second_xt,
        mounted_joint: nil
      },
      cloth: %{
        source: "36513dcbb711cfb1cc5e28350d520916e5252a44",
        prepared_elevation: @prepared,
        appointed_seventh_elevation: @resolutioned,
        signed_elevation_difference: @resolutioned - @prepared,
        ordered_purchases: [1, 2, 3, 4],
        width_and_height: [0.96, 0.22],
        loaded_deformation: nil
      },
      approach: %{
        source: "operating-witness.json#/assembly/footings/0–1",
        comparisons:
          Enum.map(Enum.take(@stock["footings"], 2), fn stock ->
            %{
              source: stock["section"],
              center: CardRelationings.point(stock["contact"], chart),
              corners: Enum.map(stock["platform"], &CardRelationings.point(&1, chart)),
              phase: stock["phase"],
              prepared_margin: stock["footprintMargin"],
              supported_receiver: nil
            }
          end),
        first_bump: nil,
        wall: "RE-STEPPING Wall",
        reciprocal_office: "RE-STOMPING",
        terminal_wall_camera: nil
      },
      purchasing: AtRestFitment.read(@stock, seat["airCourse"], chart),
      active_fitment: fitment(seat["airCourse"], needle, chart),
      first_held:
        "Recover the loaded Needle section ON the Seat Cushion, occupied pressure and travel, signed axis and permitted sweep, and both mounted XT faces."
    }
  end

  defp fitment(air, needle, chart) do
    valve = ClaspedSections.valve()
    [[left, _, far], [right, top, near]] = cushion = air["cushionTrial"]
    cushion_face = [[left, top, far], [right, top, far], [right, top, near], [left, top, near]]

    cloth =
      get_in(TraversalingPurchase.medium(), ["machinePiece", "fittings", "sail"])
      |> hd()
      |> Enum.take(4)

    cloth_center = hd(cloth) |> add(Enum.at(cloth, 2)) |> scale(0.5)
    flap = valve.flap.site
    upper = valve.route.toward
    lower = valve.route.origin
    [first | _] = InauguralComingAboard.pockets("ROOMING/01")
    door_side = CardThreshold.pocket_reference(first, [0, 0], "A")["point"]
    [u, v] = first["halfSpans"]

    pocket_face =
      Enum.map(
        [[-u, -v, 0], [u, -v, 0], [u, v, 0], [-u, v, 0]],
        &CardThreshold.resolve(&1, door_side, first["basis"])
      )

    terrestrial = needle.origin.first_xt.filed_terrestrial_comparison
    computer = if terrestrial, do: CardRelationings.native_point(terrestrial, chart)
    foot = needle.origin.groundward
    point = &CardRelationings.point(&1, chart)

    receiver = %{
      cushion: cushion_face,
      cushion_stock: cushion,
      flap: valve.flap.outline,
      pan: valve.native_pan,
      support_pan: air["seatPan"],
      cloth: cloth,
      origins: [lower, flap, upper, cloth_center],
      first_xt: [foot, computer],
      second_xt: door_side,
      second_face: pocket_face
    }

    candidates =
      for {name, [x, _, z]} <- [
            {"Posterior-aligned upper-face sleeve", @body["contact"]},
            {"Sacral-aligned upper-face sleeve", @body["sacral"]}
          ] do
        candidate(name, [x, top, z], receiver, point, chart)
      end

    probe = ConjointZero.cushion_probe(air, TraversalingPurchase.medium())

    third =
      candidate(
        "Conjoint Groundward–sacral upper-face trial",
        probe.point,
        receiver,
        point,
        chart
      )

    signed_probe = %{
      probe
      | point: point.(probe.point),
        grounding_line: Enum.map(probe.grounding_line, point),
        three_native_pittons: Enum.map(probe.three_native_pittons, point),
        projected_support: Enum.map(probe.projected_support, point)
    }

    %{
      authority: @fitment_authority,
      retained_cushion: Enum.map(cushion, point),
      native_mixing: Enum.map(receiver.origins, point),
      cloth_elevation_trials: cloth_elevation_trials(cloth, point),
      candidates: candidates,
      support_phases: support_phases(third, probe, chart),
      support_sections:
        Enum.map(candidates ++ [third], &support_section(&1, probe, cushion_face, chart)),
      conjoint_investigation: %{support: signed_probe, trial: third, elected: nil},
      standing: "Constructed finite trial assemblies · actual loaded qualification held",
      particular_choice:
        "Both source-aligned upper-face sleeves reach the finite Valve. Establish the actual loaded Cushion interface and whether a supported sleeve and sliding Valve coupling may occupy that stock before choosing an attachment.",
      qualified_candidate: nil
    }
  end

  # The support is a comparison at the upper Cushion plane. Containment of
  # the whole oblique section is necessary but cannot issue a mounting.
  defp support_section(trial, probe, cushion, chart) do
    [center, flap] = trial.course.native_shaft
    axis = unit(sub(flap, center))
    radius = trial.stock.probe_radius
    support = probe.projected_support
    signed = &CardRelationings.point(&1, chart)
    restore = &CardRelationings.native_point(&1, chart)
    inverse = fn p -> restore.(signed.(p)) end
    [start, finish] = Enum.map([center, flap], inverse)
    recovered_axis = unit(sub(finish, start))

    faces =
      for {name, boundary} <- [pittons: support, cushion: cushion] do
        margins = section_margins(boundary, center, axis, radius)
        recovered = section_margins(Enum.map(boundary, inverse), start, recovered_axis, radius)
        error = Enum.zip_with(margins, recovered, &abs(&1.clearance - &2.clearance)) |> Enum.max()

        %{
          name: name,
          native: boundary,
          signed: Enum.map(boundary, signed),
          edges: margins,
          inverse_error: error,
          contains: error <= @tolerance and Enum.all?(margins ++ recovered, &(&1.clearance >= 0))
        }
      end

    %{
      name: trial.name,
      faces: faces,
      radius: radius,
      shaft: trial.course.native_shaft,
      signed_axis: trial.stock.axis,
      axis_error: norm(sub(recovered_axis, axis)),
      contained: Enum.all?(faces, & &1.contains) and norm(sub(recovered_axis, axis)) <= @tolerance
    }
  end

  # Bill CR-075. A shared rigid transformation preserves support margins.
  # Carry the pins and plane normal together. Reprojection along world UP
  # after the turn is an adverse control, never an alternative attachment.
  defp support_phases(trial, probe, chart) do
    [center, flap] = trial.course.native_shaft
    radius = trial.stock.probe_radius
    datum = CardRelationings.continuing()["pivot"]
    pivot = CardRelationings.source()["pivot"]

    rotate = fn v, d, sign ->
      RoomRibbon.rotate(v, d["axis"], sign * d["step"] * :math.pi() / 180)
    end

    first = &rotate.(&1, datum["upper"], 1)
    second = &rotate.(&1, datum["lower"], 1)
    ordered = &first.(second.(&1))
    reversed = &second.(first.(&1))
    undo = fn v -> rotate.(rotate.(v, datum["upper"], -1), datum["lower"], -1) end
    turn = fn p, f -> add(pivot, f.(sub(p, pivot))) end
    point = &CardRelationings.point(&1, chart)
    up = [0, 1, 0]
    centroid = scale(Enum.reduce(probe.projected_support, &add/2), 1 / 3)

    phases =
      for {phase, motion} <- [{:over, first}, {:around, ordered}] do
        carry = &turn.(&1, motion)
        moved = carry.(center)
        axis = motion.(unit(sub(flap, center)))
        normal = motion.(up)
        face = Enum.map(probe.projected_support, carry)

        vertical =
          for pin <- probe.three_native_pittons do
            p = carry.(pin)
            add(p, scale(up, dot(sub(hd(face), p), normal) / dot(up, normal)))
          end

        signed_axis = ClaspedSections.vector(axis, chart)

        margins = fn boundary, c ->
          section_margins(Enum.map(boundary, point), point.(c), signed_axis, radius)
          |> Enum.map(& &1.clearance)
        end

        %{
          phase: phase,
          center: point.(moved),
          normal: ClaspedSections.vector(normal, chart),
          axis: signed_axis,
          carried: margins.(face, moved),
          vertical_control: margins.(vertical, moved),
          centroid_control: margins.(face, carry.(centroid)),
          native: face,
          shaft: [moved, carry.(flap)]
        }
      end

    errors =
      for p <- [center, flap | probe.projected_support] do
        restored = CardRelationings.native_point(point.(turn.(p, ordered)), chart)
        norm(sub(turn.(restored, undo), p))
      end

    %{
      source: "CR-075 · 666ea076 · shared sacral control",
      chart: chart,
      phases: phases,
      order_difference: norm(sub(turn.(center, ordered), turn.(center, reversed))),
      inverse: Enum.max(errors)
    }
  end

  defp section_margins([a, b, c | _] = outline, center, axis, radius) do
    normal = unit(cross(sub(b, a), sub(c, a)))
    incidence = dot(axis, normal)

    Enum.zip_with(outline, tl(outline) ++ [a], fn from, toward ->
      inward = unit(cross(normal, sub(toward, from)))
      distance = dot(sub(center, from), inward)
      extent = radius * :math.sqrt(1 + :math.pow(dot(axis, inward) / incidence, 2))
      %{inward: inward, distance: distance, extent: extent, clearance: distance - extent}
    end)
  end

  defp candidate(name, center, receiver, point, chart) do
    [lower, flap, upper, cloth] = receiver.origins
    shaft_axis = unit(sub(flap, center))
    shaft_span = norm(sub(flap, center))
    support = finite_face(receiver.cushion, center, shaft_axis)
    entry = finite_face(receiver.flap, flap, shaft_axis)
    cloth_axis = unit(sub(cloth, upper))
    body = [center, flap, upper, cloth]
    # The half-bound probe gives a strict numerical clearance control. Its radius
    # is recomputed from both existing receiving faces and never appoints stock.
    sleeve_radius = min(support.axial_radius_limit, entry.axial_radius_limit)
    radius = sleeve_radius / 2
    route = [lower, flap, upper]
    chart_a = &CardRelationings.native_point(&1, chart)
    cushion_depth = Enum.at(center, 1) - Enum.at(flap, 1)
    collar_section = finite_face(receiver.cloth, cloth, cloth_axis)

    %{
      name: name,
      center: point.(center),
      stock: %{
        ends: Enum.map([center, flap], point),
        axis: ClaspedSections.vector(shaft_axis, chart),
        length: shaft_span,
        probe_radius: radius,
        maximum_radius_from_faces: sleeve_radius,
        expanded_occupied_pan_interval: clip([center, flap], receiver.pan, radius),
        cushion_stock_interval: clip([center, flap], receiver.cushion_stock, 0),
        isolated_sleeve: %{
          axis: Enum.map([center, flap], point),
          bore_radius: sleeve_radius,
          shaft_radius: radius,
          simulated_radial_clearance: sleeve_radius - radius,
          cushion_lateral_edge_margin:
            sleeve_wall([center, flap], receiver.cushion_stock) - sleeve_radius,
          installed: nil
        },
        occupied_pan_centerline: clip([center, flap], receiver.pan, 0),
        support_pan_centerline: clip([center, flap], receiver.support_pan, 0)
      },
      cushion: support,
      valve: entry,
      reverse_cushion: finite_face(receiver.cushion, center, scale(shaft_axis, -1)),
      reverse_valve: finite_face(receiver.flap, flap, scale(shaft_axis, -1)),
      course: %{
        forward: Enum.map(body, point),
        reverse: Enum.map(Enum.reverse(body), point),
        native_path: body,
        native_shaft: [center, flap],
        return_requires_sliding_connection: true
      },
      signed_inverse_residual:
        body |> Enum.map(&norm(sub(&1, chart_a.(point.(&1))))) |> Enum.max(),
      mixing: %{
        path: Enum.map(route, point),
        reverse: Enum.map(Enum.reverse(route), point),
        lower: norm(sub(flap, lower)),
        upper: norm(sub(upper, flap))
      },
      collar: %{
        span: norm(sub(cloth, upper)),
        path: Enum.map([upper, cloth], point),
        reverse: Enum.map([cloth, upper], point),
        cloth_contact: collar_section,
        reverse_cloth_contact: finite_face(receiver.cloth, cloth, scale(cloth_axis, -1)),
        continued_axis: ClaspedSections.vector(cloth_axis, chart),
        turn_from_mixing:
          :math.acos(max(-1, min(1, dot(unit(sub(upper, flap)), cloth_axis)))) * 180 / :math.pi(),
        actual_loaded_contact: nil
      },
      first_xt: xt(receiver.first_xt, body, point),
      first_xt_axis: first_xt_axis(receiver.first_xt, body, point),
      second_xt: xt([receiver.second_xt], body, point),
      second_xt_face: second_xt_face(receiver.second_xt, receiver.second_face, body, point),
      down: for(fraction <- [0, 0.25, 0.5], do: down(center, flap, cushion_depth * fraction)),
      sweep:
        for(
          degrees <- [-45, -2, -1, 0, 1, 2, 45],
          do: sweep(center, flap, receiver.flap, degrees, chart)
        ),
      material_pressure: nil,
      qualified: false
    }
  end

  # For a circular shaft at oblique incidence, constrain the ellipse at the
  # finite face by its support function in each in-plane edge normal.
  defp finite_face([a, b, _c, d] = face, site, axis) do
    normal = unit(cross(sub(b, a), sub(d, a)))
    coefficient = dot(axis, normal)

    supports =
      face
      |> Enum.zip(tl(face) ++ [a])
      |> Enum.map(fn {from, toward} ->
        inward = unit(cross(normal, sub(toward, from)))
        distance = dot(sub(site, from), inward)
        ellipsoid = :math.sqrt(1 + :math.pow(dot(axis, inward) / coefficient, 2))
        {distance, distance / ellipsoid}
      end)

    %{
      incidence: coefficient,
      edge_margin: supports |> Enum.map(&elem(&1, 0)) |> Enum.min(),
      axial_radius_limit: supports |> Enum.map(&elem(&1, 1)) |> Enum.min()
    }
  end

  @doc "Replay the two existing rigid rail controls in the supplied Cloth frame."
  def cloth_elevation_trials([first, second, third, fourth] = cloth, point) do
    delta = @resolutioned - @prepared

    for {office, from, toward} <- [
          {"Lower numbered purchases /1 → /3 held", first, second},
          {"Upper numbered purchases /2 → /4 held", fourth, third}
        ] do
      axis = unit(sub(toward, from))

      moved =
        Enum.map(cloth, fn vertex ->
          add(from, RoomRibbon.rotate(sub(vertex, from), axis, delta * :math.pi() / 180))
        end)

      restored =
        Enum.map(moved, fn vertex ->
          add(from, RoomRibbon.rotate(sub(vertex, from), axis, -delta * :math.pi() / 180))
        end)

      %{
        source: office,
        prepared_elevation: @prepared,
        appointed_seventh_elevation: @resolutioned,
        elevation_difference: delta,
        axis_points: Enum.map([from, toward], point),
        corners_before: Enum.map(cloth, point),
        corners_after: Enum.map(moved, point),
        native_to_numbered: [1, 3, 4, 2],
        nodal_displacements: Enum.zip_with(cloth, moved, &norm(sub(&2, &1))),
        inverse_residual: Enum.zip_with(cloth, restored, &norm(sub(&2, &1))) |> Enum.max(),
        loaded_deformation: nil
      }
    end
  end

  defp first_xt_axis([foot, computer], body, point) when is_list(computer) do
    {from, toward} =
      body
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.flat_map(fn [a, b] ->
        [
          {foot, nearest(foot, a, b)},
          {computer, nearest(computer, a, b)},
          {nearest(a, foot, computer), a},
          {nearest(b, foot, computer), b}
        ] ++
          interior_pair(foot, computer, a, b)
      end)
      |> Enum.min_by(fn {a, b} -> norm(sub(b, a)) end)

    %{
      native_axis: Enum.map([foot, computer], point),
      closest_pair: Enum.map([from, toward], point),
      finite_lateral_gap: norm(sub(toward, from)),
      mounted: nil
    }
  end

  defp first_xt_axis(_, _, _), do: nil

  defp interior_pair(first, second, third, fourth) do
    u = sub(second, first)
    v = sub(fourth, third)
    w = sub(first, third)
    a = dot(u, u)
    b = dot(u, v)
    c = dot(v, v)
    d = dot(u, w)
    e = dot(v, w)
    determinant = a * c - b * b

    if determinant > @tolerance do
      s = (b * e - c * d) / determinant
      t = (a * e - b * d) / determinant

      if s >= 0 and s <= 1 and t >= 0 and t <= 1,
        do: [{add(first, scale(u, s)), add(third, scale(v, t))}],
        else: []
    else
      []
    end
  end

  defp second_xt_face(anchor, square, body, point) do
    {station, span} = nearest_course(anchor, body)
    axis = unit(sub(anchor, station))

    %{
      ordered_face: Enum.map(square, point),
      tie: Enum.map([station, anchor], point),
      span: span,
      contact: finite_face(square, anchor, axis),
      reverse_contact: finite_face(square, anchor, scale(axis, -1)),
      mounted: nil
    }
  end

  defp down(center, flap, travel) do
    translated = add(center, [0, -travel, 0])
    length = norm(sub(flap, translated))

    %{
      vertical_input: -travel,
      candidate_span: length,
      required_axial_change: length - norm(sub(flap, center))
    }
  end

  defp sweep(center, flap, outline, degrees, chart) do
    vector = RoomRibbon.rotate(sub(flap, center), [1, 0, 0], degrees * :math.pi() / 180)
    hit = ClaspedSections.incidence(outline, center, unit(vector), chart)
    distance = hit["parameter"]

    %{
      degrees_about_native_xt: degrees,
      endpoint_separation: norm(sub(add(center, vector), flap)),
      finite_reach: hit["forwardInsideSection"] && distance <= norm(vector) + @tolerance
    }
  end

  defp xt(anchors, body, point) do
    for anchor <- anchors, is_list(anchor) do
      {station, gap} = nearest_course(anchor, body)

      %{
        anchor: point.(anchor),
        nearest_station: point.(station),
        finite_tie_span: gap,
        mounted_face: nil
      }
    end
  end

  defp nearest_course(anchor, body) do
    body
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [from, toward] ->
      closest = nearest(anchor, from, toward)
      {closest, norm(sub(anchor, closest))}
    end)
    |> Enum.min_by(&elem(&1, 1))
  end

  defp nearest(point, from, toward) do
    direction = sub(toward, from)
    t = dot(sub(point, from), direction) / dot(direction, direction)
    add(from, scale(direction, min(1, max(t, 0))))
  end

  defp sleeve_wall(points, [[left, _, far], [right, _, near]]) do
    points
    |> Enum.flat_map(fn [x, _, z] -> [x - left, right - x, z - far, near - z] end)
    |> Enum.min()
  end

  defp clip([first, second], [lower, upper], radius) do
    sub(second, first)
    |> Enum.zip(first)
    |> Enum.zip(Enum.zip(lower, upper))
    |> Enum.reduce_while([0, 1], fn {{d, start}, {low, high}}, [enter, exit] ->
      low = low - radius
      high = high + radius

      if abs(d) < @tolerance do
        if start >= low and start <= high, do: {:cont, [enter, exit]}, else: {:halt, nil}
      else
        [near, far] = Enum.sort([(low - start) / d, (high - start) / d])
        limit = [max(enter, near), min(exit, far)]
        if hd(limit) <= List.last(limit), do: {:cont, limit}, else: {:halt, nil}
      end
    end)
  end

  defp comparison(office, native_point, first, second, chart) do
    {start, finish} =
      Enum.min_max_by([first, second], &Enum.at(CardRelationings.native_point(&1, chart), 1))

    vector = sub(finish, start)
    point = CardRelationings.point(native_point, chart)
    t = dot(sub(point, start), vector) / dot(vector, vector)
    projected = add(start, scale(vector, t))
    nearest_finite = add(start, scale(vector, min(1, max(0, t))))

    %{
      office: office,
      point: point,
      axis_parameter: t,
      axis_miss: norm(sub(point, projected)),
      segment_miss: norm(sub(point, nearest_finite)),
      finite_contact: t >= 0 and t <= 1 and norm(sub(point, projected)) <= 1.0e-9
    }
  end
end
