defmodule PublicSituationMachineTurnZero.Architecture.AtRestPurchaseComparison do
  @moduledoc "Native operands for a prepared FIVE comparison with two independently positioned references."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, ProjectioningManifold}
  alias PublicSituationMachineTurnZero.Workshop.Lanterning

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @half_source "docs/engineering/hardening-appliance-hallway/bill-eighteenth-cr009/circuits.md"

  def read(profile, scope) do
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
            "First physical refusal · the selected FIVE and the native PITONING/Knuckle attachment, occupied envelope and allowable motion remain unbound."
        }

      {:error, reason} ->
        %{phase: "HELD", refusal: reason}
    end
  end

  defp operands(%{
         chart: chart,
         faces: [face, other],
         finite_pair: %{contacts: [first, second]},
         line: line
       })
       when chart in ["A", "B"] do
    with {:ok, basis} <- face_basis(face.native_corners),
         {:ok, _} <- face_basis(other.native_corners),
         true <- face.id != other.id && first.face != second.face,
         {:ok, p} <- contact(first, [face, other], line, chart),
         {:ok, q} <- contact(second, [face, other], line, chart),
         true <-
           first.forward.parameter < second.forward.parameter &&
             norm(sub(p.point, q.point)) > @epsilon do
      {:ok, basis, face, [p, q]}
    else
      {:error, reason} -> {:error, reason}
      _ -> {:error, "Two distinct, ordered finite profile contacts are required."}
    end
  end

  defp operands(_),
    do: {:error, "The current filed profile has no two qualified finite comparison contacts."}

  defp face_basis([a, b, c, d] = corners) do
    with true <-
           Enum.all?(corners, fn
             [x, y, z] -> is_number(x) && is_number(y) && is_number(z)
             _ -> false
           end),
         edge = sub(b, a),
         plane = cross(edge, sub(d, a)),
         true <- norm(plane) > @epsilon,
         normal = unit(plane),
         true <- abs(dot(normal, sub(c, a))) < @epsilon,
         vectors = Enum.zip_with(corners, [b, c, d, a], &sub(&2, &1)),
         winding =
           Enum.zip_with(vectors, tl(vectors) ++ [hd(vectors)], &dot(cross(&1, &2), normal)),
         true <- Enum.all?(winding, &(&1 > @epsilon)) do
      u = unit(edge)
      {:ok, %{u: u, v: cross(normal, u), normal: normal}}
    else
      _ -> {:error, "The filed four-point face is degenerate, nonplanar or out of order."}
    end
  end

  defp face_basis(_), do: {:error, "The filed face must supply exactly four ordered corners."}

  defp contact(%{face: id, forward: %{point: point, parameter: parameter}}, faces, line, chart) do
    with %{corners: corners} <- Enum.find(faces, &(&1.id == id)),
         %{inside: true, point: hit, parameter: t} <-
           ProjectioningManifold.incidence(corners, line.from, sub(line.toward, line.from)),
         true <-
           t > 0 && t < 1 && abs(t - parameter) < @epsilon && norm(sub(point, hit)) < @epsilon do
      {:ok, %{face: id, point: CardRelationings.native_point(hit, chart), parameter: t}}
    else
      _ ->
        {:error, "A proposed contact leaves its finite source, direction or ordered occurrence."}
    end
  end
end
