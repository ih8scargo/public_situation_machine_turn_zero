alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  BoundedStageOne,
  CardRelationings,
  ProjectioningLaw
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

fixture = System.fetch_env!("CR186_GOBBS_FIXTURE")
marker = "  %{
    issuing: receipt.issuing.turn,"
[first, last] = File.read!(fixture) |> String.split(marker, parts: 2)

hook = """
  frame = room.(recipient)["frame"]
  plan = FurnishingSurface.ordinary_proposal(cards.(recipient))
  saved_two = room.(recipient)["record"]["two"]
  source = PublicSituationMachineTurnZero.Architecture.SameMaterialSource.read(cards.(from))
  lane = row.(recipient).standing["lanes"][row.(recipient).standing["scope"]]
  true = plan["draftDigest"] == saved_two["digest"] and receipt.receiving_term == saved_two["digest"]
  true = is_map(saved_two["authored"]["descriptor"])
  true = plan["holdingCourse"] == frame["holding"]
  true = frame["two"]["pointA"] == plan["plane"]["center"]
  true = receipt.projected_hailing.charts["A"].own_two == frame["two"]["pointA"]
  true = receipt.projected_hailing.charts["B"].own_two == frame["two"]["pointB"]
  true = receipt.projected_hailing.toward.rooming == frame["identity"]
  nil = receipt.standing.acquisition.tail_pinning
  nil = receipt.selectioning.accepted_interval
  original = {from.owner, source.binding.term, source.binding.road["registration"], source.turn["bearing"], receipt.projected_hailing.from.rooming}
  retained = {recipient.owner, lane["folder"]["id"], frame["one"]["pointA"], frame["one"]["pointB"]}
  result = %{original: original, retained: retained, receiving_turn: receipt.receiving.turn,
    issuing_turn: receipt.issuing.turn, signed_center_a: frame["two"]["pointA"], signed_center_b: frame["two"]["pointB"],
    bearing: plan["bearing"], address: frame["two"]["address"], re_seating: is_map(receipt[:reseating]),
    prepared_road: FurnishingSurface.road_registration(plan)["developed"], stop: receipt.receiving_gap}
  Process.put(:xxv186_readings, [result | Process.get(:xxv186_readings, [])])
"""

{_, vars} = Code.eval_string(first <> hook <> marker <> last, [], file: fixture)
get = &Keyword.fetch!(vars, &1)
"d603aee8f64995e8b24ffb43bba7abf61aaf7ab7" = build = get.(:build)
[zero, reverse, one, two] = Enum.reverse(Process.get(:xxv186_readings))
true = zero.original == one.original and one.original == two.original
true = zero.retained == one.retained and one.retained == two.retained
true = elem(reverse.retained, 0) != elem(zero.retained, 0)
[0, 1, 2] = Enum.map([zero, one, two], & &1.receiving_turn)
[true, true, true, false] = Enum.map([zero, reverse, one, two], & &1.re_seating)
true = two.prepared_road == 0

for read <- [zero, reverse, one, two],
    do:
      true =
        norm(sub(read.signed_center_a, CardRelationings.native_point(read.signed_center_b, "B"))) <
          1.0e-9

[issued_a, issued_b, second_b] = Enum.map([:a_one, :b_one, :b_two], get)
true = issued_b.xt["origin"] == second_b.xt["origin"]
true = issued_b.head_tail["tail"]["point"] == second_b.pin
[1, 1, 0] = Enum.map([issued_a, issued_b, second_b], & &1.balance)
things = Map.new(AtRestScene.read().things, &{&1.id, &1})
law = ProjectioningLaw.read(BoundedStageOne.phase_registration(things))
{:error, [refusal | _]} = ProjectioningLaw.require_integrated(law)
{:ok, u13a} = ProjectioningLaw.workshop_projection(law, "A")
{:ok, u13b} = ProjectioningLaw.workshop_projection(law, "B")
true = abs(u13a.forward.parameter - 0.6) < 1.0e-9
true = abs(u13a.reverse.parameter - 0.4) < 1.0e-9
true = norm(sub(u13a.center, CardRelationings.native_point(u13b.center, "B"))) < 1.0e-9
nil = law.extent_correspondence.ordered_signed_measure
nil = law.u13.actual_return.finite_line

get.(:write).("xxv186.json", %{
  executable: build,
  observations: Enum.map([zero, reverse, one, two], &Map.drop(&1, [:original, :retained])),
  same_originating_term_road_bearing_and_room: true,
  retained_receiver_here_and_folder: true,
  independently_owned_here: true,
  second_pin_matches_prior_tail: second_b.pin,
  b_xt_origin_equal: true,
  final_balances: [1, 0],
  u13: %{
    a: u13a,
    b: u13b,
    normalized: law.u13.normalized_center,
    whole_law_first_refusal: refusal
  },
  authenticated_reload: Map.take(get.(:browser), ["turn", "equal", "sequence"])
})

IO.puts("CR-186 exact source operands verified")
