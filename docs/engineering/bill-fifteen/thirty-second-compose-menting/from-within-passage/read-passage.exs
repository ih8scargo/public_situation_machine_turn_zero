alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestOnOn,
  AtRestScene,
  CardRelationings,
  FootingPassage,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, norm: 1, dot: 2, cross: 2, unit: 1]

build = "e45db0bc7cec2a9cff22ddccb3e6c1c46237e554"
{output, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^build = String.trim(output)
fixture = System.fetch_env!("BILL_WITHIN_REPLAY") |> File.read!() |> Jason.decode!()
^build = fixture["build"]
true = Enum.all?(fixture["results"], & &1["exactReturn"])
[desktop | _] = fixture["results"]
closure = get_in(desktop, ["onOn", "closure"])
fit = closure["full"]["fit"]
[alongside, within] = closure["sequences"]
true = alongside["trial_neighbour"]["translation_clear"]
nil = within["trial_neighbour"]["installed_clear"]

door = ResponsiveApproach.rooming("ROOMING/01")
[pocket, adjacent | _] = InauguralComingAboard.pockets(door["id"])
[a, b, _, _] = door["points"]
floor_edge = scale(add(a, b), 0.5)
ray = pocket["signedRay"]
seated_axis = Enum.at(pocket["basis"], 1)
[up | _] = fit["basis"]
mouth = fit["a"]
door_offset = dot(sub(mouth, a), ray)
floor_root = add(pocket["center"], scale(seated_axis, -Enum.at(pocket["center"], 1)))
true = Enum.chunk_every(door["floor"], 2, 1, :discard) |> Enum.any?(&(&1 == [a, b]))
[root_x, _, root_z] = floor_root

floor_crossings =
  door["floor"]
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.count(fn [[x, _, z], [next_x, _, next_z]] ->
    z > root_z != next_z > root_z and
      root_x < x + (next_x - x) * (root_z - z) / (next_z - z)
  end)

false = rem(floor_crossings, 2) == 1
true = abs(dot(ray, up)) < 1.0e-12

%{inside: true, parameter: door_t} =
  door_hit =
  ProjectioningManifold.incidence(door["points"], pocket["center"], ray)

%{inside: true, parameter: threshold_t} =
  ProjectioningManifold.incidence(door["points"], door["threshold"], ray)

true = abs(door_t - 3.10) < 1.0e-12 and abs(threshold_t - 1.60) < 1.0e-12

%{inside: true, parameter: reverse_t} =
  ProjectioningManifold.incidence(pocket["footprint"], door_hit.point, scale(ray, -1))

true = abs(reverse_t - door_t) < 1.0e-12
nil = ProjectioningManifold.incidence(door["points"], mouth, up)

nil =
  ProjectioningManifold.incidence(Enum.at(fit["interfaces"], 1)["opening"], pocket["center"], ray)

scene = Map.new(AtRestScene.read().things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(scene)
perch = NinthPerch.read()
regarding = perch.optics.eye
regarding_direction = unit(sub(regarding.toward, regarding.from))
shared = Enum.at(fit["interfaces"], 1)["opening"]

%{inside: false} =
  regarding_door =
  ProjectioningManifold.incidence(door["points"], regarding.from, regarding_direction)

%{inside: false} =
  regarding_collar =
  ProjectioningManifold.incidence(shared, regarding.from, regarding_direction)

true = Enum.all?(Enum.take(regarding.hits, 2), &(&1.inside and &1.parameter > 0))
small = AtRestBodilySection.pinning()
large = scene["projectioning-crossing"]
large_points = large.registration["corners"]
[large_first, large_second, _, large_last] = large_points
large_normal = unit(cross(sub(large_second, large_first), sub(large_last, large_first)))

%{inside: true, parameter: larger_t} =
  toward_larger =
  ProjectioningManifold.incidence(large_points, pocket["center"], scale(ray, -1))

true = larger_t > 0

%{parameter: outward_t} =
  ProjectioningManifold.incidence(large_points, pocket["center"], ray)

true = abs(outward_t + larger_t) < 1.0e-12

[first, last] = within["sweep"]["travel"]
[enter, leave] = within["trial_neighbour"]["contact_interval"]
stand = fit["carriers"]["first"]
incoming = fit["carriers"]["second"]
[low, high] = [first, last]
moving = Enum.concat(incoming["section"])
stationary = Enum.concat(stand["section"])
native_interval = FootingPassage.contact_interval(moving, stationary, up, [low, high])
true = norm(sub(native_interval, [enter, leave])) < 1.0e-12
reservation = closure["full"]["reservation"]
[a0, middle] = reservation["here"]
[a1, ^middle] = reservation["projection_toward_here"]
[^a0, ^a1] = reservation["interval"]
true = abs(middle - a0 - (a1 - middle)) < 1.0e-12

# This length is a lower bound between the existing endpoints, never a proposed axis or feed.
floor_chord = norm(sub(mouth, floor_edge))
true = floor_chord > a1 - middle

record = %{
  build: build,
  native_browser_viewports: Enum.map(fixture["results"], & &1["viewport"]),
  gallery: %{
    id: door["id"],
    floor_source: door["floorSource"],
    floor: door["floor"],
    threshold_source: door["thresholdSource"],
    threshold: door["threshold"],
    door: door["points"],
    floor_edge: floor_edge,
    floor_root_comparison: floor_root,
    projected_root_inside_floor: false,
    normal: ray,
    ray_hit: door_hit,
    threshold_advance: threshold_t,
    reverse_advance: reverse_t,
    collar_plane_offset: door_offset,
    floor_to_current_collar_chord: floor_chord
  },
  smaller: %{
    source: "AtRestBodilySection.pinning/0 · prepared Pocketing TWO",
    center: pocket["center"],
    points: small.face,
    normal: small.normal,
    purchase: small.purchase,
    footprint: pocket["footprint"],
    pocket: pocket["key"]
  },
  larger: %{
    source: large.source,
    center: large.origin,
    points: large_points,
    normal: large_normal,
    inward_ray: toward_larger,
    outward_ray_parameter: outward_t
  },
  regard: %{
    source: "NinthPerch.read/0 · seated Eye through finite NINTH",
    eye: regarding.from,
    aimed: regarding.toward,
    surfaces: perch.aperture,
    hits: Enum.take(regarding.hits, 2),
    door: regarding_door,
    collar: regarding_collar
  },
  projection: Map.put(instrument.eye, :crossing, instrument.crossing),
  receiver: %{
    source: "AtRestClosure.fit/3 · authored Pocketing half-spans on the acquired boundary",
    center: mouth,
    b: CardRelationings.point(mouth, "B"),
    axis: up,
    width_height: fit["inside"],
    apertures: Enum.map(fit["interfaces"], & &1["opening"]),
    stock_faces: Enum.map(fit["interfaces"], & &1["outside"]),
    chart_inverse: closure["full"]["receiving_boundary"]["shared"]["trial_mouth"]["residual"],
    door_parallel: true,
    installed_face: nil,
    receipt: nil
  },
  reservation: reservation,
  negative: %{
    standing: Map.take(stand, ~w(address source section interval)),
    incoming: Map.take(incoming, ~w(address source section interval)),
    travel: [first, last],
    contact: [enter, leave],
    fraction: (leave - enter) / (last - first),
    station_clearance: incoming["margins"]
  },
  alongside: %{
    shift: alongside["trial_neighbour"]["offset"],
    comparison_clear: alongside["trial_neighbour"]["translation_clear"],
    adjacent_pocket: adjacent["key"]
  },
  light: %{
    independent: closure["full"]["receiving_boundary"]["passage"]["light"],
    final_half: closure["full"]["light"]["crossing"]
  }
}

IO.puts(Jason.encode!(record, pretty: true))
