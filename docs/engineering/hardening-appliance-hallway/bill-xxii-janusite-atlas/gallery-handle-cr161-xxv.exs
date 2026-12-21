# mix run --no-start --no-compile <probe> <CR159 JSON> <AKIMBO JSON> <output>
import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, norm: 1, scale: 2, unit: 1]

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CollarRegistration,
  EmbodiedRegarding,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach
}

[crossing_file, akimbo_file, output] = System.argv()
load = fn name -> name |> File.read!() |> Jason.decode!() end
crossing = load.(crossing_file)["charts"]["A"]["ninth_crossing"]
akimbo = load.(akimbo_file)["charts"]["A"]["akimbo"]
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
v = fn [x, y, z] -> [x, z, -y] end
half = fn [x, y, z] -> [-x, y, -z] end
tol = 1.0e-10

check = fn point ->
  assert norm(sub(point, a.(b.(point)))) < tol
  b.(point)
end

body_a = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
body_b = EmbodiedRegarding.read(0, "monitorPlane", nil, "B")
eye = body_a["eye"]["origin"]
seat = body_a["seat"]
zero = [3, 0, -2]
assert_in_delta norm(sub(seat, zero)), :math.sqrt(2), tol
assert norm(sub(body_b["eye"]["origin"], check.(eye))) < tol
assert akimbo["body"]["order"] == ~w(L S R)
assert akimbo["holding"]["coupling"] == nil

# Seat-registered half-turn comparator in A coordinates, then re-expressed in B.
# The surveyed B installation and its actual translation are unavailable.
pose = fn point -> add(seat, half.(sub(point, seat))) end

monitor =
  ResponsiveApproach.source()["screens"]["perch"]
  |> then(fn [p, _, q, _] -> scale(add(p, q), 0.5) end)

assert norm(sub(sub(monitor, seat), [0, 1.4, 2])) < tol
assert norm(sub(sub(pose.(monitor), seat), [0, 1.4, -2])) < tol

landmarks = %{
  "zero" => zero,
  "seat" => seat,
  "eye" => eye,
  "monitor" => monitor,
  "sacral" => body_a["sacral"]
}

pose_points =
  Map.new(landmarks, fn {name, point} ->
    assert norm(sub(point, pose.(pose.(point)))) < tol
    {name, check.(pose.(point))}
  end)

source = ResponsiveApproach.source()

doors =
  for door <- source["doors"] do
    %{
      "bearing" => [x, _, z] = direction,
      "id" => id,
      "first" => first,
      "threshold" => threshold,
      "points" => corners
    } = door

    assert_in_delta norm(sub(first, eye)), 1.5, tol
    assert_in_delta norm(sub(threshold, eye)), 3.0, tol
    assert norm(sub(add(eye, scale(direction, 3)), threshold)) < tol
    hit = ProjectioningManifold.incidence(corners, eye, direction)
    returned = ProjectioningManifold.incidence(Enum.map(corners, check), b.(eye), v.(direction))
    assert_in_delta hit.parameter, returned.parameter, tol
    assert norm(sub(hit.point, a.(returned.point))) < tol
    assert hit.inside == returned.inside

    room = ResponsiveApproach.rooming(id)

    %{
      id: id,
      angle_a: :math.atan2(x, z) * 180 / :math.pi(),
      a: %{origin: eye, first: first, threshold: threshold, bearing: direction, corners: corners},
      b: %{
        origin: b.(eye),
        first: check.(first),
        threshold: check.(threshold),
        bearing: v.(direction),
        corners: Enum.map(corners, check)
      },
      return_a: Enum.map([threshold, first, eye], fn point -> a.(b.(point)) end),
      opposed_bearing_b: v.(half.(direction)),
      signed_face: %{a: hit, b: returned},
      threshold_source: room["thresholdSource"],
      mount: door["installed"]
    }
  end

opposition =
  for {door, idx} <- Enum.with_index(doors) do
    opposite = Enum.at(doors, rem(idx + 4, 8))
    error = norm(sub(half.(door.a.bearing), opposite.a.bearing))
    assert error > tol
    %{a: door.id, comparison: opposite.id, direction_residual: error}
  end

pin = crossing["pinning"]
[h0, h1] = [pin["standing_from"]["from"], pin["standing_from"]["toward"]]
[issue0, issue1] = [pin["pretend_continuation"]["from"], pin["pretend_continuation"]["toward"]]
native0 = pin["native_continuation"]["from"]
assert h1 == issue0
assert_in_delta norm(sub(h1, h0)), 6, tol
assert_in_delta norm(sub(issue1, issue0)), 6, tol
assert_in_delta norm(sub(native0, h1)), pin["native_endpoint_residual"], tol

room = ResponsiveApproach.rooming("ROOMING/01")
table = CollarRegistration.standing_extent(%{"ordinaryTable" => room}, "A")
assert table["levelResidual"] < tol
table_center = table["origin"]
radius = norm(sub(hd(table["outline"]), table_center))
[_, table_level, _] = table_center
[_, h_start_y, _] = h0
[_, h_end_y, _] = h1
table_t = (table_level - h_start_y) / (h_end_y - h_start_y)
table_hit = add(h0, scale(sub(h1, h0), table_t))
assert table_t < 0
[purchase, _] = crossing["allocations"]["here"]["return"]
step = add(purchase, scale(unit(sub(table_center, purchase)), 1.5))
assert_in_delta norm(sub(step, purchase)), 1.5, tol
assert norm(sub(step, table_center)) > tol
up_by = [[3, 1.10, -1], [3, 2.40, -1]]
assert_in_delta norm(sub(List.last(up_by), hd(up_by))), 1.30, tol

perch = NinthPerch.read()

for_ray = fn source_ray ->
  for {face, index} <- Enum.with_index(perch.aperture) do
    %{origin: origin, direction: direction} =
      %{origin: source_ray["origin"], direction: source_ray["direction"]}

    x = ProjectioningManifold.incidence(face, origin, direction)
    y = ProjectioningManifold.incidence(Enum.map(face, check), b.(origin), v.(direction))
    assert_in_delta x.parameter, y.parameter, tol
    assert norm(sub(x.point, a.(y.point))) < tol
    %{face: index, a: x, b: y}
  end
end

eye_hits = for_ray.(body_a["eye"])
light_hits = for_ray.(body_a["light"])
assert_in_delta hd(eye_hits).a.parameter, 2, tol
assert_in_delta List.last(eye_hits).a.parameter, 2.12, tol
assert Enum.all?(eye_hits, &(not &1.a.inside))
assert_in_delta hd(light_hits).a.parameter, 0, tol

result = %{
  source_build: "b79ea5d75c6b1a4fa8923899bbe1a1ab554d8e77",
  originating_archive: "14f4c77ac7bc324a5b5944518b3df007e46276cd",
  a: %{body: body_a, landmarks: landmarks, floor: source["floor"]},
  b: %{
    body: body_b,
    landmarks: Map.new(landmarks, fn {k, p} -> {k, check.(p)} end),
    floor: Enum.map(source["floor"], check),
    opposed_landmarks: pose_points,
    opposed_akimbo_points: Enum.map(akimbo["body"]["points"], &check.(pose.(&1))),
    opposed_akimbo_basis: Enum.map(akimbo["body"]["basis"], &v.(half.(&1)))
  },
  akimbo: akimbo["body"],
  one_holding: akimbo["holding"],
  two_pointings: akimbo["elections"],
  doors: doors,
  four_ordinal_opposition: opposition,
  handle: %{
    a: [h0, h1],
    b: [check.(h0), check.(h1)],
    extent: norm(sub(h1, h0)),
    issue_a: [issue0, issue1],
    issue_b: [check.(issue0), check.(issue1)],
    native_a: [native0, pin["native_continuation"]["toward"]],
    native_b: Enum.map([native0, pin["native_continuation"]["toward"]], check),
    native_gap: norm(sub(native0, h1)),
    section: nil,
    mounted: nil
  },
  table: %{
    source: room["tableSource"],
    a: table,
    b: CollarRegistration.standing_extent(%{"ordinaryTable" => room}, "B"),
    radius: radius,
    handle_plane_parameter: table_t,
    handle_plane_point: table_hit,
    handle_radial_residual: norm(sub(table_hit, table_center)) - radius,
    paired_footing: Map.take(crossing["allocations"], ~w(source here over_across footing)),
    hypothetical_toward_table_from_footing: %{
      from_a: purchase,
      at_1_5_a: step,
      at_1_5_b: check.(step),
      remaining_distance: norm(sub(step, table_center))
    },
    independent_up_by_a: up_by,
    independent_up_by_b: Enum.map(up_by, check)
  },
  ray: %{
    eye: eye_hits,
    light: light_hits,
    architectural_two: ProjectioningManifold.reliable()["monitor"],
    numeric_2_a: add(eye, scale(body_a["eye"]["direction"], 2)),
    same_occurrence_closure: nil
  }
}

ordered = fn walk, value ->
  cond do
    is_map(value) ->
      value
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map(fn {key, item} -> {to_string(key), walk.(walk, item)} end)
      |> Jason.OrderedObject.new()

    is_list(value) ->
      Enum.map(value, &walk.(walk, &1))

    true ->
      value
  end
end

File.write!(output, Jason.encode!(ordered.(ordered, result), pretty: true) <> "\n")
