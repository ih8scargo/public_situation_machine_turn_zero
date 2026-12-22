alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestRecursive,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  HelicalNext
}

{ref, 0} = System.cmd("git", ["rev-parse", "HEAD"])
executable = String.trim(ref)
true = executable == "0752764506b3b34d17b2bbcd24eda2c4caa5fc4d"
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    executable,
    scene.geometry_revision,
    "cr164-ground-read-only",
    %{turn: 0},
    cards
  )

read = fn chart ->
  AtRestConjoint.read(
    cards,
    sources,
    chart,
    %{folder: nil, file: nil},
    HelicalNext.reference(),
    context
  )
end

helix = HelicalNext.reference()
world = Computatorium.native_world()
atlas = AtRestRecursive.atlas(sources, cards)
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
macaroni = atlas.macaroni

charts =
  Map.new(~w(A B), fn chart ->
    local = read.(chart)
    {chart,
     %{
       five: local.tupleship.five_seven.territories.five,
       reseating_purchase: Map.take(local.tupleship.reseating_purchase, [:prepared, :acquired, :correspondence, :advances_on_regard]),
       native_leaves: local.tupleship.curved_leaves,
       pointer: atlas.embodying.charts[chart].pointer,
       tube: macaroni.charts[chart].tube,
       basis_probe:
         Enum.map([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]], fn point ->
           PublicSituationMachineTurnZero.Architecture.CardRelationings.point(point, chart)
         end)
     }}
  end)

IO.puts(
  Jason.encode!(%{
    build: executable,
    empty_sweep_guard: Tuple.to_list(AtRestRestep.sweep(nil, cards, nil, nil, %{})),
    empty_surface_guard: Tuple.to_list(CardMotor.command(cards, :pilot, "surface_open", %{})),
    geometry_revision: scene.geometry_revision,
    ground: helix.groundward,
    working_ground: Computatorium.reference().ground,
    rail: Computatorium.vertical_rail(),
    fixed: world["fixed"],
    table: Computatorium.registration().optics.finished_table,
    table_stock: world["stock"]["cb:table"],
    seat_back_stock: world["stock"]["cb:seat-back"],
    human_circle: Enum.find(world["groundward"]["references"], &(&1["id"] == "human-circle")),
    seat: helix.seat,
    monitor: helix.monitor,
    body: Map.take(body, ~w(seat sacral hips)),
    axes: Computatorium.axes(),
    coil: Map.take(helix, [:source, :station_step, :next_pitch, :stations, :mounted_wheel]),
    lily: atlas.embodying.lily,
    bellows: CardThreshold.source()["bellows"],
    tube_source: macaroni.tube_source,
    tube_mount: macaroni.mounting,
    charts: charts
  })
)
