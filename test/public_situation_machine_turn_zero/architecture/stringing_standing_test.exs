defmodule PublicSituationMachineTurnZero.Architecture.StringingStandingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CivicInstrument,
    FurnishingSurface,
    VolumetricStanding
  }

  test "the chest reference, existing COB and axial section retain independent signed registrations" do
    cards = CardMotor.initial()
    proposal = FurnishingSurface.ordinary_proposal(cards)
    read = VolumetricStanding.read(cards, proposal, nil)

    standing = read["stringing"]
    identity = CivicInstrument.source()["registration"]["cob"]["registeredAddress"]
    assert standing["thing"]["address"] == identity
    assert standing["unVanishing"]["regardableThrough"] == identity
    assert standing["unVanishing"]["originCoordinate"] == nil

    chest = standing["unVanishing"]["chestLandmark"]
    assert chest["a"] == [3, 1.43, -2.96]
    assert chest["b"] == CardRelationings.point(chest["a"], "B")
    assert chest["inverseResidual"] < 1.0e-9

    axial = standing["axialPresentation"]
    assert axial["squareAxle"]["a"] == read["axial"]["stock"]
    assert axial["crossing"]["encompassingXZ"] == [4.5, -2.5]
    assert axial["crossing"]["localA"] == [3, 2.4, -1]
    assert axial["referenceRayThroughBore"]
    assert_in_delta axial["tableReferenceSpan"], 1, 1.0e-9
    assert axial["tableInverseResidual"] < 1.0e-9
    assert axial["boreRim"]["inverseResidual"] < 1.0e-9
    assert axial["boreLowerRim"]["inverseResidual"] < 1.0e-9
    assert_in_delta axial["sectionThickness"], 0.04, 1.0e-9
    assert axial["cobThrough"]["a"] == [[4.5, 4, -2], [6, 4, -2], [7.5, 4, -2]]
    assert axial["supportedTransfer"] == read["axial"]["supportedTransfer"]
    assert axial["fittedAssembly"] == nil
    assert axial["embodiedToAxialTransform"] == nil
    assert standing["volumetricOffices"]["conversion"] == nil
    assert standing["materialStanding"] == nil
    assert proposal["draftDigest"] == nil
  end
end
