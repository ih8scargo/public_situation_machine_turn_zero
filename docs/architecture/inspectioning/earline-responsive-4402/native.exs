alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestScene,
  BoundedStageOne,
  CageCensus,
  CardRelationings,
  InscriptionResolution,
  NinthPerch,
  PrimitiveRegistration,
  ProjectioningManifold,
  TransverseCircuit
}

alias PublicSituationMachineTurnZero.Workshop.SnailBody

build = "4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd"
scene = AtRestScene.read()

true =
  scene.geometry_revision == "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"

things = Map.new(scene.things, &{&1.id, &1})
shell = ApplianceShell.read(scene)
stage = BoundedStageOne.registration(build, shell, things)
census = CageCensus.summary()
letters = InscriptionResolution.curved_cages()
coil = SnailBody.reference_arc()

# Use one already elected Seat, the independently registered Eye and the exact prepared receiver.
source = shell.things["seat"].source

params = %{
  "office" => "seat",
  "id" => "seat",
  "source" => source,
  "chart" => "A",
  "revision" => build,
  "geometry_revision" => scene.geometry_revision
}

{:ok, seat} = TransverseCircuit.read(params, %{build: build, shell: shell})
eye = seat.signed["A"].eye
b_eye = seat.signed["B"].eye
true = eye["receiving"]["inside"] and not eye["aperture"]["inside"]
true = b_eye["receiving"]["inside"] and not b_eye["aperture"]["inside"]
inverse = CardRelationings.native_point(b_eye["receiving"]["point"], "B")

true =
  Enum.zip(eye["receiving"]["point"], inverse)
  |> Enum.all?(fn {a, b} -> abs(a - b) < 1.0e-12 end)

# Compare fixed rays at the original receiver and a released direction at the same finite plane.
instrument = PublicSituationMachineTurnZero.Architecture.AtRestOnOn.instrument(things)
ray = instrument.eye

reverse =
  ProjectioningManifold.incidence(
    instrument.crossing.corners,
    ray.origin,
    Enum.map(ray.direction, &(-&1))
  )

true = ray.hit.inside and ray.hit.parameter > 0 and reverse.parameter < 0

measure = fn name, fun ->
  _ = fun.()
  samples = for _ <- 1..7, do: elem(:timer.tc(fun), 0)
  %{name: name, samples_us: samples, median_us: Enum.at(Enum.sort(samples), 3)}
end

phases = [
  measure.("AtRestScene.read", &AtRestScene.read/0),
  measure.("CageCensus.inventory", &CageCensus.inventory/0),
  measure.("ApplianceShell.read", fn -> ApplianceShell.read(scene) end),
  measure.("BoundedStageOne.registration", fn ->
    BoundedStageOne.registration(build, shell, things)
  end),
  measure.("PrimitiveRegistration.optical_courses", fn ->
    PrimitiveRegistration.optical_courses(build, shell)
  end),
  measure.("PrimitiveRegistration.index", fn ->
    PrimitiveRegistration.index(build, scene.geometry_revision)
  end),
  measure.("TransverseCircuit.registration", fn ->
    TransverseCircuit.registration(build, shell)
  end),
  measure.("Jason.encode scene", fn -> Jason.encode!(scene) end),
  measure.("Jason.encode optical courses", fn ->
    Jason.encode!(PrimitiveRegistration.optical_courses(build, shell))
  end)
]

read_ids = ~w(seat seated-human seat-back regarding-eye working-seam projectioning-crossing
              table table-camera ninth-perch un-vanishing gallery-floor mixing-down-under)

poses =
  for {id, thing} <- Map.take(things, read_ids), into: %{} do
    {id, %{a: thing.origin, b: CardRelationings.point(thing.origin, "B"), source: thing.source}}
  end

data = %{
  build: build,
  geometry: scene.geometry_revision,
  timings: phases,
  scene: %{
    things: length(scene.things),
    json_bytes: byte_size(Jason.encode!(scene)),
    shell_json_bytes: byte_size(Jason.encode!(shell)),
    stage_json_bytes: byte_size(Jason.encode!(stage))
  },
  addresses: %{
    census: census,
    letters: length(letters),
    first_letter_keys: Map.keys(hd(letters)),
    coil_samples: length(coil.samples),
    coil_purchases: length(coil.purchases),
    coil_length: coil.length,
    poses: poses,
    absent_scene_ids: read_ids -- Map.keys(things)
  },
  crossing: %{
    prepared_A: eye,
    prepared_B: b_eye,
    historical_eye: ray.hit,
    historical_forward_light: instrument.light.hit,
    reversed_eye_from_original_origin: reverse,
    source: seat.source,
    no_fitted_traversal: true
  },
  ninth: Map.take(NinthPerch.read(), [:source, :origin, :readable, :reciprocal])
}

IO.puts(Jason.encode!(data))
