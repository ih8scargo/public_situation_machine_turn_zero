# Run with mix run --no-start --no-compile on Gobbs 9e304f0a.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  HeadTailRegistration,
  NinthPerch,
  OperativeStringing,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [sub: 2, norm: 1, cross: 2, dot: 2, scale: 2]

alias PublicSituationMachineTurnZero.Architecture.ProjectioningManifold

epsilon = 1.0e-10
point_b = fn [x, y, z] -> [x + 3, z + 5.02, 0.40 - y] end
point_a = fn [x, y, z] -> [x - 3, 0.40 - z, y - 5.02] end
vector_b = fn [x, y, z] -> [x, z, -y] end
vector_a = fn [x, y, z] -> [x, -z, y] end

zero_a = [3, 0, -2]
seat_a = [3, 1, -3]
zero_b = point_b.(zero_a)
seat_b = point_b.(seat_a)
delta_b = sub(seat_b, zero_b)

for point <- [zero_a, seat_a] do
  assert norm(sub(point, point_a.(point_b.(point)))) < epsilon
  assert norm(sub(point_b.(point), CardRelationings.point(point, "B"))) < epsilon
  assert norm(sub(point, CardRelationings.native_point(point_b.(point), "B"))) < epsilon
end

assert norm(sub(vector_a.(delta_b), sub(seat_a, zero_a))) < epsilon
assert_in_delta norm(delta_b), :math.sqrt(2), epsilon

perch = NinthPerch.read()
perch_points = %{seat: perch.groundward.seat, eye: perch.groundward.eye, flat: perch.origin}

perch_b = Map.new(perch_points, fn {name, value} -> {name, point_b.(value)} end)
flat_offset = sub(perch_points.flat, perch_points.seat)
assert norm(sub(sub(perch_b.flat, perch_b.seat), vector_b.(flat_offset))) < epsilon

holding = "personal"

operate = fn cards, operation, params ->
  {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(params, "holding", holding))
  next
end

cards = operate.(CardMotor.initial(), "ordinary_aboard", %{})
cards = operate.(cards, "ordinary_text", %{"text" => "G", "turn" => "0"})
cards = operate.(cards, "ordinary_square", %{"index" => 3})
assert TheatreStanding.current_turn(cards) == nil

proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
prepared = HeadTailRegistration.read(proposal, road, nil)
custody = OperativeStringing.read(proposal, road, prepared, nil)
prepared_budget = OperativeStringing.budget(custody, road, :prepared)
held_budget = OperativeStringing.budget(custody, road, :held)
assert Map.put(held_budget, :phase, :prepared) == prepared_budget
assert prepared_budget.receipt == nil

token = FurnishingSurface.token(cards, proposal)
filed_cards = operate.(cards, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(filed_cards)
receipt = turn["reciprocalSuccession"]
filed = receipt["headTail"]
assert turn["index"] == 1
assert receipt["revision"] == proposal["draftDigest"]
assert filed["head"] == prepared["head"]
assert filed["tail"] == prepared["tail"]

filed_custody = OperativeStringing.read(proposal, road, filed, nil)
filed_budget = OperativeStringing.budget(filed_custody, road, :filed)
assert filed_budget.receipt == filed["result"]
assert prepared_budget.stringing == filed_budget.stringing
assert prepared_budget.stringing.appointment["extent"] == 1.5

for budget <- [prepared_budget, held_budget, filed_budget] do
  for field <-
        ~w(opening_supply issued paid_out released secured gathered returned remaining_supply)a do
    assert Map.fetch!(budget.stringing, field) == nil
  end

  for field <- ~w(available_allocation used returned secured remaining_allowance)a do
    assert Map.fetch!(budget.chaining, field) == nil
  end
end

signed = prepared["receiving"]["signedTailPurchase"]
assert signed == filed["receiving"]["signedTailPurchase"]
direction = prepared["tail"]["direction"]
[received | _] = prepared["receiving"]["frame"]["basis"]
axis = ProjectioningManifold.bearing_axis()

independent = fn from, toward, around ->
  from = sub(from, scale(around, dot(from, around)))
  toward = sub(toward, scale(around, dot(toward, around)))
  :math.atan2(dot(around, cross(from, toward)), dot(from, toward)) * 180 / :math.pi()
end

reverse = HeadTailRegistration.signed_purchase(received, direction, axis)
axis_reverse = HeadTailRegistration.signed_purchase(direction, received, scale(axis, -1))
assert_in_delta signed["A"], independent.(direction, received, axis), epsilon

assert_in_delta signed["B"],
                independent.(vector_b.(direction), vector_b.(received), vector_b.(axis)),
                epsilon

assert_in_delta signed["B"], signed["A"], epsilon
assert_in_delta reverse["B"], -signed["B"], epsilon
assert_in_delta axis_reverse["B"], -signed["B"], epsilon
assert HeadTailRegistration.signed_purchase(axis, received, axis) == nil

b = HeadTailRegistration.acquired(turn, "B")
a = HeadTailRegistration.acquired(turn, "A")
b_return = HeadTailRegistration.acquired(turn, "B")
assert b == b_return
assert b.turn == a.turn and b.term == a.term and b.material == a.material
assert b.registration == a.registration and b.native == a.native
assert b.inverse_error < epsilon
assert norm(sub(a.seat, point_a.(b.seat))) < epsilon
assert norm(sub(a.sacral, point_a.(b.sacral))) < epsilon
assert receipt == TheatreStanding.current_turn(filed_cards)["reciprocalSuccession"]

assert {:error, _} =
         CardMotor.command(filed_cards, :ft, "surface_open", %{
           "token" => token,
           "holding" => holding
         })

result = %{
  executable: "9e304f0ac8be7b50e7f8f7d67856fb8a415f25ed",
  profile: "Established synthetic ordinary FT fixture, one surface_open TURN",
  inaugural: %{
    a: %{zero: zero_a, seat: seat_a, displacement: sub(seat_a, zero_a)},
    b: %{zero: zero_b, seat: seat_b, displacement: delta_b},
    length: norm(delta_b)
  },
  registered_perch_reference: %{
    b: perch_b,
    a: perch_points,
    seat_to_flat_a: flat_offset,
    seat_to_flat_b: sub(perch_b.flat, perch_b.seat),
    independently_installed_pose: nil
  },
  prepared: Map.take(prepared, ~w(acquisition head tail road receiving predecessor nextTurn)),
  filed: Map.take(filed, ~w(acquisition head tail road receiving predecessor result)),
  signed_degrees: signed,
  reversed_operand_degrees: reverse,
  reversed_axis_degrees: axis_reverse,
  degenerate_purchase: nil,
  axis: %{a: axis, b: vector_b.(axis)},
  acquired_B: b,
  acquired_A: a,
  same_B_readback: b == b_return,
  duplicate_filing_refused: true,
  budgets: %{prepared: prepared_budget, held: held_budget, filed: filed_budget}
}

[output_path] = System.argv()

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

File.write!(output_path, Jason.encode!(ordered.(ordered, result), pretty: true) <> "\n")
