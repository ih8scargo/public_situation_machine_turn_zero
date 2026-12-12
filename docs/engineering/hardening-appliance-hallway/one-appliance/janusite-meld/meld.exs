alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell,
  AtRestClosure,
  AtRestOnOn,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  ClosingFraming,
  Computatorium,
  FiniteRibbonClosure,
  FurnishingSurface,
  InauguralComingAboard,
  ProjectioningManifold,
  ResponsiveApproach,
  StandingLandinging,
  TheatreStanding,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{HereWedging, SnailBody}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

build = "241d61a88a580ba00dc1bfe206568cb56e92a969"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(head)

b = &CardRelationings.point(&1, "B")
returned = &CardRelationings.native_point(&1, "B")
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
initial = CardMotor.initial()
approach = ResponsiveApproach.initial()
door = InauguralComingAboard.prepared()
[pocket | _] = InauguralComingAboard.pockets(door)

# Read the native Footing comparison with a synthetic held subject.
# This is a fixture of its geometry, independent of actual ON-ON authorization.
cards =
  Map.put(initial, "inaugural_coming_aboard", %{
    "evidence" => %{"door" => door, "pocket" => pocket["key"]}
  })

proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
instrument = AtRestOnOn.instrument(sources)

elected = %{
  subject: %{
    source: road["identity"],
    pocket: pocket["key"],
    address: [0, 0],
    revision: build,
    tail: %{"point" => List.last(road["path"])},
    turn: 0
  },
  side: "A",
  approach: approach,
  instrument: instrument
}

{:ok, at_rest} = AtRestClosure.begin(cards, "synthetic-geometry", elected)
native = AtRestClosure.read(at_rest)

operate = fn state, action, value ->
  {:ok, next} = AtRestClosure.operate(state, %{"action" => action, "value" => value})
  next
end

sequences =
  for kind <- ["alongside", "within"], into: %{} do
    chosen = operate.(at_rest, "arrange", kind)
    fitted = operate.(chosen, "fit", "second")
    {:error, _} = AtRestClosure.operate(fitted, %{"action" => "entry"})
    {kind, AtRestClosure.read(fitted).sequence}
  end

true = sequences["alongside"].trial_neighbour.translation_clear
false = sequences["within"].trial_neighbour.translation_clear
nil = sequences["within"].installed_support
nil = sequences["within"].receipt
nil = TheatreStanding.current_turn(cards)
equal_endpoint = native.reservation.here |> List.last()
^equal_endpoint = native.reservation.projection_toward_here |> List.last()

fit = native.fit
[lower, shared, upper] = fit.interfaces
opposed = fit.normals.a
true = norm(Enum.zip_with(hd(opposed), List.last(opposed), &+/2)) == 0.0
out_inverse = fn points -> Enum.map(points, &returned.(b.(&1))) end

mouth_residual =
  Enum.zip_with(shared.opening, out_inverse.(shared.opening), &norm(sub(&1, &2))) |> Enum.max()

true = mouth_residual < 1.0e-10

survey = ResponsiveApproach.rooming(door)
[first, second | _] = survey["points"]
floor_mid = Enum.zip_with(first, second, &((&1 + &2) / 2))
axis = pocket["signedRay"]

%{inside: true, parameter: toward_t} =
  toward = ProjectioningManifold.incidence(survey["points"], pocket["center"], axis)

%{inside: true, parameter: reverse_t} =
  reverse =
  ProjectioningManifold.incidence(pocket["footprint"], toward.point, Enum.map(axis, &(-&1)))

true = abs(toward_t - reverse_t) < 1.0e-10
nil = ProjectioningManifold.incidence(shared.opening, pocket["center"], axis)
crease = ClosingFraming.read("A")
true = crease["acquiredCeiling"] == crease["approachingFloor"]

[low, high] = Computatorium.native_world()["eight"]
[x, y, z] = Enum.zip_with(high, low, &-/2)
volume = x * y * z
true = volume == 512
placed = HereWedging.model().snail

within = fn point, [a, b] ->
  Enum.zip_with([point, a, b], fn [n, lo, hi] -> lo <= n and n <= hi end) |> Enum.all?()
end

registered = Computatorium.native_world()
six_count = Enum.count(placed.points, &within.(&1, registered["six"]))
eight_count = Enum.count(placed.points, &within.(&1, registered["eight"]))
true = six_count == 0 and eight_count == 30

carrier_high =
  placed.faces |> List.flatten() |> Enum.chunk_every(3) |> Enum.map(&Enum.at(&1, 1)) |> Enum.max()

close_command = fn state, action, params ->
  {:ok, changed} = CardMotor.command(state, :ft, action, Map.put(params, "holding", "meld-proof"))
  changed
end

draft =
  initial
  |> close_command.("ordinary_aboard", %{})
  |> close_command.("ordinary_text", %{"text" => "G", "turn" => "0"})
  |> close_command.("ordinary_square", %{"index" => 3})

local =
  close_command.(draft, "surface_open", %{
    "token" => FurnishingSurface.token(draft, FurnishingSurface.ordinary_proposal(draft))
  })

state =
  local
  |> get_in(["native", "A"])
  |> ResponsiveApproach.restore()
  |> Map.put(:fifth_regarding, UpstandingRegarding.initial())
  |> Map.put(:finite_closure, true)

reading =
  StandingLandinging.read(local, state, FurnishingSurface.ordinary_proposal(local), "A").finite_closure

true = reading["firstUnclosed"] == "P1" and !reading["closed"]
{:error, _} = FiniteRibbonClosure.probe(reading, "unregistered", "P4")

arc = SnailBody.reference_arc()
alongside = BoundedStageOne.registration(build, ApplianceShell.read(scene), sources).alongside

report = %{
  build: build,
  geometry: scene.geometry_revision,
  half: %{
    reservation: native.reservation,
    world_eight: [low, high],
    volume: volume,
    each_symbolic_half: volume / 2,
    split_x: (hd(low) + hd(high)) / 2,
    split_z: (Enum.at(low, 2) + Enum.at(high, 2)) / 2
  },
  footing: %{
    entry: fit.a,
    entrance_b: fit.b,
    axis_a: hd(fit.basis),
    axis_b: sub(b.(hd(fit.basis)), b.([0, 0, 0])),
    floor: fit.floor,
    inside: fit.inside,
    outside: fit.outside,
    stock: fit.thickness,
    contact_area: fit.contact_area,
    normals: fit.normals,
    carrier_margins: Map.new(fit.carriers, fn {k, c} -> {k, c.margins} end),
    offset_margin: fit.offset_margin,
    simultaneous: fit.interference,
    interfaces: [lower, shared, upper],
    mouth_inverse_residual: mouth_residual,
    receiving_boundary: native.receiving_boundary,
    sequence: sequences,
    door: %{
      edge: [first, second],
      floor_midpoint: floor_mid,
      source: survey["floorSource"],
      points: survey["points"],
      pocket: pocket["center"],
      toward: toward,
      reverse: reverse,
      lower_bound_to_mouth: norm(sub(fit.a, floor_mid))
    }
  },
  closure: %{
    equal_prepared_boundary: Map.drop(crease, ["source"]),
    first_open: reading["firstUnclosed"],
    mounted: reading["closed"],
    rows: for(row <- reading["rows"], do: Map.take(row, ~w(id source disposition refusal)))
  },
  retained_placement: %{
    scale: placed.scale,
    points: placed.points,
    source: placed.source,
    sixth: placed.sixth_purchase,
    fit_counts: [six_count, eight_count],
    carrier_high: carrier_high,
    local_arc_length: arc.length,
    sample_count: length(arc.samples),
    purchase_count: length(arc.purchases)
  },
  alongside: alongside
}

IO.puts(Jason.encode!(report))
