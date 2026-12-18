defmodule PublicSituationMachineTurnZero.Architecture.ClosingFraming do
  @moduledoc "Reciprocal readback of the independently qualified Storybook framing PRETEND."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ConjointDiorama,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2, norm: 1]

  @path Path.expand("../../../priv/grounding/twenty-fifth/closing-framing.json", __DIR__)
  @external_resource @path
  @record File.read!(@path) |> Jason.decode!()

  def offices do
    a = read("A")

    boundaries(
      a["floor"],
      a["acquiredCeiling"],
      a["approachingFloor"],
      a["nextApproachingCeiling"],
      @record["closure"]["source"]
    )
    |> Enum.map(fn
      %{key: "acquiredCeiling"} = office -> %{office | label: "Acquired Ceiling FROM HERE"}
      office -> office
    end)
  end

  def current(%{
        floor: floor,
        ceiling: ceiling,
        approaching_floor: approaching_floor,
        approaching_ceiling: approaching_ceiling
      }) do
    boundaries(
      floor,
      ceiling,
      approaching_floor,
      approaching_ceiling,
      "ConjointDiorama.framing/2"
    )
  end

  defp boundaries(floor, ceiling, approaching_floor, approaching_ceiling, source) do
    basis = [[1, 0, 0], [0, 0, -1], [0, 1, 0]]

    for {key, label, center, normal} <- [
          {"floor", "Grounding Flooring FROM HERE", floor, [0, 1, 0]},
          {"acquiredCeiling", "Ceiling Closure FROM HERE", ceiling, [0, -1, 0]},
          {"approachingFloor", "Approaching Flooring FROM HERE", approaching_floor, [0, 1, 0]},
          {"nextApproachingCeiling", "THIS NEXT APPROACHING CEILING FROM HERE",
           approaching_ceiling, [0, -1, 0]}
        ] do
      corners = ProjectioningManifold.square(center, basis, 6)["corners"]
      corners = if normal == [0, 1, 0], do: corners, else: Enum.reverse(corners)
      reciprocal = CardRelationings.point(center, "B")

      %{
        key: key,
        label: label,
        source: source,
        a: %{center: center, normal: normal, corners: corners},
        b: %{
          center: reciprocal,
          normal: sub(CardRelationings.point(add(center, normal), "B"), reciprocal),
          corners: Enum.map(corners, &CardRelationings.point(&1, "B"))
        }
      }
    end
  end

  def read(face) do
    closure = @record["closure"]
    floor = TraversalingPurchase.medium()["zero"]
    ceiling = add(floor, sub(closure["ceiling"], closure["floor"]))

    registered = %{"standing" => "acquired", "floor" => floor, "ceiling" => ceiling}
    successor = ConjointDiorama.framing([%{"index" => 1, "wholeFraming" => registered}], face)
    [boundary] = successor.completed

    %{
      "source" => @record,
      "floor" => CardRelationings.point(floor, face),
      "acquiredCeiling" => boundary.point,
      "approachingFloor" => successor.floor,
      "nextApproachingCeiling" => successor.ceiling,
      "residual" => norm(sub(successor.floor, boundary.point))
    }
  end
end
