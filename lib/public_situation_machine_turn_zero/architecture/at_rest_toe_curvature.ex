defmodule PublicSituationMachineTurnZero.Architecture.AtRestToeCurvature do
  @moduledoc "An addressed Toe, carriage and seated projection comparison with a reversible COB read."

  alias PublicSituationMachineTurnZero.Architecture.{
    CagingPassage,
    CardMotor,
    CardRelationings,
    NinthPerch,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.JanusiteInheritance

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "9dce8fef43af70b9d41132f4bdeb57733702e27a"
  @source "JanusiteInheritance.model/1 · SnailBody.arc_frame/1 · historical ROOM"
  @tolerance 1.0e-9

  def read(tuple, reading) do
    chart = tuple.chart
    point = &CardRelationings.point(&1, chart)
    workshop = CagingPassage.specimen()
    perch = NinthPerch.read()
    eye = tuple.four_points.upper.native["eye"]["origin"]
    screen = tuple.curved_leaves.references.screen
    perch_face = Enum.map(perch.readable.corners, point)
    seat = perch.groundward.seat
    [[seat_left, _, _], _] = perch.protected.boxes["cb:seat"]
    [_, seat_y, seat_z] = seat
    glass = CardMotor.native_subject(%{"object" => "glass"})

    projection = %{
      eye: eye,
      perch: perch_face,
      screen: screen.corners,
      wrong_origin: point.(perch.origin)
    }

    %{
      authority: @authority,
      chart: chart,
      turn: tuple.state.turn,
      build: tuple.state.build,
      source: @source,
      seat: point.(seat),
      shared: %{
        id: workshop.source_line.id,
        road: Enum.map(workshop.source_line.points, point),
        cob_same_line: workshop.cob_course.points == workshop.source_line.points,
        guiding_rail: Enum.map(workshop.guide_rail, point),
        incoming_rail: Enum.map(workshop.inheritance.inaugural_xt.points, point),
        glass: Enum.map(glass["paths"], fn path -> Enum.map(path, point) end),
        crossing: workshop.crossing.id,
        road_width: workshop.road.top_to_bottom,
        road_thickness: workshop.road.thickness,
        physical_rail_join: nil
      },
      letters: Enum.map(workshop.letters, &letter(&1, workshop, point, projection)),
      cob: %{
        alongside: point.([seat_left, seat_y, seat_z]),
        alongside_source: "source-world.json#/stock/cb:seat/bounds · seat-side PRETEND reference",
        mounted_return: nil
      },
      authored: reading.caging_passage.authored,
      doll: %{
        source: tuple.airiness_doll.up.support_source,
        housing: tuple.airiness_doll.up.boundary |> List.last(),
        direct_miss: tuple.airiness_doll.up.direct_cut,
        transform: nil
      },
      references: %{
        framing: Map.take(tuple.cubical.cubical, [:source, :center, :edge, :basis]),
        invariant_here: reading.sixth_to.xt_to_xt,
        gauge: tuple.airiness_doll.gauge.source,
        mixing: "NeedleMixingRegarding.read/3 · separate XT and YT mixing references",
        ink: "Toy Kit Movements 13–15 · Quilling and Inkwell",
        floor_ground: "AtRestScene · source-world.json#/six · Groundward base and SIXTH",
        flat: "NinthPerch.read/0 · finite NINTH readable flat",
        screen: screen.source
      },
      independent_light: :closure_withdrawn
    }
  end

  defp letter(letter, workshop, point, projection) do
    [leading, trailing] = letter.toes
    addresses = [leading.address, letter.address, trailing.address]
    carriage = letter.carriage
    curve = Enum.map(addresses, &JanusiteInheritance.sample(&1, "source", workshop.offset).point)

    flat =
      for {address, across} <- [
            {leading.address, -0.5},
            {trailing.address, -0.5},
            {letter.address, 0.35}
          ] do
        sample = JanusiteInheritance.sample(address, "flat", workshop.offset)
        add(sample.point, scale(sample.across, across))
      end

    [a, b, c] = curve
    x = sub(b, a)
    y = sub(c, b)
    axis = sub(trailing.point, leading.point)
    angle = :math.atan2(dot(cross(x, y), carriage.across), dot(x, y))
    orient = fn v -> sub(point.(v), point.([0, 0, 0])) end

    toe_rows =
      for toe <- letter.toes do
        candidate = JanusiteInheritance.sample(toe.address, "source", workshop.offset)
        reconstructed = add(candidate.point, scale(candidate.across, -0.5))

        %{
          office: toe.id,
          address: toe.address,
          attached_reference: point.(toe.point),
          rail_edge_residual: norm(sub(toe.point, reconstructed))
        }
      end

    [_, _, crown] = letter.wedge.points
    chord = unit(axis)
    crown_offset = sub(crown, leading.point)
    axial = scale(chord, dot(chord, crown_offset))
    radial = sub(crown_offset, axial)
    quarter = add(leading.point, add(axial, cross(chord, radial)))

    material = Enum.map(letter.wedge.points, point)
    signed_curve = Enum.map(curve, point)
    guide = Enum.map(letter.loop.points, point)

    %{
      identity: letter.id,
      material_id: letter.wedge.material_id,
      glyph: letter.letter,
      address: letter.address,
      toes: toe_rows,
      toe_spacing: norm(axis),
      oriented_toe_axis: orient.(unit(axis)),
      centerline: signed_curve,
      signed_turn_per_extent: angle / ((norm(x) + norm(y)) / 2),
      reverse_turn_per_extent: -angle / ((norm(x) + norm(y)) / 2),
      frame: %{
        origin: point.(carriage.point),
        tangent: orient.(carriage.tangent),
        transverse: orient.(carriage.across),
        normal: orient.(carriage.normal),
        guide_offset: 0.75,
        guide_axis_perpendicular_residual: abs(dot(carriage.across, carriage.tangent))
      },
      guide: %{points: guide, stitch: letter.loop.stitch},
      material: material,
      allocation: workshop.road.top_to_bottom,
      flat: flat,
      projection: %{
        fixed_eye: project(material, signed_curve, flat, projection.eye, projection.perch),
        changed_receiver:
          project(material, signed_curve, flat, projection.eye, projection.screen),
        substituted_origin:
          project(material, signed_curve, flat, projection.wrong_origin, projection.perch)
      },
      without_guide: %{
        unchanged_toes: 2,
        quarter_turn_crown: point.(quarter),
        crown_displacement: norm(sub(quarter, crown))
      },
      mounting: nil
    }
  end

  defp project(material, curve, flat, eye, face) do
    cut = fn measured ->
      case ProjectioningManifold.incidence(face, eye, sub(measured, eye)) do
        nil -> nil
        hit -> Map.take(hit, [:point, :uv, :parameter, :inside])
      end
    end

    image = Enum.map(material, cut)
    trace = Enum.map(curve, cut)
    [a, b, _, d] = face
    size = [norm(sub(b, a)), norm(sub(d, a))]
    scaled = fn %{uv: uv} -> Enum.zip_with(uv, size, &Kernel.*/2) end

    %{
      origin: eye,
      receiver: face,
      material: image,
      curve: trace,
      curvature_residual: chord_residual(trace, scaled),
      flat_shape_residual: shape_residual(image, flat, scaled),
      registered_material_to_flat: nil
    }
  end

  defp chord_residual([%{} = first, %{} = middle, %{} = last], scaled) do
    a = scaled.(first)
    m = scaled.(middle)
    b = scaled.(last)
    axis = sub(b, a)
    local = sub(m, a)
    if norm(axis) > @tolerance, do: norm(sub(local, scale(unit(axis), dot(local, unit(axis)))))
  end

  defp chord_residual(_, _), do: nil

  # A ratio is independent of detector magnification and translation. The
  # third vertex retains both length ratios so a line fit cannot hide shear.
  defp shape_residual([%{} = a, %{} = b, %{} = c], flat, scaled) do
    with [i, j] <- ratios([scaled.(a), scaled.(b), scaled.(c)]),
         [m, n] <- ratios(flat) do
      norm([i - m, j - n])
    end
  end

  defp shape_residual(_, _, _), do: nil

  defp ratios([a, b, c]) do
    base = norm(sub(b, a))
    if base > @tolerance, do: [norm(sub(c, a)) / base, norm(sub(c, b)) / base]
  end
end
