defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeamAccounts do
  @moduledoc "Two signed seam readbacks of an authorized furnishing and its independent receiver."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    DirectedHarbor,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, unit: 1]

  def read(%{reseating: %{issuing: author, receiving: %{facing: wall}}} = registration, optics) do
    %{id: receipt, issuing: a, receiving: b} = registration

    with %{projection: %{}} <- a,
         %{projection: %{}} <- b,
         %{kind: _, boundary: _} <- registration.purchase,
         true <- a.frame != b.frame and wall.frame == b.frame do
      approved = author.accounts.selected_j06
      occurrence = DirectedHarbor.seal({author.source, author.revision, a.turn, a.phase})

      %{
        occurrence: occurrence,
        hailing_reference: receipt,
        disposition: "Hailing received · prepared seam comparison",
        reconciliation: nil,
        originating_appointments: author.appointments,
        authored_what_for: author.particular,
        condition: author.condition,
        accounting: %{
          authored_range: author.extent,
          selected_j06: %{interval: approved.bounds, unit: "u of J06 reservation"},
          stringing: author.accounts.stringing,
          developed_chaining: author.accounts.chaining,
          bobbining: nil,
          human_importance: nil,
          purchase: nil,
          material_debit: nil
        },
        seams: [
          %{
            office: "Near Monitor S-E-A-M",
            source: "ProjectioningManifold.reliable/0",
            issuing: monitor(a, author.file, occurrence),
            receiving: monitor(b, wall.file, occurrence),
            accepted_interval: nil
          },
          %{
            office: "OVER ACROSS Table S-E-A-M through FIVE",
            source: "ReciprocalOptics.local/2 · each independent ROOMING Table",
            issuing: table(a, author.file, occurrence),
            receiving: table(b, wall.file, occurrence),
            finite_receiving: wall.through.aperture.through_along,
            common_forward_light: optics && optics.same_forward_address,
            accepted_interval: nil
          }
        ],
        new_occupancy: 0,
        material_receipt: nil,
        actual_tail_pinning: nil,
        tone: nil
      }
    else
      _ -> nil
    end
  end

  def read(_, _), do: nil

  defp monitor(side, file, occurrence) do
    native = ProjectioningManifold.reliable()
    [from, toward] = native["seam"]
    sign = &CardRelationings.point(&1, side.chart)

    side
    |> account(file, occurrence)
    |> Map.merge(%{
      interval: [sign.(from), sign.(toward)],
      direction: unit(sub(sign.(toward), sign.(from)))
    })
  end

  defp table(side, file, occurrence) do
    table = side.projection
    sign = &CardRelationings.point(&1, side.chart)

    side
    |> account(file, occurrence)
    |> Map.merge(%{
      pivot: sign.(table.pivot),
      degrees: table.degrees,
      boundary: Enum.map(table.path, sign),
      direction: unit(sub(sign.(side.plane["center"]), sign.(side.here)))
    })
  end

  defp account(side, file, occurrence) do
    %{
      reference: DirectedHarbor.seal({occurrence, side.source, side.frame, side.phase}),
      local_file: Map.take(file, ~w(id revision)),
      turn: side.turn,
      phase: side.phase,
      chart: side.chart,
      address: side.address
    }
  end
end
