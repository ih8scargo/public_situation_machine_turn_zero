defmodule PublicSituationMachineTurnZero.Architecture.AtRestCornering do
  @moduledoc "Signed native Cornering and Water Table readback, with separate material qualification."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    AtRestTableGauge,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    GroundwardUpstanding,
    InscriptionResolution,
    ProjectioningLaw,
    ResoundingReadiness,
    ResponsiveApproach,
    SameMaterialSource
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9

  def read(cards, curve, chart, order, turn) do
    table = water_table(chart)
    optics = Computatorium.registration()
    horns = ResoundingReadiness.read(cards)
    receiver = horns.centered_receiver
    valve = ClaspedSections.valve()
    station24 = ClaspedSections.seat_pan(valve.references["Station 24"], chart)["nativeStation24"]
    u13 = ProjectioningLaw.u13(InscriptionResolution.letters())

    %{
      table: table,
      bend: bend(curve, chart, order, table),
      detent:
        Map.merge(GroundwardUpstanding.calibration(), %{
          furnishing: ~w(LARGE MEDIUM LITTLE),
          traversaling: ~w(LITTLE MEDIUM LARGE)
        }),
      motors:
        for reference <- optics.inscriptions,
            reference.id in ~w(xt-to-xt xt-toward-yt yt-toward-yt) do
          Map.update!(reference, :points, &signed(&1, chart))
        end,
      letters: Enum.map(InscriptionResolution.letters(), &Map.take(&1, ~w(id letter word))),
      u13: %{
        id: u13.id,
        source: u13.authority,
        line: signed(u13.zeroeth.line, chart),
        bearing: ClaspedSections.vector(u13.zeroeth.direction, chart),
        station_join: nil
      },
      stationing: %{native_24: station24, same_occurrence_25: nil, same_occurrence_26: nil},
      marks: marks(cards),
      resounding: %{
        presentation: receiver.presentation,
        motion: receiver.motion,
        regarding: receiver.regarding,
        original_cup: CardRelationings.point(receiver.original_cup, chart),
        five: receiver.five,
        seventh: receiver.seventh,
        receiving_axis: horns.twist.receiving_axis,
        regarding_degrees: horns.twist.degrees,
        projectioning_degrees: if(chart == "A", do: 135, else: -135),
        applied: horns.twist.applied,
        receiving:
          Map.take(ResoundingReadiness.cupping(cards, turn), [
            :retained,
            :qualified_resounding,
            :operative_tone,
            :observationing_bell
          ]),
        mounted_cup: horns.twist.supported_cup,
        common_pivot: nil
      }
    }
  end

  def marks(cards) do
    with %{
           binding: %{reservation: reservation, road: %{"interval" => [start, finish]} = road},
           marks: marks
         } <-
           SameMaterialSource.read(cards) do
      span = finish - start
      last = List.last(marks)

      %{
        reservation_source: "SameMaterialSource.read/1 · authenticated /02 receipt",
        count: reservation.extent,
        last: Map.take(last, ~w(identity address)),
        acquired_interval: [start, finish],
        filed_developed: road["developed"],
        next_address: last["address"] + 1,
        required_extent: 1,
        shortfall: max(0, 1 - span),
        condition:
          if(span < 1,
            do: "Acquired interval shorter than ONE EX-TENT",
            else: "Mount the qualified Mark to the actual backward Airplane course"
          ),
        spatial_mark: nil
      }
    end
  end

  def water_table(chart) do
    table = ResponsiveApproach.source()["table"]
    [upper, upper_bore, lower, lower_bore] = table["paths"]
    optics = Computatorium.registration().optics
    normal = unit(sub(hd(upper), hd(lower)))
    normal_signed = ClaspedSections.vector(normal, chart)

    %{
      source: table["filing"],
      support:
        Map.take(AtRestTableGauge.table().support, [:id, :office, :source, :points])
        |> Map.update!(:points, &signed(&1, chart)),
      structural: CardRelationings.point(optics.structural_table, chart),
      finished: CardRelationings.point(optics.finished_table, chart),
      normal: normal_signed,
      thickness: dot(sub(hd(upper), hd(lower)), normal),
      upper: %{
        rim: signed(upper, chart),
        bore: signed(upper_bore, chart),
        plane: CardRelationings.point(hd(upper), chart)
      },
      lower: %{
        rim: signed(lower, chart),
        bore: signed(lower_bore, chart),
        plane: CardRelationings.point(hd(lower), chart)
      },
      flatness: max(flatness(upper, normal), flatness(lower, normal)),
      contact: nil
    }
  end

  def bend(%{approaching: [_, _ | _] = source, held: held} = curve, chart, order, table) do
    ordered = if order == "reverse", do: Enum.reverse(source), else: source
    native = Enum.map(ordered, &CardRelationings.native_point(&1, chart))
    arc = Bearingings.arc(native, chart)
    path = arc["path"]
    segments = Enum.chunk_every(Enum.dedup(path), 2, 1, :discard)

    {corners, _} =
      path
      |> Enum.dedup()
      |> Enum.chunk_every(3, 1, :discard)
      |> Enum.with_index(1)
      |> Enum.map_reduce(0.0, fn {[from, point, toward], index}, developed ->
        distance = developed + norm(sub(point, from))
        entrance = unit(sub(point, from))
        departure = unit(sub(toward, point))
        axis = cross(entrance, departure)

        row = %{
          index: index,
          point: point,
          distance: distance,
          entrance: entrance,
          departure: departure,
          turn_degrees: :math.atan2(norm(axis), dot(entrance, departure)) * 180 / :math.pi(),
          bend_axis: if(norm(axis) > @tolerance, do: unit(axis)),
          signed_table_angle: Bearingings.signed_angle(entrance, departure, table.normal)
        }

        {row, distance}
      end)

    %{
      source: curve.source,
      axis_source: curve.axis_source,
      station: curve.station,
      held: held,
      order: order,
      path: path,
      chord: arc["chord"],
      developed: arc["developed"],
      corners: corners,
      return: Enum.reverse(path),
      topmost_relative_to_planes: %{
        upper: Enum.max(Enum.map(path, &dot(sub(&1, table.upper.plane), table.normal))),
        lower: Enum.max(Enum.map(path, &dot(sub(&1, table.lower.plane), table.normal)))
      },
      cuts:
        for {[from, toward], index} <- Enum.with_index(segments, 1),
            {face, boundary} <- [upper: table.upper, lower: table.lower],
            hit = cut(from, toward, boundary, table.normal) do
          Map.merge(hit, %{segment: index, face: face})
        end,
      inverse: Enum.zip_with(ordered, path, &norm(sub(&1, &2))) |> Enum.max(),
      material_successor: nil
    }
  end

  def bend(_, _, _, _), do: nil

  defp cut(from, toward, boundary, normal) do
    delta = sub(toward, from)
    signed = dot(delta, normal)

    if abs(signed) > @tolerance do
      parameter = dot(sub(boundary.plane, from), normal) / signed

      if parameter >= 0 and parameter <= 1 do
        point = add(from, scale(delta, parameter))
        rim = within?(point, boundary.rim, normal)
        bore = within?(point, boundary.bore, normal)

        %{
          point: point,
          parameter: parameter,
          rim: rim,
          bore: bore,
          finite: rim and not bore,
          direction: if(signed > 0, do: :out, else: :in)
        }
      end
    end
  end

  defp within?(point, closed, normal) do
    ring = Enum.drop(closed, -1)
    center = Enum.zip_with(ring, &(Enum.sum(&1) / length(ring)))

    closed
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.all?(fn [a, b] ->
      edge = sub(b, a)
      inward = dot(cross(edge, sub(center, a)), normal)
      side = dot(cross(edge, sub(point, a)), normal)
      side * if(inward >= 0, do: 1, else: -1) >= -@tolerance
    end)
  end

  defp flatness([origin | _] = path, normal) do
    path |> Enum.map(&abs(dot(sub(&1, origin), normal))) |> Enum.max()
  end

  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
end
