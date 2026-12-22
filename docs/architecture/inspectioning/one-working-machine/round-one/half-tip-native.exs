# Run in the exact sealed checkout with MIX_ENV=test mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  HelicalNext,
  TheatreStanding,
  TraversalingPurchase
}

{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
seal = String.trim(commit)
true = seal == "03e356429609ce12a2f623da522b338eae709c64"
cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)

frames =
  Map.new(~w(A B), fn chart ->
    {chart,
     Map.new([0, 25, -25], fn angle ->
       {to_string(angle),
        Map.take(
          EmbodiedRegarding.read(angle, "monitorPlane", nil, chart),
          ~w(axis seat sacral hips hipSections hipRegistration eye light)
        )}
     end)}
  end)

line = fn id ->
  Enum.find(Computatorium.registration().inscriptions, fn row -> row.id == id end)
end

helix = HelicalNext.reference()
medium = TraversalingPurchase.medium()

IO.puts(
  Jason.encode!(%{
    seal: seal,
    turn: TheatreStanding.current_turn(cards),
    halves: [line.("half-here"), line.("half-across")],
    zero_one: Computatorium.native_world()["fixed"]["zero_one"],
    frames: frames,
    gimbal: medium["gimbalizing"],
    charts:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B")),
    helical:
      Map.take(helix, [
        :source,
        :next_pitch,
        :station_step,
        :opening,
        :mounted_wheel,
        :gauge_station_binding
      ]),
    helical_stations:
      Map.new([0, 8, 16], fn station ->
        {to_string(station), HelicalNext.regarding_station(helix, "A", station)}
      end),
    table: ClaspedSections.table("A")
  })
)
