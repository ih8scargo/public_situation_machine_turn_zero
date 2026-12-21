# Read the existing reference producers on the exact CR-153 executable.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint, AtRestScene, Bearingings, BoundedStageOne, CardMotor,
  CardRelationings, Computatorium, FurnishingSurface, HelicalNext, InscriptionResolution,
  ProjectioningManifold, SeventhReference, TransverseRegarding
}
alias PublicSituationMachineTurnZero.Workshop.BearingRegistrationStudy

scene = AtRestScene.read()
cards = CardMotor.initial()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
reference = Computatorium.reference()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
limit = TransverseRegarding.limit()
native_path = road["path"]
context = BoundedStageOne.context("cr154-source", scene.geometry_revision, "personal", %{turn: 0}, cards)
control_groundward = %{folder: %{"id" => "source-comparison", "label" => "Source comparison"}, file: nil}

signed = fn points, chart -> Enum.map(points, &CardRelationings.point(&1, chart)) end
local_paths = Computatorium.registration().inscriptions
paths = Enum.filter(local_paths, &(&1.id in ~w(xt-to-xt xt-toward-yt yt-toward-yt yt-to-xt up-one)))

charts = Map.new(~w(A B), fn chart ->
  c = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)
  preview = AtRestConjoint.read(cards, sources, chart, control_groundward, basis, context)
  planes = c.seam_regarding.plates
  folder = Enum.find(preview.seam_regarding.plates, &(&1.id == 3)).evidence.square
  {chart, %{
    guide: Bearingings.zeroeth(chart),
    bar: signed.(reference.bar, chart),
    working_seam: signed.(reference.seam, chart),
    paths: Enum.map(paths, &%{&1 | points: signed.(&1.points, chart)}),
    road: Bearingings.arc(native_path, chart),
    locked_road: Map.new(~w(from toward), fn lock ->
      {lock, TransverseRegarding.locked_curve(reference, %{bar_scan: limit, curvature_lock: lock}, proposal, chart)}
    end),
    plates: planes,
    folder_preview: folder,
    tunnel_comparison: Map.take(c.workshop.passage, [:door, :incidence, :quadranglementing, :acquired]),
    roundabout: AtRestConjoint.roundabout_passage(chart),
    folded_sections: Map.new(-limit..limit, fn n ->
      section = TransverseRegarding.move_section(reference, %{bar_scan: n}, [hd(native_path)])
      {n, %{section | grip: CardRelationings.point(section.grip, chart),
                     points: signed.(section.points, chart), inverse: signed.(section.inverse, chart)}}
    end)
  }}
end)
angles = Map.new(~w(A B), fn chart ->
  e = [1, 0, 0]
  {north, up} = if chart == "A", do: {[0, 0, -1], [0, 1, 0]}, else: {[0, -1, 0], [0, 0, -1]}
  {chart, Bearingings.signed_angle(e, north, up)}
end)
out = %{
  charts: charts, quarter_angles: angles, station_limit: limit,
  upper_step: CardRelationings.continuing()["pivot"]["upper"]["step"],
  road_identity: road["identity"], road_address: road["receivingAddress"],
  guide_faces: Map.take(ProjectioningManifold.reliable(), ~w(here monitor)),
  centerings: [SeventhReference.inscription_ancestry() | SeventhReference.inscription_references()],
  civic_addresses: Enum.map(InscriptionResolution.letters(), &Map.take(&1, ~w(id glyph word index))),
  trial: BearingRegistrationStudy.model()
}
File.write!(System.fetch_env!("CR154_NATIVE_WITNESS"), Jason.encode!(out))
