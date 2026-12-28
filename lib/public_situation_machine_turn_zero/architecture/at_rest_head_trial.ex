defmodule PublicSituationMachineTurnZero.Architecture.AtRestHeadTrial do
  @moduledoc "Detached local vertical section and finite Bar-to-knee comparisons."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardReciprocal,
    CardRelationings,
    Computatorium
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, dot: 2, norm: 1]

  @eps 1.0e-9

  def read(chart) when chart in ["A", "B"] do
    {_, body} = AtRestGroundwardReciprocal.body_archive()
    pts = body["landmarks"]
    world = Computatorium.native_world()
    stock = world["stock"]
    eye = world["eye"]
    ^eye = pts["eye"]
    [x, y, z] = eye
    here = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "constitutional:HERE"))
    ceiling = Enum.at(here["center"], 1)
    rise = ceiling - y
    head = [x, ceiling, z - rise]
    sign = &CardRelationings.point(&1, chart)
    [_, ny, nz] = here["normal"]
    [_, cy, cz] = here["center"]
    [[_, bottom, _], [_, _, lip]] = stock["cb:seat"]["bounds"]
    [_, ky, kz] = pts["Lknee"]
    t = (bottom - y) / (ky - y)
    low = (lip - t * kz) / (1 - t) - z
    high = cz - z + (cy - y) * ny / nz

    refs =
      Map.take(pts, ~w(eye head mouth neck Leye Reye Lear Rear Lknee Rknee))
      |> Map.merge(%{"trial" => head, "sacral" => [3, 1.1, -3.175]})

    rays =
      for {id, origin} <- [{"EYE", eye}, {"HEAD", head}] do
        target = [3, 2.4, -1]
        delta = sub(target, origin)

        %{
          id: id,
          origin: sign.(origin),
          up: ground(origin, [0, 1, -1], chart),
          down: ground(origin, [0, -1, 1], chart),
          parallel: ground(origin, [0, 0, 1], chart),
          projection: ground(origin, [0, -1, 0], chart),
          center_elevation:
            :math.atan2(
              Enum.at(delta, 1),
              List.last(hd(stock["cb:monitor"]["bounds"])) - List.last(origin)
            ) * 180 / :math.pi(),
          elevation: :math.atan2(Enum.at(delta, 1), List.last(delta)) * 180 / :math.pi(),
          glass: box(origin, delta, stock["cb:glass"]["bounds"], sign),
          monitor: box(origin, delta, stock["cb:monitor"]["bounds"], sign)
        }
      end

    samples =
      for d <- [0.0, 0.55, low, 0.65, high, 0.75, 1.3] do
        bar = [x, y, z + d]

        knees =
          for id <- ~w(Lknee Rknee) do
            delta = sub(pts[id], bar)

            boxes =
              for {name, %{"bounds" => bounds}} <- stock,
                  hit = box(bar, delta, bounds, sign),
                  do: {name, hit}

            body_hits =
              for [name, u, v, r] <- body["segments"],
                  hit = capsule(bar, delta, pts[u], pts[v], r),
                  do: %{name: name, t: hit}

            %{
              id: id,
              point: sign.(pts[id]),
              stock: Map.new(boxes),
              body: Enum.sort_by(body_hits, & &1.t),
              here: crossing(bar, delta, here, sign)
            }
          end

        %{
          distance: d,
          bar: sign.(bar),
          knees: knees,
          bearings: Map.new(refs, fn {k, p} -> {k, sub(sign.(p), sign.(bar))} end)
        }
      end

    %{
      chart: chart,
      head: sign.(head),
      eye: sign.(eye),
      archived: sign.(pts["head"]),
      back: sub(sign.(eye), sign.(head)),
      rise: rise,
      ceiling: ceiling,
      rays: rays,
      limits: [low, high],
      samples: samples,
      width: high - low,
      registration: nil,
      section: refs,
      waistband: waistband(world, sign),
      six: world["six"],
      axle: Enum.map(stock["cb:square-axle"]["bounds"], sign),
      rail:
        Enum.map(world["rail"], fn row ->
          [x, y, z] = row["point"]

          %{
            native: row["point"],
            point: sign.(row["point"]),
            distance: row["distance"],
            id: row["id"],
            source: row["source"],
            back: [-z - 2.62, y - 1.31, x - 0.4]
          }
        end),
      square: Enum.take(here["boundary"], 4),
      stock: Map.new(stock, fn {k, v} -> {k, v["bounds"]} end)
    }
  end

  defp waistband(world, sign) do
    [a, b] = seam = Computatorium.reference().seam
    center = scale(add(a, b), 0.5)

    [here, next] =
      for id <- ~w(HERE NEXT) do
        points = Enum.find(world["groundward"]["references"], &(&1["id"] == id))["points"]
        points |> Enum.take(4) |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)
      end

    join = scale(add(here, next), 0.5)
    cloth = get_in(CardRelationings.source(), ~w(piece fittings sail)) |> hd() |> Enum.take(4)

    %{
      origins: Enum.map([here, join, next], sign),
      center: sign.(center),
      native_center: center,
      axis: Enum.map(seam, sign),
      offset: sub(sign.(center), sign.(join)),
      inverse: sub(sign.(join), sign.(center)),
      cloth: cloth,
      wobbling: nil,
      basis: for(v <- [[1, 0, 0], [0, 1, 0], [0, 0, 1]], do: sub(sign.(v), sign.([0, 0, 0]))),
      zero: sign.([0, 0, 0])
    }
  end

  # t is signed along the supplied direction. Only the forward half-ray can receive.
  def ground([_, y, _] = origin, [_, dy, _] = direction, chart) do
    if abs(dy) < @eps do
      %{status: "parallel", t: nil, point: nil}
    else
      t = -y / dy
      [x, _, z] = point = add(origin, scale(direction, t))

      status =
        cond do
          t < 0 -> "backward"
          x < 0 or x > 6 or z < -6 or z > 0 -> "outside HERE"
          true -> "forward"
        end

      %{status: status, t: t, point: CardRelationings.point(point, chart)}
    end
  end

  defp crossing(origin, delta, s, sign) do
    n = s["normal"]
    den = dot(delta, n)

    if abs(den) > @eps do
      t = dot(sub(s["center"], origin), n) / den
      p = add(origin, scale(delta, t))
      uv = for axis <- ~w(u v), do: dot(sub(p, s["center"]), s[axis])

      if t >= -@eps and t <= 1 + @eps and Enum.all?(uv, &(abs(&1) <= 2 + @eps)) do
        %{point: sign.(p), uv: uv, t: max(0.0, t), back: 1 - max(0.0, t)}
      end
    end
  end

  defp box(origin, delta, [lo, hi], sign) do
    interval =
      Enum.zip([origin, delta, lo, hi])
      |> Enum.reduce_while({0.0, 1.0}, fn {p, d, a, b}, {l, h} = pair ->
        cond do
          abs(d) < @eps and (p < a or p > b) ->
            {:halt, nil}

          abs(d) < @eps ->
            {:cont, pair}

          true ->
            s = (a - p) / d
            e = (b - p) / d
            left = max(l, min(s, e))
            right = min(h, max(s, e))
            if left > right + @eps, do: {:halt, nil}, else: {:cont, {left, max(left, right)}}
        end
      end)

    if interval do
      {first, last} = interval

      %{
        first: first,
        last: last,
        point: sign.(add(origin, scale(delta, first))),
        exit: sign.(add(origin, scale(delta, last)))
      }
    end
  end

  # Distance to a closed segment is convex. Bracket its minimum before finding first contact.
  defp capsule(origin, delta, u, v, r) do
    axis = sub(v, u)
    length2 = dot(axis, axis)

    gap = fn t ->
      offset = sub(add(origin, scale(delta, t)), u)
      q = min(1, max(0, dot(offset, axis) / length2))
      norm(sub(offset, scale(axis, q))) - r
    end

    {_, m} =
      Enum.reduce(1..48, {0.0, 1.0}, fn _, {a, b} ->
        l = (2 * a + b) / 3
        h = (a + 2 * b) / 3
        if gap.(l) < gap.(h), do: {a, h}, else: {l, b}
      end)

    if gap.(m) <= @eps do
      {_, hit} =
        Enum.reduce(1..40, {0.0, m}, fn _, {a, b} ->
          t = (a + b) / 2
          if gap.(t) > @eps, do: {t, b}, else: {a, t}
        end)

      hit
    end
  end
end
