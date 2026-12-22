# Exact CR-167 compiled checkout. MIX_ENV=test mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestHarbor,
  AtRestScene,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  TheatreStanding
}

{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
seal = String.trim(commit)
true = seal == "03e356429609ce12a2f623da522b338eae709c64"
cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
harbor = AtRestHarbor.read(sources).harbor
helix = HelicalNext.reference()
five = FurnishingSurface.fifth_projection()
axle = AtRestAxleSection.read()

IO.puts(
  Jason.encode!(%{
    seal: seal,
    turn: TheatreStanding.current_turn(cards),
    wedges: CivicInstrument.source()["wedgings"],
    ring:
      Enum.map(Enum.take(helix.stations, 9), &Map.take(&1, [:point, :index, :degrees, :sample])),
    five: five,
    harbor: harbor,
    stock: Computatorium.native_world()["stock"],
    axle_floor: axle.floor,
    valve: Map.take(ClaspedSections.valve(), [:flap, :route]),
    charts:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B"))
  })
)
