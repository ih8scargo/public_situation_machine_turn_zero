defmodule PublicSituationMachineTurnZero.Architecture.StorybookingCourse do
  @moduledoc "The finite part of the EIGHTH reference visible through the actual SEVENTH and NINTH sections."
  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, ProjectioningManifold}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, add: 2, dot: 2, cross: 2, scale: 2, norm: 1]

  @epsilon 1.0e-9

  def position(nil), do: "parallel"
  def position(%{inside: false}), do: "outside"
  def position(%{parameter: t}) when abs(t) < @epsilon, do: "origin"
  def position(%{parameter: t}) when abs(t - 1) < @epsilon, do: "endpoint"
  def position(%{parameter: t}) when t > 0 and t < 1, do: "through"
  def position(_), do: "beyond"

  # Clip in the destination plane against each ordered edge cone, then
  # discard points on this side of the section. No selected camera offset.
  def visible(origin, sleeve, [near, far, eighth], face) do
    boundary = Enum.reduce([near, far, sleeve], eighth, &project(&2, origin, &1))

    if length(boundary) >= 3 do
      aim = middle(boundary)
      direction = sub(aim, origin)

      [s, n, f, e] =
        cuts =
        Enum.map(
          [sleeve, near, far, eighth],
          &ProjectioningManifold.incidence(&1, origin, direction)
        )

      with "through" <- position(s),
           true <- position(n) in ["origin", "through"],
           "through" <- position(f),
           "endpoint" <- position(e),
           true <- n.parameter + @epsilon < f.parameter,
           true <-
             abs(s.parameter - n.parameter) > @epsilon and
               abs(s.parameter - f.parameter) > @epsilon,
           true <- norm(direction) > @epsilon do
        back = ProjectioningManifold.incidence(sleeve, aim, scale(direction, -1))

        %{
          boundary: boundary,
          native_boundary: Enum.map(boundary, &CardRelationings.native_point(&1, face)),
          hits: cuts,
          target: aim,
          native: Enum.map([origin, aim], &CardRelationings.native_point(&1, face)),
          order:
            Enum.zip(~w(seventh near far eighth), cuts)
            |> Enum.sort_by(fn {_, cut} -> cut.parameter end)
            |> Enum.map(&elem(&1, 0)),
          inverse: norm(sub(back.point, s.point))
        }
      else
        _ -> nil
      end
    end
  end

  defp project([], _, _), do: []

  defp project(boundary, origin, [a, b, _, d] = section) do
    normal = cross(sub(b, a), sub(d, a))
    distance = dot(normal, sub(origin, a))
    center = middle(section)

    if abs(distance) < @epsilon do
      # The Light may start on the near plane. Require a finite launch.
      case ProjectioningManifold.incidence(section, origin, normal) do
        %{inside: true} -> boundary
        _ -> []
      end
    else
      edges(section)
      |> Enum.reduce(boundary, fn {p, q}, region ->
        side = cross(sub(p, origin), sub(q, origin))
        sign = dot(side, sub(center, origin))
        clip(region, fn x -> sign * dot(side, sub(x, origin)) end)
      end)
      |> clip(fn x -> -distance * dot(normal, sub(x, a)) end)
    end
  end

  defp clip(polygon, value) do
    for {a, b} <- edges(polygon), reduce: [] do
      list ->
        x = value.(a)
        y = value.(b)
        next = if x >= 0, do: [a | list], else: list
        if x * y < 0, do: [add(a, scale(sub(b, a), x / (x - y))) | next], else: next
    end
    |> Enum.reverse()
  end

  defp middle(points), do: scale(Enum.reduce(points, &add/2), 1 / length(points))
  defp edges([]), do: []
  defp edges([a | rest] = polygon), do: Enum.zip(polygon, rest ++ [a])
end
