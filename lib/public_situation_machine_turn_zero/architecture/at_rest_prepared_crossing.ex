defmodule PublicSituationMachineTurnZero.Architecture.AtRestPreparedCrossing do
  @moduledoc "The owner-local ordered prepared FOUR carried by the existing Netting receipt."

  alias PublicSituationMachineTurnZero.Architecture.CardRelationings

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def registration([a, b, c, d] = corners) do
    center = midpoint(a, c)
    winding = cross(sub(b, a), sub(d, a))

    if norm(sub(center, midpoint(b, d))) < @epsilon and norm(winding) > @epsilon do
      %{ordered_four: corners, center: center, normal: unit(winding)}
    end
  end

  def registration(_), do: nil

  def read(
        %{
          "identity" =>
            %{"crossing" => crossing, "folder" => folder, "file" => file, "turn" => turn} =
              identity,
          "prepared_four" => %{"ordered_four" => corners},
          "selection" => %{"source" => source, "reference" => crossing, "road" => road},
          "reference" => receipt,
          "originating_occurrence" => occurrence,
          "phase" => "locative PRETEND"
        },
        %{folder: folder, turn: turn, files: %{prepared: %{status: "registered", file: file}}},
        chart
      )
      when chart in ~w(A B) do
    with %{center: center, normal: normal} <- registration(corners) do
      [a, b, c, d] = ordered = Enum.map(corners, &CardRelationings.point(&1, chart))
      signed_center = CardRelationings.point(center, chart)
      zero = CardRelationings.point([0, 0, 0], chart)
      signed_normal = sub(CardRelationings.point(normal, chart), zero)
      inverse = Enum.map(ordered, &CardRelationings.native_point(&1, chart))

      %{
        receipt: receipt,
        originating_occurrence: occurrence,
        source: source,
        binding: Map.put(identity, "prepared_road", road),
        phase: "locative PRETEND · retained",
        chart: chart,
        ordered_four: ordered,
        center: signed_center,
        normal: signed_normal,
        native_return: inverse,
        inverse_residual: Enum.max(Enum.zip_with(inverse, corners, &norm(sub(&1, &2)))),
        diagonals: %{
          a: diagonal(a, signed_center, c, ["lower-left", "center", "upper-right"]),
          b: diagonal(d, signed_center, b, ["upper-left", "center", "lower-right"])
        },
        acquired_ordered_lines: nil,
        mounted_crossing: nil
      }
    end
  end

  def read(_, _, _), do: nil

  defp diagonal(from, center, toward, addresses) do
    %{
      addresses: addresses,
      halves: [
        %{office: "HALF FOR HERE", from: from, toward: center, extent: norm(sub(center, from))},
        %{
          office: "HALF FOR OVER ACROSS FROM HERE",
          from: center,
          toward: toward,
          extent: norm(sub(toward, center))
        }
      ],
      return: [toward, center, from]
    }
  end

  defp midpoint(a, b), do: scale(add(a, b), 0.5)
end
