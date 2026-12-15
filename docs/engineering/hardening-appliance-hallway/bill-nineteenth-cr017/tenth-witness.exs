# Run from the detached held checkout with mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestRibbon,
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HornTunneling,
  NinthPerch,
  ProjectioningManifold,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [dot: 2, norm: 1, sub: 2]

held = "cd260779fb16940173cfbdb7a62874ecf84a407d"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == held

initial = CardMotor.initial()
same_point? = fn a, b -> norm(sub(a, b)) < 1.0e-12 end
image = fn point -> CardRelationings.point(point, "B") end
inverse = fn point -> CardRelationings.native_point(point, "B") end
shape = initial |> CardMotor.view("A") |> CardMotor.cob_paths()

cards =
  for ordinal <- 0..9, {role, side} <- [{:ft, "A"}, {:tf, "B"}] do
    state = %{initial | "ordinal" => ordinal}
    read = CardMotor.view(state, side)
    paths = CardMotor.cob_paths(read)
    [origin | _] = hd(shape)
    [relocated | _] = hd(paths)
    delta = sub(relocated, origin)

    for {path, reference} <- Enum.zip(paths, shape),
        {point, predecessor} <- Enum.zip(path, reference) do
      true = same_point?.(sub(point, predecessor), delta)
    end

    {:ok, focused} = CardMotor.command(state, role, "re_reference", %{})
    {:ok, returned} = CardMotor.command(focused, role, "return_reference", %{})
    true = Map.drop(returned, ["sequence", "events"]) == Map.drop(state, ["sequence", "events"])
    true = Enum.all?(returned["events"], &(&1["consequential"] == false))
    {:error, _} = CardMotor.command(state, role, "card", %{"ordinal" => 10})
    {:error, _} = HornTunneling.elect(state, %{})
    %{
      face: read.card["id"],
      side: side,
      ordinal: ordinal,
      upon: read.cob.upon,
      toward: read.cob.toward,
      oneShapeTranslation: delta,
      localReturn: true,
      extraOrdinalRefused: true,
      unscopedHornRefused: true
    }
  end

reference = Computatorium.reference()
frame = FurnishingSurface.geometry(0)
registration = Computatorium.registration()
axes = Computatorium.axes()
bodily = AtRestBodilySection.read()
pinning = AtRestBodilySection.pinning()
reliable = ProjectioningManifold.reliable()
medium = TraversalingPurchase.medium()
historical_seat =
  File.read!("docs/architecture/inspectioning/machine-atlas/third/standing-witness.json")
  |> Jason.decode!()

historical_material =
  File.read!("docs/architecture/inspectioning/machine-atlas/third/joints-witness.json")
  |> Jason.decode!()
  |> Map.fetch!("seam")

historical_plan =
  File.read!("docs/architecture/inspectioning/machine-atlas/third/reference-plates/measurements.json")
  |> Jason.decode!()

[needle_from, needle_toward] = medium["needle"]
needle_direction = sub(needle_toward, needle_from)

needle_incidence =
  for name <- ["here", "monitor", "staging"], into: %{} do
    {name, ProjectioningManifold.incidence(reliable[name]["corners"], needle_from, needle_direction)}
  end

# The floor plan and the inclined signed OUT reading use different displacements.
[x, _, z] = registration.world.lower
[dx, dy, dz] = registration.world.extent
plan = [[x, 0, z], [x + dx, 0, z + dz]]
plan_extent = norm(sub(List.last(plan), hd(plan)))
signed_displacement = [0, dy, dz]
true = abs(plan_extent - 8 * :math.sqrt(2)) < 1.0e-12
true = abs(dot(signed_displacement, axes.out) - plan_extent) < 1.0e-12

optics = NinthPerch.read().optics
paths = %{
  working_seam: reference.seam,
  transverse_bar: reference.bar,
  reliable_seam: reliable["seam"],
  reliable_monitor: reliable["monitor"]["corners"],
  reliable_here: reliable["here"]["corners"],
  ninth: frame.ninth,
  table_to_cob: bodily.chord,
  ground_to_seat: bodily.axial_comparison,
  cob_to_cross_comparison: bodily.optical_comparison,
  point_out: bodily.pointing["outComparison"],
  needle_shaft: medium["needle"],
  prepared_half: pinning.half,
  translated_half: pinning.translated,
  pocket_receiver: pinning.face,
  tail_course: pinning.there,
  eye: [optics.eye.from, optics.eye.toward],
  light: [optics.aimed_light.from, optics.aimed_light.toward],
  historical_material: historical_material["string"],
  historical_plan_axis: [historical_plan["central"]["origin"], historical_plan["tableTHREE"],
    historical_plan["centralAxisAtMonitor"]],
  historical_wheel_cap: [historical_seat["wheel"], historical_seat["horn"]],
  historical_cup_connector: hd(historical_seat["poses"])["connector"],
  historical_cloth: hd(historical_seat["poses"])["cloth"]
}

reciprocal = Map.new(paths, fn {id, path} -> {id, Enum.map(path, image)} end)

for {id, path} <- paths, {point, b} <- Enum.zip(path, Map.fetch!(reciprocal, id)) do
  true = same_point?.(point, inverse.(b))
end

IO.puts(Jason.encode!(%{
  held: held,
  scope: "Offline held source and historical Seat comparison",
  cards: cards,
  pathsA: paths,
  pathsB: reciprocal,
  barLength: norm(sub(List.last(reference.bar), hd(reference.bar))),
  seamLength: norm(sub(List.last(reference.seam), hd(reference.seam))),
  needleIncidence: needle_incidence,
  actualPinning: TraversalingPurchase.seam()["actualPinning"],
  carriedSupport: bodily.feet,
  signedBodilyInverseResidual: bodily.inverse_residual,
  separateEyeAndLight: %{eye: optics.eye, light: optics.aimed_light},
  historicalSeat: Map.take(historical_seat, ~w(wheel cup horn bore hook needleOffset hookBudget)),
  historicalMaterial: Map.take(historical_material, ~w(chartZ monitorHit nearLength farLength)),
  historicalPlan: Map.take(historical_plan, ~w(central centralAxisAtMonitor monitorBounds tableTHREE)),
  preparedRibbonAvailableAtInitialStanding: AtRestRibbon.available?(initial),
  materialOnInitialStanding: TraversalingPurchase.index(TraversalingPurchase.course(initial)),
  plan: %{
    source: registration.world.source,
    corners: plan,
    extent: plan_extent,
    signedDisplacement: signed_displacement,
    up: dot(signed_displacement, axes.up),
    out: dot(signed_displacement, axes.out),
    across: dot(signed_displacement, axes.across),
    ninthJoin: registration.ninth_join
  }
}, pretty: true))
