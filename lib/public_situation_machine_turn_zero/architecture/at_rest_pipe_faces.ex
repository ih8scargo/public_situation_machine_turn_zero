defmodule PublicSituationMachineTurnZero.Architecture.AtRestPipeFaces do
  @moduledoc "Crosswalk from the native pipe slice to the authorized ordinary face read."

  alias PublicSituationMachineTurnZero.Floatationing.Diorama
  alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, CoBuildingGeometry}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  @model CoBuilding.model(CoBuilding.new())
  @pipe CoBuilding.selected(@model, "cb:yt-pipe")
  @tail CoBuilding.selected(@model, "cb:tail-return")
  @outer Diorama.outer_facets(@pipe, 20..31)
  @mesh @pipe.source_geometry
  @exposed MapSet.new(@mesh.faces, &Enum.sort/1)
  @occurrences (for station <- 20..31,
                    sector <- 0..7,
                    {corners, face} <-
                      Enum.with_index(Enum.at(@mesh.cells, station * 8 + sector).faces) do
                  %{
                    id: "cb:yt-pipe/cell/#{station}/#{sector}/face/#{face}",
                    station: station,
                    sector: sector,
                    native_face: face,
                    corners: corners,
                    boundary: MapSet.member?(@exposed, Enum.sort(corners)),
                    outer_id: if(face == 2, do: Enum.at(@outer, (station - 20) * 8 + sector).id)
                  }
                end)
  @by_id Map.new(@occurrences, &{&1.id, &1})
  @by_outer Map.new(Enum.filter(@occurrences, & &1.outer_id), &{&1.outer_id, &1})
  @additional Enum.filter(@occurrences, &(&1.boundary && is_nil(&1.outer_id)))

  def ring_points, do: @pipe.points
  def points, do: Enum.slice(ring_points(), 20..32)
  def tail_comparison, do: @tail.historical_v7_points
  def revision, do: @pipe.source_hash
  def outer, do: @outer
  def additional_boundary_ids, do: Enum.map(@additional, & &1.id)

  def census do
    exposed = Enum.count(@occurrences, & &1.boundary)

    %{
      revision: revision(),
      native_cells: length(@occurrences) |> div(6),
      directed_occurrences: length(@occurrences),
      emitted_boundary_occurrences: exposed,
      native_internal_occurrences: length(@occurrences) - exposed,
      carried_outer_addresses: map_size(@by_outer),
      added_ordinary_boundary_addresses: length(@additional)
    }
  end

  def occurrence(id), do: @by_id[id] || @by_outer[id]

  def native_frame(%{corners: [a, b, _, d] = corners}) do
    u = unit(sub(b, a))
    normal = unit(cross(sub(b, a), sub(d, a)))
    center = CoBuildingGeometry.centroid(corners)

    %{
      center: center,
      basis: [u, cross(normal, u), normal],
      corners: corners,
      ordered_edge_extents:
        corners |> Enum.zip(tl(corners) ++ [a]) |> Enum.map(fn {p, q} -> norm(sub(q, p)) end),
      planar_departure: corners |> Enum.map(&abs(dot(sub(&1, a), normal))) |> Enum.max()
    }
  end
end
