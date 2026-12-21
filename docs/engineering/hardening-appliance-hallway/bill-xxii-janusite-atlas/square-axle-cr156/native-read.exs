# Run this read on the exact CR-155 warranted executable (fe65816a).
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestConjoint,
  AtRestRecursive,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CollarRegistration,
  Computatorium,
  HelicalNext,
  ProjectioningManifold
}

alias PublicSituationMachineTurnZero.Workshop.{LayeringZero, SnailBody, StringRibbonGeometry}

scene = AtRestScene.read()
cards = CardMotor.initial()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
layer = LayeringZero.model()

context =
  BoundedStageOne.context("cr156-source", scene.geometry_revision, "personal", %{turn: 0}, cards)

macaroni = AtRestRecursive.atlas(sources, cards).macaroni
world = Computatorium.native_world()

charts =
  Map.new(~w(A B), fn chart ->
    read = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil}, basis, context)

    paths =
      for path <- Computatorium.registration().inscriptions,
          path.id in ~w(xt-to-xt xt-toward-yt yt-toward-yt yt-to-xt up-one),
          do: %{path | points: Enum.map(path.points, &CardRelationings.point(&1, chart))}

    {chart,
     %{
       macaroni: Map.drop(macaroni.charts[chart], [:hinge, :outlines, :digiting]),
       paths: paths,
       zero: Map.take(read.conjoint_zero, [:upper, :lower]),
       optics: read.optical_origins,
       course: read.motor_course,
       oag: read.oag_regarding,
       sailcloth: CollarRegistration.sail_cloth(chart),
       helical: Enum.map(0..16, &HelicalNext.regarding_station(basis, chart, &1))
     }}
  end)

historical_pocketing = StringRibbonGeometry.pocketing()

historical_sheet =
  StringRibbonGeometry.faces(%{id: "pocketing", trace: historical_pocketing}, "flat")

packet = %{
  world: Map.take(world, ~w(stock six eight fixed aperture)),
  axle: AtRestAxleSection.read(),
  ground: basis.groundward,
  manifold: Map.take(ProjectioningManifold.reliable(), ~w(here monitor)),
  charts: charts,
  bellows_source: CardThreshold.source()["bellows"],
  macaroni: Map.drop(macaroni, [:charts]),
  layer: %{
    version: layer.version,
    center: layer.center,
    seat: layer.seat,
    table: layer.table,
    zero: layer.zero,
    ceiling: layer.ceiling,
    opening: layer.opening,
    pieces:
      Enum.filter(
        layer.pieces,
        &(&1.id == "snail:coil" or
            &1.id == "transverse:axis" or String.starts_with?(&1.id, "cob:"))
      )
  },
  historical_coil: SnailBody.reference_arc(),
  historical_pocketing: historical_pocketing,
  historical_sheet: Enum.map(historical_sheet, &Map.take(&1, [:world, :back_world])),
  cup:
    "docs/architecture/inspectioning/one-working-machine/composition.json"
    |> File.read!()
    |> Jason.decode!()
    |> Map.fetch!("things")
    |> Enum.filter(&(&1["id"] in ~w(cup cup-variance))),
  station_step: basis.station_step,
  next_pitch: basis.next_pitch,
  helical_source: basis.source
}

File.write!(System.fetch_env!("CR156_NATIVE_WITNESS"), Jason.encode!(packet))
