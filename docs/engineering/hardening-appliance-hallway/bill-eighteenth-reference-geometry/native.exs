# Run with MIX_ENV=test mix run --no-start from the exact candidate checkout.
alias PublicSituationMachineTurnZero.Architecture.{
  AuthoredMarkAddresses, CardMotor, CardRelationings, FurnishingSurface, GroundwardUpstanding,
  HeadTailRegistration, NinthPerch, ProjectioningManifold, SeventhReference, TheatreStanding, TwoArrows
}

{actual_build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"d15137eb66185f3d844380d266f1666acec24508" = String.trim(actual_build)

command = fn cards, event, params ->
  {:ok, next} = CardMotor.command(cards, :ft, event, Map.put(params, "holding", "synthetic"))
  next
end

prepare = fn cards ->
  proposal = FurnishingSurface.ordinary_proposal(cards)
  current = TheatreStanding.current_turn(cards)
  road = FurnishingSurface.road_registration(proposal)
  endpoints = HeadTailRegistration.read(proposal, road, current)
  rays = TwoArrows.prepare(proposal, road, current)

  %{
    proposal: Map.take(proposal, ~w(from pocket address bearing bearingSource draftDigest plane opticalPurchase)),
    road: Map.take(road, ~w(interval developed registration)),
    head: endpoints["head"],
    road_tail: endpoints["tail"],
    framing_tail: ProjectioningManifold.prospective_tail(nil),
    rays: Map.take(rays, ~w(head tail)),
    current_turn: current && current["index"]
  }
end

initial = command.(CardMotor.initial(), "ordinary_aboard", %{})
draft = command.(initial, "ordinary_text", %{"text" => "Synthetic Road 0", "turn" => "0"})
stable = prepare.(draft)
^stable = prepare.(draft)
point = %{"occasion" => FurnishingSurface.ordinary_occasion(draft), "action" => "point",
  "along" => 0, "pivot" => 18, "address" => stable.proposal["address"]}
baseline_elected = command.(draft, "ordinary_regarding", %{point | "pivot" => 0})
zero_pivot = prepare.(baseline_elected)
directed = command.(draft, "ordinary_regarding", point)
moved = prepare.(directed)
true = moved.current_turn == nil and moved.framing_tail == stable.framing_tail
true = moved.rays["head"]["precedingPinning"] == zero_pivot.rays["head"]["precedingPinning"]
true = moved.proposal["plane"]["center"] == zero_pivot.proposal["plane"]["center"]
{:error, refusal} = CardMotor.command(draft, :ft, "ordinary_regarding",
  Map.merge(point, %{"occasion" => "stale", "holding" => "synthetic"}))
returned = command.(directed, "ordinary_regarding", %{
  "action" => "return", "occasion" => FurnishingSurface.ordinary_occasion(directed)
})
^stable = prepare.(returned)

ready = command.(directed, "ordinary_square", %{"index" => 3})
before = prepare.(ready)
token = FurnishingSurface.token(ready, FurnishingSurface.ordinary_proposal(ready))
acquired = command.(ready, "surface_open", %{"token" => token})
receipt = TheatreStanding.current_turn(acquired)["reciprocalSuccession"]
1 = receipt["turn"]
true = receipt["headTail"]["head"] == before.head and receipt["headTail"]["tail"] == before.road_tail
{:error, duplicate} = CardMotor.command(acquired, :ft, "surface_open",
  %{"token" => token, "holding" => "synthetic"})

draft_source = %{"descriptor" => %{"id" => "sample", "revision" => "sample-file"}, "path" => ["garden"]}
pointer = fn text, pocket, predecessor ->
  marks = AuthoredMarkAddresses.revise(text, nil, %{}, draft_source)["marks"]
  cards = %{"furnishing_surface" => %{"draftSource" => draft_source,
    "authoredMarks" => %{"revision" => text, "marks" => marks}}}
  original = FurnishingSurface.ordinary_proposal(initial)["plane"]
  plan = %{"from" => predecessor, "pocket" => pocket, "address" => [0, 0],
    "draftDigest" => text, "plane" => original}
  GroundwardUpstanding.preparation(cards, plan)
end

pocket = "rooming:pretend/01/pocketing/01"
four = pointer.("ROOM", pocket, 0)
nine = pointer.("ROOM HERE", pocket, 0)
twenty_three = pointer.(String.duplicate("X", 23), pocket, 0)
boundary = pointer.(String.duplicate("X", 122), pocket, 0)
overflow = pointer.(String.duplicate("X", 123), pocket, 0)
other = pointer.("ROOM", "rooming:pretend/01/pocketing/02", 1)
true = four["pointer"]["head"] == nine["pointer"]["head"]
true = four["pointer"]["interimTail"] != nine["pointer"]["interimTail"]
true = other["pointer"]["status"] =~ "awaits"
true = length(boundary["pointer"]["cage"]) == 122
true = overflow["pointer"]["status"] =~ "span"

perch = NinthPerch.read()
table_reference = fn cards ->
  SeventhReference.table_comparison(cards, FurnishingSurface.ordinary_proposal(cards))
end
six_seven = %{
  fixed_here: ProjectioningManifold.reliable()["here"],
  staging: table_reference.(ready),
  acquired: table_reference.(acquired)
}
for state <- [six_seven.staging, six_seven.acquired] do
  true = state["panelComparison"]["maximumInverseResidual"] < 1.0e-9
  nil = state["panelComparison"]["appointedMaterialPlacement"]
end
true = six_seven.staging["table"] == six_seven.acquired["table"]
map = &CardRelationings.point(&1, "B")
a = stable.framing_tail["center"]
inverse = CardRelationings.native_point(map.(a), "B")
IO.puts(Jason.encode!(%{
  fixed: %{framing_tail: stable.framing_tail, ninth: Map.take(perch, [:aperture, :optics, :origin]),
    a_b_inverse_example: [a, map.(a), inverse]},
  six_seven: six_seven, retained: stable, elected_zero: zero_pivot, pivot: moved, returned: returned,
  stale: refusal, duplicate: duplicate, acquired: Map.take(receipt, ~w(turn material revision needles headTail twoArrows)),
  next_provisional_plane_datum: prepare.(acquired).proposal["plane"]["from"],
  pointer: %{four: four, nine: nine, twenty_three: twenty_three, boundary: Map.drop(boundary["pointer"], ["cage"]), overflow: overflow["pointer"],
    other: other["pointer"]}
}, pretty: true))
