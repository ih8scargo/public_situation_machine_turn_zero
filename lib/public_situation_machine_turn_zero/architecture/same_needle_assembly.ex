defmodule PublicSituationMachineTurnZero.Architecture.SameNeedleAssembly do
  @moduledoc "Read the authenticated Road against the native SEVENTH section beside TAMPING."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    FurnishingSurface,
    ProjectioningManifold,
    SeamContacts,
    SeventhStaging
  }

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
