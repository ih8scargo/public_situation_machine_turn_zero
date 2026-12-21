alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestOnOn,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  ResponsiveApproach,
  TheatreStanding,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon

[export_path, output] = System.argv()
export = export_path |> File.read!() |> Jason.decode!()
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(revision)
true = build == export["build"]
cards = CardMotor.initial()
scene = AtRestScene.read()
context = BoundedStageOne.context(build, scene.geometry_revision, "fixture", %{turn: 0}, cards)
sources = Map.new(scene.things, &{&1.id, &1})

held_folder = %{
  folder: %{"id" => "synthetic-plate-root", "label" => "Synthetic Grounding Folder"},
  file: nil
}

packets =
  for chart <- ~w(A B), into: %{} do
    read =
      AtRestConjoint.read(cards, sources, chart, held_folder, HelicalNext.reference(), context)

    tuple = read.tupleship
    sealed = export["charts"][chart]
    true = Jason.decode!(Jason.encode!(tuple.akimbo)) == sealed["akimbo"]
    context = Map.take(tuple.state, [:build, :turn, :geometry_revision, :card])
    true = Jason.decode!(Jason.encode!(context)) == sealed["context"]

    {chart,
     %{
       akimbo: tuple.akimbo,
       ribbon: tuple.ribbon,
       context: context,
       center_frames: tuple.center.frames,
       stock: tuple.cubical.stock,
       cubical: tuple.cubical.cubical,
       cloth: Enum.at(read.motor_course.interfaces, 3).reference.cloth
     }}
  end

reference = Computatorium.reference()
upper = FurnishingSurface.geometry(0).upper
eye = [3, 1.63, -3]

bar_cases =
  for {left, right} <- [{0, 0}, {1, 0}, {0, 1}, {1, 1}, {-1, 1}, {1, -1}] do
    report = AtRestOnOn.wall_registration(reference, left, right, upper, eye)
    Map.take(report, [:stations, :corners, :degrees, :inverse, :registration])
  end

[first, last] = reference.seam
left = TransverseRegarding.move_section(reference, %{bar_scan: -1}, [first, last, hd(upper)])
right = TransverseRegarding.move_section(reference, %{bar_scan: 1}, [first, last, hd(upper)])
local = %{ResponsiveApproach.initial() | locality: "ROOMING/01"}
room = ResponsiveApproach.rooming_section(local)
table = ResponsiveApproach.table_section(local, room)
tipped = ResponsiveApproach.command(local, "tip-table", %{"delta" => 12})
returned = ResponsiveApproach.command(tipped, "tip-table", %{"delta" => -12})
true = ResponsiveApproach.table_section(returned, room) == table

origin = TheatreStanding.current_turn(cards)

true =
  CardRelationings.native_point(CardRelationings.point([1, 2.4, -1], "B"), "B") == [
    1.0,
    2.4,
    -1.0
  ]

report = %{
  build: build,
  chart_packets: packets,
  native_seam: reference.seam,
  native_bar: reference.bar,
  face: upper,
  bar_cases: bar_cases,
  directed_stations: %{left: left, right: right},
  table: %{point: table.point, axis: table.axis, exact_return: true},
  route_thickness: MaterialRibbon.new().thickness,
  current_turn: (origin && origin["index"]) || 0,
  exact_akimbo_packets_match_sealed_export: true
}

File.write!(output, Jason.encode!(report))
