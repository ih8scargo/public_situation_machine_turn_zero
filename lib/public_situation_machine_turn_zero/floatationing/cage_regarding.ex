defmodule PublicSituationMachineTurnZero.Floatationing.CageRegarding do
  @moduledoc "Read-only Regarding of a native EIGHT cage and its directed faces."

  alias PublicSituationMachineTurnZero.Architecture.{CageCensus, CardRelationings, Computatorium}

  def reference(world) do
    %{
      summary: CageCensus.summary(),
      addresses: CageCensus.address_ids(),
      enclosure: world.eight,
      post: Computatorium.native_world()["fixed"]["post"]
    }
  end

  def read(params, reference) do
    with true <- params["census"] == reference.summary["sourceDigest"] || :stale,
         chart when chart in ["A", "B"] <- params["chart"],
         address when is_binary(address) <- params["address"],
         %{} = cell <- CageCensus.resolve(address),
         %{} = face <- find_face(cell, params["face"]),
         direction when direction in ["selected", "reciprocal"] <- params["direction"] do
      select(cell, face, chart, direction)
    else
      :stale -> %{status: :stale}
      _ -> %{status: :invalid}
    end
  end

  defp find_face(cell, id), do: Enum.find(cell["faces"], &(&1["id"] == id))

  defp select(cell, face, chart, "selected"), do: reading(:ok, cell, face, chart)

  defp select(cell, %{"neighbor" => nil} = face, chart, "reciprocal"),
    do: reading(:boundary, cell, face, chart)

  defp select(_cell, face, chart, "reciprocal") do
    neighbor = CageCensus.resolve(face["neighbor"])
    reading(:ok, neighbor, find_face(neighbor, face["opposite"]), chart)
  end

  defp reading(status, cell, face, chart) do
    native_origin = face["origin"]
    origin = CardRelationings.point(native_origin, chart)

    %{
      status: status,
      address: cell["id"],
      indices: cell["indices"],
      face: face,
      chart: chart,
      signed: %{
        center: CardRelationings.point(cell["center"], chart),
        origin: origin,
        basis: if(chart == "A", do: face["basis"], else: face["basisB"]),
        corners: Enum.map(face["corners"], &CardRelationings.point(&1, chart)),
        inverse_origin: CardRelationings.native_point(origin, chart),
        inverse_corners:
          Enum.map(face["corners"], fn corner ->
            corner |> CardRelationings.point(chart) |> CardRelationings.native_point(chart)
          end)
      },
      cell_faces: Enum.map(cell["faces"], & &1["corners"])
    }
  end
end
