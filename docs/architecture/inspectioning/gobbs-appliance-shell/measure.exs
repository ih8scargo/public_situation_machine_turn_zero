alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  CageCensus,
  CardRelationings
}

scene = AtRestScene.read()
shell = ApplianceShell.read(scene)

inverse = fn a, b ->
  Enum.zip_with(a, b, fn x, y -> abs(x - y) end) |> Enum.max()
end

census = CageCensus.inventory()

center_residual =
  census
  |> Enum.map(&inverse.(&1["center"], &1["inverseToA"]))
  |> Enum.max()

interfaces = Enum.group_by(Enum.flat_map(census, & &1["faces"]), & &1["interface"])

for {_address, [a, b]} <- interfaces do
  true = a["opposite"] == b["id"]
  true = b["opposite"] == a["id"]
end

quarter = hd(shell.theatre.bounds)
extent = Enum.at(List.last(shell.theatre.bounds), 1) - Enum.at(quarter, 1)
cut_leg = extent / :math.sqrt(2)

cut_datum =
  Enum.at(quarter, 1) - Enum.at(List.last(shell.theatre.bounds), 2) + 2 * extent - cut_leg

measurement = %{
  geometryRevision: shell.revision,
  census:
    Map.take(shell.census, ~w(sourceDigest addresses localFaces interiorInterfaces boundaryFaces)),
  signedAB: %{
    chart: shell.chart,
    maxCenterInverseResidual: center_residual,
    table: %{
      A: shell.things["table"].origin,
      B: CardRelationings.point(shell.things["table"].origin, "B")
    },
    finiteFivePasses: shell.things["reciprocal-five"].registration.direct_miss.through
  },
  eight: shell.theatre.bounds,
  six: Map.take(shell.land, ~w(bounds base top height diameter inverseResidual)),
  cut: %{
    pitch: shell.theatre.cutaway.pitch,
    leg: cut_leg,
    yMinusZ: cut_datum,
    fractionOfCrossSection: cut_leg * cut_leg / (2 * extent * extent)
  },
  monitor: shell.crossing["monitor"],
  here: shell.crossing["here"],
  there: shell.crossing["staging"],
  seam: shell.crossing["seam"],
  apron: shell.apron,
  seat: %{
    origin: shell.cards["1"].origin,
    support: shell.ground.support,
    pan: shell.seat["seatPan"]
  },
  ninth: shell.reciprocal,
  ninthFlat: shell.perch.readable,
  zero: shell.ground,
  cob: Map.take(shell.line, [:original, :radius, :extent, :chain])
}

IO.puts(Jason.encode!(measurement, pretty: true))
