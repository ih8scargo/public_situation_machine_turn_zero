alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  AtRestTableGauge,
  CardMotor,
  Computatorium,
  ProjectioningManifold,
  SeventhReference,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.LayeringZeroOpening

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
native = Computatorium.native_world()
[foot, seat] = Enum.take(native["fixed"]["zero_one"], -2)
opening = LayeringZeroOpening.build(foot, seat)

things =
  for thing <- scene.things,
      thing.id in ~w(table cob rail six gauge projectioning-cross projectioning-crossing ROOMING/01),
      into: %{} do
    {thing.id, thing}
  end

seventh = SeventhReference.registered_zero(CardMotor.initial())
true = seventh["A"].zero.qualified and seventh["B"].zero.qualified

IO.puts(
  Jason.encode!(%{
    shell: Map.take(shell, [:revision, :perch, :line, :land, :wedging_needle, :chart, :crossing]),
    things: things,
    table_stock: native["stock"]["cb:table"],
    table_support_marks: Computatorium.table_support_marks(),
    axes: Computatorium.axes(),
    join: Computatorium.ninth_join(),
    reliable: ProjectioningManifold.reliable(),
    gauge: AtRestTableGauge.gauge(),
    half: AtRestTableGauge.signed_half(),
    historic_openings: Enum.map(opening.doors, &Map.take(&1, [:id, :string, :principal, :points, :origins])),
    prepared_upstanding: UpstandingRegarding.prepared(),
    seventh: Map.new(seventh, fn {view, data} -> {view, data.zero} end),
    ninth_footprint: scene.ninth_inscription
  })
)
