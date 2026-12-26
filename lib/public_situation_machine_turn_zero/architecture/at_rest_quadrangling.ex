defmodule PublicSituationMachineTurnZero.Architecture.AtRestQuadrangling do
  @moduledoc "Lawful FOUR comparisons and finite NINTH Regarding for native Square addresses."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    CardRelationings,
    NinthPerch,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def regarding(%{chart: chart, native_squares: squares}, origin) do
    perch = NinthPerch.read()
    sign = &CardRelationings.point(&1, chart)
    corners = Enum.map(perch.readable.corners, sign)
    center = scale(add(hd(corners), Enum.at(corners, 2)), 0.5)
    %{normal: normal} = ProjectioningManifold.finite_basis(corners)
    monitor = Enum.map(ProjectioningManifold.reliable()["monitor"]["corners"], sign)

    target = %{
      id: perch.readable.id,
      source: perch.ancestry.flat,
      center: center,
      corners: corners,
      normal: normal
    }

    choices =
      for {square, face} <- Enum.with_index(squares),
          {corner, slot} <- Enum.with_index(square.corners) do
        native_corner = CardRelationings.native_point(corner, chart)

        %{
          address: face * 4 + slot,
          source: square.id,
          source_path: square.source,
          office: square.office,
          corner: slot + 1,
          point: corner,
          origin: origin,
          native_endpoints: [CardRelationings.native_point(origin, chart), native_corner],
          direction: sub(corner, origin),
          reciprocal_direction: sub(origin, corner),
          inverse: norm(sub(corner, sign.(native_corner))),
          ninth: %{
            target: target.id,
            approach: compare(origin, corner, target, monitor),
            reciprocal: compare(corner, origin, target, monitor)
          }
        }
      end

    %{target: target, choices: choices}
  end

  defp compare(from, toward, target, monitor) do
    direction = sub(toward, from)

    case ProjectioningManifold.finite_incidence(target.corners, from, direction) do
      nil ->
        %{status: "parallel or zero direction", signed_axis: dot(target.normal, direction)}

      %{parameter: parameter, point: point, inside: inside} = hit ->
        occluder = ProjectioningManifold.finite_incidence(monitor, from, direction)

        status =
          cond do
            parameter <= 0 ->
              "behind or at origin"

            parameter > 1 + 1.0e-9 ->
              "beyond selected endpoint"

            not inside ->
              "outside finite face or on its boundary"

            match?(%{inside: true, parameter: t} when t > 0 and t < parameter, occluder) ->
              "occluded by registered Monitor"

            true ->
              "finite prospective cut"
          end

        edges = Enum.zip(target.corners, tl(target.corners) ++ [hd(target.corners)])

        margins =
          Enum.map(edges, fn {a, b} ->
            dot(cross(unit(sub(b, a)), sub(point, a)), target.normal)
          end)

        Map.merge(hit, %{
          status: status,
          margins: margins,
          signed_axis: dot(target.normal, direction)
        })
    end
  end

  def comparison(chart) when chart in ~w(A B) do
    %{"corners" => [ll, lr, ur, ul], "basis" => [_, _, up]} =
      ProjectioningManifold.reliable()["here"]

    sign = &CardRelationings.point(&1, chart)
    center = scale(add(ll, ur), 0.5)
    raised = add(ur, scale(up, 2))
    run = norm(sub(ur, ll))
    rise = dot(sub(raised, ur), up)
    u2 = scale(sub(lr, ll), 0.5)
    v2 = scale(sub(ul, ll), 0.5)
    base = [ll, add(ll, u2), add(add(ll, u2), v2), add(ll, v2)]
    upper = Enum.map(base, &add(&1, scale(up, 2)))

    %{
      founding: "XT TO XT",
      straight_sixth: %{office: "YT TO XT STANDS UPON XT TO XT", extent: 6},
      pinning_origin: "XT TOWARD YT",
      circuit: Enum.map([ll, ul, ur, lr, ll], sign),
      legs: ["XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT"],
      center: sign.(center),
      flat: Enum.map([ll, lr, ur, ul], sign),
      ascending_b: halves(sign.(ll), sign.(center), sign.(ur)),
      descending_a: halves(sign.(ul), sign.(center), sign.(lr)),
      raised_b: %{
        endpoints: Enum.map([ll, raised], sign),
        midpoint: sign.(scale(add(ll, raised), 0.5)),
        plan_extent: run,
        plan_degrees: :math.atan2(norm(sub(ul, ll)), norm(sub(lr, ll))) * 180 / :math.pi(),
        rise: rise,
        chord: norm(sub(raised, ll)),
        elevation_degrees: :math.atan2(rise, run) * 180 / :math.pi(),
        developed_six_max_rise: :math.sqrt(max(0, 36 - run * run))
      },
      axes: %{from_left: [2, 2], from_bottom: [2, 2], full: 4},
      two_cube: Enum.map(base ++ upper, sign),
      four_seam: Enum.map([ll, lr], sign),
      four_regarding_aperture_extent: 4,
      material_half_endpoints: nil,
      cr286_lattice: AtRestBendingableOne.fold(chart, 0)
    }
  end

  defp halves(from, center, toward) do
    [
      %{
        office: "HALF FOR HERE TOWARD CENTER",
        from: from,
        toward: center,
        fraction: 0.5,
        chord: norm(sub(center, from))
      },
      %{
        office: "HALF FOR OVER ACROSS FROM CENTER",
        from: center,
        toward: toward,
        fraction: 0.5,
        chord: norm(sub(toward, center))
      }
    ]
  end
end
