defmodule PublicSituationMachineTurnZero.Architecture.NinthPerchTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, Computatorium, NinthPerch}

  test "the ordinary Thing registers the mounted stock and the independent ordered Flat" do
    perch = NinthPerch.read()
    thing = Enum.find(AtRestScene.read().things, &(&1.id == perch.id))
    assert thing.registration.perch == perch
    assert [%{kind: :face, inscription: _, points: flat} | solids] = thing.shapes
    assert flat == perch.readable.corners
    assert length(solids) == 6
    assert Enum.all?(solids, &(&1.kind == :box && &1.solid))
    assert perch.readable.normal == [0, 0, -1]
    assert_in_delta perch.readable.thickness, 0.02, 1.0e-12
    assert perch.reciprocal.residual < 1.0e-12
    assert perch.groundward.origin == hd(Computatorium.native_world()["fixed"]["post"])
    assert Enum.all?(Enum.concat(perch.groundward.contacts), &(Enum.at(&1, 1) == 0))
  end

  test "both finite faces pass the seated and reverse rays while the inherited controls refuse" do
    perch = NinthPerch.read()
    assert perch.optics.eye.through
    assert perch.optics.aimed_light.through
    assert perch.optics.reciprocal_eye.through
    refute perch.optics.upper_inherited.through
    refute perch.optics.five_control.through
    assert [near, far, eighth] = perch.optics.eye.hits
    assert near.parameter < far.parameter and far.parameter < eighth.parameter
    assert eighth.point == perch.eighth_reference
    assert_in_delta eighth.parameter, 1.0, 1.0e-12
    assert %{fitted_mount: nil} = Computatorium.ninth_join()
  end
end
