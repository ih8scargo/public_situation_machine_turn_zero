defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjointDiorama do
  @moduledoc "The appointed conjoint offices and source-qualified inputs to the existing Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestFiveAttachment,
    AtRestFivePocketing,
    AtRestFoldSupport,
    AtRestScene,
    CardRelationings,
    ContinuityProduction,
    HeadTailRegistration,
    InscriptionResolution,
    ProjectioningManifold,
    TheatreStanding,
    ThereHereRegard
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @half_offices ["HALF FOR HERE TOWARD CENTER", "HALF FOR OVER ACROSS FROM CENTER"]

  def read(chart, crossing, squares, geometry, footings) do
    cage = InscriptionResolution.curved_cage("inscription-letter-13")

    %{
      crossing: %{
        source: crossing.source,
        corners: Enum.map(crossing.registration["corners"], &CardRelationings.point(&1, chart)),
        receiver: nil
      },
      square_offices: [
        "ONE · real-real HERE FROM DOWN UNDER",
        "TWO · own HERE WEDGE OVER ACROSS FROM THERE TOWARD HERE",
        "THREE · approaching THERE, retained reference",
        "FOUR · COB Placementing between HERE and THERE"
      ],
      native_squares: squares,
      five_pocketing: AtRestFivePocketing.read(chart),
      square_office_binding: CardRelationings.square_office_binding(chart),
      folding: %{
        office: "Each COB comes to stand by Folding FROM WITHIN",
        source: "R12 · Footings accretion and folding",
        trials:
          Enum.map(footings, fn footing ->
            %{id: footing.id, entrance: CardRelationings.point(footing.entrance, chart)}
          end),
        support: nil
      },
      transverse: %{
        offices: ["Outer supporting U", "Middle curved Regarding U", "Within-U straight carrier"],
        half_turn: 180,
        real_return_bearing: 135,
        pretend_region: 45,
        phases: [
          "Before RE-STEPPING · Valve Collar",
          "After RE-STEPPING · Seat-back / Sounding Cup"
        ],
        common_mount: nil,
        actual_return: nil
      },
      retained_cage: %{
        source: cage["source"],
        leading: CardRelationings.point(cage["native"]["leadingToe"], chart),
        trailing: CardRelationings.point(cage["native"]["trailingToe"], chart)
      },
      owners: [owner("receiving"), owner("reciprocal")],
      half_offices: @half_offices,
      half_comparisons: %{ascending_b: geometry.ascending_b, descending_a: geometry.descending_a},
      purchasing_correspondence: nil,
      e: optical_e(chart),
      fold_support: AtRestFoldSupport.read()
    }
  end

  defp owner(role) do
    %{
      role: role,
      cob_count: 1,
      toes:
        Enum.map(["Leading Toe", "Trailing Toe"], fn office ->
          %{
            office: office,
            point: nil,
            support: nil,
            first_missing:
              "Owner-local ordered Toe source and supported contact on the same occurrence."
          }
        end),
      halves:
        Enum.map(
          @half_offices,
          &%{
            office: &1,
            endpoints: nil,
            support: nil,
            first_missing:
              "Acquired previous TOWARD to successor FROM, ordered PIN/TAIL and Road support."
          }
        ),
      purchasing: nil
    }
  end

  def authenticated(cards, context, five) do
    acquired = ContinuityProduction.source_line(cards, context, "A")
    current = TheatreStanding.current_turn(cards)
    optical = AtRestFiveAttachment.optical(five, context.holding)

    Map.new(~w(A B), fn chart ->
      {chart,
       %{
         purchasing: purchasing(optical, chart),
         acquired: acquired_read(acquired, current, chart)
       }}
    end)
  end

  defp purchasing(
         %{
           chart: from_chart,
           surface: surface,
           targets: targets,
           origin: origin,
           attachment: attachment
         },
         chart
       ) do
    signed = fn p -> signed_point(p, from_chart, chart) end
    origin = signed.(origin.center)
    crossing = AtRestScene.projectioning_crossing()
    face = Enum.map(crossing.registration["corners"], &CardRelationings.point(&1, chart))

    %{
      chart: chart,
      receipt: attachment.receipt,
      provenance: attachment.recipient,
      grant: attachment.grant,
      extent: attachment.extent,
      source: surface.source,
      corners: Enum.map(surface.corners, signed),
      center: signed.(surface.center),
      targets: Enum.map(targets, &pointing(&1, signed, origin, face)),
      seat: if(attachment.seat, do: CardRelationings.point(attachment.seat.native, chart)),
      seat_occasion: attachment.seat && attachment.seat.occasion,
      inverse: surface.inverse,
      material_point: if(attachment.material_point, do: signed.(attachment.material_point)),
      material_datum: purchasing_datum(attachment[:material_datum], from_chart, chart, signed),
      source_material_faces: attachment[:source_material_faces],
      ordered_vertices: attachment.ordered_vertices,
      seat_transform: attachment.seat_transform,
      support: attachment.support,
      first_missing: attachment.first_missing,
      material_contract: attachment.material_contract
    }
  end

  defp purchasing(_, _), do: nil

  defp purchasing_datum(%{chart: from, normal: [_, _, _] = normal} = datum, from, chart, signed) do
    if from == chart do
      datum
    else
      Map.merge(datum, %{chart: chart, normal: sub(signed.(normal), signed.([0, 0, 0]))})
    end
  end

  defp purchasing_datum(_, _, _, _), do: nil

  defp pointing(%{point: point} = address, sign, origin, face) do
    target = sign.(point)

    %{address | point: target}
    |> Map.put(:crossing, %{
      from: origin,
      toward: target,
      forward: incidence(face, origin, target),
      reciprocal: incidence(face, target, origin)
    })
  end

  defp incidence(face, from, toward) do
    case ProjectioningManifold.finite_incidence(face, from, sub(toward, from)) do
      %{parameter: parameter, inside: inside} = hit ->
        standing =
          cond do
            parameter <= 0 -> "behind or at origin"
            parameter > 1 + 1.0e-9 -> "beyond selected endpoint"
            not inside -> "outside or on boundary"
            true -> "finite optical cut"
          end

        Map.put(hit, :status, standing)

      nil ->
        %{status: "parallel or coincident endpoints"}
    end
  end

  defp signed_point(point, chart, chart), do: point

  defp signed_point(point, from_chart, chart),
    do: point |> CardRelationings.native_point(from_chart) |> CardRelationings.point(chart)

  defp acquired_read(
         %{interim: [%{reference: head}, %{reference: tail}]} = acquired,
         current,
         chart
       ) do
    chord = norm(sub(tail, head))

    %{
      source: "ContinuityProduction.source_line/3 · acquired /02",
      registration: acquired.registration,
      file: Map.take(acquired.file, [:id, :revision]),
      term: acquired.authored_revision,
      turn: acquired.turn,
      endpoints: Enum.map([head, tail], &CardRelationings.point(&1, chart)),
      inverse: acquired.inverse_residual,
      chord: chord,
      retained_toes: retained_toes(acquired, current, chart),
      disposition:
        if(chord <= 1.0e-9,
          do: "Zero chord · direction unavailable",
          else: "Acquired Head/Tail · HALF support held"
        )
    }
  end

  defp acquired_read(_, _, _), do: nil

  defp retained_toes(
         %{
           holding: holding,
           turn: turn,
           material: material,
           authored_revision: term,
           registration: road
         },
         %{"ship" => holding, "index" => turn} = current,
         chart
       ) do
    with %{
           term: ^term,
           material: ^material,
           registration: %{"roadRegistration" => ^road},
           faces_and_toes: paths,
           inverse_error: inverse,
           mounted_thickness: thickness
         } <-
           HeadTailRegistration.acquired(current, chart),
         [leading, trailing] <- List.last(paths) do
      %{
        source: "HeadTailRegistration.acquired/2 · owner-local retained Road carrier",
        ordered: [
          %{office: "Leading Toe", reference: leading},
          %{office: "Trailing Toe", reference: trailing}
        ],
        mounted_thickness: thickness,
        inverse: inverse,
        supported_stitchings: nil
      }
    else
      _ -> nil
    end
  end

  defp retained_toes(_, _, _), do: nil

  defp optical_e(chart) do
    %{source: source, e: e} = ThereHereRegard.opening()
    sign = &CardRelationings.point(&1, chart)

    %{
      source: source,
      addresses: e.addresses,
      span: Enum.map([e.from, e.toward], sign),
      tangents: Enum.map([e.start_tangent, e.end_tangent], &sub(sign.(&1), sign.([0, 0, 0]))),
      pivot: nil,
      common_receiver: nil
    }
  end
end
