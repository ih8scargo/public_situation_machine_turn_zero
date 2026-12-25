defmodule PublicSituationMachineTurnZero.Floatationing.ThroughingSection do
  @moduledoc "Paired signed readings of the detached Table Line and the native EIGHT address trial."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    CardRelationings,
    Computatorium,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Floatationing.Diorama
  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: M

  @source "Inspectioning-er B68 · 3c8825a1173ac2afa5bf0fafc8cf756c89cc512e"
  @line [[6.20, 3.0, -2.0], [9.20, 3.02, -2.60]]
  @half_width 0.06
  @half_thickness 0.01

  def read(world, table, pivot) do
    center = Computatorium.registration().optics.structural_table
    [entry, _] = @line
    aperture = ProjectioningManifold.reliable()
    bore = ring(table, center, table.inner_radius)
    inner = ring(pivot, center, pivot.inner_radius)
    outer = ring(pivot, center, pivot.outer_radius)

    [cx, _, cz] = center
    [x, _, z] = entry
    local = [x - cx, z - cz]
    [bottom, top] = pivot.height
    y = Enum.at(entry, 1)

    obstruction =
      if y >= bottom && y <= top && margin(outer, local) > 0 && margin(inner, local) < 0 do
        %{
          source: pivot.id,
          point: entry,
          parameter: 0,
          signed_clearance: -min(margin(outer, local), -margin(inner, local))
        }
      end

    ring_center = [0, 0]
    coupon_radius = :math.sqrt((0.16 + @half_width) ** 2 + @half_thickness ** 2)
    axle = AtRestAxleSection.read()
    centered = (axle.bore - axle.width * :math.sqrt(2)) / 2
    [c1, c2, c3, c4] = aperture["monitor"]["corners"]

    %{
      source: @source,
      standing: "Detached inspection only",
      table_bore_margin: margin(bore, ring_center) - coupon_radius,
      pivot_bore_apothem: margin(inner, ring_center),
      axle_coupon: %{
        source: axle.source,
        aligned: (axle.bore - axle.width) / 2,
        forty_five: centered,
        shifted: centered - 0.02
      },
      line: @line,
      obstruction: obstruction,
      supported_inlet: nil,
      receiving_face: nil,
      mounted_maximum: nil,
      first_missing:
        "Signed mounted key and finite inlet and receiving face. At the detached inlet the fixed pivot already occupies the Line.",
      optical: %{
        source: "ProjectioningManifold.reliable/0 · ordered Monitor square",
        corners: [c1, c2, c3, c4],
        charts: paired([c1, c3]),
        standing: "Finite square diagonal · actual XT/YT collar lock and curved handoff held"
      },
      charts: paired(@line),
      bounds: %{eight: world.eight.bounds, six: world.six.bounds},
      stationings: stationings()
    }
  end

  defp paired([a, b] = endpoints) do
    for chart <- ~w(A B), into: %{} do
      points = Enum.map(endpoints, &CardRelationings.point(&1, chart))
      [from, toward] = points

      residual =
        Enum.zip_with(points, [a, b], fn point, native ->
          M.norm(M.sub(CardRelationings.native_point(point, chart), native))
        end)
        |> Enum.max()

      {chart,
       %{
         forward: points,
         reverse: [toward, from],
         delta: M.sub(toward, from),
         reciprocal_delta: M.sub(from, toward),
         inverse: residual
       }}
    end
  end

  defp stationings do
    for x <- [0, 7], y <- [0, 7], z <- [0, 7], axis <- 0..2 do
      corner = [x, y, z]
      address = Diorama.address(corner)
      index = Enum.at(corner, axis)
      toward = Diorama.address(List.replace_at(corner, axis, if(index == 0, do: 1, else: 6)))

      %{
        id: address.id <> "/inward/" <> Enum.at(~w(X UP Z), axis),
        from: address.id,
        toward: toward.id,
        charts: paired([address.center, toward.center])
      }
    end
  end

  defp ring(stock, [cx, _, cz], radius) do
    for face <- stock.faces,
        [x, _, z] <- face,
        abs(:math.sqrt((x - cx) ** 2 + (z - cz) ** 2) - radius) < 1.0e-7,
        do: [x - cx, z - cz]
  end

  defp margin(ring, point) do
    [first | _] =
      polygon = ring |> Enum.uniq() |> Enum.sort_by(fn [x, z] -> :math.atan2(z, x) end)

    (polygon ++ [first])
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.map(fn [[x, z], [xx, zz]] ->
      [px, pz] = point
      dx = xx - x
      dz = zz - z
      (dx * (pz - z) - dz * (px - x)) / :math.sqrt(dx * dx + dz * dz)
    end)
    |> Enum.min()
  end
end
