# Run in the exact ffc7b8de checkout with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  Bearingings,
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  FurnishingSurface,
  InauguralComingAboard,
  OrdinaryContext,
  ProjectioningManifold,
  ResponsiveApproach,
  SensoryRegarding,
  TheatreStanding,
  TraversalingPurchase,
  TwoArrows,
  VolumetricStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

eps = 1.0e-9
near = fn a, b -> assert norm(sub(a, b)) < eps end

signed = fn a ->
  b = CardRelationings.point(a, "B")
  near.(CardRelationings.native_point(b, "B"), a)
  %{a: a, b: b}
end

direction = fn vector ->
  sub(CardRelationings.point(vector, "B"), CardRelationings.point([0, 0, 0], "B"))
end

command = fn cards, op, data ->
  CardMotor.command(cards, :ft, op, Map.put(data, "holding", "zeroeth-seventh-synthetic"))
end

type = fn cards, string, turn ->
  command.(cards, "ordinary_text", %{"text" => string, "turn" => turn})
end

{:ok, seat} = command.(CardMotor.initial(), "inaugural_seat", %{})
{:ok, here} = command.(seat, "inaugural_within", %{"direction" => 1})
{:ok, room} = command.(here, "inaugural_rooming", %{"door" => "ROOMING/01"})
id = hd(InauguralComingAboard.pockets("ROOMING/01"))["key"]

{:ok, lock} =
  InauguralComingAboard.prospect("ROOMING/01", id, [0, 0], ResponsiveApproach.initial())

{:ok, zero} = command.(room, "inaugural_confirm", %{"lock" => lock})
{:ok, blank} = type.(zero, " ", "0")
{:ok, first} = type.(zero, "G", "0")

elect = fn cards, address, pivot, along, action ->
  command.(cards, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(cards),
    "action" => action,
    "address" => address,
    "along" => along,
    "pivot" => pivot
  })
end

{:ok, prepared_there} = elect.(zero, [0, 0], 25, 0, "point")
{:ok, first_there} = elect.(first, [0, 0], 25, 0, "point")
{:ok, first_farther} = elect.(first, [0.15, 0], 35, 1, "point")

{:ok, first_bent} =
  command.(first_there, "ordinary_regarding", %{
    "action" => "interpolate",
    "occasion" => FurnishingSurface.ordinary_occasion(first_there),
    "index" => 2
  })

{:ok, continuation} = type.(first_bent, "GO", "0")
{:ok, next_there} = elect.(continuation, [0.15, 0], 35, 1, "point")
{:ok, replaced} = type.(first, "S", "0")
{:ok, cleared} = type.(first, "", "0")

for cards <- [
      zero,
      blank,
      prepared_there,
      first,
      first_there,
      first_farther,
      first_bent,
      continuation,
      next_there,
      replaced,
      cleared
    ] do
  assert is_nil(TheatreStanding.current_turn(cards))
end

reliable = ProjectioningManifold.reliable()
seated = TraversalingPurchase.medium()["seat"]
sacral = TraversalingPurchase.medium()["sacral"]
zero_a = Bearingings.zeroeth("A")
zero_b = Bearingings.zeroeth("B")
[xt, v, normal] = reliable["here"]["basis"]
assert zero_a["axis"] == xt
near.(direction.(xt), zero_b["axis"])
near.(CardRelationings.native_point(zero_b["from"], "B"), zero_a["from"])

# The at-rest identity is the appointed comparison. The historical native fields
# are read separately so this witness cannot promote the comparison to implementation.
rest = VolumetricStanding.registration()
sixth = rest["landinging"]
assert sixth["height"] == 6 && sixth["diameter"] == 6

read = fn cards ->
  proposal = FurnishingSurface.ordinary_proposal(cards)

  %{
    road: FurnishingSurface.road_registration(proposal),
    proposal: proposal,
    frame: proposal["plane"]
  }
end

context = fn cards, previous ->
  assigns = %{
    cards: cards,
    material_role: :ft,
    diorama_reading: "",
    civic_folder: nil,
    cob_ready: false,
    common_onward: false,
    theatre_face: "A",
    responsive: ResponsiveApproach.initial(),
    frozen_regarding: nil,
    cage_cell: CageCensus.resolve("EIGHT/0/0/0"),
    cage_summary: CageCensus.summary(),
    sensory_state: SensoryRegarding.initial(),
    fifth_regarding: nil,
    ordinary_resource: nil
  }

  OrdinaryContext.prepare(previous, assigns, nil)
end

r0 = read.(zero)
r_first = read.(first)
r_prepared = read.(prepared_there)
r_first_there = read.(first_there)
r_bent = read.(first_bent)
assert r0.road == r_first.road
assert r_prepared.road == r_first_there.road
first_head = get_in(first, ["inaugural_coming_aboard", "firstHead"])
assert first_head["character"] == "G"
assert is_nil(get_in(blank, ["inaugural_coming_aboard", "firstHead"]))
assert get_in(replaced, ["inaugural_coming_aboard", "firstHead"]) == first_head
assert get_in(cleared, ["inaugural_coming_aboard", "firstHead"]) == first_head

assert r_first_there.proposal["draftDigest"] == r_bent.proposal["draftDigest"]
base_context = context.(zero, nil)
first_context = context.(first_there, base_context)
bent_context = context.(first_bent, first_context)
assert bent_context.native.road == r_bent.road
seven = bent_context.view.middle.seventh_reference
assert Enum.all?(~w(sixth seventh commonPoint), &is_nil(seven["seams"][&1]))
volume = VolumetricStanding.read(first_bent, r_bent.proposal, bent_context.view.middle)
assert is_nil(volume["seventh"]["nativeCylinder"])

# Compare the same source addresses before and after the particularization.
# These are actual Road samples resolved by the existing native projection.
samples = fn %{"path" => [first | rest], "developed" => developed, "projection" => chart} ->
  {entries, _} =
    Enum.map_reduce(rest, {first, 0.0}, fn point, {last, distance} ->
      next = distance + norm(sub(point, last))
      fraction = next / developed
      {{fraction, AnchoredProjectioning.lettering_point(point, fraction, chart)}, {point, next}}
    end)

  [{0.0, first} | entries]
end

projected = fn reading -> samples.(reading.road) end
p0 = projected.(r_first_there)
p1 = projected.(r_bent)
assert Enum.map(p0, &elem(&1, 0)) == Enum.map(p1, &elem(&1, 0))
assert r_bent.road["addresses"] == r_first_there.road["addresses"]

offsets =
  Enum.zip_with(p0, p1, fn {fraction, before}, {_, current} ->
    delta = sub(current, before)

    %{
      at: fraction,
      source: signed.(before),
      current: signed.(current),
      deltaA: delta,
      deltaB: direction.(delta)
    }
  end)

peak = Enum.max_by(offsets, &norm(&1.deltaA))
assert norm(peak.deltaA) > 0.001
near.(hd(offsets).deltaA, [0, 0, 0])
near.(List.last(offsets).deltaA, [0, 0, 0])

# A source-addressed seated comparison to each actual elected center.
# The working Motor currently anchors its own closing line at a different point.
pan_source = [3.18, 1.10, -3.02]
pan_delta_local = CardThreshold.chart([0, 0.15, 0], [0, 0, 0], [xt, v, normal])
pan_local_from_seat = CardThreshold.chart(pan_source, seated, [xt, v, normal])

compare_frame = fn label, cards ->
  reading = read.(cards)
  frame = reading.frame
  basis = frame["basis"]
  there = frame["center"]
  address = [reading.proposal["pocket"], reading.proposal["address"]]
  from_local = CardThreshold.chart(seated, there, basis)
  toward_local = CardThreshold.chart(there, seated, [xt, v, normal])
  seat_span = sub(there, seated)
  guide_span = sub(there, zero_a["from"])
  [native_from, native_return] = frame["materialTowardHERE"]

  near.(native_from, there)
  near.(CardThreshold.resolve(from_local, there, basis), seated)
  near.(CardThreshold.resolve(toward_local, seated, [xt, v, normal]), there)

  # Carry the reference offset and the .15 segment in the elected basis.
  # Its attachment point is explicitly a framing comparison until the mount qualifies.
  pan_from = CardThreshold.resolve(pan_local_from_seat, there, basis)
  pan_to = CardThreshold.resolve(add(pan_local_from_seat, pan_delta_local), there, basis)
  pan_direction = sub(pan_to, pan_from)
  pan_return = CardThreshold.chart(pan_to, there, basis)
  near.(pan_return, add(pan_local_from_seat, pan_delta_local))
  assert_in_delta norm(pan_direction), 0.15, eps
  assert_in_delta norm(direction.(pan_direction)), 0.15, eps

  pan = get_in(reading.proposal, ["receivingFitment", "pan"])

  %{
    label: label,
    address: address,
    bearing: reading.proposal["bearing"],
    revision: reading.proposal["draftDigest"],
    there: signed.(there),
    seat: signed.(seated),
    seat_local_in_there: from_local,
    there_local_over_zeroeth: toward_local,
    basisA: basis,
    basisB: Enum.map(basis, direction),
    candidate_line_A: [seated, there],
    candidate_line_B: Enum.map([seated, there], &CardRelationings.point(&1, "B")),
    finite_extent: norm(seat_span),
    along_A: unit(seat_span),
    along_B: direction.(unit(seat_span)),
    signed_guide_azimuth_A:
      Bearingings.signed_angle(xt, [Enum.at(guide_span, 0), 0, Enum.at(guide_span, 2)], normal),
    signed_YT_A: dot(seat_span, scale(v, -1)),
    native_closing_line: [native_from, native_return],
    native_seat_gap: norm(sub(native_return, seated)),
    pan: %{
      comparison_from: signed.(pan_from),
      comparison_to: signed.(pan_to),
      spanA: pan_direction,
      spanB: direction.(pan_direction),
      actual_receiving_read: pan
    }
  }
end

zero_frame = compare_frame.("ZERO", zero)
there1 = compare_frame.("First elected THERE", first_there)
there2 = compare_frame.("Second elected THERE", first_farther)
next_frame = compare_frame.("Continuing revision", next_there)
assert there1.address != there2.address && there1.bearing != there2.bearing
assert there1.seat == there2.seat && there2.seat == next_frame.seat
assert there1.there != there2.there

# Deliberate wrong-depth and reversed-source controls at an actual elected optical meeting.
optical = r_first_there.proposal["opticalPurchase"]
meeting = TwoArrows.optical_meeting(optical)
assert is_list(meeting["point"])
eye = optical["eye"]
projection_ray = optical["projection"]
reversed = Map.update!(projection_ray, "direction", &scale(&1, -1))
wrong_depth = Map.update!(projection_ray, "origin", &add(&1, [0, 0.15, 0]))
reverse_result = TwoArrows.directed_incidence(eye, reversed, :ray)
depth_result = TwoArrows.directed_incidence(eye, wrong_depth, :ray)
assert is_nil(reverse_result["point"]) && is_nil(depth_result["point"])

assert {:error, stale} =
         command.(continuation, "ordinary_regarding", %{
           "action" => "point",
           "occasion" => FurnishingSurface.ordinary_occasion(first),
           "address" => [0, 0],
           "along" => 0,
           "pivot" => 25
         })

{:ok, elected} = command.(continuation, "ordinary_square", %{"index" => 3})
token = FurnishingSurface.token(elected, FurnishingSurface.ordinary_proposal(elected))

assert {:error, unauthorized} =
         CardMotor.command(elected, :tf, "surface_open", %{
           "token" => token,
           "holding" => "zeroeth-seventh-synthetic"
         })

{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
assert {:error, replay} = command.(acquired, "surface_open", %{"token" => token})
{:ok, later} = type.(acquired, "N", "1")
assert TheatreStanding.current_turn(later) == turn

snapshot = fn cards ->
  surface = FurnishingSurface.read(cards)
  info = read.(cards)

  %{
    text: surface["text"],
    square: surface["square"],
    revision: info.proposal["draftDigest"],
    source: info.road["registration"],
    holding: info.proposal["holdingCourse"],
    historical_first_head: get_in(cards, ["inaugural_coming_aboard", "firstHead"])
  }
end

measures = fn reading ->
  %{
    developed: reading.road["developed"],
    chord: reading.road["chord"],
    unsigned_difference: reading.road["developed"] - reading.road["chord"],
    presented: reading.road["projection"]["presented"],
    endpoint_YT:
      dot(sub(List.last(reading.road["path"]), hd(reading.road["path"])), scale(v, -1)),
    interpolation: reading.proposal["control"]["interpolation"],
    registration: reading.road["registration"]
  }
end

IO.puts(
  Jason.encode!(
    %{
      baseline: "ffc7b8de71f55165f14a887bb7c3415dbc220e52",
      rest_comparison: %{
        sixth: Map.drop(sixth, ~w(ringsA ringsB)),
        seventh_inherits_this_geometry: true,
        particularized_yt_axle: nil,
        seat: signed.(seated),
        sacral: signed.(sacral),
        zeroethA: zero_a,
        zeroethB: zero_b,
        here: reliable["here"]
      },
      frames: [zero_frame, there1, there2, next_frame],
      native_ordinary: %{
        same_road_as_signed_witness: true,
        seams: Map.take(seven["seams"], ~w(sixth seventh commonPoint)),
        pan: seven["receivingPan"],
        native_seventh_cylinder: volume["seventh"]["nativeCylinder"]
      },
      stringing:
        Enum.map(
          [zero, blank, first, first_there, first_bent, continuation, replaced, cleared],
          snapshot
        ),
      road: %{
        at_rest: measures.(r0),
        first_held: measures.(r_first),
        elected_before_stringing: measures.(r_prepared),
        first_elected: measures.(r_first_there),
        first_with_elected_interpolation: measures.(r_bent),
        peak_signed_addressed_offset: peak,
        signed_offsets: offsets
      },
      pan_source: %{
        top: signed.(pan_source),
        local_from_seat: pan_local_from_seat,
        local_span: pan_delta_local,
        station: signed.([3.18, 1.04, -3.02]),
        valve: signed.([3.18, 1.19, -3.02]),
        native_comparison: ClaspedSections.seat_pan([3.18, 1.19, -3.02], "A")
      },
      controls: %{
        meeting: meeting,
        reversed: reverse_result,
        wrong_depth: depth_result,
        stale: stale,
        unauthorized: unauthorized,
        replay: replay
      },
      acquisition: %{
        turn: turn["index"],
        material: turn["reciprocalSuccession"]["material"],
        revision: turn["reciprocalSuccession"]["revision"],
        preserved_in_following_draft: TheatreStanding.current_turn(later) == turn
      }
    },
    pretty: true
  )
)
