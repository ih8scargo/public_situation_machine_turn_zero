import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CivicInstrument,
  ClaspedSections,
  Computatorium,
  HeldPurchase,
  HelicalNext,
  NinthPerch,
  ResponsiveApproach,
  TheatreStanding,
  TraversalingPurchase
}

[output] = System.argv()
initial = CardMotor.initial()
native = TraversalingPurchase.medium()
cob = CivicInstrument.source()["registration"]["cob"]
table = ClaspedSections.table("A")

local =
  ResponsiveApproach.initial()
  |> ResponsiveApproach.command("arrive", %{"id" => "ROOMING/02"})
  |> ResponsiveApproach.command("point", %{"x" => 320, "y" => 280})

assert local.locality == "ROOMING/02" and local.pointer
pointer = Map.new(["A", "B"], fn chart -> {chart, HeldPurchase.pointer(local, chart)} end)
assert_in_delta pointer["A"].extent, pointer["B"].extent, 1.0e-10
assert_in_delta pointer["A"].inverse, 0, 1.0e-10
assert_in_delta pointer["B"].inverse, 0, 1.0e-10
assert TheatreStanding.current_turn(initial) == nil

scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})

context =
  BoundedStageOne.context(
    String.duplicate("0", 40),
    scene.geometry_revision,
    "test",
    %{turn: 0},
    initial
  )

reference = HelicalNext.reference()
scope = %{folder: nil, file: nil, acquired_file: nil}
perch = NinthPerch.read()

chart =
  Map.new(["A", "B"], fn face ->
    row = AtRestConjoint.read(initial, things, face, scope, reference, context).tupleship
    gallery = row.groundward_gallery

    {face,
     %{
       anchor: row.center.frames,
       gallery: Map.take(gallery, [:origin, :levels, :projection]),
       wedge: Enum.find(gallery.wedgings, &(&1.id == "ROOMING/02"))
     }}
  end)

result = %{
  build: "484ae68623f7d7994bdce5d42d2f8c789053c653",
  cob: Map.take(cob, ~w(point bearing paths chart filing registeredAddress office standing)),
  table: table,
  directions: Computatorium.axes(),
  physical: %{actual_mount: nil, actual_occupied_extremity: nil},
  fixed: Map.take(native, ~w(groundward seat eye zero)),
  perch: %{point: NinthPerch.origin(), optics: perch.optics.eye},
  chart: chart,
  pointer: pointer,
  survey: %{
    origin: ResponsiveApproach.origin(local),
    bearing: local.lock.bearing,
    comparison_inset: true,
    pointer_data: Map.take(local.pointer, [:cob, :tip, :extent])
  }
}

File.write!(output, Jason.encode!(result))
