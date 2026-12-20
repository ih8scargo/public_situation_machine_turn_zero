alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRecursive,
  AtRestScene,
  AtRestAxleSection,
  Computatorium
}

a = AtRestRecursive.atlas(Map.new(AtRestScene.read().things, &{&1.id, &1}))

IO.puts(
  Jason.encode!(%{
    axle: AtRestAxleSection.read(),
    basis: Computatorium.axes(),
    poses: Enum.map(a.sweep.poses, &Map.take(&1, [:rims, :center, :tilt])),
    cylinder: a.sweep.cylinder
  })
)
