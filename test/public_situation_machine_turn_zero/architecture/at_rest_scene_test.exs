defmodule PublicSituationMachineTurnZero.Architecture.AtRestSceneTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CivicInstrument,
    Computatorium,
    ProjectioningManifold,
    ResponsiveApproach
  }

  test "the ordinary scene retains exact distinct transverse, HERE and surveyed source addresses" do
    scene = AtRestScene.read()
    things = Map.new(scene.things, &{&1.id, &1})
    frame = Computatorium.reference()
    [from, toward] = frame.seam
    seam = things["working-seam"]

    assert seam.shapes == [%{kind: :line, points: frame.seam}]
    assert seam.registration.from == from
    assert seam.registration.toward == toward
    assert seam.registration.axis == Computatorium.axes().across
    assert seam.registration.extent == Computatorium.measures().contiguous_square
    assert things["transverse-bar"].shapes == [%{kind: :line, points: frame.bar}]
    assert things["projectioning-cross"].origin == CivicInstrument.source()["cross"]["point"]
    assert things["projectioning-crossing"].origin != things["projectioning-cross"].origin

    assert things["here"].registration["corners"] ==
             ProjectioningManifold.reliable()["here"]["corners"]

    assert things["cob"].origin == CivicInstrument.source()["registration"]["cob"]["point"]

    for door <- ResponsiveApproach.source()["doors"] do
      assert things[door["id"]].shapes == [%{kind: :face, points: door["points"]}]
    end

    assert scene.geometry_revision == AtRestScene.read().geometry_revision
  end
end
