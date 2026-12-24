defmodule PublicSituationMachineTurnZero.Architecture.AtRestCubicalRegarding do
  @moduledoc "The appointed .04 PRETEND section in the continuing Groundward Regard."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    CardRelationings,
    CardThreshold,
    Computatorium,
    ProjectioningManifold,
    TwoZeroLocalities
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @authority "05df8bddcdb6c131722cb737a915db6b8136f21c"
  @labels ~w(U V NORMAL)

  def read(reading, tuple) do
    chart = tuple.chart
    frame = tuple.center.frames.machine
    [exact, sensitivity] = Enum.at(reading.seam_regarding.plates, 6).evidence.cubes
    solid = cubical(exact, frame, chart)
    directional = paired_faces(solid)
    crossing = quadrangling(reading.placed_inscriptions.crossing)
    collar = collar(reading.collar)
    wing = wings(reading.oag_regarding, tuple.chart)
    groundward = groundward(reading.groundward, reading.computing[:real_real], tuple.state)

    addresses = [
      %{place: "REAL REAL Terrestrial Computer", source: groundward.computer.source},
      %{place: "Groundward Folder File", source: groundward.source},
      %{place: "Grounded HERE CENTER", source: frame.source},
      %{place: ".04 CUBICAL", source: solid.source},
      %{place: "Cup and Collar", source: collar.source},
      %{place: "Lawful Quadrangling", source: crossing.source},
      %{place: "CUBICAL Letter Cage", source: tuple.caging.source},
      %{place: "Bunting", source: tuple.center.bunting.placed_source}
    ]

    %{
      authority: @authority,
      chart: chart,
      center: frame.origin,
      seated_datum: tuple.center.frames.seated.origin,
      lower_zero: tuple.zeros.lower,
      cubical: solid,
      comparisons: directional,
      collar: collar,
      wings: wing,
      crossing: crossing,
      groundward: groundward,
      segmentationing: %{
        from_under: addresses,
        reverse: Enum.reverse(addresses),
        glyph_intervals: tuple.caging.glyph_intervals,
        bunting_glyphs: Enum.map(tuple.center.bunting.letters, & &1.id),
        bound_course: nil,
        authorized_file_continuity: nil
      },
      stock: %{
        source: reading.seam_regarding.authority,
        ribbon_thickness: Enum.at(reading.seam_regarding.plates, 9).evidence.thickness,
        table_thickness:
          Enum.at(reading.seam_regarding.plates, 12).evidence.table.dimensions |> Enum.at(1),
        open_axial: 0.015,
        full_edge_excess: exact.edge - 0.015,
        monitor_reference: exact.depth,
        half_edge_sensitivity: Map.take(sensitivity, [:edge, :signed_offsets, :depth]),
        actual_passage: nil
      },
      controls: %{
        off_center: plane_control(frame, 0.10),
        groundward_margin: plane_control(frame, 2.05),
        mounted_axis: nil
      },
      motor_advanced: false
    }
  end

  defp cubical(reference, frame, chart) do
    local =
      Enum.map(reference.vertices, &CardThreshold.chart(&1, reference.center, reference.basis))

    signed = Enum.map(local, &CardThreshold.resolve(&1, frame.origin, frame.axes))

    faces =
      for {face, index} <- Enum.with_index(reference.faces, 1) do
        normal = CardThreshold.chart(face.normal, [0, 0, 0], reference.basis)

        %{
          id: index,
          order: face.order,
          corners: Enum.map(face.order, &Enum.at(signed, &1 - 1)),
          normal: CardThreshold.resolve(normal, [0, 0, 0], frame.axes)
        }
      end

    inverse =
      Enum.zip_with(signed, local, fn point, expected ->
        native = CardRelationings.native_point(point, chart)
        a_origin = CardRelationings.native_point(frame.origin, chart)

        a_basis =
          Enum.map(frame.axes, fn axis ->
            sub(CardRelationings.native_point(add(frame.origin, axis), chart), a_origin)
          end)

        norm(sub(CardThreshold.chart(native, a_origin, a_basis), expected))
      end)

    %{
      source:
        "AtRestSeamRegarding.read/1 · full-edge CR-153 face order through the CR-158 Grounded HERE comparison",
      standing: "Elected .04 dimension in PRETEND",
      center: frame.origin,
      basis: frame.axes,
      vertices: signed,
      local_vertices: local,
      faces: faces,
      edge_count: reference.edges,
      edge: reference.edge,
      area: reference.area,
      volume: reference.volume,
      offsets: reference.signed_offsets,
      inverse_residual: Enum.max(inverse),
      actual_fit: nil
    }
  end

  defp paired_faces(solid) do
    for {axis, index} <- Enum.with_index(solid.basis) do
      first = Enum.find(solid.faces, &(dot(&1.normal, axis) < -0.99))
      last = Enum.find(solid.faces, &(dot(&1.normal, axis) > 0.99))
      negative = add(solid.center, scale(axis, -solid.edge))
      positive = add(solid.center, scale(axis, solid.edge))
      transverse = Enum.at(solid.basis, rem(index + 1, 3))
      offset = scale(transverse, solid.edge * 0.525)

      %{
        axis: Enum.at(@labels, index),
        from_face: first.id,
        toward_face: last.id,
        forward: trace([first, last], negative, axis),
        reverse: trace([last, first], positive, scale(axis, -1)),
        wrong_bearing: ProjectioningManifold.incidence(first.corners, negative, transverse),
        offset_trial: trace([first, last], add(negative, offset), axis),
        swapped_order: trace([last, first], negative, axis),
        supported_receiver: nil
      }
    end
  end

  defp trace([first, last], origin, direction) do
    a = ProjectioningManifold.incidence(first.corners, origin, direction)
    b = ProjectioningManifold.incidence(last.corners, origin, direction)

    %{
      origin: origin,
      direction: direction,
      first: a,
      last: b,
      span: norm(sub(b.point, a.point)),
      through: a.inside && b.inside && a.parameter > 0 && b.parameter > a.parameter,
      ordering: b.parameter - a.parameter
    }
  end

  defp plane_control(frame, offset) do
    [east, _, up] = frame.axes
    origin = frame.origin |> add(up) |> add(scale(east, offset))
    hit = ProjectioningManifold.incidence(frame.boundary, origin, scale(up, -1))
    edge = norm(sub(hd(frame.boundary), Enum.at(frame.boundary, 1)))
    %{offset: offset, hit: hit, x_margin: edge / 2 - abs(offset)}
  end

  defp collar(%{"cupToCollar" => cup} = reading) do
    opening = cup["transported"]
    originating = cup["purchases"]
    reverse = cup["recovered"]
    [a, b, _, d] = opening

    %{
      source: "CollarRegistration · " <> cup["cupSource"] <> " → " <> cup["collarSource"],
      from: cup["cup"],
      toward: cup["collar"],
      from_basis: cup["cupBasis"],
      toward_basis: cup["collarBasis"],
      from_purchases: originating,
      toward_purchases: opening,
      returned_purchases: reverse,
      signed_bearing: cup["signedDegrees"],
      native_axis: cup["nativeCollarAxis"],
      extent: [norm(sub(b, a)), norm(sub(d, a))],
      inverse_residual: cup["inverseResidual"],
      ordered_courses: Map.take(reading, ~w(xtToXt xtTowardYt ytTowardYt ytToXt)),
      finite_valve: get_in(reading, ["valve", "nativeThrough"]),
      common_cubical_waist: nil,
      mounted_hourglass: nil
    }
  end

  defp collar(_),
    do: %{source: "CollarRegistration · current signed Cup-to-Collar source unavailable"}

  defp wings(oag, chart) do
    endpoints = Enum.at(oag.studies, 2).evidence.bar.course.endpoints
    geometry = ProjectioningManifold.reliable()
    bar = Enum.map(endpoints, &CardRelationings.native_point(&1, chart))
    reference = %{seam: Computatorium.reference().seam, bar: bar}
    eye = Computatorium.native_world()["eye"]
    face = geometry["monitor"]["corners"]

    for [left, right] <- [[0, 0], [-1, 1], [1, -1]] do
      reading = AtRestOnOn.wall_registration(reference, left, right, face, eye)

      %{
        source: "AtRestOnOn.wall_registration/5 · prepared paired Bar",
        stations: [left, right],
        common: reading.registration.common,
        differential: reading.registration.differential,
        signed_corner_order: Enum.map(reading.corners, &CardRelationings.point(&1, chart)),
        inverse_corner_order: Enum.map(reading.inverse, &CardRelationings.point(&1, chart)),
        inverse_residual: reading.registration.residual,
        finite_cut: signed_cuts(reading.registration.cuts, chart),
        actual_waist: nil
      }
    end
  end

  defp signed_cuts(nil, _chart), do: nil

  defp signed_cuts(cuts, chart) do
    Map.new(cuts, fn {direction, hit} ->
      {direction, if(hit, do: Map.update!(hit, :point, &CardRelationings.point(&1, chart)))}
    end)
  end

  @doc "Return the existing signed SIXTEEN interval circuit."
  def quadrangling(crossing) do
    positions =
      crossing.circuit
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.flat_map(fn [from, toward] ->
        Enum.map(0..3, &add(from, scale(sub(toward, from), &1 / 4)))
      end)
      |> Kernel.++([List.last(crossing.circuit)])

    %{
      source: crossing.source,
      signed_circuit: crossing.circuit,
      directional_offices: crossing.legs,
      squares: crossing.local_squares,
      comparison: "Four equal digital intervals per signed edge",
      positions: Enum.with_index(positions, &%{address: &2, point: &1}),
      intervals: length(positions) - 1,
      mounted_crossing: crossing.installed_crossing
    }
  end

  defp groundward(groundward, computer, standing) do
    file = get_in(groundward, [:file, :descriptor])

    %{
      source: "AtRestLive.conjoint_groundward/1 · Grounding.ordinary_resources/6",
      computer: computer || %{source: "Eighteenth Filing unavailable", point: nil},
      folder: if(groundward.folder, do: Map.take(groundward.folder, ~w(id label))),
      file: if(file, do: Map.take(file, ~w(id label revision))),
      pointer: TwoZeroLocalities.pointer(file),
      standing: Map.take(standing, [:geometry_revision, :turn, :card, :draft, :material]),
      folder_world_point: nil,
      computer_world_point: nil,
      acquired_here: false
    }
  end
end
