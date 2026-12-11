alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  NinthInscription,
  NinthPerch,
  ProjectioningManifold,
  TheatreStanding,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [dot: 2, norm: 1, sub: 2, unit: 1]

perch = NinthPerch.read()
flat = perch.readable
eye = perch.groundward.eye
center = perch.origin
[_, _, near] = flat.basis
from_eye = unit(sub(center, eye))
shift = NinthPerch.reciprocal_regard()
incidence = &ProjectioningManifold.incidence/3
medium = TraversalingPurchase.medium_fitment()
plane_depth = fn point -> dot(near, sub(point, center)) end
sign = NinthInscription.read()

cards = CardMotor.initial()
sixth_reference = ProjectioningManifold.inherited_plane(nil)
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)

seventh_reference =
  Map.take(proposal["plane"], ~w(center basis corners from materialTowardHERE extent bearing))

scene = AtRestScene.read().things |> Map.new(&{&1.id, &1})
floor = scene["gallery-floor"]
outline = floor.shapes |> hd() |> Map.fetch!(:points)
edges = Enum.zip(outline, tl(outline))
area2 = fn {[x0, _, z0], [x1, _, z1]} -> x0 * z1 - x1 * z0 end
total = Enum.sum_by(edges, area2)

coordinate = fn i ->
  Enum.sum_by(edges, fn {a, b} = edge ->
    (Enum.at(a, i) + Enum.at(b, i)) * area2.(edge)
  end) / (3 * total)
end

centroid = [coordinate.(0), 0, coordinate.(2)]
transform = &CardRelationings.point(&1, "B")
recover = &CardRelationings.native_point(&1, "B")

signed_geometry = fn plane ->
  origin_b = transform.([0, 0, 0])

  %{
    center: transform.(plane["center"]),
    corners: Enum.map(plane["corners"], transform),
    basis: Enum.map(plane["basis"], &sub(transform.(&1), origin_b))
  }
end

filing = File.read!("priv/grounding/eighteenth/configurationings.json") |> Jason.decode!()
things = filing["things"]
computer = things["pp-computer"]

vertices =
  List.flatten(Enum.map(computer["paths"], fn path -> Enum.map(path, &List.to_tuple/1) end))

bounds =
  vertices
  |> Enum.map(&Tuple.to_list/1)
  |> Enum.zip()
  |> Enum.map(fn values ->
    values |> Tuple.to_list() |> Enum.min_max() |> Tuple.to_list()
  end)

waist = scene["waistband"]

true = is_nil(TheatreStanding.current_turn(cards))
true = perch.optics.eye.through
nil = incidence.(flat.corners, shift.from, shift.direction)
%{inside: true} = incidence.(flat.corners, eye, from_eye)

result = %{
  perch: %{
    center: center,
    centerB: transform.(center),
    readable: flat,
    readableB: perch.reciprocal.readable,
    normalB: perch.reciprocal.normal,
    aperture: perch.aperture,
    apertureB: perch.reciprocal.aperture,
    optics: perch.optics,
    signedPerch: shift,
    eyeToFlat: %{
      normal: plane_depth.(eye),
      chord: norm(sub(center, eye)),
      bearing: from_eye,
      flat: incidence.(flat.corners, eye, from_eye),
      opening: incidence.(hd(perch.aperture), eye, from_eye)
    },
    seatToFlat: %{normal: plane_depth.(medium["seat"]), chord: norm(sub(center, medium["seat"]))},
    seatToWorkingMonitorChord: norm(sub(medium["monitorReference"], medium["seat"])),
    physicalMonitorStock: perch.protected.boxes["cb:monitor"],
    glassStock: perch.protected.boxes["cb:glass"],
    medium: medium,
    sign: %{native: sign, size: Enum.zip_with(sign.extent, [1.70, 0.74], &Kernel.*/2)}
  },
  floor: %{
    source: floor.source,
    sceneOrigin: floor.origin,
    sceneOriginB: transform.(floor.origin),
    areaCentroid: centroid,
    areaCentroidB: transform.(centroid),
    area: abs(total / 2),
    outline: outline,
    filingReference: TheatreStanding.referent("floor"),
    filingOutline: things["gallery-floor"]["paths"],
    inverseResidual: norm(sub(centroid, recover.(transform.(centroid))))
  },
  presentation: %{
    six: %{
      kind: "reliable AT REST comparator",
      geometry: sixth_reference,
      geometryB: signed_geometry.(sixth_reference),
      acquiredTurn: nil
    },
    seven: %{
      kind: "prospective AT REST comparator",
      geometry: seventh_reference,
      geometryB: signed_geometry.(seventh_reference),
      road: Map.take(road, ~w(chord developed interval identity))
    },
    cabinet: %{
      registration: Map.take(computer, ~w(id point bearing office filing)),
      axesBounds: bounds,
      distinctVertices: length(Enum.uniq(vertices)),
      faces: length(computer["paths"])
    },
    projectioning: Map.take(things["main-projection"], ~w(point bearing office filing))
  },
  waistband: Map.take(waist, [:origin, :source, :registration, :shapes])
}

IO.puts(Jason.encode!(result, pretty: true))
