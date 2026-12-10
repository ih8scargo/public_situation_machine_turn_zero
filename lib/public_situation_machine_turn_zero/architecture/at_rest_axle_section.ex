defmodule PublicSituationMachineTurnZero.Architecture.AtRestAxleSection do
  @moduledoc "Read-only v13 floor coupon in the retained native axle chart."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, Computatorium}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @floor_source "OneCubicalDoorway.model/2 · doorway:pretend-tc · four v13 floor sections"
  # The four unchanged floor pieces surrounding the bore in the v13 native model.
  @floor [
    [[2.64, 0.12, -3.36], [2.90, 0.16, -2.6]],
    [[3.10, 0.12, -3.36], [3.36, 0.16, -2.6]],
    [[2.90, 0.12, -3.36], [3.10, 0.16, -3.10]],
    [[2.90, 0.12, -2.90], [3.10, 0.16, -2.6]]
  ]

  def read do
    stock = Computatorium.native_world()["stock"]["cb:square-axle"]
    [[x, _, z], [xx, _, zz]] = stock["bounds"]
    axle = [[x, 0.12, z], [xx, 0.16, zz]]
    coordinates = for i <- [x, xx], j <- [0.12, 0.16], k <- [z, zz], do: [i, j, k]
    reciprocal = Enum.map(coordinates, &CardRelationings.point(&1, "B"))
    returned = Enum.map(reciprocal, &CardRelationings.native_point(&1, "B"))

    %{
      source: @floor_source,
      stock: stock,
      floor: @floor,
      axle: axle,
      origin: [3, 0.12, -3],
      basis: [[1, 0, 0], [0, 0, -1], [0, 1, 0]],
      axial_interval: [0.12, 0.16],
      width: xx - x,
      bore: 0.20,
      measured_in: "Native extent",
      reciprocal: reciprocal,
      inverse_residual: coordinates |> Enum.zip_with(returned, &norm(sub(&1, &2))) |> Enum.max()
    }
  end
end
