alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  ConstitutionalAlignment,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  ProjectioningManifold,
  TraversalingPurchase,
  VolumetricStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

alias PublicSituationMachineTurnZero.Workshop.JanusiteInheritance

build = "241d61a88a580ba00dc1bfe206568cb56e92a969"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(head)
scene = AtRestScene.read()
b = &CardRelationings.point(&1, "B")
undo = &CardRelationings.native_point(&1, "B")

length_of = fn points ->
  Enum.chunk_every(points, 2, 1, :discard) |> Enum.sum_by(fn [x, y] -> norm(sub(y, x)) end)
end

delta_b = fn p -> sub(b.(p), b.([0, 0, 0])) end
axes = VolumetricStanding.registration()
bore = axes["axial"]
true = bore["referenceRayThroughBore"]
false = bore["exteriorControl"]
false = bore["reverseControl"]
nil = bore["commonMount"]

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
reservation = HeadTailRegistration.read(proposal, road, nil)
medium = TraversalingPurchase.medium()
fittings = medium["machinePiece"]["fittings"]
cup_a = CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "A"), "A")
cup_b = CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "B"), "B")
collar_a = cup_a["cupToCollar"]
collar_b = cup_b["cupToCollar"]

cup_transport_residual =
  Enum.zip_with(collar_a["transported"], collar_b["transported"], fn a, q ->
    norm(sub(a, undo.(q)))
  end)
  |> Enum.max()

true = cup_transport_residual < 1.0e-10
true = collar_a["inverseResidual"] < 1.0e-10

table_a =
  Map.take(ClaspedSections.table("A"), [
    :center,
    :top,
    :underside,
    :bore,
    :radius,
    :contact,
    :bore_exclusion,
    :rim_margin
  ])

table_b = Map.take(ClaspedSections.table("B"), [:center, :top, :underside, :bore, :radius])
true = table_b.center == b.(table_a.center)

prepared_half = ProjectioningManifold.one_tenth()
seam = ProjectioningManifold.reliable()["seam"]
[seam_from, seam_toward] = seam
rail = Computatorium.vertical_rail().stations |> Enum.slice(2..4)

specimen = JanusiteInheritance.model(JanusiteInheritance.new())
true = specimen.source_line.points == specimen.cob_course.points
nil = specimen.cob_course.actual_craft
[primary | _] = specimen.letters
[lead, trail] = primary.toes
source_frame = JanusiteInheritance.sample(primary.address, "source", specimen.offset)
roof = add(source_frame.point, scale(source_frame.across, 0.35))
loop_gap = primary.loop.points |> Enum.map(&norm(sub(&1, roof))) |> Enum.min()
true = abs(loop_gap - 0.32) < 1.0e-12
[[axis_from, axis_to]] = fittings["collar"]
span = sub(axis_to, axis_from)
t = dot(sub(medium["sacral"], axis_from), span) / dot(span, span)
finite_axis = add(axis_from, scale(span, max(0, min(1, t))))
axis_residual = norm(sub(medium["sacral"], finite_axis))
cages = InscriptionResolution.curved_cages()
true = length(cages) == 25

glyphs =
  for cage <- cages do
    paths = cage["native"]
    toes = [paths["leadingToe"], paths["trailingToe"]]
    glyph = paths["glyph"]["point"]
    a = [hd(toes), glyph, List.last(toes)]
    all_b = Enum.map(a, b)

    inverse_residual =
      Enum.zip_with(a, all_b, fn p, q -> norm(sub(p, undo.(q))) end) |> Enum.max()

    true = inverse_residual < 1.0e-10

    %{
      id: cage["id"],
      interval: cage["interval"],
      source: cage["source"],
      a: a,
      b: all_b,
      toe_chord: norm(sub(List.last(toes), hd(toes))),
      inverse_residual: inverse_residual
    }
  end

[a, _q, c] = Enum.at(glyphs, 17).a
[d, _u, _v] = Enum.at(glyphs, 18).a
same = norm(sub(c, d))

report = %{
  build: build,
  geometry: scene.geometry_revision,
  table: %{
    a: table_a,
    b: table_b,
    finished: Computatorium.registration().optics,
    axial_control: bore
  },
  collar: %{
    sacral_a: medium["sacral"],
    sacral_b: b.(medium["sacral"]),
    cup: medium["soundCup"],
    fittings: Map.take(fittings, ~w(collar sail)),
    a: collar_a,
    b: collar_b,
    inverse_between_charts: cup_transport_residual,
    sacral_to_finite_comparison_axis: %{
      unbounded_parameter: t,
      nearest: finite_axis,
      distance: axis_residual
    },
    seated_axis_b: delta_b.([0, 1, 0])
  },
  references: %{
    seam: %{a: seam, b: Enum.map(seam, b), length: norm(sub(seam_toward, seam_from))},
    height_stations: rail,
    half_comparison: prepared_half
  },
  road: %{
    prospective: Map.take(road, ~w(identity path registration developed chord interval)),
    retained_head_tail: Map.take(reservation, ~w(head tail carrier seam)),
    acquired: false
  },
  original_witness: %{
    source: specimen.source_line.id,
    specimen: "ROOM",
    scale: specimen.scale,
    points: specimen.source_line.points,
    guide: specimen.guide_rail,
    developed: specimen.road.length,
    sampled: length_of.(specimen.source_line.points),
    road_width: specimen.road.top_to_bottom,
    road_thickness: specimen.road.thickness,
    first_letter: %{
      id: primary.id,
      toes: [lead, trail],
      top_candidate: roof,
      guide_centerline_gap: loop_gap,
      loop: primary.loop.points
    },
    clearance: specimen.clearance,
    table: specimen.table,
    ending: specimen.inheritance,
    shared_points: true
  },
  letter_cages: %{
    glyphs: glyphs,
    registered_bearing: "A/B; each Toe is the same filed point in two charts",
    n18_trailing_to_m19_leading: same,
    n18_toe_span: norm(sub(c, a))
  }
}

IO.puts(Jason.encode!(report))
