defmodule PublicSituationMachineTurnZero.Architecture.EmergingLine do
  @moduledoc "Read-only signed relations for the placed Letter course and the ordinary NINTH reader."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterRegarding,
    AtRestStationRegistration,
    CardRelationings,
    ClaspedSections,
    CubicalFaceRegistration,
    FurnishingSurface,
    HelicalNext,
    InscriptionResolution
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @letters [3, 5, 8, 11, 13, 16, 17, 18, 23, 25]
  @four_i Enum.map([8, 11, 16, 23], &"inscription-letter-#{&1}")
  @subdivisions [2, 4, 8]

  def reference do
    coil = HelicalNext.reference()
    points = Enum.map(coil.roundabout.spatial, & &1.a)
    developed = Enum.zip_with(points, tl(points), &norm(sub(&2, &1))) |> Enum.sum()
    letters = InscriptionResolution.letters()
    count = length(letters)

    prepared =
      Map.new(@subdivisions, fn divisions ->
        rows = InscriptionResolution.transport(points, developed, divisions)
        {divisions, Enum.filter(rows, &(&1["index"] in @letters))}
      end)

    %{
      source: coil.source,
      developed: developed,
      count: count,
      subdivisions: @subdivisions,
      sit: Enum.slice(letters, 9, 9) |> Enum.map_join(& &1["letter"]),
      charts: Map.new(~w(A B), &{&1, chart_read(&1, coil, prepared, developed)}),
      shared_course: %{
        ten: [4, 6],
        reciprocal: [6, 4],
        fixed: 5,
        overlap: [2.40, 6],
        covered: 8.40,
        overlap_extent: 3.60,
        travel: 12,
        reflection_of_four: 4.40,
        supported_accommodation: nil
      },
      tenth: %{
        letter_nine_center: 8.5 / count,
        seam: 9 / count,
        letter_ten_center: 9.5 / count,
        letter_ten_third_quarter: 9.75 / count,
        letter_ten_end: 10 / count,
        half_letter: 0.5 / count,
        normalized_to_native: nil
      },
      mounted_e: nil,
      outgoing_course: nil
    }
  end

  defp chart_read(chart, coil, prepared, developed) do
    signed = &CardRelationings.point(&1, chart)

    rows =
      Map.new(@subdivisions, fn divisions ->
        {divisions, Enum.map(prepared[divisions], &occurrence(&1, chart, developed))}
      end)

    ring = AtRestStationRegistration.ring(chart)
    caging = AtRestCenterRegarding.caging_return(coil, chart)

    %{
      chart: chart,
      pitch: ClaspedSections.vector(coil.next_pitch, chart),
      radius: coil.radius,
      stations: length(coil.roundabout.spatial) - 1,
      fixed_seat: signed.(coil.seat),
      fixed_eye: signed.(coil.eye),
      rows: rows,
      four_i: rows[8] |> Enum.filter(&(&1.letter == "I")) |> four_frame(),
      ring: %{
        source: ring.revision,
        interval_degrees: ring.interval_degrees,
        forward: Enum.take(ring.stations, 7),
        reciprocal: Enum.take(Enum.reverse(ring.stations), 7),
        regions: ring.regions,
        installed_join: ring.physical_join
      },
      u13: caging.u13,
      n18: caging.n18,
      cob: outward(chart),
      first_missing: :signed_material_to_coil_and_receiving_transform
    }
  end

  @doc "Qualify the four distinct signed candidates in their filed occurrence order."
  def four_frame(rows) do
    order = Enum.map(rows, & &1.id)

    with @four_i <- order,
         [a, b, c, d] <- Enum.map(rows, & &1.point),
         winding = cross(sub(b, a), sub(c, a)),
         true <- norm(winding) > @epsilon do
      departure = abs(dot(sub(d, a), unit(winding)))

      %{
        order: order,
        departure: departure,
        tolerance: @epsilon,
        coplanar: departure <= @epsilon,
        repeated_visit: nil
      }
    else
      _ -> %{order: order, refusal: :filed_occurrence_order_or_winding}
    end
  end

  defp occurrence(row, chart, developed) do
    [from, toward] = row["interval"]
    sample = Enum.at(row["samples"], div(length(row["samples"]), 2))
    point = CardRelationings.point(sample["point"], chart)
    cage = InscriptionResolution.transported_cage(row, nil)
    geometry = CubicalFaceRegistration.read(cage, chart)
    basis = Enum.map(cage["native"]["glyph"]["basis"], &ClaspedSections.vector(&1, chart))
    inverse = CardRelationings.native_point(point, chart)

    %{
      id: row["id"],
      letter: row["letter"],
      ordinal: row["index"],
      source: geometry.source,
      interval: [from, toward],
      address: sample["address"],
      developed_address: sample["address"] * developed,
      point: point,
      basis: basis,
      inverse: inverse,
      residual: norm(sub(inverse, sample["point"])),
      face: hd(geometry.faces),
      toes: geometry.toes
    }
  end

  defp outward(chart) do
    five = FurnishingSurface.fifth_projection("A")
    table = ClaspedSections.table("A")
    direction = unit(five.offset)
    signed = &CardRelationings.point(&1, chart)
    from = five.point

    for extent <- [0.01, 0.02] do
      delta = scale(direction, extent)
      [x, y, z] = toward = add(from, delta)
      projection = [x, table.top, z]
      radial = norm(sub(projection, [hd(table.center), table.top, List.last(table.center)]))
      returned = CardRelationings.native_point(signed.(toward), chart) |> sub(delta)

      %{
        source: five.source,
        extent: extent,
        start: signed.(from),
        toward: signed.(toward),
        delta: ClaspedSections.vector(delta, chart),
        up: Enum.at(delta, 1),
        height_above_table_reference: Enum.at(sub(toward, five.table), 1),
        table_face: %{
          point: signed.(projection),
          height: y - table.top,
          radial: radial,
          outer_margin: table.radius - radial,
          inner_margin: radial - table.bore,
          finite: radial >= table.bore and radial <= table.radius
        },
        tangential_extent: norm([hd(delta), 0, List.last(delta)]),
        returned: signed.(returned),
        residual: norm(sub(from, returned)),
        mounted_contact: nil
      }
    end
  end
end
