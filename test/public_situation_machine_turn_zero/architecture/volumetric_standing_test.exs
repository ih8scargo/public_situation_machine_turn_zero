defmodule PublicSituationMachineTurnZero.Architecture.VolumetricStandingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    VolumetricStanding
  }

  test "the appointed encompassing midpoint and inscribed cylinder retain the independent local Cross" do
    %{"landinging" => landinging, "crossing" => crossing, "axial" => axial} =
      VolumetricStanding.registration()

    assert landinging["bounds"] == [[1.5, 0, -5.5], [7.5, 6, 0.5]]
    assert landinging["diameter"] == 6
    assert landinging["height"] == 6
    assert landinging["base"] == [4.5, 0, -2.5]
    assert landinging["top"] == [4.5, 6, -2.5]
    assert length(landinging["doors"]) == 8
    assert landinging["axisB"] == [0, 0, -1]
    assert landinging["postCenteredOverrunXZ"] == [1.5, 0.5]
    assert landinging["inverseResidual"] < 1.0e-9
    assert length(landinging["tangencies"]) == 4
    refute landinging["mountedGroundwardBinding"]
    assert crossing["encompassingXZ"] == [4.5, -2.5]
    assert crossing["successiveXZ"] == [[1.5, 0.5], [1.5, 0.5]]
    assert crossing["localA"] == [3, 2.4, -1]
    refute crossing["localToEncompassing"]
    refute crossing["encompassingVerticalDatum"]

    assert axial["referenceRayThroughBore"]
    refute axial["exteriorControl"]
    assert axial["reverseParameter"] < 0
    refute axial["reverseControl"]
    assert_in_delta axial["referenceSpan"], 1, 1.0e-9
    assert_in_delta axial["conditionalCornerMargin"], 0.235147186, 1.0e-9
    assert axial["inverseResidual"] < 1.0e-9
    refute axial["commonMount"]
  end

  test "native section controls preserve the prepared Tail and differentiate encounter and acquisition" do
    cards = CardMotor.initial()
    proposal = FurnishingSurface.ordinary_proposal(cards)
    reading = VolumetricStanding.read(cards, proposal, nil)
    seventh = reading["seventh"]
    assert_in_delta seventh["historicalArc"]["radius"], 1.3, 1.0e-9
    assert Enum.map(seventh["sections"], & &1["degrees"]) == [-45, 0, 45]
    assert Enum.all?(seventh["sections"], &(&1["inverseResidual"] < 1.0e-9))
    refute seventh["nativeCylinder"]

    reservation = reading["reservationing"]
    assert reservation["zero"]["id"] == "c-cage/0/0"
    assert reservation["candidateOne"]["id"] == "c-cage/0/1"
    assert_in_delta reservation["mouthSectionLength"], 0.212132034, 1.0e-9
    assert reservation["stock"]["allowancePerNewPocketing"] == 1.5
    refute reservation["operativeTail"]
    refute reservation["stock"]["newDebit"]
    refute reading["outward"]["productionPhase"]
    refute reading["outward"]["recipientGrant"]
    assert reading["netting"]["inletPlaneParameter"] < 0

    for %{"windowControls" => controls} <- reading["netting"]["sections"] do
      assert controls["forward"].inside
      assert controls["forward"].parameter > 0
      refute controls["exterior"].inside
      assert controls["reverse"].parameter < 0
      refute controls["evaluatedTerm"]
    end
  end
end
