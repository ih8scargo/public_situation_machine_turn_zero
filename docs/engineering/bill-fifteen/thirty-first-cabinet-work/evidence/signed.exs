alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestScene,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  OriginatingStanding,
  ProjectioningManifold,
  ReciprocalRegistration
}

{:ok, cards} = CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
road_measures = Computatorium.ordinary_road_measures(road)
reference = Computatorium.reference()
optics = Computatorium.registration().optics
scene = AtRestScene.read()
body = AtRestBodilySection.read()

sources =
  scene.things
  |> Enum.filter(&(&1.id in ~w(seat seat-underside bodily-cob cob pointingable projectioning-cross
                               projectioning-crossing working-seam transverse-bar paired-flats
                               seat-axle regarding-eye projectioning-light un-vanishing)))
  |> Enum.map(&Map.take(&1, [:id, :source, :origin, :standing]))

points = %{
  seat: [3, 1, -3],
  cob_body: body.cob,
  cross: OriginatingStanding.read()["pointing"]["origin"],
  foot: [3, 0, -3],
  bar_from: hd(reference.bar),
  bar_toward: List.last(reference.bar)
}

reciprocal = Map.new(points, fn {id, point} ->
  b = CardRelationings.point(point, "B")
  {id, %{a: point, b: b, recovered: CardRelationings.native_point(b, "B")}}
end)

record = %{
  receipt: nil,
  scene_revision: scene.geometry_revision,
  reference: Map.take(reference, [:seam, :bar, :upper, :lower]),
  optics: optics,
  native_axes: Computatorium.axes(),
  native_chart: CardRelationings.source()["chart"],
  native_counterpoints: reciprocal,
  road: %{
    comparison: road_measures.cob,
    receiving_frame: road["receivingFrame"],
    originating_frame: road["fromFrame"],
    developed: road["developed"],
    chord: road["chord"],
    interval: road["interval"]
  },
  bodily_compare: Map.take(body, [:cob, :offset, :chord, :optical_comparison, :feet]),
  displayed_sources: sources,
  monitor: CivicInstrument.source()["registration"]["monitor"],
  cross_center: CivicInstrument.source()["cross"]["point"],
  here: ProjectioningManifold.reliable()["here"],
  pointing: Map.take(OriginatingStanding.read()["pointing"], ~w(origin extent outComparison reciprocalComparison tenthSeamMount)),
  door_pointer_comparison: ReciprocalRegistration.read(ReciprocalRegistration.initial()).pointer,
  confirmed_pocket_comparison: CardThreshold.pocket_reference(hd(CardThreshold.source()["pockets"]), [0, 0], "A")
}

IO.puts(Jason.encode!(record, pretty: true))
