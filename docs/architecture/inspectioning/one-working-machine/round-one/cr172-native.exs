alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  FirstXtLineage,
  InauguralComingAboard,
  SeventhStaging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.{
  GeometryExploration,
  LayeringZero,
  SnailEmergence,
  SnailWeave,
  SnailWeaveGeometry
}

{rev, 0} = System.cmd("git", ["rev-parse", "HEAD"])
seal = String.trim(rev)
true = seal == "03e356429609ce12a2f623da522b338eae709c64"
initial = CardMotor.initial()
nil = TheatreStanding.current_turn(initial)
nil = FirstXtLineage.issuing_origin(initial, "documentary-unbound")
nil = SeventhStaging.current(initial)

model = LayeringZero.model()
coil = Enum.find(model.pieces, &(&1.id == "snail:coil"))

{:ok, weave} =
  SnailWeave.import(File.read!("docs/visual-witnesses/snail-weave/two-woven-turns.json"))

emergence = SnailEmergence.model(weave, SnailWeaveGeometry.model(weave))
coils = Enum.map(1..5, &GeometryExploration.coil/1)

swirl =
  for i <- 0..12 do
    theta = i * :math.pi() / 6
    [275 + 80 * :math.cos(theta), 272 + 80 * :math.sin(theta)]
  end

read_swirl = &InauguralComingAboard.signed_swirl(&1, [275, 272])
1 = read_swirl.(swirl)
-1 = read_swirl.(Enum.reverse(swirl))
short = read_swirl.(Enum.take(swirl, 2))
true = short > 0 and short < 0.2
true = InauguralComingAboard.upward?([300, 400], [300, 300])
false = InauguralComingAboard.upward?([300, 300], [300, 400])

IO.puts(
  Jason.encode!(%{
    seal: seal,
    turn: TheatreStanding.current_turn(initial),
    stage: SeventhStaging.current(initial),
    coil_registry: coil,
    folded_coils:
      Enum.map(coils, fn item ->
        Map.take(item, [:id, :radius, :width, :thickness, :depth, :entrance, :points])
      end),
    contact: GeometryExploration.interference(Enum.at(coils, 0), Enum.at(coils, 1)),
    emergence: Map.take(emergence.binding, [:prefix, :prefix_addresses, :seam]),
    emergence_registration:
      Map.take(emergence.registration, [:fixed_seat, :revised_eye, :revised_aperture]),
    swirl: %{
      forward: swirl,
      inverse: Enum.reverse(swirl),
      sign: 1,
      inverse_sign: -1,
      short_sign: short
    },
    rooming_view: CardThreshold.gallery_rotation("ROOMING/01").regarding,
    chart:
      Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], &CardRelationings.point(&1, "B"))
  })
)
