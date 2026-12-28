defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryFile do
  @moduledoc "The exact Groundward antecedent and signed PRETEND address of Gallery Pocketing ONE."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def placement(frame, gallery, source) do
    a_corners = gallery.own_aperture.charts["A"].four
    proposed = CardRelationings.native_point(frame.first.center, frame.chart)
    eye = gallery.regarding.eye
    signed_point = &CardRelationings.point(&1, frame.chart)
    signed_vector = &ClaspedSections.vector(&1, frame.chart)

    with %{u: right, v: up, normal: depth} <- ProjectioningManifold.finite_basis(a_corners) do
      [a, b, _, d] = a_corners
      origin = gallery_center(a_corners)
      axes = [right, up, depth]
      local = CardThreshold.chart(proposed, origin, axes)
      restored = CardThreshold.resolve(local, origin, axes)
      tangent = unit(sub(proposed, eye))
      front = dot(sub(origin, eye), depth)

      incidence =
        incidence(a_corners, eye, tangent, depth, front, gallery.bearing, signed_point)

      i = signed_point.(origin)
      l = add(origin, scale(right, -2))
      xt = add(l, scale(up, -2))
      [sr, su, sn] = axes = Enum.map(axes, signed_vector)

      %{
        status: "PRETEND",
        source: source,
        address: local,
        original_chart: frame.chart,
        original_point: frame.first.center,
        original_outline: frame.first.original,
        trial_outline: frame.first.outline,
        proposed_footing: frame.first.footprint,
        direction: signed_vector.(tangent),
        seated_eye: signed_point.(eye),
        seated_inverse: signed_point.(sub(restored, eye)),
        residual: norm(sub(restored, proposed)),
        chart_inverse_residual:
          norm(sub(CardRelationings.native_point(signed_point.(restored), frame.chart), proposed)),
        square: %{
          origin: i,
          corners: Enum.map(a_corners, signed_point),
          axes: axes,
          handedness: dot(cross(sr, su), sn),
          scale: [norm(sub(b, a)), norm(sub(d, a))],
          receiving_side: if(front < 0, do: "positive depth", else: "negative depth"),
          normalized_flat: %{i: i, left: signed_point.(l), xt: signed_point.(xt)}
        },
        incidence: incidence,
        ribbon: "Ordered surveyed outline and proposed Footing. File-to-material marks held.",
        first_pinning: nil,
        fitted: nil,
        confirmation: nil
      }
    end
  end

  defp incidence(corners, eye, direction, depth, front, bearing, sign) do
    case ProjectioningManifold.finite_incidence(corners, eye, direction) do
      %{point: point, signed: signed, parameter: parameter, inside: inside} = hit ->
        margin =
          corners
          |> Enum.zip(tl(corners) ++ [hd(corners)])
          |> Enum.map(fn {from, toward} ->
            dot(cross(unit(sub(toward, from)), sub(point, from)), depth)
          end)
          |> Enum.min()

        receiving = dot(depth, bearing) > @epsilon and signed > @epsilon and parameter > 0

        Map.merge(hit, %{
          point: sign.(point),
          edge_margin: margin,
          receiving: receiving,
          eye_distance: -front,
          return_residual: norm(sub(sub(point, scale(direction, parameter)), eye)),
          result: if(inside and receiving, do: "HIT", else: "MISS"),
          veiling: nil
        })

      nil ->
        %{result: "MISS", reason: "No incidence with this ordered receiving face.", veiling: nil}
    end
  end

  defp gallery_center(corners), do: corners |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)
end
