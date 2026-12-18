defmodule PublicSituationMachineTurnZero.Architecture.BowStringRegard do
  @moduledoc "The retained Bow String and the appointed center Return in the existing signed Screen charts."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  def read(%{source: wall_source, face: wall}, chart) do
    [lower, _, _, upper_left] = wall["corners"]
    edge_midpoint = midpoint(lower, upper_left)
    upright = sub(edge_midpoint, lower)
    center = wall["center"]
    base = sub(center, edge_midpoint)
    stock = CardMotor.native_subject(%{"ordinal" => 8})
    [path] = stock["paths"]
    distal = List.last(path)

    %{
      triangle: %{
        source: wall_source,
        edge: signed([lower, upper_left], chart),
        edge_midpoint: point(edge_midpoint, chart),
        half_edge: norm(upright),
        full_edge: norm(sub(upper_left, lower)),
        upright: signed([lower, edge_midpoint], chart),
        base: signed([edge_midpoint, center], chart),
        diagonal: signed([lower, center], chart),
        diagonal_extent: norm(sub(center, lower)),
        normalized_dot: dot(base, upright) / (norm(base) * norm(upright)),
        mounted: nil
      },
      screen: %{
        source: wall_source,
        corners: signed(wall["corners"], chart),
        center: point(center, chart),
        projected_four: point(ProjectioningManifold.reliable()["monitor"]["center"], chart)
      },
      bow_string: %{
        source: stock["source"],
        identity: stock["id"],
        forward: signed(path, chart),
        original_return: signed(Enum.reverse(path), chart),
        chord: norm(sub(distal, hd(path))),
        developed:
          path
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.sum_by(fn [p, q] -> norm(sub(q, p)) end),
        center_return: signed([distal, center], chart),
        original_return_gap: norm(sub(hd(path), center)),
        inverse_residual:
          Enum.zip_with([distal, center], signed([distal, center], chart), fn p, q ->
            norm(sub(p, CardRelationings.native_point(q, chart)))
          end)
          |> Enum.max(),
        mounted: nil,
        finite_passage: nil
      },
      own_screen: nil
    }
  end

  def with_local(reading, %{receiver: %{corners: corners, origin: origin}, turn: index}) do
    owner_screen(
      reading,
      corners,
      origin,
      "AtRestOpening.receiver · saved TWO",
      index,
      "prepared"
    )
  end

  def with_local(reading, _), do: reading

  def with_recorded(reading, %{"plane" => plane, "index" => index}, chart) do
    owner_screen(
      reading,
      signed(plane["corners"], chart),
      point(plane["center"], chart),
      "CardMotor · same authenticated TURN receiver",
      index,
      "recorded"
    )
  end

  defp owner_screen(reading, corners, origin, source, index, phase) do
    center = corners |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)
    start = hd(reading.bow_string.center_return)

    %{
      reading
      | own_screen: %{
          source: source,
          turn: index,
          phase: phase,
          center: center,
          corners: corners,
          center_residual: norm(sub(center, origin)),
          bow_comparison: [start, center],
          mounted: nil
        }
    }
  end

  defp midpoint(a, b), do: scale(add(a, b), 0.5)
  defp point(native, chart), do: CardRelationings.point(native, chart)
  defp signed(path, chart), do: Enum.map(path, &point(&1, chart))
end
