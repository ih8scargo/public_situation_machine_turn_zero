alias PublicSituationMachineTurnZero.Architecture.{
  AtRestFootings,
  AtRestNativeIII,
  AtRestOnOn,
  AtRestScene,
  AtRestSuccessor,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  FurnishingSurface,
  InauguralComingAboard,
  NinthPerch,
  OrdinaryFraming,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.GeometryExploration

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

holding = "detached-closure"
command = fn state, name, params ->
  CardMotor.command(state, :ft, name, Map.put(params, "holding", holding))
end

initial = CardMotor.initial()
door = InauguralComingAboard.prepared()
[pocket, other | _] = InauguralComingAboard.pockets(door)
{:ok, seated} = command.(initial, "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{"direction" => 1})
{:ok, roomed} = command.(within, "inaugural_rooming", %{"door" => door})

{:ok, lock} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

{:ok, confirmed} = command.(roomed, "inaugural_confirm", %{"lock" => lock})
{:ok, drafted} = command.(confirmed, "ordinary_text", %{"text" => "T", "turn" => "0"})

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
revision = ["detached-closure", drafted["sequence"]]
{:ok, origin} = AtRestOnOn.begin(drafted, sources, holding, revision)

request = %{
  "token" => origin.token,
  "operation" => "move",
  "station" => 1,
  "source" => origin.instrument.bar.source,
  "point" => origin.instrument.bar.center,
  "side" => "A"
}

{:ok, moved, moved_readback} = AtRestOnOn.operate(origin, revision, request)
"Selectioning" = moved_readback.selectioning.kind
next_request = %{request | "token" => moved.token}
{:error, duplicate} = AtRestOnOn.operate(moved, revision, next_request)
{:error, refused} = AtRestOnOn.operate(moved, revision, %{next_request | "station" => 6})
{:error, stale} = AtRestOnOn.operate(moved, ["stale"], next_request)

{:ok, returned, %{returned: true}} =
  AtRestOnOn.operate(moved, revision, %{"token" => moved.token, "operation" => "return"})

true = origin.approach == returned.approach
false = OrdinaryFraming.available?(confirmed)
{:error, early_ceiling} = OrdinaryFraming.inspect(confirmed, holding)
{:error, early_entry} = OrdinaryFraming.admit(confirmed, "whole")
nil = TheatreStanding.current_turn(drafted)
nil = drafted["piece"]
native_receipt = AtRestNativeIII.read(confirmed, AtRestNativeIII.initial()).receipt

source = AtRestSuccessor.read(drafted, holding)
floor = source.frame.floor
boundary = source.frame.ceiling
up = unit(sub(boundary, floor))
[from_xt, _, _] = pocket["basis"]
forward = pocket["signedRay"]
x = unit(sub(from_xt, scale(up, dot(from_xt, up))))
z = cross(up, x)
proper_basis = [up, x, z]
bpoint = &CardRelationings.point(&1, "B")
frame = &CardThreshold.resolve(&1, boundary, proper_basis)

prepared_points = Enum.map([1, 0.5, 0], &sub(boundary, scale(up, &1)))
light = origin.instrument.light
eye = origin.instrument.eye
reliable = ProjectioningManifold.reliable()

angle = fn a, b -> :math.atan2(norm(cross(a, b)), dot(a, b)) * 180 / :math.pi() end
orientation = fn direction ->
  axis = unit(direction)

  %{
    yawFromRoomingYT: :math.atan2(dot(axis, x), dot(axis, forward)) * 180 / :math.pi(),
    pitchFromHorizontal:
      :math.atan2(dot(axis, up), norm(sub(axis, scale(up, dot(axis, up))))) * 180 / :math.pi()
  }
end

preview =
  Enum.map(prepared_points, fn point ->
    direction = unit(sub(point, light.origin))

    %{
      pointA: point,
      pointB: bpoint.(point),
      localHeight: dot(sub(point, floor), up) / norm(sub(boundary, floor)),
      fromFixedLight: light.origin,
      unitDirection: direction,
      opticalAimingDelta: angle.(light.direction, direction),
      administrativeStanding: "prepared comparison, no receipt",
      orientation: orientation.(direction),
      finiteHits: %{
        crossing:
          ProjectioningManifold.incidence(origin.instrument.crossing.corners, light.origin, direction),
        heldFour: ProjectioningManifold.incidence(reliable["here"]["corners"], light.origin, direction),
        monitorFlat: ProjectioningManifold.incidence(reliable["monitor"]["corners"], light.origin, direction)
      }
    }
  end)

coils =
  Enum.map(1..2, fn i ->
    trial = GeometryExploration.coil(i)
    source_stations = Enum.take(trial.sections, 2)

    %{
      source: trial.id,
      width: trial.width,
      thickness: trial.thickness,
      sourceStations: source_stations,
      localGateStations:
        Enum.map(source_stations, fn station ->
          Enum.map(station.corners, &sub(&1, trial.entrance))
        end),
      mountedComparisonA:
        Enum.map(source_stations, fn station ->
          Enum.map(station.corners, &frame.(sub(&1, trial.entrance)))
        end)
    }
  end)

# Keep both actual native receivers, the signed TWO square, and the surveyed Seat-back distinct.
seat_back = sources["seat-back"].registration
seat_controls =
  Enum.map([pocket, other], fn receiver ->
    square = ProjectioningManifold.square(receiver["center"], receiver["basis"], 2)
    lower_left = hd(square["corners"])

    %{
      source: receiver["key"],
      receiptInThisReplay: receiver["key"] == pocket["key"],
      center: receiver["center"],
      footprint: receiver["footprint"],
      lowerLeft: lower_left,
      sqrtTwoDistance: norm(sub(square["center"], lower_left)),
      forwardFromHere:
        ProjectioningManifold.incidence(
          seat_back.corners, origin.instrument.from_here,
          sub(receiver["center"], origin.instrument.from_here)
        ),
      throughReceiverTowardHere:
        ProjectioningManifold.incidence(
          seat_back.corners, receiver["center"],
          sub(origin.instrument.from_here, receiver["center"])
        )
    }
  end)

five = sources["reciprocal-five"].registration.reciprocal_five
[_, four, three] = five
direction_four_three = sub(three, four)
axis = Computatorium.axes()
collar =
  CollarRegistration.succession(
    [],
    nil,
    FurnishingSurface.ordinary_proposal(drafted)["plane"],
    eye.hit.point
  )

valve = ClaspedSections.valve()
exit_a = valve.route.toward
collar_a = collar["toward"]["origin"]
axial_from = valve.route.direction

IO.puts(Jason.encode!(%{
  executable: "f4371181f2b623b21535b76e65f644fde1f39716",
  onOn: %{
    initial: origin.prior.bar_scan,
    moved: Map.take(moved_readback.reading, [:station, :fold, :grip, :subject, :receivers, :return_residual]),
    selectioning: Map.take(moved_readback.selectioning, [:kind, :sound]),
    exactReturn: returned.approach == origin.approach,
    duplicate: duplicate,
    stale: stale,
    pastLimit: refused
  },
  protectedStock: Map.merge(
    Map.new(Computatorium.native_world()["stock"], fn {id, stock} -> {id, stock["bounds"]} end),
    Map.new(NinthPerch.read().supports ++ [NinthPerch.read().plate], fn item ->
      {"ninth:" <> item.id, item.bounds}
    end)
  ),
  held: %{
    six: origin.instrument.six,
    firstHere: origin.instrument.from_here,
    room: ResponsiveApproach.rooming(door) |> Map.take(~w(id bearing source floorSource thresholdSource)),
    elected: native_receipt.pocket,
    existingNativeIII: Map.take(native_receipt, [:door, :pocket, :sequence, :address]),
    turn: TheatreStanding.current_turn(drafted),
    material: drafted["piece"]
  },
  closure: %{
    source: source,
    earlyCeilingRefusal: early_ceiling,
    earlyEntryRefusal: early_entry,
    translationBasis: proper_basis,
    footings: AtRestFootings.read(initial).footings
      |> Enum.map(&Map.take(&1, [:id, :station, :lanterns, :awake, :acquired])),
    nativeTrialIntersection: AtRestFootings.read(initial).interference,
    receivingFootprint: pocket["halfSpans"],
    coils: coils,
    preview: preview
  },
  reciprocalFourThroughThree: %{
    basis: "registered R59 FIVE → FOUR → THREE reference",
    endpointsA: [four, three],
    endpointsB: Enum.map([four, three], bpoint),
    deltasA: %{up: dot(direction_four_three, axis.up), out: dot(direction_four_three, axis.out)},
    reverseIsDistinctFromOnOnForward: true
  },
  collar: Map.merge(Map.take(collar, ~w(source from toward recovered relativeBearing inverseResidual)), %{
    valveExitReference: exit_a,
    collarReference: collar_a,
    valveExitToCollarDistance: norm(sub(collar_a, exit_a)),
    straightContinuationTurn: angle.(axial_from, sub(collar_a, exit_a)),
    installedActuation: valve.installed_actuation,
    preservedNativeObstruction: valve.native_margin
  }),
  optics: %{eye: eye, independentLight: light, referenceFour: reliable["here"],
    referenceMonitor: reliable["monitor"]},
  seatBack: %{stock: seat_back, controls: seat_controls},
  signedPointReversalResidual: Enum.max(Enum.map(prepared_points, fn point ->
    norm(sub(point, CardRelationings.native_point(bpoint.(point), "B")))
  end))
}, pretty: true))
