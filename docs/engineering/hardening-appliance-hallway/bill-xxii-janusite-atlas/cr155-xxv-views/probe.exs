alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint, AtRestScene, BoundedStageOne, HelicalNext,
  CardMotor, CardRelationings, CardThreshold, ClaspedSections, CollarRegistration,
  Computatorium, ConstitutionalAlignment, FurnishingSurface, NinthPerch,
  OriginatingStanding, ProjectioningManifold, ResoundingReadiness, RetainedFifth
}
alias PublicSituationMachineTurnZero.Workshop.{CubicalConstruction, GeometryExploration, LayeringZero, SnailBody}

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
readiness = ResoundingReadiness.read(cards)
reference = Computatorium.reference()
charts = for chart <- ~w(A B), into: %{} do
  signed = CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, chart), chart)
  {chart, %{
    collar: Map.take(signed, ~w(cupToCollar valve xtToXt xtTowardYt ytTowardYt ytToXt crossing)),
    bar: Enum.map(reference.bar, &CardRelationings.point(&1, chart))
  }}
end

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
context = BoundedStageOne.context("fixture", scene.geometry_revision, "synthetic-holding", %{turn: 0}, cards)
groundward = %{folder: %{"id" => "synthetic-plate-root", "label" => "Synthetic Grounding Folder"}, file: nil}

packets = for chart <- ~w(A B), into: %{} do
  reading = AtRestConjoint.read(cards, sources, chart, groundward, HelicalNext.reference(), context)
  {chart, reading.fifth_regarding}
end

report = %{
  packets: packets,
  build: String.trim(build),
  charts: charts,
  bellows: hd(CardThreshold.source()["bellows"]),
  optics: Map.take(NinthPerch.read().optics, [:eye, :aimed_light, :five_control]),
  pointing: Map.take(OriginatingStanding.read()["pointing"], ~w(origin extent outComparison reciprocalComparison tenthSeamMount)),
  body: Map.take(get_in(OriginatingStanding.read(), ~w(charts A landmarks)), ~w(seatedSupport seatedEye seatedSacral)),
  pocket_plane: Map.take(proposal["plane"], ~w(center corners basis)),
  layer_coil: Enum.find(LayeringZero.model().pieces, &(&1.id == "snail:coil")),
  fifth_at_rest: RetainedFifth.prospective(cards, proposal),
  valve: Map.take(ClaspedSections.valve(), [:flap, :native_margin, :installed_actuation, :route]),
  footing: ProjectioningManifold.projected_footing(ProjectioningManifold.reliable()["here"]),
  snail: SnailBody.reference_arc(),
  coil: Map.take(GeometryExploration.coil(1), [:id, :source, :frame, :unit, :width, :thickness, :sections]),
  cubic: Map.take(CubicalConstruction.gauge("SIX"), [:source, :reference, :maximum_separation, :frame, :source_to_cubical]),
  readiness: %{
    fitted_support: readiness.cloth.fitted_support,
    mounted_bar: readiness.bar.mounting,
    applied_twist: readiness.twist.applied,
    centered_receiver: Map.take(readiness.centered_receiver, [:five, :seventh, :mounting]),
    pending_unbuttoning: readiness.pending_unbuttoning
  }
}
[path] = System.argv()
File.write!(path, Jason.encode!(report))
