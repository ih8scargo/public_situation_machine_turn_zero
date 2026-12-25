defmodule PublicSituationMachineTurnZero.Floatationing.LatticeCourse do
  @moduledoc "Clip a finite native segment at the EIGHT grid, retaining address and signed direction."

  alias PublicSituationMachineTurnZero.Architecture.{CageCensus, CardRelationings}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon
  @epsilon 1.0e-9

  def trace(from, toward, lower) do
    direction = sub(toward, from)
    length = norm(direction)
    point = &add(from, scale(direction, &1))

    cuts =
      for {base, axis} <- Enum.with_index(lower),
          delta = Enum.at(direction, axis),
          abs(delta) > @epsilon,
          plane <- 0..8,
          t = (base + plane - Enum.at(from, axis)) / delta,
          t > @epsilon and t < 1 - @epsilon,
          do: t

    if length > @epsilon do
      [0.0 | Enum.sort([1.0 | cuts])]
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.reject(fn [a, b] -> b - a <= @epsilon end)
      |> Enum.map(fn [a, b] ->
        enter = point.(a)
        exit = point.(b)
        indices = Enum.zip_with(point.((a + b) / 2), lower, &floor(&1 - &2))
        cell = CageCensus.resolve(indices)

        %{
          address: cell && cell["id"],
          from: enter,
          toward: exit,
          extent: (b - a) * length,
          entry: crossing_face(cell, enter, direction),
          exit: crossing_face(cell, exit, direction),
          signed:
            Map.new(["A", "B"], fn chart ->
              {chart, Enum.map([enter, exit], &CardRelationings.point(&1, chart))}
            end)
        }
      end)
    else
      []
    end
  end

  defp crossing_face(nil, _, _), do: nil

  defp crossing_face(cell, point, direction) do
    faces =
      Enum.filter(cell["faces"], fn face ->
        [_, _, normal] = face["basis"]

        abs(dot(direction, normal)) > @epsilon and
          abs(dot(sub(point, face["origin"]), normal)) < @epsilon
      end)

    case faces do
      [face] -> Map.take(face, ["id", "interface", "opposite", "basis", "basisB"])
      _ -> nil
    end
  end
end
