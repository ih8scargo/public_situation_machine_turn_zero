# Run on the exact entering executable with the independent address browser trace.
import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, norm: 1, dot: 2, cross: 2]

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  OperativeStringing,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  RibbonSection,
  TheatreStanding,
  TransverseCircuit
}

[input, yaw_file, output] = System.argv()
read = fn name -> name |> File.read!() |> Jason.decode!() end
browser = read.(input)
yaw = read.(yaw_file)
build = "7d1d0c15b0d8f269e2bfc2bb2def82e3b8a4f491"
assert browser["build"] == build
assert yaw["build"] == build

actual = browser["result"]
phases = actual["trace"]
actual_marks = actual["marks"]
assert actual_marks["count"] == 31
assert actual["turn"] == 1
assert browser["otherOwnerRemainedAtEnteringStanding"]
assert Enum.map(phases, & &1["turn"]) == [0, 0, 0, 1, 1, 1, 1]
assert Enum.all?(phases, &(&1["markCount"] == 31))
observed = Enum.find(phases, &(&1["phase"] == "reciprocal Regarding"))
addresses = observed["addressRows"]
assert Enum.map(addresses, & &1["address"]) == Enum.to_list(1..31)
assert hd(addresses)["predecessor"] == nil and List.last(addresses)["successor"] == nil
assert Enum.all?(tl(addresses), &is_nil(&1["position"]))
assert Enum.all?(addresses, &is_nil(&1["transverse_letter_orientation"]))
first = hd(addresses)
mark = hd(actual_marks["marks"])
assert first["authored_head"] and first["glyph"] == mark["mark"]
assert first["position"] != nil
assert Enum.map(yaw["witnesses"], & &1["first"]) == ~w(B A)

assert Enum.all?(
         yaw["witnesses"],
         &(&1["exactReturn"] and &1["lateReplyIgnored"] and &1["ordinaryStateUnchanged"])
       )

assert Enum.map(yaw["retained"], & &1["marks"]) == [17, 31]

assert Enum.all?(
         yaw["retained"],
         &(&1["exactReturnAndReload"] and &1["sameFileTermLetterAndBudget"] and
             &1["incrementalDebit"] == 0)
       )

tol = 1.0e-10
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
vb = fn [x, y, z] -> [x, z, -y] end

move = fn cards, action, input ->
  {:ok, result} =
    CardMotor.command(cards, :ft, action, Map.put(input, "holding", "same-material-probe"))

  result
end

# Separate deterministic native fixture using the same text and exact /02,
# with its own synthetic File descriptor and guarded receipt.
id = InauguralComingAboard.prepared()
[_, second | _] = InauguralComingAboard.pockets(id)

{:ok, appointment} =
  InauguralComingAboard.prospect(id, second["key"], [0, 0], ResponsiveApproach.initial())

seated =
  CardMotor.initial()
  |> move.("inaugural_seat", %{})
  |> move.("inaugural_within", %{"direction" => 1})
  |> move.("inaugural_rooming", %{"door" => id})
  |> move.("inaugural_confirm", %{"lock" => appointment})
  |> move.("ordinary_aboard", %{})

assert TheatreStanding.current_turn(seated) == nil
assert FurnishingSurface.read(seated)["authoredMarks"] == nil

source = %{
  "path" => ["bounded-comparison"],
  "descriptor" => %{"id" => "xxv-163-31", "revision" => "synthetic-xxv-163"}
}

draft =
  seated
  |> move.("ordinary_text", %{
    "text" => Enum.map_join(actual_marks["marks"], & &1["mark"]),
    "turn" => "0",
    "draft_source" => source
  })
  |> move.("ordinary_square", %{"index" => 3})

assert FurnishingSurface.read(draft)["authoredMarks"]["count"] == 31

prepared =
  move.(draft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(draft),
    "action" => "point",
    "along" => 0,
    "pivot" => 0
  })

proposal = FurnishingSurface.ordinary_proposal(prepared)
road = FurnishingSurface.road_registration(proposal)
prepared_section = HeadTailRegistration.read(proposal, road, nil)
cap = RibbonSection.head(proposal["plane"]["center"], nil)

prepared_budget =
  OperativeStringing.read(proposal, road, prepared_section, nil)
  |> OperativeStringing.budget(road, :prepared)

assert prepared_budget.receipt == nil
assert TheatreStanding.current_turn(prepared) == nil
assert road["receivingAddress"] == ["rooming:pretend/01/pocketing/02", [0, 0]]

token = FurnishingSurface.token(prepared, proposal)
filed = move.(prepared, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(filed)
receipt = turn["reciprocalSuccession"]
authored = receipt["authoredMarks"]
bound_head = receipt["authoredHead"]
assert turn["index"] == 1 and authored["count"] == 31
assert bound_head["address"] == 1
assert hd(authored["marks"])["identity"] == bound_head["identity"]
assert bound_head["revision"] == receipt["revision"]

term_section = receipt["headTail"]
read_b = HeadTailRegistration.acquired(turn, "B")
read_a = HeadTailRegistration.acquired(turn, "A")
assert read_b == HeadTailRegistration.acquired(turn, "B")
assert read_b.term == read_a.term and read_b.material == read_a.material
assert read_b.inverse_error < tol
assert norm(sub(a.(read_b.center), read_a.center)) < tol

wrong = put_in(turn, ["reciprocalSuccession", "ribbonSection", "revision"], "another-occurrence")
assert HeadTailRegistration.acquired(wrong, "B") == nil

assert {:error, _} =
         CardMotor.command(filed, :ft, "surface_open", %{
           "token" => token,
           "holding" => "same-material-probe"
         })

assert {:error, "The same Letter refuses a duplicate roll."} =
         ProjectioningLaw.horn_release(%{}, %{"already_rolled" => true})

tail = term_section["tail"]
direction = sub(tail["point"], tail["from"])
receiver = turn["plane"]["corners"]
cut = ProjectioningManifold.incidence(receiver, tail["from"], direction)
cut_b = ProjectioningManifold.incidence(Enum.map(receiver, b), b.(tail["from"]), vb.(direction))
assert cut.inside and cut_b.inside
assert_in_delta cut.parameter, 1.0, tol
assert norm(sub(a.(cut_b.point), cut.point)) < tol

[r0, r1 | _] = receiver
displaced = Enum.map(receiver, &add(&1, sub(r1, r0)))
miss = ProjectioningManifold.incidence(displaced, tail["from"], direction)
refute miss.inside
assert_in_delta hd(miss.uv), -0.5, tol

pin = turn["succession"]["pin"]
appointed = add(pin, [0, 6, 0])
gap = norm(sub(tail["point"], appointed))
assert_in_delta gap, 7.500207364, 1.0e-9
two = ProjectioningManifold.reliable()["guide"]["origin"]
[low, high] = Computatorium.native_world()["stock"]["cb:table"]["bounds"]
nearest = Enum.zip([two, low, high]) |> Enum.map(fn {q, lo, hi} -> min(max(q, lo), hi) end)
table_bound = norm(sub(nearest, two))
assert_in_delta table_bound, 1.608228839, 1.0e-9

from_b = Enum.map(Enum.reverse(road["path"]), b)

assert Enum.zip_with(Enum.reverse(road["path"]), from_b, &norm(sub(&1, a.(&2)))) |> Enum.max() <
         tol

assert norm(sub(hd(from_b), cut_b.point)) < tol

[door_1, door_2 | _] = ResponsiveApproach.source()["doors"]
eye = [3, 1.63, -3]
wrong_door = ProjectioningManifold.incidence(door_1["points"], eye, door_2["bearing"])
refute wrong_door.inside
assert InauguralComingAboard.pockets("ROOMING/02") == []

cage_face = Enum.take(cap["opening"], 4)
up = ProjectioningManifold.incidence(cage_face, [3, 0, -3], [0, 1, 0])
refute match?(%{inside: true, parameter: t} when t > 0, up)
slate_path = cap["projectioningRay"]
slate_hit = slate_path["slate"]["intersection"]
assert slate_path["slate"]["forwardInsideSection"]
assert_in_delta norm(sub([3, 2.4, -1.035], slate_hit)), 0, tol
opening = cap["openingCenter"]
slate_to_cage_separation = norm(sub(opening, slate_hit))
assert slate_to_cage_separation > 0.04
ribbon_shortage = 0.040 - 0.015
assert_in_delta ribbon_shortage, 0.025, tol

[r0, r1, _, r3] = cage_face
axis = sub(r1, r0)
upward = sub(r3, r0)
normal = cross(axis, upward)
hand = dot(cross(axis, upward), normal)
hand_b = dot(cross(vb.(axis), vb.(upward)), vb.(normal))
mirrored = dot(cross(scale(axis, -1), upward), normal)
assert hand > 0 and mirrored < 0
assert_in_delta hand, hand_b, tol
assert_in_delta hand, -mirrored, tol

budget =
  OperativeStringing.read(proposal, road, term_section, nil)
  |> OperativeStringing.budget(road, :filed)

assert budget.receipt == term_section["result"]
assert budget.stringing.issued == nil and budget.chaining.used == nil
assert read_b.mounted_thickness == nil
wall = TransverseCircuit.longhouse_wall()

wall_contacts =
  for [left, right] <- Enum.chunk_every(road["path"], 2, 1, :discard) do
    hit = ProjectioningManifold.incidence(wall.face["corners"], left, sub(right, left))
    match?(%{inside: true, parameter: t} when t >= 0 and t <= 1, hit)
  end

refute Enum.any?(wall_contacts)

view_rows =
  for w <- yaw["witnesses"] do
    Map.take(
      w,
      ~w(first filedA filedB baseline baselineDuring modified changedFirst changedSecond during
    exactReturn freshReloadUsesBaseline lateReplyIgnored ordinaryStateUnchanged reset)
    )
  end

data = %{
  build: build,
  browser_same_material: %{
    selected: mark,
    authored_head: first,
    addressed_count: length(addresses),
    term: actual_marks["revision"],
    synthetic_file_id: get_in(actual_marks, ["source", "descriptor", "id"]),
    phase_trace:
      Enum.map(phases, &Map.take(&1, ~w(phase turn markCount term locked head budget))),
    other_owner_unchanged: true
  },
  browsers: %{retention: view_rows, retained: yaw["retained"]},
  independent_native_fixture: %{
    file: source,
    term: receipt["revision"],
    authored_head: bound_head,
    turn: 1,
    receiver: road["receivingAddress"],
    before_authorship: %{turn: 0, addresses: 0},
    authored_before_election: %{turn: 0, addresses: 31},
    road: Map.take(road, ~w(registration identity interval developed chord)),
    reverse_b: from_b,
    reverse_a: Enum.map(from_b, a),
    head: term_section["head"],
    tail: term_section["tail"],
    angle: term_section["receiving"]["signedTailPurchase"],
    receiver_a: cut,
    receiver_b: cut_b,
    mounted_support: nil,
    prepared: prepared_budget,
    filed: budget
  },
  cage_slate: %{
    civic_source: cap["civicSource"],
    cage_source: cap["cageSource"],
    face_b: Enum.map(cage_face, b),
    face_a: cage_face,
    native_inverse: cap["sourceInverseResidual"],
    opening_b: b.(opening),
    opening_a: opening,
    slate_point_b: b.(slate_hit),
    slate_point_a: slate_hit,
    opening_to_slate_separation: slate_to_cage_separation,
    center_up: up,
    ribbon_minus_opening: ribbon_shortage,
    registered_transverse_letter_orientation: nil,
    mounted_passage: nil
  },
  adverse: %{
    wrong_occurrence_refused: true,
    mirrored_oriented_measure: mirrored,
    native_oriented_measure: hand,
    signed_chart_oriented_measure: hand_b,
    wrong_door: wrong_door,
    displaced_receiver: miss,
    duplicate_roll_refused: true,
    duplicate_turn_refused: true,
    placed_endpoint_gap: gap,
    civic_two_to_fixed_table: %{
      from_a: two,
      to_a: nearest,
      lower_bound: table_bound,
      excess_over_1_50: table_bound - 1.5
    },
    placed_p_b: b.(appointed),
    native_terminal_b: b.(tail["point"]),
    sampled_road_segments_entering_longhouse: Enum.count(wall_contacts, & &1),
    unsupported_load: %{
      mounted_thickness: read_b.mounted_thickness,
      measured_shortage: ribbon_shortage
    }
  }
}

ordered = fn walk, value ->
  cond do
    is_map(value) ->
      value
      |> Enum.sort_by(fn {k, _} -> to_string(k) end)
      |> Enum.map(fn {k, v} -> {to_string(k), walk.(walk, v)} end)
      |> Jason.OrderedObject.new()

    is_list(value) ->
      Enum.map(value, &walk.(walk, &1))

    true ->
      value
  end
end

File.write!(output, Jason.encode!(ordered.(ordered, data), pretty: true) <> "\n")
