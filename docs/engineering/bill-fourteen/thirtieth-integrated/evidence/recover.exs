alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  OriginatingStanding,
  ProjectioningManifold,
  RailContinuity,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.Lanterning

near = fn a, b ->
  Enum.zip_with(a, b, &abs(&1 - &2)) |> Enum.max() < 1.0e-10
end

state = ResponsiveApproach.initial()
selected = ResponsiveApproach.command(state, "elect", %{"id" => "ROOMING/01"})
true = selected.locality == nil
nil = ConstitutionalAlignment.door_regarding(state, "A")
^state = ResponsiveApproach.command(state, "elect", %{"id" => "ROOMING/99"})
a = ConstitutionalAlignment.door_regarding(selected, "A")
b = ConstitutionalAlignment.door_regarding(selected, "B")
four = a["gearing"]["xt"]
five = a["gearing"]["yt"]
[0, 1, 4, 5] = Enum.map(four, & &1["station"])
[[1], [2, 3, 4], [5]] = Enum.map(a["gearing"]["shifts"], & &1["ytStations"])
[0.5, 1, 1.5, 2, 2.5] = Enum.map(five, & &1["sourceExtent"])

for field <- ["xt", "yt"] do
  for {native, reciprocal} <- Enum.zip(a["gearing"][field], b["gearing"][field]) do
    true = near.(native["point"], CardRelationings.native_point(reciprocal["point"], "B"))
    true = near.(CardRelationings.point(native["point"], "B"), reciprocal["point"])
  end
end

for station <- [1, 4, 5] do
  xt = Enum.find(four, &(&1["station"] == station))
  yt = Enum.find(five, &(&1["index"] == station))
  true = near.(xt["point"], yt["point"])
end

census = CageCensus.summary()

%{"addresses" => 512, "localFaces" => 3072, "interiorInterfaces" => 1344, "boundaryFaces" => 384} =
  census

nil = CageCensus.resolve("EIGHT/8/0/0")
cells = Map.new(CageCensus.inventory(), &{&1["id"], &1})
faces = cells |> Map.values() |> Enum.flat_map(& &1["faces"])
by_id = Map.new(faces, &{&1["id"], &1})
nil_fields = ["office", "seam", "stitch"]
true = Enum.all?(faces, &Enum.all?(nil_fields, fn field -> is_nil(&1[field]) end))

for face <- faces, face["neighbor"] do
  other = Map.fetch!(by_id, face["opposite"])
  true = face["id"] == other["opposite"]
  true = face["interface"] == other["interface"]
  true = near.(face["origin"], other["origin"])
  true = near.(face["originB"], other["originB"])
  true = near.(List.last(face["basis"]), Enum.map(List.last(other["basis"]), &(-&1)))
  true = face["forward"] == other["inverse"]
end

cell = Map.fetch!(cells, "EIGHT/4/2/4")
face = Enum.find(cell["faces"], &(&1["id"] == "EIGHT/4/2/4/face/Y/1"))
neighbor = Map.fetch!(by_id, face["opposite"])
true = near.(cell["center"], cell["inverseToA"])

probe = [0.25, -0.125, 0.375]

mapped =
  Enum.map(face["forward"], fn row ->
    Enum.zip_with(row, probe, &*/2) |> Enum.sum()
  end)

fixed_point = CardThreshold.resolve(probe, face["origin"], face["basis"])
true = near.(fixed_point, CardThreshold.resolve(mapped, neighbor["origin"], neighbor["basis"]))

[_, _, _] =
  reg_halves =
  Computatorium.registration().inscriptions
  |> Enum.filter(&(&1.id in ["half-here", "half-across", "seven"]))

orig = OriginatingStanding.read()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
reg = Computatorium.registration()
ref = Computatorium.reference()
scene = AtRestScene.read()
table = Enum.find(scene.things, &(&1.id == "table"))
camera = reg.optics.invariant_camera
datum = reg.optics.structural_table
true = near.(Enum.zip_with(camera, datum, &-/2), [0, 3, 0])
[0.5, 0.5] = [reg.measures.re_step_here, reg.measures.re_step_over_across]
2 = Lanterning.inaugural()
2 = Lanterning.footing_lights()
table_a = CardRelationings.native_point(CardRelationings.point(datum, "B"), "B")
true = near.(datum, table_a)
here = ProjectioningManifold.reliable()["here"]
through = ProjectioningManifold.incidence(here["corners"], [3, 1.4, -3], [0, 1, 0])
miss = ProjectioningManifold.incidence(here["corners"], [5.01, 1.4, -3], [0, 1, 0])
back = ProjectioningManifold.incidence(here["corners"], [3, 1.4, -3], [0, -1, 0])
true = through.inside and through.parameter > 0
false = miss.inside
true = back.inside and back.parameter < 0

rail_a = RailContinuity.read(CardMotor.initial(), "A")
rail_b = RailContinuity.read(CardMotor.initial(), "B")
nil = rail_a.current
nil = rail_b.chaining
nil = rail_a.string
[] = rail_b.strings
true = rail_a.source_rail == rail_b.source_rail
true = near.(CardRelationings.point(rail_a.seam, "B"), rail_b.seam)

result = %{
  scope:
    "Exact candidate compiled readers only. Survey comparison, no steering act, occupied fit, device capture or material receipt.",
  candidate: "e384826060146fbc6b1d967ba479c1c58e369a52",
  gearing: %{door: a["door"], arrival: selected.locality, a: a["gearing"], b: b["gearing"]},
  eight: %{
    summary: census,
    cell: Map.take(cell, ~w(id center frameB inverseToA)),
    pair: [face, neighbor],
    local_probe: [probe, mapped],
    world_probe: fixed_point
  },
  scene: %{
    digest: scene.geometry_revision,
    size: length(scene.things),
    locality: Map.take(table, [:id, :source, :origin]),
    cylindrical: ref.cylinder,
    table: Map.take(reg.optics, [:structural_table, :finished_table, :invariant_camera]),
    table_in_B: CardRelationings.point(datum, "B"),
    table_join: Enum.find(reg.joins, &(&1.id == "cubical-table")),
    axle: Computatorium.native_world()["stock"]["cb:square-axle"],
    held_half: [reg.measures.re_step_here, reg.measures.re_step_over_across],
    signed_half_and_seven: reg_halves
  },
  eyes: %{
    originating:
      Map.take(orig["pointing"], ~w(source origin extent outComparison reciprocalComparison)),
    embodied: Map.take(body, ~w(eye cross fourTowardFive light rayParameters)),
    here_probe: %{
      source: "ProjectioningManifold.reliable/0#here",
      through: through,
      miss: miss,
      behind: back
    },
    native_seam_source: CardThreshold.source()["seam"]["halfSections"] |> Enum.take(5) |> length()
  },
  empty_rail: %{
    source: rail_a.source_rail,
    a: Map.take(rail_a, [:current, :chaining, :string, :seam]),
    b: Map.take(rail_b, [:current, :chaining, :string, :seam])
  },
  lanterning: Lanterning.registry()
}

IO.puts(Jason.encode!(result, pretty: true))
