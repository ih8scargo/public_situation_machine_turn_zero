defmodule PublicSituationMachineTurnZero.Architecture.AtRestConjointDiorama do
  @moduledoc "The appointed conjoint offices and source-qualified inputs to the existing Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ContinuityProduction,
    InscriptionResolution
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
      square_office_binding: nil,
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
      purchasing_correspondence: nil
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

    Map.new(~w(A B), fn chart ->
      {chart, %{purchasing: purchasing(five, chart), acquired: acquired_read(acquired, chart)}}
    end)
  end

  defp purchasing(
         %{
           receipt: receipt,
           chart: from_chart,
           purchase_section: %{
             observationing_five: %{receipt: receipt, surface: surface, targets: targets},
             zero_i: %{purchasing_surface: %{five_mounting: %{receipt: receipt} = attachment}}
           }
         },
         chart
       ) do
    signed = fn p -> signed_point(p, from_chart, chart) end

    %{
      receipt: receipt,
      provenance: attachment.recipient,
      grant: attachment.grant,
      extent: attachment.extent,
      source: surface.source,
      corners: Enum.map(surface.corners, signed),
      center: signed.(surface.center),
      targets: Enum.map(targets, &Map.update!(&1, :point, signed)),
      seat: if(attachment.seat, do: CardRelationings.point(attachment.seat.native, chart)),
      seat_occasion: attachment.seat && attachment.seat.occasion,
      inverse: surface.inverse,
      material_point: attachment.material_point,
      ordered_vertices: attachment.ordered_vertices,
      seat_transform: attachment.seat_transform,
      support: attachment.support,
      first_missing: attachment.first_missing
    }
  end

  defp purchasing(_, _), do: nil

  defp signed_point(point, chart, chart), do: point

  defp signed_point(point, from_chart, chart),
    do: point |> CardRelationings.native_point(from_chart) |> CardRelationings.point(chart)

  defp acquired_read(%{interim: [%{reference: head}, %{reference: tail}]} = acquired, chart) do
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
      disposition:
        if(chord <= 1.0e-9,
          do: "Zero chord · direction unavailable",
          else: "Acquired Head/Tail · HALF support held"
        )
    }
  end

  defp acquired_read(_, _), do: nil
end
