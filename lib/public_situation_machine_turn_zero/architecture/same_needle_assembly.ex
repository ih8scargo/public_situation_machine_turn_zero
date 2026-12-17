defmodule PublicSituationMachineTurnZero.Architecture.SameNeedleAssembly do
  @moduledoc "Read the authenticated Road against the native SEVENTH section beside TAMPING."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    FurnishingSurface,
    ProjectioningManifold,
    RibbonSection,
    SeamContacts,
    SeventhStaging
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2]

  @endpoint_tolerance 1.0e-9

  @doc "Read the same current receipt already verified by the signed TAMPING entrance."
  def read(cards, turn, native, chart) do
    receipt = turn["reciprocalSuccession"]
    road = receipt["road"]
    path = road["path"]
    point = &CardRelationings.point(&1, chart)
    frame = FurnishingSurface.geometry(0)
    corners = Enum.map(native.purchase["four"], point)
    needle = receipt["needleFrom"]

    %{
      source: "CardMotor · reciprocalSuccession · signed Road and retained opening",
      material: Map.take(receipt, ~w(turn material revision)),
      preceding_head: native.from_head,
      authored_head: receipt["authoredHead"],
      road: Map.take(road, ~w(registration developed interval)),
      needle:
        if needle do
          Map.merge(Map.take(needle, ~w(occasion preceding source)), %{
            "shaft" => Enum.map(needle["appointment"]["nativeShaft"], point),
            "pinning" => point.(needle["pinning"])
          })
        end,
      stage: SeventhStaging.observation(cards, turn["ship"]),
      seam: SeamContacts.finite_course(frame.seam, path, chart),
      bar: SeamContacts.finite_course(frame.bar, path, chart),
      ordered_opening: road_incidence(corners, Enum.map(path, point)),
      finite_road_section: finite_road_section(receipt, road, corners, frame, chart),
      terminal_road_comparison: terminal_road(road, point),
      second_yt_reference: Enum.map(native.purchase["ytTowardYt"], point),
      issued: %{
        tip_patch: nil,
        traversaling_subarc: nil,
        folded_face: nil,
        material_four: nil,
        second_yt: nil
      }
    }
  end

  defp terminal_road(
         %{"path" => [_, _ | _] = path, "developed" => developed, "registration" => registration},
         point
       )
       when developed >= 0.01 do
    cut = path |> Enum.reverse() |> Enum.dedup() |> SnailBody.prefix(0.01) |> Enum.reverse()

    %{
      source: registration,
      interval: [developed - 0.01, developed],
      points: Enum.map(cut, point),
      unit: "u"
    }
  end

  defp terminal_road(_, _), do: nil

  defp finite_road_section(
         %{"needleFrom" => %{}, "ribbonSection" => binding} = receipt,
         road,
         corners,
         frame,
         chart
       )
       when is_map(binding) do
    identity =
      Map.merge(RibbonSection.identity(road), Map.take(receipt, ~w(turn material revision)))

    if Map.take(binding, Map.keys(identity)) == identity do
      %{"native" => native, "source" => source} = RibbonSection.section(road)
      [leading, trailing | _] = native["faces"]
      point = &CardRelationings.point(&1, chart)

      %{
        source: source,
        binding: binding,
        chart: chart,
        leading_cap: Enum.map(leading, point),
        trailing_cap: Enum.map(trailing, point),
        ribbon_edges:
          Enum.map(native["ribbon"], fn edge ->
            points = Enum.map(edge, point)

            %{
              points: points,
              ordered_opening: road_incidence(corners, points),
              seam: SeamContacts.finite_course(frame.seam, edge, chart),
              bar: SeamContacts.finite_course(frame.bar, edge, chart)
            }
          end)
      }
    end
  end

  defp finite_road_section(_, _, _, _, _), do: nil

  # The filed Road can end on the receiving square. Keep an endpoint
  # comparison distinct from a finite through-hit on a segment interior.
  defp road_incidence(corners, path) do
    for {[from, toward], index} <- path |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index(),
        %{} = hit <- [ProjectioningManifold.incidence(corners, from, sub(toward, from))],
        hit.inside,
        hit.parameter >= -@endpoint_tolerance and hit.parameter <= 1 + @endpoint_tolerance do
      extent =
        if hit.parameter > @endpoint_tolerance and hit.parameter < 1 - @endpoint_tolerance,
          do: "segment interior",
          else: "segment endpoint"

      Map.merge(hit, %{segment: index, extent: extent})
    end
  end
end
