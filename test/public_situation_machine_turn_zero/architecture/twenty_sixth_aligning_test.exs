defmodule PublicSituationMachineTurnZero.Architecture.TwentySixthAligningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach,
    RoadRelationings,
    SeamContacts,
    SituatedCamera,
    TheatreStanding,
    TransverseRegarding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2]

  test "the two rays meet a finite directed receiver in its independent chart" do
    reliable = ProjectioningManifold.reliable()
    assert reliable["here"]["extent"] == 4
    assert reliable["monitor"]["extent"] == 4
    assert Enum.take(reliable["here"]["corners"], 2) == reliable["seam"]
    assert Enum.take(reliable["monitor"]["corners"], 2) == reliable["seam"]

    for pocket <- CardThreshold.source()["pockets"], u <- [-0.2, 0, 0.2], v <- [-0.2, 0.2] do
      a = EmbodiedRegarding.receiving(pocket, [u, v], 9, "A")
      b = EmbodiedRegarding.receiving(pocket, [u, v], 9, "B")

      assert a["directedReceiving"]
      refute a["monitorThrough"]
      assert a["eye"]["origin"] != a["projection"]["origin"]
      assert a["invariantCamera"] == [6, 6, -2]
      assert b["target"] == CardRelationings.point(a["target"], "B")
      assert a["includedAngle"] == b["includedAngle"]

      for ray <- [a["eye"], a["projection"]] do
        assert_in_delta ray["receiving"]["parameter"], 1, 1.0e-9
        assert ray["receiving"]["signed"] < 0
      end
    end
  end

  test "the appointed Monitor obstruction and the independently qualified Camera survive the Medium fitment" do
    fitment = TraversalingPurchase.medium_fitment()
    assert fitment["standing"] == ["MEDIUM CASE", "MEDIUM SHOE", "STEADY PLUS STEADY"]
    assert_in_delta fitment["sacralToMonitorChord"], 2.533895223, 1.0e-9

    for pocket <- CardThreshold.source()["pockets"],
        datum <- ~w(nearPlane monitorPlane farPlane),
        pivot <- 0..90//9,
        u <- [-0.35, 0, 0.35],
        v <- [-0.25, 0.25] do
      optics = EmbodiedRegarding.receiving(pocket, [u, v], pivot, "A", datum)
      assert optics["directedReceiving"]
      refute optics["monitorThrough"]
      obstruction = optics["monitorObstruction"]
      assert obstruction["verified"]
      assert obstruction["eyeSignedDepth"] > 0
      assert obstruction["projectionSignedDepth"] <= 0
      refute obstruction["throughAvailable"]
    end

    state = ResponsiveApproach.initial()
    reference = Computatorium.reference()
    not_seen = SituatedCamera.read(reference, state, "A")
    seen = SituatedCamera.read(reference, %{state | bar_scan: 5}, "A")
    refute not_seen.available
    assert seen.available
    assert seen.camera == not_seen.camera
    assert 0 < seen.aperture_parameter && seen.aperture_parameter < seen.tamping_parameter
    assert seen.tamping_parameter < 1
  end

  test "the lower closure preserves the native Station 24 refusal and the independent SEAM contact" do
    valve = ClaspedSections.valve()
    below = ClaspedSections.seat_pan(valve.route.origin, "A")
    at = ClaspedSections.seat_pan(valve.references["Station 24"], "A")
    above = ClaspedSections.seat_pan(valve.route.toward, "A")

    assert_in_delta below["closureExtent"], 0.04, 1.0e-9
    assert below["standing"] == "appointed lower closure"
    assert at["standing"] == "on the closure boundary"
    refute below["projectedContinuationAvailable"]
    refute at["projectedContinuationAvailable"]
    assert above["projectedContinuationAvailable"]
    assert_in_delta above["nativeStation24"]["margin"], -0.15, 1.0e-9
    refute above["nativeStation24"]["occupiedPassageAvailable"]
    assert above["independentRelief"]["margin"] > 0
    assert SeamContacts.read(Computatorium.reference().seam, "A")["distinctContacts"] == 1
    assert SeamContacts.read(Computatorium.reference().seam, "B")["distinctContacts"] == 1
  end

  test "the native Landing retains the signed .06/.04/.06 stack and separates projected and occupied conditions" do
    a = ClaspedSections.landing_section("A")
    b = ClaspedSections.landing_section("B")

    assert Enum.map(a.intervals, & &1.office) == [
             "Mixing Region",
             "Valve closure · LANDING",
             "Seat Pan"
           ]

    assert_in_delta a.total_extent, 0.16, 1.0e-12

    for {section, reciprocal, extent} <- Enum.zip([a.intervals, b.intervals, [0.06, 0.04, 0.06]]) do
      assert_in_delta section.extent, extent, 1.0e-12
      assert reciprocal.from == CardRelationings.point(section.from, "B")
      assert reciprocal.toward == CardRelationings.point(section.toward, "B")
    end

    for chart <- [a, b] do
      refute chart.approach["projectedContinuationAvailable"]
      refute chart.boundary["projectedContinuationAvailable"]
      assert chart.above["projectedContinuationAvailable"]
      assert_in_delta chart.boundary["nativeStation24"]["margin"], -0.15, 1.0e-12
      refute chart.above["nativeStation24"]["occupiedPassageAvailable"]
      assert is_nil(chart.mounted_opening)
    end
  end

  test "dated Regardings survive separately and only the exact qualified election acquires" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

    {:ok, cards} =
      FurnishingSurface.ordinary_draft(cards, %{"text" => "Synthetic Road", "turn" => "0"})

    move = %{"action" => "point", "along" => 0, "pivot" => 9, "address" => [0.2, 0.1]}
    old = Map.put(move, "occasion", FurnishingSurface.ordinary_occasion(cards))

    assert {:error, _} =
             regard(cards, %{
               "action" => "point",
               "along" => 0,
               "pivot" => 9,
               "address" => [0.5, 0]
             })

    assert {:ok, appointed} = regard(cards, move)
    assert {:error, _} = CardMotor.command(appointed, :ft, "ordinary_regarding", old)
    assert {:error, _} = CardMotor.command(cards, :tf, "ordinary_regarding", old)
    assert TheatreStanding.current_turn(appointed) == nil

    assert {:ok, moved} = regard(appointed, %{move | "along" => 1})

    assert {:ok, local} =
             FurnishingSurface.ordinary_draft(moved, %{
               "text" => "Synthetic Road II",
               "turn" => "0"
             })

    assert {:ok, first_region} = regard(local, %{move | "along" => -1})
    assert {:error, _} = regard(first_region, %{"action" => "freeze", "slot" => "five"})
    assert {:ok, first} = regard(first_region, %{"action" => "freeze", "slot" => "ninth"})
    assert {:ok, second_region} = regard(first, %{move | "along" => 1})
    assert {:ok, second} = regard(second_region, %{"action" => "freeze", "slot" => "two"})
    assert {:ok, together} = regard(second, %{"action" => "clasp"})
    proposal = FurnishingSurface.ordinary_proposal(together)
    assert [ninth, two] = proposal["regardingClasp"]
    assert ninth["office"] == "FROM NINTH AWAY FROM TWO TOWARD ZERO"
    assert ninth["from"]["id"] == "ninth-perch"
    assert two["office"] == "FROM TWO TOWARD THREE AT FOUR"
    refute ninth["pocket"] == two["pocket"]

    assert {:ok, returned} = regard(together, %{"action" => "return"})
    refute FurnishingSurface.ordinary_proposal(returned)["opticalPurchase"]
    refute TheatreStanding.current_turn(returned)

    assert FurnishingSurface.read(returned)["regardings"] ==
             FurnishingSurface.read(together)["regardings"]

    assert {:ok, elected} =
             CardMotor.command(together, :ft, "ordinary_square", %{"index" => 3})

    final = FurnishingSurface.ordinary_proposal(elected)
    election = %{"holding" => "synthetic", "token" => FurnishingSurface.token(elected, final)}
    assert {:ok, acquired} = CardMotor.command(elected, :ft, "surface_open", election)

    assert %{"index" => 1, "bearing" => bearing, "reciprocalSuccession" => receipt} =
             TheatreStanding.current_turn(acquired)

    assert bearing == final["opticalPurchase"]["bearing"]
    assert receipt["opticalPurchase"] == final["opticalPurchase"]
    fitment = receipt["receivingFitment"]
    assert fitment["needle"]["point"] == final["opticalPurchase"]["target"]
    assert fitment["needle"]["needleFollows"] == fitment["needle"]["point"]
    assert_in_delta fitment["tube"]["nativeSeparation"], 2.259756624, 1.0e-9
    assert fitment["tube"]["residual"] < 1.0e-9
    assert fitment["collar"]["inverseResidual"] < 1.0e-9
    assert fitment["acquiredAt"]["occasion"] == hd(acquired["events"])["occasion"]
    assert fitment["acquiredAt"]["material"] == acquired["piece"]["id"]
    assert receipt["regardingClasp"] == [ninth, two]
    assert receipt["fashioningInterval"]["fraction"] == 0.125
    assert receipt["road"] == FurnishingSurface.road_registration(final)
    assert receipt["road"]["identity"] == InscriptionResolution.road_identity()
    assert receipt["conJointing"]["continuity"]["sameFrame"]
    assert receipt["conJointing"]["continuity"]["belowSeatSignedHeight"] < 0
    assert receipt["conJointing"]["occupied"] == "retained finite qualifications"

    assert [j05, j06] = receipt["conJointing"]["weave"]
    assert j05["toward"] == j06["from"]
    assert j06["toward"]["address"] == fitment["needle"]["address"]
    assert j06["chart"]["disposition"] == "qualified computational CON-Jointing-Menting"
    assert receipt["needles"]["from"]["address"] == [0, "constitutional:HERE", [0, 0]]

    assert receipt["needles"]["toward"]["axis"] ==
             List.last(receipt["needles"]["aperture"]["basis"])

    assert {:error, _} = CardMotor.command(acquired, :ft, "surface_open", election)
  end

  test "finer Inscriptioning keeps the same intervals and endpoints ALONG THROUGH" do
    path = [[0, 0, 0], [1, 0, 0], [1, 2, 0]]
    coarse = InscriptionResolution.transport(path, 3, 2)
    fine = InscriptionResolution.transport(path, 3, 8)

    assert Enum.frequencies_by(fine, & &1["word"]) == %{
             "THE" => 3,
             "PUBLIC" => 6,
             "SITUATION" => 9,
             "MACHINE" => 7
           }

    for {a, b} <- Enum.zip(coarse, fine) do
      assert Map.take(a, ~w(id interval relations)) == Map.take(b, ~w(id interval relations))
      assert hd(a["samples"]) == hd(b["samples"])
      assert List.last(a["samples"]) == List.last(b["samples"])
    end
  end

  test "every SEVEN election preserves the same addressed letters and resolves the elected projected length" do
    path = [[0, 0, 0], [1, 0, 0], [1, 2, 0]]
    native = InscriptionResolution.transport(path, 3, 4)

    for fraction <- [0, 0.25, 0.5, 0.75, 1] do
      chart = AnchoredProjectioning.lettering_chart(path, fraction)
      assert_in_delta chart["presented"], :math.sqrt(5) + fraction * (3 - :math.sqrt(5)), 1.0e-9
      projected = InscriptionResolution.transport(path, 3, 4, chart)

      for {source, elected} <- Enum.zip(native, projected) do
        assert source["id"] == elected["id"]

        assert Enum.map(source["samples"], & &1["point"]) ==
                 Enum.map(elected["samples"], & &1["point"])
      end

      assert hd(hd(projected)["samples"])["projected"] == hd(path)
      assert List.last(List.last(projected)["samples"])["projected"] == List.last(path)
    end
  end

  test "source cages are finite and addressed under both curved and flattened Regarding" do
    curved = InscriptionResolution.curved_cages()
    assert length(curved) == 25
    path = [[0, 0, 0], [1, 0, 0], [1, 2, 0]]
    basis = ProjectioningManifold.reliable()["here"]["basis"]

    for fraction <- [0, 0.25, 0.5, 0.75, 1] do
      chart = AnchoredProjectioning.lettering_chart(path, fraction)

      cages =
        path |> InscriptionResolution.transport(3, 8, chart) |> InscriptionResolution.cages(basis)

      assert Enum.map(cages, &Map.take(&1, ~w(id interval allocation))) ==
               Enum.map(curved, &Map.take(&1, ~w(id interval allocation)))

      for cage <- curved ++ cages, side <- [cage["native"], cage["projection"]] do
        for end_frame <- [side["from"], side["toward"]] do
          [u, v, w] = end_frame["basis"]
          assert_in_delta norm(sub(cross(u, v), w)), 0, 1.0e-9
          assert_in_delta dot(v, w), 0, 1.0e-9
        end

        assert length(side["faces"]) >= 6
        assert Enum.all?(side["faces"], &(length(&1) == 4))
        assert length(side["ribbon"]) == 2
        refute side["leadingToe"] == side["trailingToe"]
      end
    end
  end

  test "SEVENTH interpolation stays with the authored Pocketing, framed revision and predecessor" do
    {:ok, seated} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

    assert {:error, _} = regard(seated, %{"action" => "interpolate", "index" => 2})

    target = %{"action" => "point", "along" => 0, "pivot" => 25, "address" => [0, 0]}
    {:ok, one} = regard(seated, target)

    {:ok, authored} =
      CardMotor.command(one, :ft, "ordinary_text", %{"text" => "G", "turn" => "0"})

    {:ok, bent} = regard(authored, %{"action" => "interpolate", "index" => 2})

    prepared = FurnishingSurface.ordinary_proposal(authored)
    deformed = FurnishingSurface.ordinary_proposal(bent)

    assert prepared["opticalPurchase"] ==
             one |> FurnishingSurface.ordinary_proposal() |> Map.fetch!("opticalPurchase")

    assert deformed["ordinaryInterpolation"]["fraction"] == 0.5

    road = FurnishingSurface.road_registration(deformed)
    signed = FurnishingSurface.ordinary_resolution(deformed, road)
    refute signed["variance"]["coincident"]
    assert_in_delta norm(signed["variance"]["deltaA"]), norm(signed["variance"]["deltaB"]), 1.0e-9
    assert norm(sub(signed["variance"]["currentA"], signed["variance"]["returnedA"])) < 1.0e-9
    assert signed["differentiatedAxle"]["A"] |> hd() == TraversalingPurchase.medium()["seat"]
    [from, toward] = signed["prospectiveFrame"]["span"]["A"]
    assert_in_delta norm(sub(toward, from)), 0.15, 1.0e-9
    refute signed["prospectiveFrame"]["span"]["mountedFace"]

    {:ok, returned} = regard(bent, %{"action" => "interpolate", "index" => 4})
    zero = FurnishingSurface.ordinary_proposal(returned)

    resolution =
      FurnishingSurface.ordinary_resolution(zero, FurnishingSurface.road_registration(zero))

    assert resolution["variance"]["coincident"]
    assert resolution["variance"]["deltaA"] == [0, 0, 0]
    refute resolution["differentiatedAxle"]
    assert zero["draftDigest"] == deformed["draftDigest"]

    {:ok, moved} = regard(bent, %{target | "pivot" => 30})
    refute FurnishingSurface.ordinary_proposal(moved)["ordinaryInterpolation"]

    {:ok, two} = regard(bent, %{target | "along" => 1, "pivot" => 35, "address" => [0.15, 0]})
    proposal_two = FurnishingSurface.ordinary_proposal(two)
    refute proposal_two["authoringFrame"]
    refute proposal_two["ordinaryInterpolation"]
    assert {:error, _} = regard(two, %{"action" => "interpolate", "index" => 2})
    assert proposal_two["control"]["interpolation"] == nil
    assert TheatreStanding.current_turn(two) == TheatreStanding.current_turn(seated)

    {:ok, unchanged} =
      CardMotor.command(two, :ft, "ordinary_text", %{"text" => "G", "turn" => "0"})

    refute FurnishingSurface.ordinary_proposal(unchanged)["authoringFrame"]

    {:ok, whitespace} =
      CardMotor.command(two, :ft, "ordinary_text", %{"text" => "G ", "turn" => "0"})

    refute FurnishingSurface.ordinary_proposal(whitespace)["authoringFrame"]

    for carried <- [two, unchanged, whitespace] do
      assert_region_refusal(carried)
    end

    {:ok, fresh} =
      CardMotor.command(whitespace, :ft, "ordinary_text", %{"text" => "GS", "turn" => "0"})

    {:ok, varied} = regard(fresh, %{"action" => "interpolate", "index" => 2})
    second = FurnishingSurface.ordinary_proposal(varied)
    assert second["pocket"] == proposal_two["pocket"]
    assert second["ordinaryInterpolation"]["frame"]["region"]["pocket"] == second["pocket"]
    refute second["ordinaryInterpolation"]["frame"] == deformed["ordinaryInterpolation"]["frame"]

    {:ok, four} = CardMotor.command(varied, :ft, "ordinary_square", %{"index" => 3})
    token = FurnishingSurface.token(four, FurnishingSurface.ordinary_proposal(four))

    {:ok, acquired} =
      CardMotor.command(four, :ft, "surface_open", %{"holding" => "synthetic", "token" => token})

    predecessor = TheatreStanding.current_turn(acquired)
    refute FurnishingSurface.ordinary_proposal(acquired)["control"]["interpolation"]

    {:ok, after_turn} =
      CardMotor.command(acquired, :ft, "ordinary_text", %{"text" => "NEXT", "turn" => "1"})

    {:ok, after_bend} = regard(after_turn, %{"action" => "interpolate", "index" => 2})
    after_proposal = FurnishingSurface.ordinary_proposal(after_bend)

    assert after_proposal["ordinaryInterpolation"]["frame"]["region"]["predecessor"] ==
             acquired["piece"]["id"]

    assert TheatreStanding.current_turn(after_bend) == predecessor

    {:ok, other} = regard(after_bend, %{target | "along" => -1})
    assert_region_refusal(other)
    assert TheatreStanding.current_turn(other) == predecessor
    assert other["piece"] == acquired["piece"]
    assert other["versions"] == acquired["versions"]
    assert other["traversaling_purchase"] == acquired["traversaling_purchase"]
  end

  defp assert_region_refusal(cards) do
    {:ok, four} = CardMotor.command(cards, :ft, "ordinary_square", %{"index" => 3})
    proposal = FurnishingSurface.ordinary_proposal(four)
    refute FurnishingSurface.ordinary_ready?(four, proposal)
    token = FurnishingSurface.token(four, proposal)

    assert {:error, _} =
             CardMotor.command(four, :ft, "surface_open", %{
               "holding" => "synthetic",
               "token" => token
             })
  end

  test "Handle folds native WEDGINGS with two independently signed optical incidences" do
    {:ok, seated} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

    {:ok, elected} =
      regard(seated, %{"action" => "point", "along" => 0, "pivot" => 25, "address" => [0, 0]})

    proposal = FurnishingSurface.ordinary_proposal(elected)
    body = EmbodiedRegarding.read(25, "monitorPlane", nil, "A")
    reference = Computatorium.reference()
    approach = ResponsiveApproach.initial()

    rest = TransverseRegarding.waistband(reference, approach, proposal)
    folded = %{approach | bar_scan: TransverseRegarding.limit()}
    swing = TransverseRegarding.waistband(reference, folded, proposal)
    a = TransverseRegarding.prospective_incidence(swing, folded, proposal, body, "A")
    b = TransverseRegarding.prospective_incidence(swing, folded, proposal, body, "B")

    assert rest.fold == 0
    assert a["foldDegrees"] == 45
    assert b["foldDegrees"] == -45
    assert length(a["planes"]) == 4
    refute rest.squares == swing.squares
    assert_in_delta norm(a["tamping"]["reading"]), 1, 1.0e-9
    assert_in_delta dot(a["tamping"]["reading"], a["tamping"]["transverse"]), 0, 1.0e-9

    for {native, reciprocal} <- Enum.zip(a["planes"], b["planes"]) do
      assert Enum.map(native["corners"], &CardRelationings.point(&1, "B")) ==
               reciprocal["corners"]

      assert Map.keys(native["rays"]) == ["eye", "projection"]
    end

    net = a["netting"]
    assert net["rays"]["eye"]["illuminated"]
    assert net["rays"]["projection"]["illuminated"]
    assert List.last(net["towardHERE"]) == TraversalingPurchase.medium()["seat"]
    refute net["mountedReceiver"]
    refute net["evaluatedTerm"]
    refute a["seatedCeiling"]
    refute TheatreStanding.current_turn(elected)
  end

  test "constitutional aperture extents, drafted material and reciprocal charts have distinct offices" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

    {:ok, drafted} =
      FurnishingSurface.ordinary_draft(cards, %{"text" => "New String", "turn" => "0"})

    proposal = FurnishingSurface.ordinary_proposal(drafted)
    road = FurnishingSurface.road_registration(proposal)
    assert road == FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(cards))

    a = RoadRelationings.read(drafted, proposal, road, "A")
    b = RoadRelationings.read(drafted, proposal, road, "B")
    assert map_size(a["prepositionings"]) == 26
    assert length(a["points"]) == 8
    assert a["continuity"] == b["continuity"]
    assert List.last(a["weave"])["chart"]["disposition"] == "standing TOWARD"

    measured = Computatorium.ordinary_road_measures(road)
    assert measured.cubical.bounds == [[1.5, 0, -5.5], [7.5, 6, 0.5]]
    assert measured.cob.rise == [[6, 3, -2], [6, 4, -2]]
    [cob, ahead] = measured.cob.prospective
    assert_in_delta norm(sub(ahead, cob)), 0.5, 1.0e-9
    assert_in_delta dot(sub(ahead, cob), Computatorium.axes().up), 0, 1.0e-9
    [here, anchor, across] = measured.re_step.points
    assert_in_delta measured.re_step.extent, 1, 1.0e-9
    assert_in_delta norm(sub(anchor, here)), 0.5, 1.0e-9
    assert_in_delta norm(sub(across, anchor)), 0.5, 1.0e-9
    assert_in_delta dot(measured.opening.from, measured.opening.toward), 0, 1.0e-9

    for {left, right} <- Enum.zip(a["points"], b["points"]) do
      assert left["from"] == right["from"]
      assert left["toward"] == right["toward"]
      assert right["chart"]["recovered"] == left["chart"]["reciprocal"]
      assert right["chart"]["chartResidual"] < 1.0e-9
    end

    point = hd(a["points"])["from"]
    reflected = update_in(point["basis"], &Enum.reverse/1)

    assert RoadRelationings.correspondence(reflected, point, "B", true)["disposition"] ==
             "refused · incompatible frame"

    for {election, measure} <- [{"whole", :contiguous_square}, {"footing", :footing}] do
      aperture = ProjectioningManifold.road_aperture(hd(road["path"]), election)
      [origin, across, _, up] = aperture["corners"]

      assert_in_delta norm(sub(across, origin)),
                      Map.fetch!(Computatorium.measures(), measure),
                      1.0e-9

      assert_in_delta dot(sub(across, origin), sub(up, origin)), 0, 1.0e-9
    end
  end

  defp regard(cards, data) do
    request = Map.put(data, "occasion", FurnishingSurface.ordinary_occasion(cards))
    CardMotor.command(cards, :ft, "ordinary_regarding", request)
  end
end
