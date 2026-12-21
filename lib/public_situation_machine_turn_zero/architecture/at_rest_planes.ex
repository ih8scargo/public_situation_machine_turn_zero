defmodule PublicSituationMachineTurnZero.Architecture.AtRestPlanes do
  @moduledoc "Signed finite plane comparisons from the existing AT REST producers."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TransverseCircuit,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(cards, perch) do
    wall = TransverseCircuit.longhouse_wall()
    [near, far] = perch.aperture
    [cloth] = TraversalingPurchase.medium()["machinePiece"]["fittings"]["sail"]
    proposal = cards && FurnishingSurface.ordinary_proposal(cards)
    ordinary = get_in(proposal, ["authoringFrame"]) && get_in(proposal, ["plane", "corners"])

    book = [
      {"Near Aperture", "NinthPerch.read/0 · aperture/0", near},
      {"Far Aperture", "NinthPerch.read/0 · aperture/1", far},
      {"Longhouse Gallery Wall", wall.source, wall.face["corners"]},
      {"SEVENTH · Sail Cloth reference", "TraversalingPurchase.medium/0 · sail",
       Enum.take(cloth, 4)},
      {"EIGHTH · opening comparison", perch.ancestry.eighth, perch.eighth},
      {"NINTH · readable surface", perch.ancestry.flat, perch.readable.corners},
      {"Ordinary FOUR · prepared receiver", "FurnishingSurface.ordinary_proposal/1", ordinary},
      {"FIVE · mounted Purchasing Surfacing held", "R62 · tuple:purchase-surface-five", nil}
    ]

    pose = ResponsiveApproach.restore(get_in(cards || %{}, ["native", "A"]))
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
    rays = %{eye: body["eye"], light: body["light"]}

    %{
      eighth_reference: perch.eighth_reference,
      seam: ProjectioningManifold.reliable()["seam"],
      bar: Computatorium.reference().bar,
      charts: Map.new(~w(A B), &{&1, rows(book, rays, &1)})
    }
  end

  defp rows(book, rays, chart) do
    faces =
      Enum.map(book, fn {label, source, corners} ->
        %{
          label: label,
          source: source,
          frame: frame(corners, chart),
          support: nil
        }
      end)

    Enum.zip_with(faces, tl(faces) ++ [nil], fn face, following ->
      Map.merge(face, %{
        next: relation(face.frame, following && following.frame),
        rays: Map.new(rays, fn {office, ray} -> {office, ray_read(ray, face.frame, chart)} end)
      })
    end)
  end

  defp frame([_, _, _, _] = native, chart) do
    [a, b, c, d] = corners = Enum.map(native, &CardRelationings.point(&1, chart))
    u = sub(b, a)
    v = sub(d, a)
    widths = [norm(u), norm(v)]
    area = norm(cross(u, v))

    if area > 1.0e-9 do
      h = unit(u)
      n = unit(cross(u, v))

      %{
        origin: a,
        corners: corners,
        basis: [h, cross(n, h), n],
        equation: %{normal: n, constant: dot(n, a)},
        widths: widths,
        rectangular: abs(dot(u, v)) < 1.0e-9 and norm(sub(c, add(b, v))) < 1.0e-9,
        inverse_residual:
          Enum.zip_with(corners, native, fn point, original ->
            norm(sub(CardRelationings.native_point(point, chart), original))
          end)
          |> Enum.max()
      }
    end
  end

  defp frame(_, _), do: nil

  defp relation(nil, _), do: nil
  defp relation(_, nil), do: nil

  defp relation(from, toward) do
    %{forward: transform(from, toward), return: transform(toward, from)}
  end

  defp transform(from, toward) do
    delta = sub(from.origin, toward.origin)

    %{
      linear: Enum.map(toward.basis, fn row -> Enum.map(from.basis, &dot(row, &1)) end),
      translation: Enum.map(toward.basis, &dot(&1, delta))
    }
  end

  defp ray_read(%{"origin" => p, "direction" => d}, face, chart) do
    p = CardRelationings.point(p, chart)
    d = ClaspedSections.vector(d, chart)
    hit = if face && face.rectangular, do: ProjectioningManifold.incidence(face.corners, p, d)

    reverse =
      if face && face.rectangular,
        do: ProjectioningManifold.incidence(face.corners, p, scale(d, -1))

    %{origin: p, direction: d, hit: hit, reverse: reverse}
  end
end
