alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  AtRestGlass,
  AtRestTableGauge,
  InscriptionResolution,
  GroundwardUpstanding,
  NinthPerch,
  FurnishingSurface,
  Computatorium,
  TheatreStanding,
  HelicalNext
}

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(ref)
true = executable in ~w(d913f8873cbf20cf90afecaea688315cd58c3197)
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    executable,
    scene.geometry_revision,
    "cr166-two-toe-read-only",
    %{turn: 0},
    cards
  )

alias PublicSituationMachineTurnZero.Workshop.{
  JanusiteInheritance,
  LetterTransformInspection,
  RoomFromHere
}

perch = NinthPerch.read()
j = JanusiteInheritance.model(JanusiteInheritance.new())
r = hd(j.letters)
true = r.letter == "R"
true = j.source_line.points == j.cob_course.points
true = j.source_line.id == j.cob_course.source_line_id
true = length(r.toes) == 2 and r.loop.stitch == false

c = RoomFromHere.model(RoomFromHere.new())

{rows, state} =
  Enum.map_reduce(
    [
      {:bearing, 0},
      {:bearing, 90},
      {:bearing, 0},
      {:door, 90},
      {:curvature, 0.75},
      {:door, 0},
      {:curvature, 0}
    ],
    LetterTransformInspection.new(),
    fn action, current ->
      {:ok, next} = LetterTransformInspection.change(current, action)
      read = LetterTransformInspection.record(c, next)

      {Map.take(read, [
         :source_identity,
         :source_hash,
         :allocation,
         :material_pose,
         :Regarding,
         :Door,
         :curvature,
         :toe,
         :issuing,
         :gate
       ]), next}
    end
  )

{:error, puff} = LetterTransformInspection.change(state, :puff)

glass = AtRestGlass.read(cards)

look =
  AtRestConjoint.read(
    cards,
    sources,
    "A",
    %{folder: nil, file: nil},
    HelicalNext.reference(),
    context
  )

air = look.tupleship.airiness_doll
model_cage = InscriptionResolution.curved_cage("inscription-letter-14")
prototype = InscriptionResolution.leading_cage()

IO.puts(
  Jason.encode!(%{
    build: executable,
    geometry_revision: scene.geometry_revision,
    scene: Map.take(sources, ~w(regarding-eye working-seam doll-source ninth-perch bodily-cob)),
    perch: Map.take(perch, [:origin, :readable, :aperture, :groundward]),
    doll_bounds: GroundwardUpstanding.doll_bounds(),
    ordinary_doll_miss: air.up.direct_cut,
    gauge: Map.take(AtRestTableGauge.gauge(), [:title, :fixed, :source, :section]),
    ordinary_glass: Map.take(glass, [:source, :glass, :eye, :receiver, :addresses]),
    cob_source: Computatorium.registration().optics,
    workshop: %{
      specimen: r,
      comparison:
        Map.take(j, [
          :source_line,
          :cob_course,
          :crossing,
          :guide_rail,
          :clearance,
          :frame,
          :acquired_index,
          :table
        ]),
      matched_section: JanusiteInheritance.sample(r.address, "source", j.offset),
      flat_section: JanusiteInheritance.sample(r.address, "flat", j.offset),
      toe_sections:
        Enum.map(r.toes, fn toe -> JanusiteInheritance.sample(toe.address, "source", j.offset) end),
      transformations: rows,
      puff_refusal: puff
    },
    civic_engraving_A: Map.take(model_cage, ~w(id letter interval source allocation native)),
    inherited_leading_civic_T: Map.take(prototype, ~w(id letter interval source)),
    chart_B_probe:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B")),
    helix:
      Map.take(HelicalNext.reference(), [
        :source,
        :opening,
        :stations,
        :seat,
        :eye,
        :light,
        :gauge_station_binding
      ]),
    five: FurnishingSurface.fifth_projection(),
    filed_five: TheatreStanding.five_reference(),
    material_turn: TheatreStanding.current_turn(cards)
  })
)
