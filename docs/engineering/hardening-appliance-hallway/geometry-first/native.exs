alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  CageCensus,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  ProjectioningManifold
}

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)
world = Computatorium.native_world()
four = ProjectioningManifold.reliable()
cross = CivicInstrument.source()["cross"]
[pocket | _] = CardThreshold.source()["pockets"]
things = Map.new(scene.things, &{&1.id, &1})
census = CageCensus.inventory()

IO.puts(Jason.encode!(%{
  world: Map.take(world, ~w(six eight fixed)),
  table: things["table"].registration,
  cross: cross,
  four: Map.take(four, ~w(here monitor staging guide seam)),
  historical_four: Map.put(things["projectioning-crossing"].registration, :center, things["projectioning-crossing"].origin),
  perch: Map.take(shell.perch, [:origin, :source, :readable, :aperture, :eighth_reference, :groundward]),
  optics: shell.wedging_needle.optics,
  rail: Map.take(shell.line, [:original, :radius, :stations, :rail, :source]),
  stock: Map.take(world["stock"], ~w(cb:monitor cb:glass cb:table)),
  reference: Computatorium.reference(),
  pocket: Map.take(pocket, ~w(center basis footprint key)),
  axes: Computatorium.axes(),
  half: Computatorium.measures().cob_ahead,
  cards: Map.new(shell.cards, fn {id, card} -> {id, Map.take(card, [:origin, :title])} end),
  advance_sources: Map.new(~w(seat table six), &{&1, Map.take(things[&1], [:id, :origin, :source])}),
  addresses: Enum.map(census, &Map.take(&1, ~w(id indices center frameB))),
  census: CageCensus.summary()
}))
