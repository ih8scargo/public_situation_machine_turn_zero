import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  Computatorium,
  GroundwardUpstanding,
  HelicalNext,
  NinthPerch,
  TheatreStanding
}

[output] = System.argv()
base = CardMotor.initial()
scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    String.duplicate("0", 40),
    scene.geometry_revision,
    "test",
    %{turn: 0},
    base
  )

reference = HelicalNext.reference()
scope = %{folder: nil, file: nil, acquired_file: nil}
perch = NinthPerch.read()
gauge = AtRestTableGauge.gauge()
table = AtRestTableGauge.table()

charts =
  Map.new(["A", "B"], fn chart ->
    reading = AtRestConjoint.read(base, things, chart, scope, reference, context)
    ground = GroundwardUpstanding.plate(chart)
    sixth = reading.sixth_to

    {chart,
     %{
       gauge: reading.turn_regard.gauge,
       prepared_succession: reading.turn_regard.succession,
       sixth:
         Map.take(sixth, [
           :office,
           :xt_to_xt,
           :xt_to_yt,
           :yt_to_xt,
           :toward_table,
           :return_reference,
           :tunneling,
           :turn,
           :screen
         ]),
       doll: Enum.find(ground.paths, &(&1.id == "doll")),
       foot: Enum.find(ground.paths, &(&1.id == "foot-seat")),
       circle: ground.circle,
       seat: CardRelationings.point(perch.groundward.seat, chart),
       eye: CardRelationings.point(perch.groundward.eye, chart),
       perch: CardRelationings.point(perch.origin, chart),
       bear: CardRelationings.point(perch.eighth_reference, chart),
       cross: Enum.find(ground.points, &(&1.id == "crossing")),
       receiving: ground.receiving
     }}
  end)

assert charts["A"].gauge.a04 == charts["B"].gauge.a04
assert length(charts["A"].gauge.a04.addresses) == 25
assert charts["A"].prepared_succession == nil
assert charts["B"].prepared_succession == nil
assert TheatreStanding.current_turn(base) == nil

File.write!(
  output,
  Jason.encode!(%{
    build: "e0205e0ec2640f5efbae2f7db8454f20616bcb9f",
    seal: "7cdacc96af128a684bd4aa9d5cd7f83d7301e239",
    gauge: gauge,
    table: Map.take(table, [:finished_table, :structural_table]),
    charts: charts,
    world_seat_back: perch.protected.boxes["cb:seat-back"],
    perch_optics: perch.optics,
    perch_faces: perch.aperture ++ [perch.eighth],
    fitted_doll_bounds: GroundwardUpstanding.doll_bounds(),
    doll_source: GroundwardUpstanding.doll_source(),
    bearing_source: Computatorium.ninth_join(),
    card_wall: CardMotor.native_subject(%{"object" => "wall"})["paths"] |> hd(),
    native_turn: TheatreStanding.current_turn(base)
  })
)
