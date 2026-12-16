defmodule PublicSituationMachineTurnZero.Architecture.CommonPittoning do
  @moduledoc """
  Finite incidence in the ordered chart of an actual SEVENTH. All inputs must
  already be in one chart. The common Screen line has a separate incidence.
  """

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, norm: 1, scale: 2, dot: 2, cross: 2, unit: 1]

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, ClaspedSections}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @epsilon 1.0e-9

  def read(screen, seventh, purchase \\ nil) do
    with %{} = a <- frame(screen),
         %{} = b <- frame(seventh),
         true <- norm(sub(a.h, b.h)) < @epsilon,
         line = cross(a.n, b.n),
         true <- norm(line) > @epsilon do
      # Keep the direction registered by VII 0→1 even in the reciprocal chart.
      u = if dot(line, b.u) < 0, do: unit(scale(line, -1)), else: unit(line)

      radius =
        for f <- [a, b],
            {axis, half} <- [{f.u, f.width}, {f.v, f.height}],
            projection = abs(dot(axis, u)),
            projection > @epsilon,
            do: half / projection

      r = Enum.min(radius)
      ends = for d <- [-r, r], do: add(b.h, scale(u, d))

      %{
        center: b.h,
        u: b.u,
        v: b.v,
        normal: b.n,
        ends: ends,
        length: 2 * r,
        purchase: incidence(purchase, a, b),
        supported_pivot: nil
      }
    else
      _ -> nil
    end
  end

  @doc """
  Re-express an existing ordered carrier rim in the receiver's own VII frame.
  Retain normal depth and finite edge clearance. Neither a successful inverse
  nor a positive projected margin assigns this rim to a receiving face.
  """
  def rim(points, seventh) do
    with %{} <- frame(points),
         %{} = f <- frame(seventh) do
      basis = [f.u, f.v, f.n]

      rows =
        for p <- points do
          offset = sub(p, f.h)
          [x, y, _] = local = Enum.map(basis, &dot(offset, &1))

          back =
            Enum.zip(basis, local)
            |> Enum.reduce(f.h, fn {axis, d}, q -> add(q, scale(axis, d)) end)

          %{
            local: local,
            clearance: min(f.width - abs(x), f.height - abs(y)),
            inverse: norm(sub(back, p))
          }
        end

      inverse = rows |> Enum.map(& &1.inverse) |> Enum.max()

      if inverse < @epsilon do
        %{
          corners: Enum.map(rows, & &1.local),
          clearance: Enum.min(Enum.map(rows, & &1.clearance)),
          inverse: inverse,
          mounted: nil
        }
      end
    end
  end

  # Compare independently registered sections about World A vertical only
  # when both finite purchases span the same vertical interval through H.
  # This is a change of basis between records, never a LOCK or motion.
  def compare(%{purchase: %{} = left} = a, %{purchase: %{} = right} = b) do
    vertical = [0, 1, 0]
    native = &CardRelationings.native_point(&1, "B")
    vector = &sub(native.(&1), native.([0, 0, 0]))
    u = vector.(b.u)

    with true <- norm(sub(a.center, native.(b.center))) < @epsilon,
         true <- abs(left.length - right.length) < @epsilon,
         true <- abs(left.parameter - right.parameter) < @epsilon,
         true <- abs(dot(a.u, vertical)) < @epsilon and abs(dot(u, vertical)) < @epsilon,
         true <- vertical?(a, vertical) and vertical?(b, ClaspedSections.vector(vertical, "B")) do
      angle = :math.atan2(dot(vertical, cross(a.u, u)), dot(a.u, u))

      residual =
        for key <- [:u, :v, :normal] do
          norm(sub(RoomRibbon.rotate(a[key], vertical, angle), vector.(b[key])))
        end
        |> Enum.max()

      if residual < @epsilon, do: %{degrees: angle * 180 / :math.pi(), residual: residual}
    end
  end

  def compare(_, _), do: nil

  defp vertical?(%{purchase: %{local: [first, last], length: length}} = cut, axis) do
    projected = for u <- [cut.u, cut.v, cut.normal], do: dot(axis, u)

    length > @epsilon and norm(sub(last, first)) > @epsilon and
      norm(cross(unit(sub(last, first)), projected)) < @epsilon
  end

  defp frame([a, b, c, d] = corners) do
    with true <- Enum.all?(corners, &point?/1),
         x = sub(b, a),
         y = sub(d, a),
         true <- norm(x) > @epsilon and norm(y) > @epsilon,
         true <- abs(dot(unit(x), unit(y))) < @epsilon,
         true <- norm(sub(add(b, y), c)) < @epsilon do
      %{
        h: scale(add(a, c), 0.5),
        u: unit(x),
        v: unit(y),
        n: unit(cross(x, y)),
        width: norm(x) / 2,
        height: norm(y) / 2
      }
    else
      _ -> nil
    end
  end

  defp frame(_), do: nil
  defp point?([x, y, z]), do: is_number(x) and is_number(y) and is_number(z)
  defp point?(_), do: false

  defp incidence([p, q], screen, f) do
    with true <- point?(p) and point?(q),
         true <-
           Enum.all?([p, q], fn point ->
             offset = sub(point, screen.h)

             abs(dot(offset, screen.n)) < @epsilon and
               abs(dot(offset, screen.u)) <= screen.width + @epsilon and
               abs(dot(offset, screen.v)) <= screen.height + @epsilon
           end),
         delta = sub(q, p),
         dz = dot(delta, f.n),
         true <- abs(dz) > @epsilon,
         t = dot(sub(f.h, p), f.n) / dz,
         true <- t >= 0 and t <= 1,
         hit = add(p, scale(delta, t)),
         true <- norm(sub(hit, f.h)) < @epsilon do
      local =
        for endpoint <- [p, q] do
          for axis <- [f.u, f.v, f.n], do: dot(sub(endpoint, f.h), axis)
        end

      %{local: local, parameter: t, hit: hit, length: norm(delta), area: 0.0}
    else
      _ -> nil
    end
  end

  defp incidence(_, _, _), do: nil
end
