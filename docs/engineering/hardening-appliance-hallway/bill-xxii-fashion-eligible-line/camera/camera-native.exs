alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ConjointRegard,
  EmbodiedRegarding,
  FurnishingSurface,
  HelicalNext,
  ProjectioningManifold,
  ResponsiveApproach,
  RoundaboutRegarding,
  SituatedCamera
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

[evidence, output] = System.argv()
prepared = Jason.decode!(File.read!(evidence))
local = prepared["locative"]
fitting = prepared["mathematical_only"]
reference = HelicalNext.reference()
eye = reference.eye
close = fn a, b -> true = norm(sub(a, b)) < 1.0e-8 end
near = fn a, b -> true = abs(a - b) < 1.0e-8 end
point_b = &CardRelationings.point(&1, "B")
vector_b = &ClaspedSections.vector(&1, "B")
yaw = fn [x, _, z] -> :math.atan2(x, z) * 180 / :math.pi() end
wrap = fn degrees -> :math.fmod(degrees + 540, 360) - 180 end
source = ResponsiveApproach.source()
cards = CardMotor.initial()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
close.(body["eye"]["origin"], eye)

bearings =
  Enum.zip(source["doors"], ConjointRegard.doors())
  |> Enum.map(fn {door, id} ->
    request = %{"door" => id.id, "index" => id.index, "source" => id.source, "extent" => ""}
    true = ConjointRegard.valid?(request, 9)
    false = ConjointRegard.valid?(%{request | "index" => rem(id.index + 1, 8)}, 9)
    false = ConjointRegard.valid?(%{request | "source" => "other occurrence"}, 9)
    a = ConjointRegard.attach(%{chart: "A"}, request, cards, reference).conjoint
    b = ConjointRegard.attach(%{chart: "B"}, request, cards, reference).conjoint
    [u, v, n] = a.camera.basis
    close.(cross(u, v), n)
    close.(a.camera.from, eye)
    close.(b.camera.from, point_b.(a.camera.from))

    Enum.zip_with(a.camera.basis, b.camera.basis, fn native, signed ->
      close.(vector_b.(native), signed)
    end)

    close.(CardRelationings.native_point(b.camera.opening.point, "B"), a.camera.opening.point)
    true = a.camera.opening.inside and b.camera.opening.inside
    true = not a.camera.prepared.inside and not b.camera.prepared.inside
    nil = a.camera.mounted
    nil = b.camera.mounted
    nil = a.current
    nil = b.current

    %{
      door: door["id"],
      source: id.source,
      installed: door["installed"],
      chart_A: a.camera,
      chart_B: b.camera
    }
  end)

[one, two | _] = bearings
eight = List.last(bearings)
turn = fn previous, following -> wrap.(following.chart_A.yaw - previous.chart_A.yaw) end

turns =
  Enum.zip_with(bearings, tl(bearings) ++ [one], turn)

near.(Enum.sum(turns), -360)
true = Enum.all?(turns, &(&1 < 0 and &1 > -90))

move = &ResponsiveApproach.command(&1, "roundabout", %{"delta" => &2})
initial = ResponsiveApproach.initial()
at_eight = initial |> move.(eight.chart_A.yaw / 2) |> move.(eight.chart_A.yaw / 2)
at_one = move.(at_eight, turn.(eight, one))
at_two = move.(at_one, turn.(one, two))

for {state, selected} <- [{at_eight, eight}, {at_one, one}, {at_two, two}] do
  near.(state.yaw, selected.chart_A.yaw)
  close.(ResponsiveApproach.origin(state), source["origin"])
end

true = at_one == move.(at_one, 91)
arrived = ResponsiveApproach.command(at_one, "arrive", %{"id" => one.door})
returned = ResponsiveApproach.command(arrived, "return", %{})
0 = arrived.yaw
near.(returned.yaw, at_one.yaw)
near.(returned.distance, at_one.distance)
close.(ResponsiveApproach.origin(arrived), one.chart_A.threshold)

[_u, _v, aim] = one.chart_A.basis
saved = local["local_receiving_chart"]
same = saved["origin"]
close.(aim, List.last(saved["basis"]))
wall = local["outer_wall"]
miss = ProjectioningManifold.incidence(wall, eye, aim)
exit = ProjectioningManifold.incidence(saved["corners"], eye, aim)
false = miss.inside
true = exit.inside
close.(miss.point, hd(local["old_wall_and_two"]["wall"])["point"])
close.(exit.point, same)
direction_b = vector_b.(aim)
b_miss = ProjectioningManifold.incidence(Enum.map(wall, point_b), point_b.(eye), direction_b)

b_exit =
  ProjectioningManifold.incidence(Enum.map(saved["corners"], point_b), point_b.(eye), direction_b)

close.(point_b.(miss.point), b_miss.point)
close.(point_b.(exit.point), b_exit.point)
near.(b_miss.parameter, miss.parameter)
near.(b_exit.parameter, exit.parameter)
near.(miss.parameter, 3.15837120078931)
near.(exit.parameter, 3.228035085019827)
near.(dot(sub(one.chart_A.first, eye), aim), 1.5)
near.(dot(sub(one.chart_A.threshold, eye), aim), 3)
near.(one.chart_A.opening.parameter, 4.6)
reverse = ProjectioningManifold.incidence(wall, same, scale(aim, -1))
false = reverse.inside
near.(reverse.parameter, exit.parameter - miss.parameter)

road = local["old_road"]

nearest =
  road
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.with_index()
  |> Enum.map(fn {[p, q], i} ->
    d = sub(q, p)
    t = max(0, min(1, dot(sub(miss.point, p), d) / dot(d, d)))
    on_road = add(p, scale(d, t))

    %{
      segment: [i, i + 1],
      parameter: t,
      point: on_road,
      distance_from_M: norm(sub(miss.point, on_road))
    }
  end)
  |> Enum.min_by(& &1.distance_from_M)

true = nearest.distance_from_M > 0

wall_pivots =
  for pivot <- -1..1 do
    pose = FurnishingSurface.geometry(pivot)
    top = pose.pivot_lower |> Enum.map(&Enum.at(&1, 1)) |> Enum.max()
    floor = road |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
    near.(floor - top, 0.53)
    %{pivot: pose.pivot, wall: pose.pivot_lower, road_floor: floor, clearance: floor - top}
  end

gallery_a = RoundaboutRegarding.read(reference.roundabout, "A")
gallery_b = RoundaboutRegarding.read(reference.roundabout, "B")

Enum.zip_with(gallery_a.stations, gallery_b.stations, fn a, b ->
  close.(point_b.(a.regarded), b.regarded)
  close.(CardRelationings.native_point(b.regarded, "B"), a.regarded)
end)

nil = gallery_a.junction.finite_entry
nil = gallery_b.occupation.roller_feet
scanning = ResponsiveApproach.command(initial, "bar-regarding", %{"station" => "5"})
structural_a = SituatedCamera.read(Computatorium.reference(), scanning, "A")
structural_b = SituatedCamera.read(Computatorium.reference(), scanning, "B")
close.(point_b.(structural_a.camera), structural_b.camera)
true = structural_a.available and structural_b.available
close.(point_b.(structural_a.image.point), structural_b.image.point)

result = %{
  executable: "dc240e4bfe4e21a0bb9faaf75564796b52e3bd3d",
  source: %{
    bearing: "priv/grounding/eighteenth/responsive-registration.json#/doors",
    eye: "HelicalNext.reference/0 · EmbodiedRegarding.read/4 · monitorPlane",
    geometry:
      "FurnishingSurface.geometry/1 · ReceivedHailing.local_receiver/4 · prior exact local opening",
    same_occurrence_installed_camera: nil
  },
  bearings: bearings,
  adjacent_turns: turns,
  eye_A: %{position: eye, direction: body["eye"]["direction"], up: [0, 1, 0]},
  eye_B: %{
    position: point_b.(eye),
    direction: vector_b.(body["eye"]["direction"]),
    up: vector_b.([0, 1, 0])
  },
  sweep: %{
    operating_scope: "ResponsiveApproach provisional optical state",
    before: %{
      bearing: eight.door,
      yaw: at_eight.yaw,
      comparison_camera: eight.chart_A.from,
      look: List.last(eight.chart_A.basis)
    },
    during: %{bearing: one.door, yaw: at_one.yaw, comparison_camera: eye, look: aim},
    after: %{
      bearing: two.door,
      yaw: at_two.yaw,
      comparison_camera: two.chart_A.from,
      look: List.last(two.chart_A.basis)
    },
    yaw_outside_guard_refused: true,
    conditional_rooming_arrival: %{
      phase: arrived.phase,
      pov_origin: ResponsiveApproach.origin(arrived),
      yaw: arrived.yaw,
      lock: arrived.lock
    },
    conditional_return: %{
      origin: ResponsiveApproach.origin(returned),
      yaw: returned.yaw,
      distance: returned.distance
    },
    native_perimeter: source["floor"]
  },
  neutral: %{
    wall: wall,
    TWO: saved,
    miss_A: miss,
    miss_B: b_miss,
    saved_TWO_A: exit,
    saved_TWO_B: b_exit,
    reverse: %{yaw_A: yaw.(scale(aim, -1)), from: same, direction: scale(aim, -1), hit: reverse},
    distance_M_to_TWO: exit.parameter - miss.parameter,
    stations: [
      %{name: "Eye", extent: 0, point: eye},
      %{name: "FIRST", extent: 1.5, point: one.chart_A.first},
      %{name: "Threshold", extent: 3, point: one.chart_A.threshold},
      %{name: "Wall MISS", extent: miss.parameter, point: miss.point},
      %{name: "Saved TWO", extent: exit.parameter, point: exit.point},
      %{name: "Opening", extent: one.chart_A.opening.parameter, point: one.chart_A.opening.point}
    ]
  },
  material: %{
    authored_road: road,
    miss_nearest_road: nearest,
    wall_pivots: wall_pivots,
    prepared_holding_zeroes: local["holding_zero_points"],
    new_material_receipt: local["material_receipt"],
    new_occupancy: local["occupancy"],
    detached_positive_bar: fitting["bar"]["nearest"]["residual"],
    detached_positive_gauge: fitting["fixed_gauge"]["nearest"]["residual"]
  },
  gallery: %{
    spatial_source: gallery_a.spatial_source,
    stations_A: gallery_a.stations,
    signed_inverse_for_all: true,
    rail: gallery_a.rail,
    junction: gallery_a.junction,
    next_landing: gallery_a.next_landing,
    occupation: gallery_a.occupation
  },
  structural_camera: %{chart_A: structural_a, chart_B: structural_b},
  holds: %{
    camera_occurrence_registration: nil,
    same_occurrence_camera_owner: nil,
    acquisition: nil
  }
}

File.write!(output, Jason.encode!(result, pretty: true) <> "\n")
