# mix run --no-start --no-compile <probe> <Earline archive> <output>
import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, norm: 1, unit: 1, cross: 2, dot: 2]

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRegarding,
  CardMotor,
  CardRelationings,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  RibbonOrientation,
  RibbonSection,
  TheatreStanding,
  TransverseCircuit
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

[earline_path, output] = System.argv()
earline = earline_path |> File.read!() |> Jason.decode!()
ledger = earline["ledger"]
tol = 1.0e-9
chart = &CardRelationings.point/2
inv = &CardRelationings.native_point/2
vector = fn p, face -> sub(chart.(p, face), chart.([0, 0, 0], face)) end
b = &chart.(&1, "B")
pose_turn = fn [x, y, z] -> [-x, y, -z] end
source = ResponsiveApproach.source()
doors = source["doors"]
a_body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
b_body = EmbodiedRegarding.read(0, "monitorPlane", nil, "B")
eye = a_body["eye"]["origin"]
assert norm(sub(b_body["eye"]["origin"], b.(eye))) < tol

positive = fn hit -> match?(%{inside: true, parameter: value} when value > 0, hit) end

courses =
  for %{"id" => id, "bearing" => direction, "points" => corners} = door <- doors do
    received = ProjectioningManifold.incidence(corners, eye, direction)
    assert positive.(received)
    assert_in_delta received.parameter, 4.6, tol

    other =
      ProjectioningManifold.incidence(Enum.map(corners, b), b.(eye), vector.(direction, "B"))

    assert other.inside
    assert norm(sub(inv.(other.point, "B"), received.point)) < tol

    opposed = pose_turn.(direction)

    miss =
      for other_door <- doors do
        {other_door["id"], ProjectioningManifold.incidence(other_door["points"], eye, opposed)}
      end

    assert Enum.all?(miss, fn {_id, hit} -> not positive.(hit) end)

    points = [eye, door["first"], door["threshold"], received.point]
    b_points = Enum.map(points, b)
    returned = Enum.reverse(b_points)

    assert Enum.zip_with(returned, Enum.reverse(points), &(norm(sub(inv.(&1, "B"), &2)) < tol))
           |> Enum.all?()

    %{
      id: id,
      source: door["source"],
      b_originating: b_points,
      a_receiving_inverse: points,
      a_originating: points,
      b_receiving_inverse: b_points,
      b_return: returned,
      a_return: Enum.reverse(points),
      signed_bearing_a: direction,
      signed_bearing_b: vector.(direction, "B"),
      finite_a: received,
      finite_b: other,
      opposed_ray_a: opposed,
      opposed_tests: Map.new(miss),
      native_pocket_count: length(InauguralComingAboard.pockets(id)),
      installed: door["installed"]
    }
  end

[one, two | _] = doors
wrong = ProjectioningManifold.incidence(one["points"], eye, two["bearing"])
assert not positive.(wrong)

q = ledger["opening"]["succession"]["pin"]
tail = ledger["head_tail"]["tail"]
p = add(q, [0, 6, 0])
t = tail["point"]
gap = norm(sub(t, p))
assert_in_delta gap, 7.500207364, tol
assert ledger["authored"]["count"] == 17
assert ledger["same_receipt_return"]
assert ledger["ROAD"]["receivingAddress"] == ["rooming:pretend/01/pocketing/02", [0.0, 0.0]]

corners = ledger["opening"]["plane"]["corners"]
[c0, c1 | _] = corners
width = sub(c1, c0)
section_direction = sub(t, tail["from"])
received = ProjectioningManifold.incidence(corners, tail["from"], section_direction)
assert positive.(received)
assert_in_delta received.parameter, 1, tol
displaced = Enum.map(corners, &add(&1, width))
bad = ProjectioningManifold.incidence(displaced, tail["from"], section_direction)
refute bad.inside
assert_in_delta hd(bad.uv), -0.5, tol

# This is a truth-preserving read-only angular comparison around the archived Tail axis.
axis = [0, 1, 0]

rotate = fn p0, center, radians ->
  add(center, RoomRibbon.rotate(sub(p0, center), axis, radians))
end

operate = fn cards, action, params, owner ->
  {:ok, next} = CardMotor.command(cards, :ft, action, Map.put(params, "holding", owner))
  next
end

prepare = fn owner, text ->
  cards = operate.(CardMotor.initial(), "ordinary_aboard", %{}, owner)
  cards = operate.(cards, "ordinary_text", %{"text" => text, "turn" => "0"}, owner)
  cards = operate.(cards, "ordinary_square", %{"index" => 3}, owner)
  proposal = FurnishingSurface.ordinary_proposal(cards)
  assert TheatreStanding.current_turn(cards) == nil
  {cards, proposal, FurnishingSurface.road_registration(proposal)}
end

{b_cards, b_proposal, b_road} = prepare.("synthetic-B", "G B")
{a_cards, a_proposal, a_road} = prepare.("synthetic-A", "G A")
assert b_proposal["draftDigest"] != a_proposal["draftDigest"]
assert a_road["path"] == b_road["path"]
head = HeadTailRegistration.read(b_proposal, b_road, nil)
token = FurnishingSurface.token(b_cards, b_proposal)
filed = operate.(b_cards, "surface_open", %{"token" => token}, "synthetic-B")
turn = TheatreStanding.current_turn(filed)
receipt = turn["reciprocalSuccession"]
assert turn["index"] == 1
assert receipt["headTail"]["head"] == head["head"]
assert receipt["headTail"]["tail"] == head["tail"]
assert TheatreStanding.current_turn(a_cards) == nil

assert {:error, _} =
         CardMotor.command(filed, :ft, "surface_open", %{
           "token" => token,
           "holding" => "synthetic-B"
         })

reads = Enum.map(~w(B A B), &HeadTailRegistration.acquired(turn, &1))
assert hd(reads) == List.last(reads)
assert Enum.all?(reads, &(&1.material == receipt["material"] and &1.inverse_error < tol))

section = RibbonSection.section(b_road)["native"]
mark = RibbonOrientation.marking(section, "G")
mark_points = mark["points"]
[x_axis, y_axis, normal] = section["glyph"]["basis"]
det = fn [x, y, z] -> dot(cross(x, y), z) end
assert_in_delta det.([x_axis, y_axis, normal]), 1, tol
assert_in_delta det.(Enum.map([x_axis, y_axis, normal], &vector.(&1, "B"))), 1, tol
assert_in_delta det.([scale(x_axis, -1), y_axis, normal]), -1, tol

mirror = fn sample ->
  delta = sub(sample, mark["origin"])
  sub(sample, scale(x_axis, 2 * dot(delta, x_axis)))
end

mirrored = Enum.map(mark_points, mirror)
assert Enum.zip_with(mirrored, mark_points, &norm(sub(&1, &2))) |> Enum.max() > tol

turn_about = fn center, degrees ->
  Enum.map(mark_points, &rotate.(&1, center, degrees * :math.pi() / 180))
end

rolled = turn_about.(t, 180)
negative = turn_about.(t, -180)

for {sample, first, other} <- Enum.zip([mark_points, rolled, negative]) do
  assert norm(sub(first, other)) < tol
  assert norm(sub(rotate.(first, t, :math.pi()), sample)) < tol
end

intermediate_gap =
  Enum.zip_with(turn_about.(t, 90), turn_about.(t, -90), &norm(sub(&1, &2)))
  |> Enum.max()

assert intermediate_gap > tol

other_center = doors |> Enum.at(0) |> Map.fetch!("first")
double_other = Enum.map(rolled, &rotate.(&1, other_center, :math.pi()))
offset = sub(hd(double_other), hd(mark_points))
assert_in_delta norm(offset), 3.456070170, tol

camera = fn x, basis ->
  Enum.map(basis, &dot(sub(x, eye), &1))
end

basis = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
camera_a = Enum.map(mark_points, &camera.(&1, basis))
camera_b = Enum.map(mark_points, &camera.(&1, [[0, 0, -1], [0, 1, 0], [1, 0, 0]]))
assert camera_a != camera_b

two_face = Enum.find(AtRestRegarding.standings("A"), &(&1.id == "two")).corners
line = a_body["eye"]
light = a_body["light"]
c = ProjectioningManifold.incidence(two_face, eye, line["direction"]).point
reflected = sub(c, scale(line["direction"], 2))
assert norm(sub(reflected, eye)) < tol
delta = sub(c, light["origin"])
distance = norm(sub(delta, scale(unit(light["direction"]), dot(delta, unit(light["direction"])))))
assert_in_delta distance, 1.926221241, tol
worked_door = Enum.at(courses, 1)
point_at_door = worked_door.finite_a.point
door_return = ProjectioningManifold.incidence(two_face, point_at_door, scale(two["bearing"], -1))
assert positive.(door_return)
seam_gap = abs(Enum.at(door_return.point, 1) - 2.4)
assert_in_delta seam_gap, 0.77, tol
door_delta = sub(point_at_door, light["origin"])
closest = max(0, dot(door_delta, unit(light["direction"])))
door_light_gap = norm(sub(door_delta, scale(unit(light["direction"]), closest)))
assert_in_delta door_light_gap, 2.604962615, tol

result = %{
  executable: "55581d3d99ee0bb2af50c1f8e9b81a6832925054",
  earline_retained_source: "22b1508e4e2c86913e0d1c003f6d9a026a71c8f7",
  fixed: %{
    floor: source["floor"],
    table: source["table"]["point"],
    room_01_table: ResponsiveApproach.rooming("ROOMING/01")["table"],
    crossing: ProjectioningManifold.reliable()["guide"]["origin"],
    ninth: NinthPerch.read().aperture,
    civic_two: two_face,
    longhouse: TransverseCircuit.longhouse_wall(),
    q_a: q,
    q_b: b.(q),
    p_a: p,
    p_b: b.(p),
    issuing_a: add(p, [0, 6, 0]),
    issuing_b: b.(add(p, [0, 6, 0]))
  },
  b_body: b_body,
  a_body: a_body,
  courses: courses,
  wrong_door: %{bearing: "ROOMING/02", tested: "ROOMING/01", incidence: wrong},
  retained_02: %{
    count: ledger["authored"]["count"],
    road: ledger["ROAD"],
    result: ledger["head_tail"]["result"],
    native_start_a: t,
    native_start_b: b.(t),
    separation_from_p: gap,
    displacement_a: sub(t, p),
    displacement_b: vector.(sub(t, p), "B"),
    centered: received,
    displaced: bad,
    archived_same_receipt: ledger["same_receipt_return"]
  },
  controls: %{
    marker: mark,
    marker_b: Enum.map(mark_points, b),
    mirrored: mirrored,
    source_determinant: det.([x_axis, y_axis, normal]),
    mirrored_determinant: det.([scale(x_axis, -1), y_axis, normal]),
    plus_90: turn_about.(t, 90),
    minus_90: turn_about.(t, -90),
    intermediate_gap: intermediate_gap,
    once: rolled,
    duplicate_other_parallel_axis: double_other,
    duplicate_parallel_displacement: offset,
    camera_coordinates: [camera_a, camera_b],
    camera_native_marker: mark_points
  },
  staging: %{
    a_revision: a_proposal["draftDigest"],
    b_revision: b_proposal["draftDigest"],
    before: head,
    acquired: receipt["headTail"],
    same_b_return: true,
    a_no_advance: true,
    profile:
      "Separate synthetic ordinary CardMotor preparations. One scoped normal B-labelled fixture TURN."
  },
  optical: %{
    two_contact_a: c,
    two_contact_b: b.(c),
    mathematical_return: reflected,
    independent_light_miss: distance,
    worked_door_a: point_at_door,
    worked_door_b: b.(point_at_door),
    worked_door_return_two_a: door_return,
    worked_door_return_two_b: b.(door_return.point),
    worked_door_seam_gap: seam_gap,
    worked_door_light_gap: door_light_gap,
    mounted_return: nil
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
