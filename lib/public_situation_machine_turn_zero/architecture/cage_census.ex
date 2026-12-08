defmodule PublicSituationMachineTurnZero.Architecture.CageCensus do
  @moduledoc "The prepared native EIGHT cells and their directed unit-face charts."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    Computatorium,
    FurnishingSurface,
    InscriptionResolution
  }

  alias PublicSituationMachineTurnZero.Floatationing.Diorama

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, scale: 2, sub: 2]

  @geometry "source-world.json#/eight · Floatationing.Diorama.address/1"
  @projection_source "machine-atlas/third/opening-the-tuple/README.md#e-reciprocal-presentationing-and-three-projectionings"
  @appointment "twenty-sixth-seven-re-referencing.md#final-pre-issuance-appointmenting--at-rest-three-four-and-512-cages"
  @six_offices "twenty-eighth-re-standing.md#six-cubical-offices"
  @axes [
    {0, "X", [1, 0, 0], [0, 1, 0]},
    {1, "Y", [0, 1, 0], [0, 0, 1]},
    {2, "Z", [0, 0, 1], [1, 0, 0]}
  ]
  @reciprocal [[1, 0, 0], [0, -1, 0], [0, 0, -1]]

  def inventory do
    for x <- 0..7, y <- 0..7, z <- 0..7, do: resolve([x, y, z])
  end

  def address_ids do
    for x <- 0..7, y <- 0..7, z <- 0..7, do: Diorama.address([x, y, z]).id
  end

  def summary do
    cells = inventory()
    interfaces = cells |> Enum.flat_map(& &1["faces"]) |> Enum.frequencies_by(& &1["interface"])

    %{
      "bounds" => Computatorium.native_world()["eight"],
      "addresses" => length(cells),
      "localFaces" => Enum.sum(Map.values(interfaces)),
      "interiorInterfaces" => Enum.count(interfaces, fn {_, size} -> size == 2 end),
      "boundaryFaces" => Enum.count(interfaces, fn {_, size} -> size == 1 end),
      "curvedInscriptionPositions" => length(InscriptionResolution.curved_cages()),
      "geometrySource" => @geometry,
      "sourceDigest" =>
        cells |> :erlang.term_to_binary([:deterministic]) |> FurnishingSurface.digest(),
      "officeAppointments" => [
        %{"office" => "First Projectioning · FROM HERE", "source" => @projection_source},
        %{"office" => "Second Projectioning · THROUGH Regarding", "source" => @projection_source},
        %{
          "office" =>
            "Third Projectioning · THROUGH Appointmenting TOWARD the LONGHOUSE Gallery Road",
          "source" => @projection_source
        },
        %{"office" => "HOLDING THE LINE", "source" => @appointment},
        %{"office" => "PURCHASING SURFACE · Reciprocal Bearing", "source" => @six_offices},
        %{
          "office" => "RESONANCING THROUGH THE RETURN · STANDINGING LANDINGING",
          "source" => @six_offices
        }
      ],
      "missing" => [
        "signedFaceOfficeAssignment",
        "interfaceSeamAndStitchRegistration"
      ]
    }
  end

  def resolve("EIGHT/" <> <<x, ?/, y, ?/, z>>) when x in ?0..?7 and y in ?0..?7 and z in ?0..?7,
    do: resolve([x - ?0, y - ?0, z - ?0])

  def resolve([_, _, _] = indices) do
    case Diorama.address(indices) do
      %{id: id, center: center} ->
        %{
          "id" => id,
          "indices" => indices,
          "center" => center,
          "frameB" => CardRelationings.point(center, "B"),
          "inverseToA" =>
            center |> CardRelationings.point("B") |> CardRelationings.native_point("B"),
          "faces" =>
            for(axis <- @axes, sign <- [-1, 1], do: face(id, indices, center, axis, sign))
        }

      nil ->
        nil
    end
  end

  def resolve(_), do: nil

  defp face(id, indices, center, {dimension, axis, direction, u}, sign) do
    normal = scale(direction, sign)
    v = cross(normal, u)
    origin = add(center, scale(normal, 0.5))
    suffix = axis <> "/" <> to_string(sign)
    neighbor = indices |> List.update_at(dimension, &(&1 + sign)) |> Diorama.address()
    plane = Enum.at(indices, dimension) + if(sign == 1, do: 1, else: 0)
    lateral = List.delete_at(indices, dimension)
    interface = Enum.join(["EIGHT", "face", axis, plane | lateral], "/")
    frame = [u, v, normal]

    %{
      "id" => id <> "/face/" <> suffix,
      "interface" => interface,
      "origin" => origin,
      "basis" => frame,
      "originB" => CardRelationings.point(origin, "B"),
      "basisB" =>
        Enum.map(frame, fn vector ->
          sub(
            CardRelationings.point(add(origin, vector), "B"),
            CardRelationings.point(origin, "B")
          )
        end),
      "corners" =>
        Enum.map(
          [[-0.5, -0.5, 0], [0.5, -0.5, 0], [0.5, 0.5, 0], [-0.5, 0.5, 0]],
          &CardThreshold.resolve(&1, origin, frame)
        ),
      "opposite" => neighbor && neighbor.id <> "/face/" <> axis <> "/" <> to_string(-sign),
      "neighbor" => neighbor && neighbor.id,
      "forward" => neighbor && @reciprocal,
      "inverse" => neighbor && @reciprocal,
      "office" => nil,
      "seam" => nil,
      "stitch" => nil,
      "source" => @geometry
    }
  end
end
