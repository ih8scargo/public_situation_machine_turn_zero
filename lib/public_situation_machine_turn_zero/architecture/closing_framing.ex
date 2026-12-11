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
    b = read("B")
    basis = [[1, 0, 0], [0, 0, -1], [0, 1, 0]]

    for {key, label, normal} <- [
          {"floor", "Grounding Flooring FROM HERE", [0, 1, 0]},
          {"acquiredCeiling", "Acquired Ceiling FROM HERE", [0, -1, 0]},
          {"approachingFloor", "Approaching Flooring FROM HERE", [0, 1, 0]},
          {"nextApproachingCeiling", "THIS NEXT APPROACHING CEILING FROM HERE", [0, -1, 0]}
        ] do
      corners = ProjectioningManifold.square(a[key], basis, 6)["corners"]
      corners = if normal == [0, 1, 0], do: corners, else: Enum.reverse(corners)

      %{
        key: key,
        label: label,
        source: @record["closure"]["source"],
        a: %{center: a[key], normal: normal, corners: corners},
        b: %{
          center: b[key],
          normal: sub(CardRelationings.point(add(a[key], normal), "B"), b[key]),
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
