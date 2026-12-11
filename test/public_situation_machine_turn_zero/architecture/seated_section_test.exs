defmodule PublicSituationMachineTurnZero.Architecture.SeatedSectionTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ResponsiveApproach,
    SeatedSection,
    TheatreStanding,
    TransverseRegarding
  }

  test "native contact comparisons expose the remaining load gap through the held Seat" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "seat-trial"})

    report = reading(cards)
    assert report["occupiedComputationally"]
    assert report["equalized"]
    assert report["table"]["halves"] == [1.5, 1.5]
    assert_in_delta report["nativeStock"]["backOnPan"]["area"], 0.007, 1.0e-9
    assert_in_delta report["nativeStock"]["cushionOnPanTrial"]["area"], 0.4624, 1.0e-9
    assert_in_delta report["nativeStock"]["axleToPanGap"], 0.1, 1.0e-9
    assert report["nativeStock"]["axleBaseToZero"] == [0, 0, 1]
    assert_in_delta report["nativeStock"]["oneBearing"]["axleBoreMargin"], 0.0132257143, 1.0e-9
    assert report["nativeStock"]["oneBearing"]["axleFaceArea"] == 0
    assert report["nativeStock"]["oneBearing"]["panFaceArea"] > 0
    assert Enum.map(report["wedgings"], & &1["signedNormalChange"]) == [0, 0]
    assert length(report["preparedBinding"]) == 4
    assert Enum.all?(report["preparedBinding"], &(length(&1["sectionTests"]) == 2))
    refute report["mountedSupport"]
    refute report["mountedBinding"]

    for p <- [report["sacrum"] | Map.values(report["hips"])] do
      assert p["B"] == CardRelationings.point(p["A"], "B")
    end
  end

  test "local variance and wrong antecedent retain both held hips and the acquired TURN" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "seat-trial"})

    {:ok, cards} =
      regard(cards, %{"action" => "point", "along" => 0, "pivot" => 25, "address" => [0, 0]})

    {:ok, authored} =
      CardMotor.command(cards, :ft, "ordinary_text", %{"text" => "Seat", "turn" => "0"})

    {:ok, bent} = regard(authored, %{"action" => "interpolate", "index" => 2})
    {:ok, returned} = regard(bent, %{"action" => "interpolate", "index" => 4})
    rest = reading(authored)
    changed = reading(bent)
    reset = reading(returned)

    [xt, yt] = Enum.map(changed["wedgings"], & &1["signedNormalChange"])
    assert abs(xt) > 1.0e-9
    assert abs(yt) > 1.0e-9
    assert xt != yt
    assert changed["hips"] == rest["hips"]
    assert reset["hips"] == rest["hips"]
    assert Enum.map(reset["wedgings"], & &1["signedNormalChange"]) == [0, 0]
    assert TheatreStanding.current_turn(bent) == TheatreStanding.current_turn(returned)

    stale = reading(bent, &put_in(&1, ["variance", "currentB"], [0, 0, 0]))
    assert Enum.map(stale["wedgings"], & &1["signedNormalChange"]) == [nil, nil]
  end

  test "two opposed Handle prospects report the same corner address in both WEDGINGS" do
    cards = CardMotor.initial()
    proposal = FurnishingSurface.ordinary_proposal(cards)

    region =
      FurnishingSurface.ordinary_resolution(
        proposal,
        FurnishingSurface.road_registration(proposal)
      )

    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    approach = ResponsiveApproach.initial()
    limit = TransverseRegarding.limit()

    [at_rest, behind, ahead] =
      for station <- [0, -limit, limit] do
        handle =
          TransverseRegarding.waistband(
            Computatorium.reference(),
            %{approach | bar_scan: station},
            proposal
          )

        report = SeatedSection.read(cards, proposal, region, body, handle)
        Enum.map(report["wedgings"], & &1["handleComparison"])
      end

    assert Enum.map(at_rest, & &1["signedNormalChange"]) == [0, 0]
    assert Enum.map(behind, & &1["degrees"]) == [-45, -45]
    assert Enum.map(ahead, & &1["degrees"]) == [45, 45]
    assert Enum.map(behind, & &1["from"]) == Enum.map(ahead, & &1["from"])
    assert Enum.all?(behind ++ ahead, &(abs(&1["signedNormalChange"]) > 1.0e-9))
    refute TheatreStanding.current_turn(cards)
  end

  test "finite incidence distinguishes the interior from exterior, reversing and grazing" do
    triangle = [[0, 0, 0], [2, 0, 0], [0, 2, 0]]
    ray = %{"origin" => [0.5, 0.5, 1], "direction" => [0, 0, -1]}

    assert SeatedSection.incidence(triangle, ray)["disposition"] == "forward interior comparison"

    assert SeatedSection.incidence(triangle, %{ray | "direction" => [0, 0, 1]})["disposition"] ==
             "behind or at origin"

    assert SeatedSection.incidence(triangle, %{ray | "origin" => [2, 2, 1]})["disposition"] ==
             "outside the finite interior"

    assert SeatedSection.incidence(triangle, %{ray | "direction" => [1, 0, 0]})["disposition"] ==
             "parallel or grazing section"

    assert SeatedSection.incidence(List.duplicate([0, 0, 0], 3), ray)["disposition"] ==
             "degenerate section"
  end

  defp reading(cards, transform \\ &Function.identity/1) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    road = FurnishingSurface.road_registration(proposal)
    regional = FurnishingSurface.ordinary_resolution(proposal, road)
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    SeatedSection.read(cards, proposal, transform.(regional), body)
  end

  defp regard(cards, params) do
    CardMotor.command(
      cards,
      :ft,
      "ordinary_regarding",
      Map.put(params, "occasion", FurnishingSurface.ordinary_occasion(cards))
    )
  end
end
