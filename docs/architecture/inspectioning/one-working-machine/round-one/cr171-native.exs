alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge,
  AtRestWedgingNeedle,
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  NinthPerch,
  SeventhStaging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Floatationing.Diorama

{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
seal = String.trim(revision)
true = seal == "03e356429609ce12a2f623da522b338eae709c64"
cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)
world = Diorama.build()
perch = NinthPerch.read()
valve = ClaspedSections.valve()

{:ok, gauge_forward} =
  AtRestTableGauge.table_reference(cards, "table-center", "table-support-1")

{:ok, gauge_back} =
  AtRestTableGauge.table_reference(cards, "table-support-1", "table-center")

views =
  for i <- [2, 3, 6, 7], into: %{} do
    id = "ROOMING/0" <> to_string(i)
    source = CardThreshold.gallery_rotation(id)

    {id, Map.take(source, [:door_source, :regarding, :threshold, :pivot, :degrees, :mounted])}
  end

[seventh, eighth] = world.seventh.regions

IO.puts(
  Jason.encode!(%{
    seal: seal,
    turn: TheatreStanding.current_turn(cards),
    regions: [seventh, eighth],
    straight_six: world.fixed.post,
    six: world.six.bounds,
    seam: AtRestWedgingNeedle.wedge(),
    native_24: ClaspedSections.seat_pan(valve.references["Station 24"], "A"),
    station_24_point: valve.references["Station 24"],
    seventh_A: Bearingings.arc(seventh.points, "A"),
    seventh_B: Bearingings.arc(seventh.points, "B"),
    gauge: AtRestTableGauge.gauge(),
    gauge_forward: gauge_forward,
    gauge_back: gauge_back,
    stage_at_rest: SeventhStaging.current(cards),
    perch: Map.take(perch, [:origin, :readable, :groundward, :optics]),
    views: views,
    charts:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B"))
  })
)
