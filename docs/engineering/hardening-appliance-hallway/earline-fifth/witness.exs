# Run at the executable root with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  AtRestScene,
  InauguralComingAboard,
  ResponsiveApproach,
  SeventhStaging,
  SituatedCamera,
  UpstandingRegarding,
  VolumetricStanding,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{:defmodule, _, [_, [do: {:__block__, _, forms}]]} =
  "test/cr143_framing_test.exs" |> File.read!() |> Code.string_to_quoted!()

{:setup_all, _, [[do: setup]]} = Enum.find(forms, &match?({:setup_all, _, _}, &1))
{fixture, _} = Code.eval_quoted(setup, [], __ENV__)

current = &TheatreStanding.current_turn/1
receipt = &Map.fetch!(current.(&1), "reciprocalSuccession")

command = fn cards, operation, data ->
  CardMotor.command(cards, :ft, operation, Map.put_new(data, "holding", "test"))
end

point = fn cards, degrees, address ->
  command.(cards, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(cards),
    "action" => "point",
    "along" => 0,
    "address" => address,
    "pivot" => degrees
  })
end

token = fn cards ->
  FurnishingSurface.token(cards, FurnishingSurface.ordinary_proposal(cards))
end

confirm = fn cards ->
  {:ok, result} = command.(cards, "surface_open", %{"token" => token.(cards)})
  result
end

second = fixture.paired
r2 = receipt.(second)

{:error, _} = command.(second, "appoint_needle_from", %{"preceding" => 1})
{:error, _} = command.(second, "appoint_needle_from", %{"preceding" => 2, "holding" => "other"})

{:error, _} =
  CardMotor.command(second, :tf, "appoint_needle_from", %{"preceding" => 2, "holding" => "test"})

{:ok, referenced} = command.(second, "appoint_needle_from", %{"preceding" => 2})
true = current.(referenced) == current.(second)
true = referenced["piece"] == second["piece"]
true = referenced["versions"] == second["versions"]

re_references =
  for face <- ["A", "B"] do
    {:ok, rereferenced} = command.(second, "re_reference", %{"face" => face})
    true = receipt.(rereferenced) == r2
    true = rereferenced["piece"] == second["piece"]
    record = hd(rereferenced["events"])["reading"]
    {:ok, returned} = command.(rereferenced, "return_reference", %{"face" => face})
    true = returned["views"][face] == second["views"][face]
    %{face: face, fifth: record["fifth"]}
  end

draft = fixture.draft.(referenced, "N THIRD · synthetic retained opening", 2)
{:ok, held} = point.(draft, 0, [0, 0])
third = confirm.(held)
fourth_draft = fixture.draft.(third, "V FOURTH · synthetic retained opening", 3)
fourth = confirm.(fourth_draft)
r3 = receipt.(third)
r4 = receipt.(fourth)
true = is_map(r3["needleFrom"])
nil = r3["needleFrom"]["fittedContact"]

pivot_draft = fixture.draft.(fourth, "P FIFTH · synthetic pivot", 4)
{:ok, pivot} = point.(pivot_draft, 9, [0.125, -0.25])
proposal = FurnishingSurface.ordinary_proposal(pivot)
prior = current.(fourth)

head_tail =
  HeadTailRegistration.read(proposal, FurnishingSurface.road_registration(proposal), prior)

true = current.(pivot) == prior
true = receipt.(pivot) == r4
true = pivot["piece"] == fourth["piece"]
{:error, _} = command.(pivot, "surface_open", %{"token" => token.(pivot_draft)})
{:error, _} = command.(pivot, "surface_open", %{"token" => token.(pivot), "holding" => "other"})

{:error, _} =
  CardMotor.command(pivot, :tf, "surface_open", %{"token" => token.(pivot), "holding" => "test"})

{:error, _} =
  command.(pivot, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(third),
    "action" => "point",
    "along" => 0,
    "address" => [0, 0],
    "pivot" => 9
  })

{:ok, withdrawn} =
  command.(pivot, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(pivot),
    "action" => "return"
  })

true = current.(withdrawn) == prior
nil = FurnishingSurface.ordinary_proposal(withdrawn)["opticalPurchase"]
{:error, _} = command.(withdrawn, "surface_open", %{"token" => token.(pivot)})

{:error, _} =
  command.(fixture.draft.(pivot, "Q changed TERM", 4), "surface_open", %{"token" => token.(pivot)})

fifth = confirm.(pivot)
r5 = receipt.(fifth)
sixth_draft = fixture.draft.(fifth, "S SIXTH · synthetic onward Fashioning", 5)
sixth_proposal = FurnishingSurface.ordinary_proposal(sixth_draft)
sixth_road = FurnishingSurface.road_registration(sixth_proposal)
reload = &(&1 |> Jason.encode!() |> Jason.decode!())
native_read = HeadTailRegistration.read(sixth_proposal, sixth_road, current.(fifth))
persisted_read = HeadTailRegistration.read(sixth_proposal, sixth_road, reload.(current.(fifth)))
native_finite = native_read["receiving"]["finite"]
persisted_finite = persisted_read["receiving"]["finite"]
true = reload.(native_finite) == reload.(persisted_finite)
%{point: _} = native_finite["contact"]
sixth = confirm.(sixth_draft)
r6 = receipt.(sixth)
{:error, _} = command.(fifth, "surface_open", %{"token" => token.(pivot)})

replace = fn cards, position, path, value ->
  update_in(
    cards,
    ["traversaling_purchase", "turns", Access.at(position)],
    &put_in(&1, path, value)
  )
end

for {position, field, value} <- [
      {-2, ~w(reciprocalSuccession headTail tail point), [0, 0, 0]},
      {-2, ~w(reciprocalSuccession authoredHead), r3["authoredHead"]},
      {-1, ~w(reciprocalSuccession authoredHead), r3["authoredHead"]},
      {-1, ~w(reciprocalSuccession headTail head), r3["headTail"]["head"]},
      {-1, ~w(plane corners), Enum.reverse(current.(fifth)["plane"]["corners"])},
      {-1, ~w(plane corners), current.(third)["plane"]["corners"]},
      {-1, ~w(address), current.(third)["address"]}
    ] do
  changed = replace.(fifth, position, field, value)
  false = AcquiredTail.intact?(changed)
  nil = AtRestStorybooking.cob(changed, "A")
  nil = AtRestStorybooking.cob(changed, "B")
end

duplicate = update_in(fifth, ["traversaling_purchase", "turns"], &(&1 ++ [List.last(&1)]))
false = AcquiredTail.intact?(duplicate)
nil = AtRestStorybooking.cob(duplicate, "A")

for cards <- [second, third, fourth, fifth, sixth] do
  true = AcquiredTail.intact?(cards)
  a = AtRestStorybooking.cob(cards, "A")
  b = AtRestStorybooking.cob(cards, "B")

  for {original, signed} <-
        Enum.zip(
          a.reference ++ [a.pin, a.tail, a.following.fifth],
          b.reference ++ [b.pin, b.tail, b.following.fifth]
        ) do
    true = norm(sub(original, CardRelationings.native_point(signed, "B"))) < 1.0e-9
  end

  nil = a.release
  nil = a.following.debit
end

row = fn cards ->
  t = current.(cards)
  r = receipt.(cards)
  a = AtRestStorybooking.cob(cards, "A")
  b = AtRestStorybooking.cob(cards, "B")

  %{
    occurrence: Map.take(t, ~w(index preceding aperture address bearing)),
    term: r["revision"],
    material: r["material"],
    mark: cards["piece"]["head"],
    inaugural: r["ribbonSection"]["authoredHead"],
    authored: r["authoredHead"],
    predecessor: r["headTail"]["predecessor"],
    head_ancestry: r["headTail"]["head"]["authoredPredecessor"],
    projected: r["headTail"]["head"]["projected"]["point"],
    tail: r["headTail"]["tail"],
    pin: a.pin,
    opening: a.opening,
    phase: a.phase,
    ordered_receiver: %{a: a.reference, b: b.reference},
    fifth: %{a: a.following.fifth, b: b.following.fifth},
    tip: %{a: a.following.tip, b: b.following.tip},
    xt_toward_yt: %{a: a.xt_toward_yt, b: b.xt_toward_yt},
    yt_toward_yt: %{a: a.yt_toward_yt, b: b.yt_toward_yt},
    inverse: %{a: a.inverse, b: b.inverse},
    filed_tail: %{a: AcquiredTail.read(cards, "A"), b: AcquiredTail.read(cards, "B")}
  }
end

true = r2["authoredHead"] != r3["authoredHead"] && r3["authoredHead"] != r4["authoredHead"]
true = r4["headTail"]["head"]["authoredPredecessor"] == r3["ribbonSection"]["authoredHead"]
false = r4["headTail"]["head"]["authoredPredecessor"] == r3["authoredHead"]
true = r5["headTail"]["head"] == head_tail["head"]
true = r5["headTail"]["tail"] == head_tail["tail"]
true = r5["pinning"] == r4["headTail"]["tail"]["point"]
true = r6["pinning"] == r5["headTail"]["tail"]["point"]
true = r5["headTail"]["tail"]["point"] == r6["headTail"]["tail"]["point"]
retained_tail = r5["headTail"]["tail"] == r6["headTail"]["tail"]
road_terminal = get_in(r6, ~w(headTail roadTerminal tail))

if retained_tail do
  true = is_map(road_terminal)
  true = road_terminal["point"] == r6["headTail"]["tail"]["point"]
  false = road_terminal["direction"] == r6["headTail"]["tail"]["direction"]
  true = r5["headTail"]["receiving"]["finite"] == r6["headTail"]["receiving"]["finite"]
else
  false = r5["headTail"]["tail"]["from"] == r6["headTail"]["tail"]["from"]
  false = r5["headTail"]["tail"]["direction"] == r6["headTail"]["tail"]["direction"]
end

true = r2["headTail"]["tail"] == r3["headTail"]["tail"]
true = r3["headTail"]["tail"] == r4["headTail"]["tail"]
true = row.(fifth).opening == row.(sixth).opening
true = row.(fifth).ordered_receiver == row.(sixth).ordered_receiver
true = row.(fourth).fifth == row.(fifth).fifth

case AcquiredTail.read(sixth, "A") do
  nil ->
    nil = AcquiredTail.read(sixth, "B")

  %{current: a, previous: previous, pin: pin} ->
    %{current: b} = AcquiredTail.read(sixth, "B")
    [departure | _] = r6["road"]["path"]
    true = a.departure == departure
    true = a.here == previous.here
    true = a.tail == previous.tail
    true = pin == previous.tail
    true = b.departure == CardRelationings.point(a.departure, "B")
end

# Exercise the live pointer independently of the signed material receiver.
pointed = fixture.observe.(fixture.ready, "point", %{"x" => 180, "y" => 250})
live = AtRestStorybooking.cob(pointed, "A")
true = is_list(live.following.tip)
true = live.reference == row.(second).ordered_receiver.a
returned = fixture.observe.(pointed, "return", %{})
nil = AtRestStorybooking.following(returned, "A").tip
true = receipt.(returned) == r2

pose = ResponsiveApproach.restore(second["native"]["A"])
staging_token = SeventhStaging.token(second, pose)

{:ok, staged} =
  command.(second, "stage_seventh", %{"token" => staging_token, "regarding" => pose})

stage = SeventhStaging.current(staged)
stage_id = SeventhStaging.id(stage)
true = receipt.(staged) == r2

{:ok, relinquished} = command.(staged, "release_seventh", %{"staging" => stage_id})
nil = SeventhStaging.current(relinquished)
true = receipt.(relinquished) == r2

stage_draft = fixture.draft.(staged, "T staged synthetic Fashioning", 2)
{:error, _} = command.(stage_draft, "surface_open", %{"token" => token.(stage_draft)})

{:ok, consumed} =
  command.(stage_draft, "surface_open", %{
    "token" => token.(stage_draft),
    "staging" => stage_id,
    "regarding" => pose
  })

nil = SeventhStaging.current(consumed)
true = SeventhStaging.acquired(consumed)["staged"] == stage
3 = current.(consumed)["index"]
nil = AtRestStorybooking.cob(consumed, "A").release

oag =
  Enum.map([staged, consumed, pivot, sixth], fn cards ->
    pose = ResponsiveApproach.restore(cards["native"]["A"])
    source = UpstandingRegarding.source(cards, pose)
    follow = fn state, action, data -> UpstandingRegarding.apply(source, state, action, data) end
    state = UpstandingRegarding.initial()
    state = follow.(state, "grip", %{"token" => source["token"], "delta" => 0})
    state = follow.(state, "elect", %{"wedging" => "SEVEN"})
    state = follow.(state, "gauge", %{"extent" => "0.001"})
    upstanding = UpstandingRegarding.read(source, state)
    "B" = upstanding["face"]
    0.001 = upstanding["gauge"]["entered"]

    reading =
      VolumetricStanding.read(cards, FurnishingSurface.ordinary_proposal(cards), %{
        upstanding: upstanding
      })

    %{"readOnly" => true, "materialDebit" => nil} = reading["oag"]
    reading["oag"]
  end)

camera = SituatedCamera.read(Computatorium.reference(), pose, "A").camera

pivot_camera =
  SituatedCamera.read(Computatorium.reference(), %{pose | human_pivot: 9}, "A").camera

true = camera == pivot_camera

fifth_module = PublicSituationMachineTurnZero.Architecture.RetainedFifth

prospective_fifth =
  if Code.ensure_loaded?(fifth_module), do: apply(fifth_module, :prospective, [pivot, proposal])

if r6["fifth"] do
  true = r4["fifth"]["fromHead"] == Map.put(r3["authoredHead"], "turn", 3)
  true = r5["fifth"]["fromHead"] == Map.put(r4["authoredHead"], "turn", 4)
  true = r6["fifth"]["fromHead"] == Map.put(r5["authoredHead"], "turn", 5)
  true = r5["fifth"]["purchase"] == r6["fifth"]["purchase"]
  true = r3["fifth"]["stitching"]["needleFrom"] == r3["needleFrom"]["occasion"]
  true = r5["fifth"]["purchase"]["four"] == row.(fifth).ordered_receiver.a
  true = prospective_fifth["fromHead"] == r5["fifth"]["fromHead"]
  true = prospective_fifth["four"] == r5["fifth"]["purchase"]["four"]
  nil = r5["fifth"]["purchase"]["fifthPoint"]

  for {field, substitute} <- [
        {~w(purchase openingHead), r3["authoredHead"]},
        {~w(stitching source), %{"descriptor" => %{"id" => "other"}}},
        {~w(stitching extent), r5["fifth"]["stitching"]["extent"] + 1},
        {~w(purchase four), Enum.reverse(r5["fifth"]["purchase"]["four"])}
      ] do
    altered = replace.(fifth, -1, ["reciprocalSuccession", "fifth" | field], substitute)
    false = AcquiredTail.intact?(altered)
    nil = apply(fifth_module, :read, [altered, current.(altered), "B"])
  end
end

fifth_receipts =
  for cards <- [fixture.first, second, third, fourth, fifth, sixth] do
    r = receipt.(cards)
    %{turn: r["turn"], binding: r["fifth"]}
  end

IO.puts(
  Jason.encode!(%{
    reference_only: referenced["needle_from"],
    re_references: re_references,
    fifth_receipts: fifth_receipts,
    prospective_fifth: prospective_fifth,
    onward_tail_preserved: retained_tail,
    onward_road_terminal: road_terminal,
    persisted_finite_matches_native: persisted_finite == native_finite,
    rows: Enum.map([fixture.first, second, third, fourth, fifth, sixth], row),
    live_tip: %{pointed: live.following.tip, returned: nil},
    staging: %{occasion: stage_id, consumed_turn: current.(consumed)["index"], release: nil},
    oag: oag,
    camera: camera,
    prospect: %{
      authority: proposal["bearingSource"],
      bearing: proposal["bearing"],
      address: proposal["address"],
      plane: proposal["plane"],
      head: head_tail["head"],
      tail: head_tail["tail"],
      optical: Map.take(proposal["opticalPurchase"], ~w(pivot pocket address directedReceiving)),
      withdrawn: true
    },
    refused: %{
      wrong_holding: true,
      wrong_turn: true,
      reciprocal_writer: true,
      stale_regarding: true,
      withdrawn_confirmation: true,
      changed_term: true,
      duplicate_confirmation: true,
      altered_receipt: true,
      duplicate_occurrence: true
    }
  })
)
