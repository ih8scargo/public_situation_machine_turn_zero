defmodule PublicSituationMachineTurnZero.Architecture.SeatBackCap do
  @moduledoc "Finite, reversible geometry of the filed Seat-back CAP."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedSections,
    Computatorium
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, sub: 2, norm: 1, scale: 2]

  @source "source-world.json#/stock/cb:seat-back"
  @epsilon 1.0e-9
  @axes [
    {[1, 0, 0], ["X−", "X+"]},
    {[0, 1, 0], ["Y−", "Y+"]},
    {[0, 0, 1], ["Z−", "Z+"]}
  ]

  def read(origin, target), do: read_stock(origin, target, "cb:seat-back")

  def read_stock(origin, target, stock) when stock in ["cb:seat-back", "cb:monitor"] do
    bounds = Computatorium.native_world()["stock"][stock]["bounds"]
    vector = sub(target, origin)
    extent = norm(vector)

    if extent > @epsilon do
      direction = scale(vector, 1 / extent)

      with ranges when length(ranges) == 3 <- slabs(bounds, origin, direction),
           start <- Enum.max(Enum.map(ranges, & &1.near)),
           stop <- Enum.min(Enum.map(ranges, & &1.far)),
           enter <- max(start, 0.0),
           leave <- min(stop, extent),
           true <- enter <= leave + @epsilon do
        enter = min(enter, extent)
        finish = max(enter, leave)

        state =
          cond do
            finish - enter <= @epsilon or Enum.any?(ranges, & &1.coplanar) -> :graze
            start < -@epsilon -> :start_inside
            true -> :crossing
          end

        entry = if start >= -@epsilon, do: contact(origin, direction, enter, bounds)

        exit =
          if stop <= extent + @epsilon, do: contact(origin, direction, finish, bounds)

        events = Enum.reject([entry, exit], &is_nil/1)

        reverse =
          Enum.map(Enum.reverse(events), fn event ->
            %{
              event
              | distance: extent - event.distance,
                faces: Enum.map(event.faces, &Map.update!(&1, :side, fn side -> -side end))
            }
          end)

        %{
          source:
            if(stock == "cb:seat-back", do: @source, else: "source-world.json#/stock/cb:monitor"),
          state: state,
          interval: [enter, finish],
          length: finish - enter,
          extent: extent,
          entry: entry,
          exit: exit,
          clips_at_target: stop > extent + @epsilon,
          charts:
            Map.new(["A", "B"], fn chart ->
              {chart,
               %{
                 origin: CardRelationings.point(origin, chart),
                 target: CardRelationings.point(target, chart),
                 forward: Enum.map(events, &signed(&1, chart)),
                 reverse: Enum.map(reverse, &signed(&1, chart))
               }}
            end)
        }
      else
        _ -> nil
      end
    end
  end

  defp slabs([low, high], origin, direction) do
    Enum.zip([low, high, origin, direction])
    |> Enum.flat_map(fn {min, max, p, v} ->
      cond do
        abs(v) > @epsilon ->
          {near, far} = Enum.min_max([(min - p) / v, (max - p) / v])
          [%{near: near, far: far, coplanar: false}]

        p >= min - @epsilon and p <= max + @epsilon ->
          [
            %{
              near: -1.0e100,
              far: 1.0e100,
              coplanar: abs(p - min) <= @epsilon or abs(p - max) <= @epsilon
            }
          ]

        true ->
          []
      end
    end)
  end

  defp contact(origin, direction, distance, [low, high]) do
    point = add(origin, scale(direction, distance))

    faces =
      for {coordinate, min, max, {axis, [lower, upper]}} <- Enum.zip([point, low, high, @axes]),
          {boundary, label, outward} <- [{min, lower, scale(axis, -1)}, {max, upper, axis}],
          abs(coordinate - boundary) <= @epsilon,
          do: %{label: label, outward: outward, side: dot(direction, outward)}

    %{distance: distance, point: point, faces: faces}
  end

  defp signed(event, chart) do
    point = CardRelationings.point(event.point, chart)
    inverse = CardRelationings.native_point(point, chart)

    %{
      event
      | point: point,
        faces:
          Enum.map(
            event.faces,
            &Map.update!(&1, :outward, fn normal -> ClaspedSections.vector(normal, chart) end)
          )
    }
    |> Map.put(:native_inverse, inverse)
    |> Map.put(:residual, norm(sub(inverse, event.point)))
  end
end
