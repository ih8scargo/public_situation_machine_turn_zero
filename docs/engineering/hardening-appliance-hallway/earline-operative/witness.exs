# Run from the executable's root with MIX_ENV=test mix run --no-start.
# Each branch starts with the same synthetic Motor, draft and held material.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  GroundwardUpstanding,
  InauguralComingAboard,
  ResponsiveApproach,
  SameMaterialSource,
  SeventhStaging,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{:defmodule, _, [_, [do: {:__block__, _, forms}]]} =
  "test/cr143_framing_test.exs" |> File.read!() |> Code.string_to_quoted!()

{:setup_all, _, [[do: setup]]} = Enum.find(forms, &match?({:setup_all, _, _}, &1))
{fixture, _} = Code.eval_quoted(setup, [], __ENV__)

event = fn cards, name, attrs ->
  CardMotor.command(cards, :ft, name, Map.put(attrs, "holding", "test"))
end

current = &TheatreStanding.current_turn/1

point = fn cards, pivot ->
  event.(cards, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(cards),
    "action" => "point",
    "along" => 0,
    "address" => [0, 0],
    "pivot" => pivot
  })
end

read = fn cards ->
  a = AtRestStorybooking.cob(cards, "A")
  b = AtRestStorybooking.cob(cards, "B")
  %{binding: binding} = SameMaterialSource.read(cards)

  for key <- [:reference, :seventh] do
    true = Enum.map(a[key], &CardRelationings.point(&1, "B")) == b[key]
  end

  true = max(a.inverse, b.inverse) < 1.0e-9
  true = is_nil(a.release) and is_nil(a.mounting)

  %{
    turn: a.turn,
    opening: a.opening,
    head: a.head,
    tail: a.tail,
    pin: a.pin,
    phase: a.phase,
    order: binding.reservation.digest,
    term: binding.term,
    receiving: a.reference,
    seventh: a.seventh,
    following: a.following,
    lineage: Map.get(a, :first_xt_lineage),
    inverse: max(a.inverse, b.inverse)
  }
end

opening = fn cards, proposal ->
  event.(cards, "surface_open", %{"token" => FurnishingSurface.token(cards, proposal)})
end

gap = fn a, b ->
  Enum.zip_with(a, b, fn x, y -> norm(sub(x, y)) end) |> Enum.max()
end

draft = fixture.third
{:ok, at_zero} = point.(draft, 0)
{:ok, at_nine} = point.(draft, 9)
true = current.(draft) == current.(at_zero) and current.(draft) == current.(at_nine)

zero = FurnishingSurface.ordinary_proposal(at_zero)
nine = FurnishingSurface.ordinary_proposal(at_nine)
true = zero["draftDigest"] == nine["draftDigest"]
zero_token = FurnishingSurface.token(at_zero, zero)
nine_token = FurnishingSurface.token(at_nine, nine)
false = zero_token == nine_token
{:error, _} = event.(at_nine, "surface_open", %{"token" => zero_token})

{:ok, first} = opening.(at_zero, zero)
{:ok, second} = opening.(at_nine, nine)
a = read.(first)
b = read.(second)

# The same ordered authored material can reach a different elected receiver frame.
true = a.turn == 3 and b.turn == 3 and a.term == b.term and a.tail == b.tail
true = gap.(a.receiving, b.receiving) > 1.0e-9
true = gap.(a.seventh, b.seventh) > 1.0e-9

# The native retained tunnel keeps the earlier receiver and carries its exact Tail.
old = read.(fixture.first)
held = read.(fixture.paired)
true = old.opening == held.opening and old.tail == held.pin
true = old.receiving == held.receiving and old.seventh == held.seventh

# Live presentation can move independently after acquisition.
shown = fixture.observe.(fixture.ready, "point", %{"x" => 180, "y" => 250})
tilted = fixture.observe.(shown, "tip-table", %{"delta" => 30})
before = read.(shown)
after_pivot = read.(tilted)
true = before.following.table != after_pivot.following.table
true = Map.drop(before, [:following]) == Map.drop(after_pivot, [:following])
true = current.(shown) == current.(tilted)

# Compare the actual Pointer endpoints and the held occurrence separately.
pose = ResponsiveApproach.restore(get_in(shown, ["native", "A"]))
%{cob: origin, tip: tip, extent: extent} = pose.pointer
true = before.following.tip == tip and origin != tip
true = abs(norm(sub(tip, origin)) - extent) < 1.0e-9
across = AtRestStorybooking.cob(shown, "B")
true = across.following.tip == CardRelationings.point(tip, "B")

other = fixture.observe.(fixture.ready, "point", %{"x" => 210, "y" => 250})
other_read = read.(other)
true = other_read.following.tip != tip
true = Map.drop(before, [:following, :inverse]) == Map.drop(other_read, [:following, :inverse])

# Same-coordinate and absent Tip are diagnostic presentation controls only.
[x, y, z] = tip
substituted_origin = [x - extent, y, z]
false = substituted_origin == origin

substitute =
  put_in(shown, ["native", "A"], %{pose | pointer: %{pose.pointer | cob: substituted_origin}})

missing = put_in(shown, ["native", "A"], %{pose | pointer: nil})
true = read.(substitute).following.tip == tip
nil = read.(missing).following.tip

true =
  Map.drop(read.(substitute), [:following, :inverse]) == Map.drop(before, [:following, :inverse])

true =
  Map.drop(read.(missing), [:following, :inverse]) == Map.drop(before, [:following, :inverse])

# Keep each signed Bar election in its own pose and held material.
joint_vi =
  for station <- [-3, 1, 3] do
    cards = fixture.observe.(fixture.ready, "roundabout", %{"delta" => -1.25})
    cards = fixture.observe.(cards, "bar-regarding", %{"station" => to_string(station)})
    responsive = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

    {:ok, staged} =
      event.(cards, "stage_seventh", %{
        "token" => SeventhStaging.token(cards, responsive),
        "regarding" => responsive
      })

    stage = SeventhStaging.current(staged)
    %{"readings" => %{"A" => ar, "B" => br}, "inherited" => inherited} = stage
    true = current.(staged) == current.(cards)
    true = inherited["material"] == SameMaterialSource.read(cards).binding.material
    true = inherited["turn"] == held.turn
    %{"distinctContacts" => 1, "contacts" => contacts} = ar["seam"]["nativeFold"]
    %{"distinctContacts" => 1, "contacts" => reciprocal} = br["seam"]["nativeFold"]

    true =
      Enum.map(contacts, &CardRelationings.point(&1.point, "B")) ==
        Enum.map(reciprocal, & &1.point)

    false = ar["valve"]["matched"]
    false = br["valve"]["matched"]

    %{
      station: station,
      fold: stage["foldDegrees"],
      turn: inherited["turn"],
      native_seam_contact: hd(contacts).point,
      distinct_seam_contacts: 1,
      next_quarter_gap: ar["seam"]["nativeFold"]["closestSubsequentQuarterSegment"].residual
    }
  end

lineage = AtRestStorybooking.cob(fixture.paired, "A")
[yt_from, yt_toward] = lineage.yt_toward_yt
false = lineage.yt_toward_yt == lineage.second_xt
true = abs(norm(sub(yt_toward, yt_from)) - 6) < 1.0e-9

IO.puts(
  Jason.encode!(%{
    joint_vi: joint_vi,
    pointer: %{
      origin: origin,
      tip: tip,
      extent: extent,
      changed_tip: other_read.following.tip,
      same_coordinate_substitution_retains_receipt: true,
      absent_tip_retains_receipt: true
    },
    curvature_calibration: GroundwardUpstanding.calibration(),
    held_yt_line: lineage.yt_toward_yt,
    held_second_xt: lineage.second_xt,
    point_elections: [
      %{pivot: 0, bearing: zero["bearing"], turn: a.turn, opening: a.opening, lineage: a.lineage},
      %{pivot: 9, bearing: nine["bearing"], turn: b.turn, opening: b.opening, lineage: b.lineage}
    ],
    max_receiving_corner_delta: gap.(a.receiving, b.receiving),
    max_seventh_corner_delta: gap.(a.seventh, b.seventh),
    same_terminal: a.tail == b.tail,
    same_authored_order: a.order == b.order,
    same_head: a.head == b.head,
    superseded_point_token_refused: true,
    retained_opening: held.opening,
    retained_turn: held.turn,
    retained_tail_to_pin: old.tail == held.pin,
    presentation_pivot: after_pivot.following.degrees,
    presentation_turn: after_pivot.turn,
    max_inverse: Enum.max([a.inverse, b.inverse, held.inverse, after_pivot.inverse])
  })
)
