defmodule PublicSituationMachineTurnZero.Architecture.AtRestFieldSide do
  @moduledoc "The filed Field Side and Groundward references alongside an existing finite Bar trial."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(%{corners: candidate, registration: %{fixed: eye_course, cuts: cuts}}) do
    if cuts do
      filed_field = square("field-side")
      field = Enum.take(filed_field["boundary"], 4)
      ground = Enum.take(square("grounded-HERE")["boundary"], 4)
      zero = TraversalingPurchase.medium()["zero"]
      course = [center(field), zero]
      corner_course = [Enum.at(field, 2), zero]
      source_course = [center(Enum.take(filed_field["sourceBoundary"], 4)), zero]

      %{
        source:
          "lawful-relationings.json#/squares/3 · Field Side → TraversalingPurchase.medium/0 · Groundward ZERO",
        phase: "PRETEND",
        charts:
          Map.new(~w(A B), fn chart ->
            points = fn path -> Enum.map(path, &CardRelationings.point(&1, chart)) end
            face = points.(candidate)
            eye = points.(eye_course)
            across = points.(course)
            seat_cut = cut(eye, face)
            field_cut = cut(across, face)

            {chart,
             %{
               field_side: points.(field),
               groundward: points.(ground),
               from_field: field_cut,
               from_field_corner: cut(points.(corner_course), face),
               from_unplaced_field: cut(points.(source_course), face),
               toward_field: cut(Enum.reverse(across), face),
               toward_pocketing: seat_cut,
               eye_return: cut(Enum.reverse(eye), face),
               cut_separation: separation(field_cut.point, seat_cut.point)
             }}
          end),
        purchase: nil,
        why:
          "The filed squares give a directed comparison. A source-owned Field Side departure and finite mounted Groundward receiver for these exact paired corners are unregistered."
      }
    end
  end

  defp square(id) do
    CardRelationings.source()["squares"]
    |> Enum.find(&(&1["id"] == id))
  end

  defp center([a, _, c, _]), do: scale(add(a, c), 0.5)

  defp cut([from, toward], [a, b, _, d] = face) do
    delta = sub(toward, from)
    axes = [sub(b, a), sub(d, a)]
    [u_axis, v_axis] = axes
    direction = unit(delta)
    normal = unit(cross(u_axis, v_axis))

    base = %{
      from: from,
      toward: toward,
      direction: direction,
      incidence: dot(normal, direction),
      segment_incidence: dot(normal, delta)
    }

    case ProjectioningManifold.incidence(face, from, delta) do
      nil ->
        Map.merge(base, %{standing: "parallel", point: nil})

      %{parameter: t, inside: inside, uv: uv} = hit ->
        finite = inside && t >= 0 && t <= 1
        margins = Enum.zip_with(axes, uv, &(norm(&1) * min(&2, 1 - &2)))

        Map.merge(base, Map.merge(hit, %{finite: finite, edge_margins: margins}))
    end
  end

  defp separation(a, b) when is_list(a) and is_list(b), do: norm(sub(b, a))
  defp separation(_, _), do: nil
end
