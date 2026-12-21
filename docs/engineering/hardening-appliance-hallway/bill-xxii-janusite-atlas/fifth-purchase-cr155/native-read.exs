alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint, AtRestScene, BoundedStageOne, CardMotor, CardRelationings, CardThreshold,
  CollarRegistration, FurnishingSurface, GroundwardUpstanding, HelicalNext, OriginatingStanding,
  RetainedFifth
}
alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, LayeringZero}

scene = AtRestScene.read()
cards = CardMotor.initial()
basis = HelicalNext.reference()
sources = Map.new(scene.things, &{&1.id, &1})
context = BoundedStageOne.context("cr155-readout", scene.geometry_revision, "personal", %{turn: 0}, cards)
proposal = FurnishingSurface.ordinary_proposal(cards)
pointing = OriginatingStanding.read()["pointing"]
source = CardThreshold.source()
model = CoBuilding.model(CoBuilding.new())
layer = LayeringZero.model()

stock = Map.new(~w(cb:monitor cb:glass cb:table cb:seat), fn id ->
  part = CoBuilding.selected(model, id)
  {id, Enum.zip_with(part.source_geometry.vertices, &{Enum.min(&1), Enum.max(&1)}) |> Enum.map(&Tuple.to_list/1)}
end)

charts = Map.new(~w(A B), fn chart ->
  read = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)
  signed = &CardRelationings.point(&1, chart)
  atlas = GroundwardUpstanding.plate(chart)
  phases = AtRestConjoint.roundabout_passage(chart)
  {chart, %{
    zero: Map.take(read.conjoint_zero, [:upper, :lower, :signed_resolution]),
    optics: read.optical_origins,
    course: read.motor_course,
    ordinary_plates: length(read.seam_regarding.plates),
    oag: read.oag_regarding,
    footing_trace: Enum.filter(atlas.paths, &(&1.id in ~w(foot-seat sacral-zero hips eye light xt-to-xt xt-toward-yt yt-toward-yt))),
    four: Enum.map(proposal["plane"]["corners"], signed),
    pointing_out: Enum.map(pointing["outComparison"], signed),
    pointing_reciprocal: Enum.map(pointing["reciprocalComparison"], signed),
    sailcloth: CollarRegistration.sail_cloth(chart),
    gallery_spans: Enum.map(phases.phases, &Map.take(&1, [:source, :from, :toward]))
  }}
end)

packet = %{
  stock: stock, charts: charts, default_receiver: [proposal["pocket"], proposal["address"]],
  bellows: source["bellows"], voice: source["paths"]["c-voice"],
  pointing: pointing, prospective_fifth: RetainedFifth.prospective(cards, proposal),
  layer: %{
    version: layer.version, opening: layer.opening,
    pieces: Enum.filter(layer.pieces, &(&1.id == "snail:coil" or String.starts_with?(&1.id, "footing:")))
  }
}
File.write!(System.fetch_env!("CR155_NATIVE_WITNESS"), Jason.encode!(packet))
