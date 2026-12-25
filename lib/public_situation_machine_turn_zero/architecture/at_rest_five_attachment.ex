defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiveAttachment do
  @moduledoc "The recipient-local material evidence boundary for an existing authorized B58."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, FirstXtLineage}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2]

  @requirements [
    %{
      id: "material_point",
      evidence: "Human-authored particular material point through the authorized CENTER"
    },
    %{
      id: "ordered_vertices",
      evidence: "Four ordered native material vertices and directed finite face basis"
    },
    %{
      id: "seat_transform",
      evidence: "Native placement into this Seat/Stanchion with signed chart inverses"
    },
    %{id: "support", evidence: "Source-bound finite supported contact and material occurrence"}
  ]

  @doc "Build the held material read only from the revalidated ordinary election and its local FOUR."
  def read(
        %{
          holding: holding,
          screen: screen,
          registration: registration,
          course: course,
          term: term,
          turn: turn,
          road: road
        } = surface,
        %{
          "id" => receipt,
          "grant" => grant,
          "extent" => extent,
          "screen" => screen,
          "receiving" => %{"course" => course, "term" => term, "road" => road}
        },
        %{
          chart: chart,
          center: %{point: center, screen: screen},
          registration: registration,
          turn: turn
        },
        cards,
        first_missing
      )
      when is_binary(holding) and is_binary(receipt) and chart in ~w(A B) do
    seat = seat(cards, holding, center, chart)

    %{
      phase: if(seat, do: "Seat authenticated · material held", else: "unavailable"),
      first_missing:
        if(seat, do: first_missing, else: "Authenticated inaugural Seat event for this Holding."),
      receipt: receipt,
      grant: grant,
      extent: extent,
      recipient:
        Map.take(surface, [
          :holding,
          :file,
          :file_revision,
          :saved_revision,
          :course,
          :frame,
          :term,
          :turn,
          :road,
          :screen,
          :registration
        ]),
      chart: chart,
      seat: seat,
      material_contract: %{
        status: "held",
        requirements: @requirements,
        first_missing: if(seat, do: "material_point", else: "authenticated_seat"),
        pointing: nil,
        toe_stitchings: nil
      },
      material_point: nil,
      ordered_vertices: nil,
      seat_transform: nil,
      support: nil
    }
  end

  def read(_, _, _, _, _), do: nil

  @doc "Join the optical read to its exact recipient attachment without admitting material evidence."
  def optical(
        %{
          receipt: receipt,
          chart: chart,
          screen: screen,
          receiving_turn: turn,
          source: %{reference: grant, extent: extent},
          retained_four: %{point: center, corners: corners},
          purchase_section: %{
            observationing_five: %{
              receipt: receipt,
              chart: chart,
              receiver: screen,
              registration: registration,
              surface: %{center: center, corners: corners} = surface,
              pointing_origin: origin,
              targets: targets
            },
            zero_i: %{
              purchasing_surface: %{
                five_mounting:
                  %{
                    receipt: receipt,
                    grant: grant,
                    extent: extent,
                    chart: chart,
                    recipient: %{
                      holding: holding,
                      screen: screen,
                      registration: registration,
                      turn: turn
                    }
                  } = attachment
              }
            }
          }
        },
        holding
      )
      when is_binary(holding) and is_binary(receipt) and chart in ~w(A B) do
    %{chart: chart, surface: surface, targets: targets, origin: origin, attachment: attachment}
  end

  def optical(_, _), do: nil

  defp seat(cards, holding, center, chart) do
    with %{
           "seatOccasion" => occasion,
           "confirmation" => confirmation,
           "seat" => [_, _, _] = native
         } <- FirstXtLineage.issuing_origin(cards, holding) do
      signed = CardRelationings.point(native, chart)

      %{
        source: "FirstXtLineage.issuing_origin/2",
        occasion: occasion,
        confirmation: confirmation,
        native: native,
        signed: signed,
        to_observationing_center: sub(center, signed)
      }
    else
      _ -> nil
    end
  end
end
