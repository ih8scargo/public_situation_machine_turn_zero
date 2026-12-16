# Use only the existing guarded isolated launch and synthetic owners.
{_, fixture} = Code.eval_file("test/browser/cr143_fixture.exs")
alias CR058HarborFixture, as: Fixture
alias PublicSituationMachineTurnZero.Grounding

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestStorybooking,
  CardRelationings,
  Computatorium,
  ContinuityProduction,
  FurnishingSurface,
  GroundwardUpstanding,
  HeldPurchase,
  ResponsiveApproach,
  SameMaterialSource,
  TheatreStanding,
  TransverseRegarding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

pair = Keyword.fetch!(fixture, :pair)
holding = pair[:holding]
cards = pair[:cards]
operate = pair[:operate]
owner = Fixture.profile()
foreign = pair[:approaching]
{:ok, _} = pair[:author].(owner, "Existing controls · exact authored synthetic String")
{:ok, _} = Fixture.event(owner.token, "card", %{"ordinal" => 9, "face" => "A"})
draft = cards.(owner)

observe = fn profile, action, attrs ->
  state = cards.(profile)
  old = ResponsiveApproach.restore(get_in(state, ["native", "A"]))
  new = ResponsiveApproach.command(old, action, attrs)

  {:ok, _} =
    Fixture.event(profile.token, "observe", %{
      "thing" => "Responsive Gallery · " <> action,
      "reading" => %{"from" => old, "toward" => new}
    })

  cards.(profile)
end

pointed = observe.(owner, "point", %{"x" => 180, "y" => 250})
drawn = AtRestStorybooking.following(pointed, "A").tip
true = is_list(drawn)
true = FurnishingSurface.ordinary_proposal(pointed) == FurnishingSurface.ordinary_proposal(draft)
nil = TheatreStanding.current_turn(pointed)

{:ok, _} = AtRestRestep.regard(owner.token, pointed, holding, 4)
first_cards = cards.(owner)
first = FurnishingSurface.ordinary_proposal(first_cards)
{:ok, old_lock} = AtRestRestep.lock(owner.token, first_cards, holding)

{:ok, _} = AtRestRestep.regard(owner.token, cards.(owner), holding, 9)
regarded = cards.(owner)
second = FurnishingSurface.ordinary_proposal(regarded)
true = first["draftDigest"] == second["draftDigest"]
true = first["address"] == second["address"]
true = first["pocket"] == second["pocket"]
true = first["bearing"] != second["bearing"]

corner_move =
  Enum.zip_with(first["plane"]["corners"], second["plane"]["corners"], &norm(sub(&1, &2)))
  |> Enum.max()

true = corner_move > 1.0e-9
nil = TheatreStanding.current_turn(regarded)

sweep = fn lock ->
  %{"token" => lock.token, "face" => "A", "from" => [300, 0], "toward" => [300, 54]}
end

{:error, _} = AtRestRestep.sweep(owner.token, regarded, holding, old_lock, sweep.(old_lock))
^regarded = cards.(owner)

for locality <- ~w(one two) do
  {:ok, room} = Grounding.rooming_fashion(owner.token, holding, "read", nil)

  {:ok, _} =
    operate.(owner, "save", %{"locality" => locality, "digest" => room["stringRevision"]})
end

{:ok, room} = Grounding.rooming_fashion(owner.token, holding, "read", nil)

{:ok, pending} =
  operate.(owner, "pending", %{"locality" => "two", "draft" => room["record"]["two"]["id"]})

ticket = pending["record"]["pending"]

{:ok, elected} =
  operate.(owner, "elect", %{"pending" => ticket["id"], "receiver" => ticket["preparedReceiver"]})

election = elected["record"]["election"]
nil = ticket["mountedPin"]
nil = election["materialConfirmation"]

{:error, _} =
  operate.(owner, "confirm", %{
    "election" => election["id"],
    "receiver" => election["receiver"],
    "pin" => election["pinReference"]
  })

{:ok, lock} = AtRestRestep.lock(owner.token, cards.(owner), holding)
locked = cards.(owner)

%{prepared: prepared, acquired: nil, pending_buttoning: %{}} =
  AtRestRestep.read(locked, holding, lock)

true = prepared.plane["corners"] == second["plane"]["corners"]
true = prepared.draft_revision == second["draftDigest"]
nil = TheatreStanding.current_turn(locked)

{:error, _} =
  AtRestRestep.sweep(owner.token, locked, holding, lock, Map.put(sweep.(lock), "face", "B"))

{:error, _} = AtRestRestep.sweep(foreign.token, cards.(foreign), holding, lock, sweep.(lock))
^locked = cards.(owner)

{:ok, _} = AtRestRestep.sweep(owner.token, locked, holding, lock, sweep.(lock))
acquired = cards.(owner)
%{turn: %{"index" => 1} = turn, binding: binding} = SameMaterialSource.read(acquired)
receipt = turn["reciprocalSuccession"]
true = receipt["revision"] == prepared.draft_revision
true = receipt["road"]["registration"] == prepared.reservation["registration"]
true = receipt["pinning"] == turn["succession"]["pin"]
true = receipt["headTail"]["head"]["projected"] == prepared.head["projected"]
true = receipt["headTail"]["tail"] == prepared.tail
true = turn["plane"]["corners"] == prepared.plane["corners"]
true = is_map(receipt["savedRooming"])

a = AtRestStorybooking.cob(acquired, "A")
b = AtRestStorybooking.cob(acquired, "B")
true = a.first_xt_lineage.receiver_corners == a.reference
true = b.first_xt_lineage.receiver_corners == b.reference
true = b.reference == Enum.map(a.reference, &CardRelationings.point(&1, "B"))
true = a.first_xt_lineage.receiver_occasion == acquired["sequence"]
true = max(a.inverse, b.inverse) < 1.0e-9
nil = a.first_xt_lineage.fold
nil = b.first_xt_lineage.fold
nil = a.mounting
nil = a.release
nil = receipt["groundwardCoursing"]["weaving"]["file"]["fittedSegmentPinning"]

{:error, _} = AtRestRestep.sweep(owner.token, acquired, holding, lock, sweep.(lock))
^acquired = cards.(owner)

# The same visible Tip from a changed Pointer origin is an in-memory adverse
# control only. Neither it nor subsequent absence changes the signed receipt.
pose = ResponsiveApproach.restore(get_in(acquired, ["native", "A"]))
%{pointer: %{tip: [x, y, z], extent: extent, cob: origin} = pointer} = pose
other_origin = [x - extent, y, z]
false = other_origin == origin
altered = put_in(acquired, ["native", "A"], %{pose | pointer: %{pointer | cob: other_origin}})
true = AtRestStorybooking.cob(altered, "A").following.tip == drawn
true = AtRestStorybooking.cob(altered, "A").first_xt_lineage == a.first_xt_lineage
nil = AtRestStorybooking.cob(altered, "A").first_xt_lineage.fold

# The COB is the Tip of the Pointer. A reversed presentation has a
# different visible Tip and cannot transfer the acquired occurrence.
present_a = HeldPurchase.pointer(pose, "A")
present_b = HeldPurchase.pointer(pose, "B")
true = present_a.tip == drawn and present_a.origin == origin
true = present_b.tip == CardRelationings.point(drawn, "B")
true = present_b.origin == CardRelationings.point(origin, "B")
true = max(present_a.inverse, present_b.inverse) < 1.0e-9
true = a.following.tip == present_a.tip and b.following.tip == present_b.tip

exchanged =
  put_in(acquired, ["native", "A"], %{pose | pointer: %{pointer | tip: origin, cob: drawn}})

exchanged_a = AtRestStorybooking.cob(exchanged, "A")
true = exchanged_a.following.tip == origin and exchanged_a.following.tip != drawn
true = exchanged_a.first_xt_lineage == a.first_xt_lineage
nil = exchanged_a.first_xt_lineage.fold
^turn = TheatreStanding.current_turn(exchanged)

for name <- [:xt_to_xt, :xt_toward_yt, :yt_toward_yt] do
  true = b[name] == Enum.map(a[name], &CardRelationings.point(&1, "B"))
end

halves =
  a.division |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [p, q] -> norm(sub(q, p)) end)

true = Enum.all?(halves, &(abs(&1 - 0.5) < 1.0e-9))
true = b.division == Enum.map(a.division, &CardRelationings.point(&1, "B"))

returned = observe.(owner, "return", %{})
nil = AtRestStorybooking.following(returned, "A").tip
nil = AtRestStorybooking.cob(returned, "A")
^turn = TheatreStanding.current_turn(returned)
%{binding: after_return} = SameMaterialSource.read(returned)
true = Map.drop(after_return, [:token]) == Map.drop(binding, [:token])

reentered = observe.(owner, "arrive", %{"id" => "ROOMING/01"})
reentered_a = AtRestStorybooking.cob(reentered, "A")
nil = reentered_a.following.tip
true = reentered_a.first_xt_lineage == a.first_xt_lineage
true = reentered_a.seventh == a.seventh

acquired_read = AtRestRestep.read(acquired, holding, nil)

nil =
  ContinuityProduction.standing(
    %{chart: "A", purchase: HeldPurchase.current(acquired, "A", acquired_read)},
    %{
      identity: :recognized,
      owner: foreign.token,
      holding: holding,
      cards: acquired,
      context: %{restep: acquired_read}
    }
  )

# The filed Harbor reader has an actual retained /02 SECOND XT section.
# Its SECOND YT is a directed line, with no second same-pose contact.
issuer = pair[:issuer]
filed = pair[:retained]
reference = filed["file"]["reference"]
guard = pair[:expected].(issuer)
issuer_before = cards.(issuer)

{:ok, %{reading: there}} =
  Grounding.harbor_observation(issuer.token, holding, guard, reference, "B")

^issuer_before = cards.(issuer)
true = {filed["observedTurn"], filed["currentTurn"]} == {1, 2}

true =
  Map.take(filed, ~w(term observedTurn occasion)) ==
    Map.take(there, ~w(term observedTurn occasion))

true =
  there["secondXT"]["corners"] ==
    Enum.map(filed["secondXT"]["corners"], &CardRelationings.point(&1, "B"))

true =
  there["secondYT"]["reference"] ==
    Enum.map(filed["secondYT"]["reference"], &CardRelationings.point(&1, "B"))

nil = filed["secondYT"]["contact"]
nil = there["secondYT"]["contact"]

# Sweep each existing Bar station against the held SEAM separately. These
# prepared incidence comparisons do not supply a SECOND YT receiving face.
bar = Computatorium.reference()
limit = TransverseRegarding.limit()

seam_sweep =
  for station <- -limit..limit do
    pose =
      ResponsiveApproach.command(ResponsiveApproach.initial(), "bar-regarding", %{
        "station" => to_string(station)
      })

    %{fold: degrees} = TransverseRegarding.move_section(bar, pose, [])

    contacts =
      for {chart, angle} <- [{"A", degrees}, {"B", -degrees}] do
        comparison =
          TransverseRegarding.elected_incidence(
            bar,
            station,
            angle,
            receipt["road"]["path"],
            chart
          )

        comparison["nativeFold"]["distinctContacts"]
      end

    [1, 1] = contacts
    %{station: station, signed_degrees_a: degrees, native_seam_contacts_a_b: contacts}
  end

result = %{
  scope: "isolated signed synthetic Human-control path",
  joint_vi: %{
    calibration: GroundwardUpstanding.calibration(),
    observed_turn: filed["observedTurn"],
    current_turn: filed["currentTurn"],
    second_xt_ordered_a: filed["secondXT"]["corners"],
    second_yt_reference_a: filed["secondYT"]["reference"],
    same_pose_second_contact: nil,
    prepared_seam_sweep: seam_sweep
  },
  responsive_point: %{
    ordered_a: [present_a.origin, present_a.tip],
    ordered_b: [present_b.origin, present_b.tip],
    registered_extent: extent,
    inverse: max(present_a.inverse, present_b.inverse),
    leaves_proposal_unchanged: true,
    exchanged_origin_tip_creates_no_fold: true
  },
  continuing_offices: %{
    native: Map.take(a, [:xt_to_xt, :xt_toward_yt, :yt_toward_yt]),
    reciprocal: Map.take(b, [:xt_to_xt, :xt_toward_yt, :yt_toward_yt]),
    appointed_halves: halves
  },
  elected_pointing: %{
    first_pivot: 4,
    second_pivot: 9,
    first_bearing: first["bearing"],
    second_bearing: second["bearing"],
    maximum_corner_movement: corner_move,
    same_predecessor_and_draft: true
  },
  turn_zero_lock: %{corners: prepared.plane["corners"], mark_count: prepared.mark_count},
  qualified_forward: %{
    turn: a.turn,
    opening: a.opening,
    native: a.first_xt_lineage,
    reciprocal: b.first_xt_lineage,
    head: a.head,
    tail: a.tail,
    pin: a.pin,
    inverse: max(a.inverse, b.inverse),
    saved_ticket_consumed: true,
    actual_release: a.release,
    mounted: a.mounting
  },
  refusals: [
    "stale LOCK",
    "separate Confirmationing",
    "reciprocal sweep",
    "foreign owner",
    "duplicate sweep"
  ],
  outside_room_read_withheld: true,
  exact_receipt_after_reentry_without_tip: true,
  equal_coordinate_substitution_creates_no_fold: true
}

File.write!(System.fetch_env!("PSM_ISSUING_EVIDENCE"), Jason.encode!(result))
