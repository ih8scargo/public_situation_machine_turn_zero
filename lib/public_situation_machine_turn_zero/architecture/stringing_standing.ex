defmodule PublicSituationMachineTurnZero.Architecture.StringingStanding do
  @moduledoc "The embodied UN-VANISHING office and its Regardable locality in the one registered COB."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CivicInstrument,
    Computatorium,
    FurnishingSurface,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @authority "Human supplemental addendum · THIS ONE NEVER-ENDING STRINGING THING and the UN-VANISHING POINT"
  @identity_source "docs/architecture/constitutional-operationings/round-nine-appointmenting.txt#L545-L561"
  @pivot_source "continuing-relationings.json#/pivot/lower"
  @body_source "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json#/landmarks/chest"
  @composition "docs/architecture/inspectioning/one-working-machine/composition.json"

  def read(axial, crossing, prior) do
    native = CivicInstrument.source()["registration"]["cob"]
    body = TraversalingPurchase.medium()
    chest = FurnishingSurface.chest_reference()

    %{"table-bore" => [top_rim, bottom_rim | _], "cob-table-through" => [cob_through | _]} =
      Computatorium.stringing_sections()

    %{
      "authority" => @authority,
      "thing" => %{
        "name" => "THIS ONE NEVER-ENDING BOBBINING STRINGING THING",
        "address" => native["registeredAddress"],
        "identitySource" => @identity_source,
        "registrationSource" => native["filing"],
        "bobbining" => "continuing supply and take-up of the Human's measured Line"
      },
      "unVanishing" => %{
        "origin" => "FROM WITHIN the Constitutioning Human through the lungs and chest",
        "originCoordinate" => nil,
        "chestLandmark" => signed(chest, @body_source),
        "seat" => signed(body["seat"], "CardRelationings.source/0 · seat"),
        "sacralPivot" => signed(body["sacral"], "CardRelationings.source/0 · pivot"),
        "pivotAxis" => body["gimbalizing"]["axis"],
        "pivotSource" => @pivot_source,
        "chestToLocalCrossing" => norm(sub(crossing["localA"], chest)),
        "regardableThrough" => native["registeredAddress"]
      },
      "axialPresentation" => %{
        "office" => "Regard the Human's current Standing through the axial locality",
        "apertureSource" => @composition <> "#table-bore",
        "boreRim" => signed_path(top_rim),
        "boreLowerRim" => signed_path(bottom_rim),
        "sectionThickness" => norm(sub(hd(top_rim), hd(bottom_rim))),
        "cobThroughSource" => @composition <> "#cob-table-through",
        "cobThrough" => signed_path(cob_through),
        "squareAxle" => signed_path(axial["stock"]),
        "crossing" => Map.take(crossing, ~w(encompassingXZ localA localB localToEncompassing)),
        "crossingToTableB" => axial["ray"],
        "referenceRayThroughBore" => axial["referenceRayThroughBore"],
        "tableReferenceSpan" => axial["referenceSpan"],
        "tableInverseResidual" => axial["inverseResidual"],
        "fittedAssembly" => nil,
        "embodiedToAxialTransform" => nil,
        "supportedTransfer" => axial["supportedTransfer"]
      },
      "volumetricOffices" => %{
        "inVoluming" => "embodied through the lungs and chest",
        "sixth" => "reliable volumetric reference",
        "seventh" => "particularized EN-VOLUMING through reciprocal Bearing",
        "conversion" => nil
      },
      "materialStanding" => material_standing(prior)
    }
  end

  defp material_standing(nil), do: nil

  defp material_standing(prior) do
    succession = prior["reciprocalSuccession"]

    %{
      "turn" => prior["index"],
      "binding" => succession["ribbonSection"],
      "collar" =>
        Map.take(
          get_in(succession, ["receivingFitment", "collar"]) || %{},
          ~w(source from toward inverseResidual)
        ),
      "heldTail" => get_in(succession, ["twoArrows", "tail", "held"])
    }
  end

  defp signed(point, source) do
    reciprocal = CardRelationings.point(point, "B")

    %{
      "source" => source,
      "a" => point,
      "b" => reciprocal,
      "inverseResidual" => norm(sub(point, CardRelationings.native_point(reciprocal, "B")))
    }
  end

  defp signed_path(points) do
    reciprocal = Enum.map(points, &CardRelationings.point(&1, "B"))

    residual =
      Enum.zip_with(points, reciprocal, fn a, b ->
        norm(sub(a, CardRelationings.native_point(b, "B")))
      end)
      |> Enum.max()

    %{"a" => points, "b" => reciprocal, "inverseResidual" => residual}
  end
end
