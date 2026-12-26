defmodule PublicSituationMachineTurnZero.Architecture.CubicalFaceRegistration do
  @moduledoc "Signed finite face and Toe references from the ordered public civic cage."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    ClaspedSections
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9
  @side_ids ~w(side-1 side-2 side-3 side-4)

  def read(%{"id" => id, "index" => index, "source" => source, "native" => cage}, chart)
      when chart in ~w(A B) do
    [leading, trailing | sides] = cage["faces"]

    faces =
      [{leading, "leading-rim"}, {trailing, "trailing-rim"}] ++
        (sides
         |> Enum.chunk_every(4)
         |> Enum.with_index(1)
         |> Enum.flat_map(fn {four, interval} ->
           Enum.zip_with(four, @side_ids, &{&1, "interval-#{interval}/#{&2}"})
         end))

    %{
      occurrence: id,
      source: source,
      office: "public prepared Regarding",
      chart: chart,
      preceding: if(index > 1, do: "inscription-letter-#{index - 1}"),
      following: if(index < 25, do: "inscription-letter-#{index + 1}"),
      toes: %{
        leading: toe(id <> "/leading-rim", cage["leadingToe"], cage["from"], leading, chart),
        trailing: toe(id <> "/trailing-rim", cage["trailingToe"], cage["toward"], trailing, chart)
      },
      faces: Enum.map(faces, fn {corners, face} -> face(id <> "/" <> face, corners, chart) end)
    }
  end

  defp toe(id, native, frame, corners, chart) do
    point = signed(native, chart)
    center = signed(frame["origin"], chart)
    [_, _, normal] = basis = Enum.map(frame["basis"], &ClaspedSections.vector(&1, chart))
    [_, _, edge_from, edge_toward] = Enum.map(corners, &signed(&1, chart))

    %{
      face: id,
      point: point,
      rim_center: center,
      material_address: frame["address"],
      rim_frame: basis,
      ribbon_normal: normal,
      signed_offset: sub(point, center),
      extent: norm(sub(point, center)),
      ordered_rim_edge: [edge_from, edge_toward],
      native_return: CardRelationings.native_point(point, chart)
    }
  end

  defp face(id, native, chart) do
    [a, b, c, d] = corners = Enum.map(native, &signed(&1, chart))
    edges = Enum.zip_with([a, b, c, d], [b, c, d, a], &sub(&2, &1))
    [ab, bc, _, _] = edges
    winding = cross(ab, bc)
    center = scale(Enum.reduce(corners, &add/2), 0.25)

    with true <- norm(winding) > @tolerance,
         normal = unit(winding),
         departure = Enum.max(Enum.map(corners, &abs(dot(sub(&1, a), normal)))),
         true <- departure <= @tolerance,
         true <- convex?(edges, normal) do
      u = unit(ab)
      basis = [u, cross(normal, u), normal]
      local = Enum.map(corners, &CardThreshold.chart(&1, center, basis))

      inverse =
        Enum.map(local, fn coordinates ->
          coordinates
          |> CardThreshold.resolve(center, basis)
          |> CardRelationings.native_point(chart)
        end)

      %{
        id: id,
        ordered_four: corners,
        center: center,
        normal: normal,
        basis: basis,
        local_four: local,
        native_return: inverse,
        departure: departure,
        inverse_residual: Enum.max(Enum.zip_with(native, inverse, &norm(sub(&1, &2))))
      }
    else
      _ -> %{id: id, ordered_four: corners, refusal: "finite planar convex FOUR unavailable"}
    end
  end

  defp convex?(edges, normal) do
    next = tl(edges) ++ [hd(edges)]
    Enum.zip_with(edges, next, &dot(cross(&1, &2), normal)) |> Enum.all?(&(&1 > @tolerance))
  end

  defp signed(point, chart), do: CardRelationings.point(point, chart)
end
