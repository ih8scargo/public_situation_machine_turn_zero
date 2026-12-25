defmodule PublicSituationMachineTurnZero.Architecture.AtRestPurchaseComparison do
  @moduledoc "Native operands for a prepared FIVE comparison with two independently positioned references."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    DirectedHarbor,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.Lanterning

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [norm: 1, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @half_source "docs/engineering/hardening-appliance-hallway/bill-eighteenth-cr009/circuits.md"

  def read(profile, scope, occurrence \\ nil) do
    case operands(profile) do
      {:ok, basis, face, points} ->
        %{
          phase: "PRETEND · filed profile comparison",
          scope: scope,
          source: profile.source,
          source_chart: profile.chart,
          face: face.id,
          corners: face.native_corners,
          center: CardRelationings.native_point(profile.center, profile.chart),
          selected_face_center: face.native_center,
          points: points,
          basis: basis,
          workshop: workshop(profile, occurrence),
          affine: Map.take(CardRelationings.source()["chart"], ~w(native table basis)),
          inherited_half: %{
            source: @half_source,
            developed: 0.5,
            first: [[3, 1, -3], [3, 1, -3.5]],
            second: [[3, 1, -3.5], [3.5, 1, -3.5]]
          },
          lanterning: %{
            source: "priv/floatationing/lanterning.json",
            initial: Lanterning.inaugural(),
            options: Lanterning.registry()["options"]
          },
          acquired: nil,
          refusal:
            "First physical refusal · the selected FIVE and the native PITTONING/Knuckle attachment, occupied envelope and allowable motion remain unbound."
        }

      {:error, reason} ->
        %{phase: "HELD", refusal: reason}
    end
  end

  defp workshop(profile, %{role: _, reference: _, turn: _} = occurrence) do
    [parent, child] = profile.faces
    parent_basis = ProjectioningManifold.finite_basis(parent.native_corners)

    lines =
      Enum.map([{parent, 0}, {child, if(profile.chart == "B", do: 1, else: 0)}], fn {face, index} ->
        [from, toward] = Enum.slice(face.native_corners, index, 2)

        %{
          id: face.id <> " · ordered edge #{index}→#{index + 1}",
          edge: [index, index + 1],
          face: face.id,
          from: from,
          toward: toward,
          direction: unit(sub(toward, from)),
          parameter: [0, 1]
        }
      end)

    [first, _] = lines

    %{
      phase: "PRETEND · filed Card edges",
      occurrence: occurrence,
      revision: DirectedHarbor.seal({occurrence, profile.source, lines}),
      lines: lines,
      central_axis: parent_basis.normal,
      relative_axis: first.direction,
      relative_pivot: first.from,
      relation:
        "PRETEND parent/child comparison. Central uses the parent face normal at fixed CENTER. Relative uses the parent's first directed edge and its FROM point.",
      appointed_point: nil,
      first_missing: "The same-occurrence appointed FIVE point and its native mounted attachment."
    }
  end

  defp workshop(_, _), do: nil

  defp operands(%{
         chart: chart,
         faces: [face, other],
         finite_pair: %{contacts: [first, second]},
         line: line
       })
       when chart in ["A", "B"] do
    with %{} = basis <- ProjectioningManifold.finite_basis(face.native_corners),
         %{} <- ProjectioningManifold.finite_basis(other.native_corners),
         true <- face.id != other.id && first.face != second.face,
         {:ok, p} <- contact(first, [face, other], line, chart),
         {:ok, q} <- contact(second, [face, other], line, chart),
         true <-
           first.forward.parameter < second.forward.parameter &&
             norm(sub(p.point, q.point)) > @epsilon do
      {:ok, basis, face, [p, q]}
    else
      {:error, reason} -> {:error, reason}
      nil -> {:error, "The filed four-point face is degenerate, nonplanar or out of order."}
      _ -> {:error, "Two distinct, ordered finite profile contacts are required."}
    end
  end

  defp operands(_),
    do: {:error, "The current filed profile has no two qualified finite comparison contacts."}

  defp contact(%{face: id, forward: %{point: point, parameter: parameter}}, faces, line, chart) do
    with %{corners: corners} <- Enum.find(faces, &(&1.id == id)),
         %{inside: true, point: hit, parameter: t} <-
           ProjectioningManifold.finite_incidence(corners, line.from, sub(line.toward, line.from)),
         true <-
           t > 0 && t < 1 && abs(t - parameter) < @epsilon && norm(sub(point, hit)) < @epsilon do
      {:ok, %{face: id, point: CardRelationings.native_point(hit, chart), parameter: t}}
    else
      _ ->
        {:error, "A proposed contact leaves its finite source, direction or ordered occurrence."}
    end
  end
end
