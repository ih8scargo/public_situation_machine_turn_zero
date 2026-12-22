alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  AtRestTableGauge,
  GroundwardUpstanding,
  NinthPerch,
  ProjectioningManifold,
  Computatorium,
  HelicalNext
}

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(ref)
true = executable in ~w(e5da2749547240d92fa21aab4b99bd1598b50faf 7cdacc96af128a684bd4aa9d5cd7f83d7301e239 5b6f563b76f6fe879b2ec63ec647f6a06134d303 5d4c8f0f6c1b2cd0b16c42298c6ad009b8de1ae7)
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    executable,
    scene.geometry_revision,
    "cr165-airiness-read-only",
    %{turn: 0},
    cards
  )

perch = NinthPerch.read()
gauge = AtRestTableGauge.gauge()
charts =
  Map.new(~w(A B), fn chart ->
    local = AtRestConjoint.read(cards, sources, chart, %{folder: nil, file: nil},
                               HelicalNext.reference(), context)
    sixth = local.sixth_to
    {chart, %{
      sixth: Map.take(sixth, [:office, :xt_to_yt, :tunneling, :return_reference, :screen, :turn]),
      gauge: local.turn_regard.gauge,
      ordinary_airiness: Map.get(local.tupleship, :airiness_doll),
      doll_plate: Enum.find(GroundwardUpstanding.plate(chart).paths, &(&1.id == "doll")),
      offsets: local.tupleship.groundward_gallery.offsets,
      hip_readiness: local.tupleship.groundward_gallery.hips
    }}
  end)

IO.puts(Jason.encode!(%{
  build: executable,
  geometry: scene.geometry_revision,
  scene: Map.take(sources, ~w(six ninth-perch working-seam doll-source gauge)),
  perch: perch,
  inherited_upper: Computatorium.ninth_join(),
  signed_gauge: gauge,
  doll_bounds: GroundwardUpstanding.doll_bounds(),
  doll_source: GroundwardUpstanding.doll_source(),
  authentic_here: ProjectioningManifold.reliable()["here"],
  table: Computatorium.registration().optics,
  charts: charts,
  chart_B_probe: Enum.map([[0,0,0],[1,0,0],[0,1,0],[0,0,1]], &CardRelationings.point(&1, "B")),
  material_turn: nil
}))
