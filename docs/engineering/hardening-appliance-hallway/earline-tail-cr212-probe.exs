alias PublicSituationMachineTurnZero.Architecture.{
  AtRestSuccessor,
  CardMotor,
  CardRelationings,
  ClaspedSections,
  InauguralComingAboard,
  ResponsiveApproach,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

expected = "efd8c43c8096306210ddbd3fe4cd6129810e9073"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^expected = String.trim(revision)
holding = "cr212-tail-b-comparison"
door = InauguralComingAboard.prepared()
[old, next] = InauguralComingAboard.pockets(door)
approach = ResponsiveApproach.initial()
{:ok, first} = InauguralComingAboard.prospect(door, old["key"], [0, 0], approach)

# In-memory inaugural comparison only. No application, Repo, or successor confirmation.
cards =
  Enum.reduce(
    [{"inaugural_seat", %{}}, {"inaugural_within", %{"direction" => 1}},
     {"inaugural_rooming", %{"door" => door}}, {"inaugural_confirm", %{"lock" => first}},
     {"ordinary_aboard", %{}}],
    CardMotor.initial(),
    fn {operation, input}, previous ->
      {:ok, updated} = CardMotor.command(previous, :ft, operation, Map.put(input, "holding", holding))
      updated
    end
  )

before = :erlang.term_to_binary(cards, [:deterministic])
nil = TheatreStanding.current_turn(cards)

binding = InauguralComingAboard.successor_candidate(cards)
^holding = binding["holding"]
true = binding["predecessor"]["pocket"] == old["key"]
true = binding["source"] == next["key"]
request = Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
{:ok, second} = InauguralComingAboard.successor_prospect(cards, request)
%{"from" => origin, "toward" => target, "fromB" => origin_b, "towardB" => target_b} = second["through"]
nil = second["materialReceipt"]
true = second["predecessor"] == binding["predecessor"]
signed = sub(target_b, origin_b)
native = sub(target, origin)
extent = norm(native)
tolerance = 1.0e-9
true = signed == second["through"]["offsetB"]
true = norm(cross(unit(native), first["doorBearing"])) < tolerance
true = dot(unit(native), first["doorBearing"]) > 0
true = norm(sub(signed, ClaspedSections.vector(native, "B"))) < tolerance
true = abs(dot(sub(origin_b, target_b), unit(signed)) + extent) < tolerance

rows =
  for pocket <- [old, next] do
    corners = pocket["footprint"]
    true = length(corners) == 4
    b_corners = Enum.map(corners, &CardRelationings.point(&1, "B"))
    inverse = Enum.map(b_corners, &CardRelationings.native_point(&1, "B"))
    residual = Enum.zip_with(corners, inverse, fn a, b -> norm(sub(a, b)) end) |> Enum.max()
    true = residual < tolerance
    basis = pocket["basis"]
    b_basis = Enum.map(basis, &ClaspedSections.vector(&1, "B"))
    [b_x, b_y, b_z] = b_basis
    [a_x, a_y, a_z] = basis
    true = abs(dot(cross(b_x, b_y), b_z) - dot(cross(a_x, a_y), a_z)) < tolerance
    basis_inverse =
      Enum.map(b_basis, fn b ->
        sub(CardRelationings.native_point(b, "B"), CardRelationings.native_point([0, 0, 0], "B"))
      end)
    true = Enum.all?(Enum.zip(basis, basis_inverse), fn {a, b} -> norm(sub(a, b)) < tolerance end)
    center_b = CardRelationings.point(pocket["center"], "B")
    true = norm(sub(CardRelationings.native_point(center_b, "B"), pocket["center"])) < tolerance
    %{pocket: pocket["key"], b_center: center_b, b_corners: b_corners, b_basis: b_basis,
      native_center: pocket["center"], ordered_inverse_residual: residual}
  end

looks =
  for delta <- [-24, 24] do
    varied = ResponsiveApproach.command(approach, "roundabout", %{"delta" => delta})
    {:ok, optical} = InauguralComingAboard.prospect(door, next["key"], [0, 0], varied)
    true = optical["reference"] == second["receiver"]["reference"]
    {:ok, ^second} = InauguralComingAboard.successor_prospect(cards, request)
    Map.take(optical, ~w(regarding bearing pocket address))
  end

true = Enum.uniq_by(looks, & &1["regarding"]) == looks
different = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] != door))
{:error, wrong_door} = InauguralComingAboard.successor_prospect(cards, Map.put(request, "door", different["id"]))
{:error, outside} = InauguralComingAboard.successor_prospect(cards, Map.put(request, "address", [99, 99]))
altered = put_in(cards, ["inaugural_coming_aboard", "evidence", "doorSource"], "substituted")
nil = InauguralComingAboard.successor_candidate(altered)
{:error, wrong_lineage} = InauguralComingAboard.successor_prospect(altered, request)
%{opening: %{mounted_entry: nil}, acquired: false} = AtRestSuccessor.read(cards, holding)
nil = TheatreStanding.current_turn(cards)
^before = :erlang.term_to_binary(cards, [:deterministic])

duplicate = CardRelationings.point(target_b, "B")
duplicate_error = norm(sub(CardRelationings.native_point(duplicate, "B"), target))
true = duplicate_error > tolerance

IO.puts(Jason.encode!(%{
  exact_candidate: expected,
  scope: "in-memory /01 PRETEND locative comparison; no acquired or occupied fixture",
  door: door, door_source: first["doorSource"], door_bearing: first["doorBearing"],
  holding: holding, antecedent: second["predecessor"], b_first_frames: rows,
  signed_offset_b: signed, native_offset_a: native, extent: extent, reverse_extent: -extent,
  regard_comparisons: looks, unchanged_cards: true, unchanged_material_turn: nil,
  duplicate_point_inverse_error: duplicate_error,
  adverse: %{wrong_door: wrong_door, outside: outside, wrong_lineage: wrong_lineage},
  mounted_entry: nil, material_receipt: nil
}, pretty: true))
