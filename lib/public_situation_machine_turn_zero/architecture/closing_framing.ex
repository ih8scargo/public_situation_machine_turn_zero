defmodule PublicSituationMachineTurnZero.Architecture.ClosingFraming do
  @moduledoc "Reciprocal readback of the independently qualified Storybook framing PRETEND."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ConjointDiorama,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2, norm: 1]

  @path Path.expand("../../../priv/grounding/twenty-fifth/closing-framing.json", __DIR__)
  @external_resource @path
  @record File.read!(@path) |> Jason.decode!()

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
