defmodule PublicSituationMachineTurnZero.GobbsTableStandingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    ClaspedSections,
    FurnishingSurface,
    NinthPerch,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  test "the structural projection retains its Table source through every elective furnishing pivot" do
    projection = FurnishingSurface.fifth_projection()
    assert projection.table == ClaspedSections.table("A")
    assert [projection.table.center, [6, 4, -2]] == AtRestBodilySection.read().chord
    refute projection.table.cob == List.last(AtRestBodilySection.read().chord)

    for pivot <- -2..2 do
      geometry = FurnishingSurface.geometry(pivot)
      assert geometry.fifth == projection.point
      assert geometry.aperture == projection.table.center
    end

    # Bill's separately recorded signed receiver. These are the printed center
    # coordinates, while the native witness reads all four full-precision corners.
    center = [5.474614899, 1.58, -0.926862797]
    assert_in_delta norm(sub(projection.point, center)), 3.811386822, 1.0e-9

    ninth = NinthPerch.read()

    for corners <- [ninth.readable.corners | ninth.aperture] do
      assert %{parameter: t, inside: false} =
               ProjectioningManifold.incidence(
                 corners,
                 projection.table.center,
                 projection.offset
               )

      assert t > 0 and t < 1
    end
  end
end
