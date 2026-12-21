# Read exact d01114196d8c2cb6122ccb5111febc6752600dd7 in a neutral synthetic fixture.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestOutreading,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CollarRegistration,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  InscriptionResolution,
  ProjectioningManifold,
  ReciprocalRegistration
}

alias PublicSituationMachineTurnZero.Floatationing.Diorama
alias PublicSituationMachineTurnZero.Workshop.LayeringZero

build = "d01114196d8c2cb6122ccb5111febc6752600dd7"
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
context = BoundedStageOne.context(build, scene.geometry_revision, "personal", %{turn: 0}, cards)
body_path = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
body = body_path |> File.read!() |> Jason.decode!()
world = Diorama.build()
[coil] = LayeringZero.model().pieces |> Enum.find(&(&1.id == "snail:coil")) |> Map.fetch!(:paths)
proposal = FurnishingSurface.ordinary_proposal(cards)
registration = ProjectioningManifold.reliable()
alignment = %{"nativePin" => registration["here"]["center"]}
collar = CollarRegistration.prospective(proposal, alignment, "A")

charts =
  Map.new(~w(A B), fn chart ->
    r = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)
    t = r.tupleship
    optic = Enum.at(r.fifth_regarding.studies, 3).evidence
    cloth = Enum.at(r.fifth_regarding.studies, 4).evidence
    bellows = Enum.at(r.fifth_regarding.studies, 5).evidence
    axle = Map.new(r.axle_regarding.studies, &{&1.id, &1.evidence})
    seam = Map.new(r.seam_regarding.plates, &{&1.id, &1.evidence})
    probe = Enum.at(r.motor_course.interfaces, 2).reference.probe

    {chart,
     %{
       body: r.appointed_body,
       zero: r.conjoint_zero,
       sources: t.zeros,
       cushion: r.workshop_fitment.cushion,
       support: r.workshop_fitment.active_fitment.support_sections,
       footing: r.workshop_fitment.purchasing.footing,
       purchasing: Map.take(r.workshop_fitment.purchasing, [:source, :plan, :pivots, :course]),
       ground_probe: probe,
       cloth: cloth,
       optics: optic,
       bellows: bellows,
       axle: Map.take(axle, ~w(01 02 03 04)),
       seam: Map.take(seam, [3, 6, 7, 8, 9, 11, 12, 13, 14]),
       center_controls: t.center.controls,
       center_frames: t.center.frames,
       coil: t.center.coil,
       paired: t.center.paired,
       bunting: t.center.bunting,
       ribbon: t.ribbon,
       cubical: t.cubical,
       gallery: t.gallery,
       square_references: AtRestOutreading.face_references(chart),
       receiver:
         ProjectioningManifold.corner_regard(
           %{
             origin: proposal["plane"]["center"],
             source: "ordinary PRETEND",
             registration: proposal["plane"]
           },
           "lower-left",
           chart
         )
     }}
  end)

packet = %{
  build: build,
  geometry_revision: scene.geometry_revision,
  turn: cards["sequence"],
  events: cards["events"],
  body_filing: body_path,
  body: body,
  planes: ReciprocalRegistration.source()["planes"],
  world_stock: Computatorium.native_world()["stock"],
  near_aperture: Computatorium.native_world()["aperture"],
  world_fixed: Computatorium.native_world()["fixed"],
  reference: registration,
  collar: collar,
  collar_ordered: CollarRegistration.ordered_comparison(collar, "A"),
  coil: coil,
  prepared_stations: basis.stations,
  cages: InscriptionResolution.curved_cages(),
  rail: world.rail,
  wedges: world.inspection.wedges,
  plate_sections: world.sections,
  facets: world.facets,
  seventh: world.seventh,
  route: Map.take(world.inspection, [:up_over, :near_section]),
  charts: charts
}

File.write!(System.fetch_env!("CR158_PLANES_NATIVE"), Jason.encode_to_iodata!(packet))
