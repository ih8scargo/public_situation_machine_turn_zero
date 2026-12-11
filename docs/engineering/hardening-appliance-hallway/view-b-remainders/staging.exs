import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [sub: 2, norm: 1, unit: 1, dot: 2, cross: 2]

alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  SeamContacts,
  StandingLandinging,
  SeventhStaging,
  TheatreStanding,
  TransverseRegarding,
  TraversalingPurchase
}

require ExUnit.Assertions
import ExUnit.Assertions

holding = "synthetic-view-b"
head = %{"holding" => holding}
{:ok, seated} = CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", head)

{:ok, written} =
  CardMotor.command(seated, :ft, "ordinary_text", %{"text" => "Synthetic Road", "turn" => "0"})

point = %{
  "action" => "point",
  "along" => 0,
  "pivot" => 25,
  "address" => [0, 0],
  "occasion" => FurnishingSurface.ordinary_occasion(written)
}

{:ok, elected} = CardMotor.command(written, :ft, "ordinary_regarding", point)
{:ok, four} = CardMotor.command(elected, :ft, "ordinary_square", %{"index" => 3})
token = FurnishingSurface.token(four, FurnishingSurface.ordinary_proposal(four))
{:ok, acquired} = CardMotor.command(four, :ft, "surface_open", Map.put(head, "token", token))
prior = TheatreStanding.current_turn(acquired)
assert prior["index"] == 1
assert FurnishingSurface.read(acquired)["text"] == ""
route = ResponsiveApproach.restore(get_in(acquired, ["native", "A"]))
reference = Computatorium.reference()
station = -3
regard = %{route | yaw: 18, bar_scan: station, human_pivot: 0}
proposal = FurnishingSurface.ordinary_proposal(acquired, regard.yaw)
preview = Enum.map(proposal["wedgings"], & &1["center"])
assert length(preview) > 1

selected = fn scan ->
  approach = %{regard | bar_scan: scan}
  election = SeventhStaging.token(acquired, approach)
  assert is_binary(election)
  %{"holding" => holding, "token" => election, "regarding" => approach}
end

assert {:error, _} = CardMotor.command(acquired, :tf, "stage_seventh", selected.(station))
{:ok, paused} = CardMotor.command(acquired, :ft, "stage_seventh", selected.(station))
stage = SeventhStaging.current(paused)
assert stage["standing"] == "AT REST FOR STAGING"
keep = ~w(piece versions traversaling_purchase)
assert Map.take(paused, keep) == Map.take(acquired, keep)
assert TheatreStanding.current_turn(paused) == prior
assert stage["from"] == Map.take(proposal, ~w(from pocket address bearing plane))
[a, b] = Enum.map(["A", "B"], &stage["readings"][&1])
assert a["bar"]["order"] == Enum.reverse(b["bar"]["order"])
assert CardRelationings.point(a["bar"]["grip"], "B") == b["bar"]["grip"]
assert a["seam"]["nativeFold"]["distinctContacts"] == 1
assert b["seam"]["nativeFold"]["distinctContacts"] == 1
refute a["valve"]["matched"] || b["valve"]["matched"]
assert stage["seven"]["reciprocalResidual"] < 1.0e-12

assert {:error, _} =
         SeventhStaging.admit(paused, SeventhStaging.id(stage), Map.put(proposal, "bearing", 27))

{:ok, control} = CardMotor.command(acquired, :ft, "stage_seventh", selected.(1))
other = SeventhStaging.current(control)

sweep =
  for scan <- -TransverseRegarding.limit()..TransverseRegarding.limit() do
    {:ok, held} = CardMotor.command(acquired, :ft, "stage_seventh", selected.(scan))
    next = SeventhStaging.current(held)
    assert Map.take(held, keep) == Map.take(acquired, keep)
    assert next["from"] == stage["from"]
    assert next["inherited"] == stage["inherited"]
    assert next["seven"]["reciprocalResidual"] < 1.0e-12

    charts =
      Map.new(["A", "B"], fn face ->
        native = next["readings"][face]

        curve =
          TransverseRegarding.locked_curve(reference, %{regard | bar_scan: scan}, proposal, face)

        [first, last] = Enum.map(reference.bar, &CardRelationings.point(&1, face))
        ends = if face == "A", do: [first, last], else: [last, first]
        assert native["seam"]["nativeFold"]["distinctContacts"] == 1
        assert Enum.reverse(curve.approaching) == curve.returning

        {face,
         %{
           "orderedReadingEnds" => ends,
           "sourceAxis" => curve.axis,
           "viewFold" => if(face == "A", do: next["foldDegrees"], else: -next["foldDegrees"]),
           "heldRoadEnd" => curve.held,
           "approaching" => curve.approaching,
           "returning" => curve.returning,
           "bar" => native["bar"],
           "contact" => native["seam"]["nativeFold"]["contacts"],
           "nearestRoad" => native["seam"]["prospectiveNearest"],
           "matchedValveCollar" => native["valve"]["matched"]
         }}
      end)

    for {native, returned} <- Enum.zip(charts["A"]["approaching"], charts["B"]["approaching"]) do
      assert norm(sub(CardRelationings.native_point(returned, "B"), native)) < 1.0e-12
    end

    release = %{"holding" => holding, "staging" => SeventhStaging.id(next)}
    {:ok, relinquished} = CardMotor.command(held, :ft, "release_seventh", release)
    assert Map.take(relinquished, keep) == Map.take(acquired, keep)
    assert FurnishingSurface.ordinary_proposal(relinquished, regard.yaw) == proposal
    %{station: scan, fraction: next["fraction"], seven: next["seven"], charts: charts}
  end

assert other["readings"]["A"]["seam"]["nativeFold"]["distinctContacts"] == 1
refute other["readings"]["A"]["bar"]["grip"] == a["bar"]["grip"]

release = %{"holding" => holding, "staging" => SeventhStaging.id(stage)}
{:ok, returned} = CardMotor.command(paused, :ft, "release_seventh", release)
assert SeventhStaging.current(returned) == nil
assert Map.take(returned, keep) == Map.take(acquired, keep)
assert TheatreStanding.current_turn(returned) == prior
assert FurnishingSurface.ordinary_proposal(returned, regard.yaw) == proposal
assert {:error, _} = CardMotor.command(returned, :ft, "release_seventh", release)

arc = Bearingings.arc(preview, "A")

assert AnchoredProjectioning.variance(arc["developed"], arc["chord"], stage["fraction"]) ==
         stage["seven"]

waist = TransverseRegarding.waistband(reference, regard, proposal)
zero = TransverseRegarding.waistband(reference, %{regard | bar_scan: 0}, proposal)
pose = fn points -> TransverseRegarding.move_section(reference, regard, points) end

pair = fn points ->
  %{"A" => points, "B" => Enum.map(points, &CardRelationings.point(&1, "B"))}
end

seam = TraversalingPurchase.seam()
[seam_ray, lip_ray] = Enum.map(["sacralToSeam", "sacralToLip"], &seam[&1])
[_, sy, sz] = seam_ray
[_, ly, lz] = lip_ray
assert_in_delta norm(sub(sub(lip_ray, seam_ray), seam["edgeDelta"])), 0, 1.0e-12
assert seam["actualPinning"] == nil

collar_a = CollarRegistration.acquired(TraversalingPurchase.course(acquired)["turns"], prior, "A")
collar_b = CollarRegistration.acquired(TraversalingPurchase.course(acquired)["turns"], prior, "B")
tail = collar_a["ytTowardYt"]

assert Enum.zip_with(
         tail,
         collar_b["ytTowardYt"],
         &norm(sub(CardRelationings.point(&1, "B"), &2))
       )
       |> Enum.max() < 1.0e-9

receiving = proposal["plane"]
body = EmbodiedRegarding.read(regard.human_pivot, regard.seated_plane, nil, "A")
target = receiving["center"]
aim = fn origin -> unit(sub(target, origin)) end

optics =
  Map.new(["eye", "light"], fn name ->
    origin = body[name]["origin"]

    {name,
     %{
       "line" => pair.([origin, target]),
       "A" => ClaspedSections.incidence(receiving["corners"], origin, aim.(origin), "A"),
       "B" => ClaspedSections.incidence(receiving["corners"], origin, aim.(origin), "B")
     }}
  end)

reading = fn view ->
  view
  |> Map.update!(
    "valve",
    &Map.take(&1, ~w(flapSource collarSource eyeElected orderedCollar matched))
  )
end

angles = %{
  "seam_sacral_toward_monitor_degrees_from_plus_z" => :math.atan2(sy, sz) * 180 / :math.pi(),
  "lip_sacral_toward_lip_degrees_from_plus_z" => :math.atan2(ly, lz) * 180 / :math.pi(),
  "between_sacral_rays_degrees" =>
    :math.atan2(norm(cross(seam_ray, lip_ray)), dot(seam_ray, lip_ray)) * 180 / :math.pi()
}

reliable = ProjectioningManifold.reliable()
expected = reliable["historical"]["inclinedDelta"]
assert norm(sub(expected, seam["edgeDelta"])) < 1.0e-12
perch = NinthPerch.reciprocal_regard()
threshold = CardThreshold.source()
[pocket | _] = threshold["pockets"]
half = threshold["address"]["addressHalf"]
left_xt = CardThreshold.pocket_reference(pocket, [-half, -half], "A")["point"]
valve = ClaspedSections.valve()

pan = %{
  point: valve.references["Station 24"],
  margin: valve.native_margin,
  occupiedPassageAvailable: false
}

assert_in_delta pan.margin, -0.15, 1.0e-12

consumer =
  Map.new(["A", "B"], fn face ->
    native =
      StandingLandinging.read(paused, Map.put(regard, :seventh_reference, true), proposal, face)

    seventh = native.seventh_reference
    seams = Map.take(seventh["seams"], ~w(sixth seventh commonPoint triangleRequired))

    assert Map.take(seams, ~w(sixth seventh commonPoint)) == %{
             "sixth" => nil,
             "seventh" => nil,
             "commonPoint" => nil
           }

    {face,
     %{
       "seams" => seams,
       "mountedBar" => seventh["seams"]["mountedBar"],
       "signedOrder" => seventh["bar"]["order"],
       "signedNormal" => seventh["bar"]["signedNormal"]
     }}
  end)

road = FurnishingSurface.road_registration(proposal)
regulated_tail = HeadTailRegistration.read(proposal, road, prior)
assert threshold["seam"]["tenthCorner"] == nil

bar_tail =
  Map.new(["A", "B"], fn face ->
    {face, SeamContacts.finite_course(reference.bar, tail, face)}
  end)

result = %{
  "fixture" =>
    "Synthetic native Card Motor Holding, acquired TURN 1 then signed STAGING. No service or Cabinet writes.",
  "held" => Map.drop(stage["inherited"], ~w(holding material mouthingFile)),
  "originatingHere" => pair.(prior["plane"]["corners"]),
  "originatingHereCenter" => pair.([prior["plane"]["center"]]),
  "selected" => stage["from"],
  "station" => station,
  "foldA" => stage["foldDegrees"],
  "foldB" => -stage["foldDegrees"],
  "bar" => pair.(reference.bar),
  "seatedHinge" => pair.(reference.seam),
  "zeroGrip" => pair.([zero.grip]),
  "waistOutline" => pair.(waist.outline),
  "waistSquares" => Enum.map(waist.squares, pair),
  "readings" => %{"A" => reading.(a), "B" => reading.(b)},
  "control" =>
    Map.take(other, ~w(station foldDegrees seven))
    |> Map.put("A", reading.(other["readings"]["A"])),
  "path" => pair.(preview),
  "roadSectionFrames" =>
    Enum.map(proposal["wedgings"], &Map.take(&1, ~w(center basis corners extent))),
  "chord" => arc["chord"],
  "developed" => arc["developed"],
  "seven" => stage["seven"],
  "bearingPurchase" => ConstitutionalAlignment.purchase(prior, proposal["plane"]),
  "tail" => %{
    "A" => tail,
    "B" => collar_b["ytTowardYt"],
    "source" => "CollarRegistration.acquired/3, YT TOWARD YT FROM THERE"
  },
  "tailDeparture" => pair.([ConstitutionalAlignment.terminal(prior)]),
  "tailReservation" => proposal["tail"] |> Map.take(~w(source center edge actualPinning)),
  "optics" => optics,
  "sweep" => sweep,
  "ninth" => %{
    "point" => pair.([perch.from]),
    "railEndReferences" => pair.([perch.away, perch.toward]),
    "directionVectors" => %{"A" => perch.direction, "B" => perch.directionB},
    "separateLowerLeftXT" => pair.([left_xt]),
    "lowerLeftAddress" => [-half, -half],
    "tenthCorner" => threshold["seam"]["tenthCorner"]
  },
  "ordinaryConsumer" => consumer,
  "station24" => pan,
  "directedRoadTail" => Map.take(regulated_tail, ~w(tail receiving seam acquisition)),
  "tailToBar" => bar_tail,
  "twoThree" => %{"A" => collar_a["crossing"], "B" => collar_b["crossing"]},
  "poseFrame" => %{
    "center" =>
      hd(TransverseRegarding.move_section(reference, %{regard | bar_scan: 0}, [zero.grip]).points),
    "grip" => waist.grip,
    "originForward" => hd(pose.([[0, 0, 0]]).points)
  },
  "hinge" =>
    Map.take(
      seam,
      ~w(line nativeLip common at edgeDelta discrepancy sacralToSeam sacralToLip depths actualPinning)
    )
    |> Map.merge(angles),
  "return" => %{
    "sameTurn" => true,
    "sameMaterialVersionsCourse" => true,
    "sameProposal" => true,
    "staleReleaseRefused" => true,
    "changedProspectRefused" => true,
    "reverseStageRefused" => true
  }
}

IO.puts(Jason.encode!(result, pretty: true))
