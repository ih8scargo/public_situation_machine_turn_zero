alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceCutaway, AtRestBodilySection, AtRestScene, CardMotor, CardRelationings, CardThreshold, CivicInstrument,
  Computatorium, EmbodiedRegarding, FurnishingSurface, InscriptionResolution, NinthPerch,
  OriginatingStanding, ProjectioningManifold, SeamContacts, TheatreStanding, TwoArrows
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

reciprocal = fn record ->
  converted = Enum.map(record, &CardRelationings.point(&1, "B"))
  returned = Enum.map(converted, &CardRelationings.native_point(&1, "B"))
  %{b: converted, recovered: returned, residual:
    Enum.zip_with(record, returned, &norm(sub(&1, &2))) |> Enum.max()}
end

body_cases =
  for angle <- [0, 25, -25] do
    body = EmbodiedRegarding.read(angle, "monitorPlane", nil, "A")
    normal = scale(body["eye"]["direction"], -1)
    hip = sub(body["hips"]["right"], body["hips"]["left"])
    u = unit(sub(hip, scale(normal, dot(hip, normal))))
    v = cross(normal, u)
    basis = [u, v, normal]
    face = ProjectioningManifold.square(body["cross"], basis, 1)
    ray = body["eye"]

    %{
      body: Map.take(body, ~w(degrees seat sacral axis eye sacralRay cross rayParameters residual hips hipSections reReferencedPlane)),
      proposedONE: Map.merge(face, %{reciprocal: reciprocal.(face["corners"]), incidence:
        ProjectioningManifold.incidence(face["corners"], ray["origin"], ray["direction"])}),
      hipSpan: norm(hip)
    }
  end

world = Computatorium.native_world()
native_marker = PublicSituationMachineTurnZero.Workshop.LayeringZero.model().pieces
  |> Enum.find(&(&1.id == "transverse:letter:2"))
frame = Computatorium.reference()
civic = CivicInstrument.source()
[head_pocket | _] = CardThreshold.source()["pockets"]
elected_pocket = CardThreshold.pocket_reference(head_pocket, [0, 0], "A")
center = elected_pocket["point"]
basis = elected_pocket["pocketBasis"]
front = ProjectioningManifold.square(center, basis, 2)["corners"]
normal = List.last(basis)
rear = Enum.map(front, &add(&1, scale(normal, -2)))
vertices = front ++ rear
faces = [[0,1,2,3],[4,7,6,5],[0,4,5,1],[1,5,6,2],[2,6,7,3],[3,7,4,0]]
cube = %{
  proposedDepth: 2, centerOfFront: center, volumeCenter: add(center, scale(normal, -1)),
  basis: basis, front: front, rear: rear, vertices: vertices, faces: faces,
  reciprocal: reciprocal.(vertices), lowerLeftXT: hd(front),
  lowerLeftDistance: norm(sub(hd(front), center)),
  receiverCorners: head_pocket["footprint"], receiverHalfSpans: head_pocket["halfSpans"],
  lowerLeftReceiverUVN: CardThreshold.chart(hd(front), center, basis)
}

{:ok, cards} = CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic-thirty-second"})
point = %{"action" => "point", "along" => 0, "pivot" => 25, "address" => [0, 0],
  "occasion" => FurnishingSurface.ordinary_occasion(cards)}
{:ok, cards} = CardMotor.command(cards, :ft, "ordinary_regarding", point)
{:ok, cards} = CardMotor.command(cards, :ft, "ordinary_text", %{"text" => "T", "turn" => "0"})
{:ok, cards} = CardMotor.command(cards, :ft, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
arrows = TwoArrows.prepare(proposal, road, nil)
historical = InscriptionResolution.leading_cage()
perch = NinthPerch.read()
scene = AtRestScene.read()

registration = %{
  source: "43154fc113b062e0dcaadbbd5cb883493f8f7f95",
  sceneRevision: scene.geometry_revision,
  world: Map.take(world, ~w(six eight fixed stock)),
  bodyCases: body_cases,
  registeredCross: Map.take(civic["cross"], ~w(point paths standing)),
  historicalCrossing: Map.take(CardThreshold.source()["here"], ~w(center basis fromGround)),
  workingSeam: frame.seam,
  bar: frame.bar,
  reliable: ProjectioningManifold.reliable(),
  pocket: elected_pocket,
  proposedTWO: cube,
  preparedPointingable: Map.take(OriginatingStanding.read()["pointing"],
    ~w(origin extent outComparison reciprocalComparison tenthSeamMount remaining)),
  bodilyCOB: AtRestBodilySection.read().cob,
  seamControls: Map.new(["A", "B"], fn side -> {side, SeamContacts.read(frame.seam, side)} end),
  sourceFaceOrder: Enum.map([-0.1, 0.0, 0.1], &{&1, FurnishingSurface.normal_order(&1)})
                   |> Enum.map(&Tuple.to_list/1),
  ninth: Map.take(perch, [:readable, :origin, :aperture, :eighth_reference, :optics, :supports, :plate]),
  cutaway: ApplianceCutaway.model(),
  historicalMarker: native_marker,
  preparedT: %{
    grapheme: "T",
    proposal: Map.take(proposal, ~w(from pocket address bearing bearingSource draftDigest authoringFrame pinning plane)),
    ordinaryOccasion: FurnishingSurface.ordinary_occasion(cards),
    road: Map.take(road, ~w(registration source developed chord path sourceBounds)),
    twoArrows: Map.take(arrows, ~w(occasion turn draftRevision head tail landingDown)),
    readiness: FurnishingSurface.ordinary_ready?(cards, proposal),
    historicalT: Map.take(historical, ~w(id index letter interval allocation source)),
    material: cards["piece"], turn: TheatreStanding.current_turn(cards)
  }
}

IO.puts(Jason.encode!(registration, pretty: true))
