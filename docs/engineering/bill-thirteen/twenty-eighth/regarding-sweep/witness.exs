# Run with MIX_ENV=test mix run --no-start at the exact native ffc7b8de checkout.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  EmbodiedRegarding,
  FurnishingSurface,
  InauguralComingAboard,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding,
  TraversalingPurchase,
  TwoArrows
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2]

tolerance = 1.0e-9
near = fn left, right -> assert norm(sub(left, right)) < tolerance end
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
vector_b = &sub(b.(&1), b.([0, 0, 0]))
hold = "regarding-sweep-synthetic"

command = fn cards, op, params ->
  CardMotor.command(cards, :ft, op, Map.put(params, "holding", hold))
end

regard = fn cards, changes ->
  command.(
    cards,
    "ordinary_regarding",
    Map.put(changes, "occasion", FurnishingSurface.ordinary_occasion(cards))
  )
end

point = fn cards, along, pivot, address ->
  regard.(cards, %{"action" => "point", "along" => along, "address" => address, "pivot" => pivot})
end

interpolate = fn cards, index ->
  regard.(cards, %{"action" => "interpolate", "index" => index})
end

type = fn cards, text, turn ->
  command.(cards, "ordinary_text", %{"text" => text, "turn" => Integer.to_string(turn)})
end

{:ok, seated} = command.(CardMotor.initial(), "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{"direction" => 1})
{:ok, door} = command.(within, "inaugural_rooming", %{"door" => "ROOMING/01"})
[pocket_one, pocket_two] = InauguralComingAboard.pockets("ROOMING/01")

{:ok, lock} =
  InauguralComingAboard.prospect(
    "ROOMING/01",
    pocket_one["key"],
    [0, 0],
    ResponsiveApproach.initial()
  )

{:ok, zero} = command.(door, "inaugural_confirm", %{"lock" => lock})

{:ok, one} = point.(zero, 0, 25, [0, 0])
{:ok, blank} = type.(one, " ", 0)
{:ok, first} = type.(one, "G", 0)
{:ok, first_elected} = point.(first, 0, 25, [0, 0])
{:ok, half} = interpolate.(first_elected, 2)
{:ok, full} = interpolate.(half, 4)
{:ok, half_again} = interpolate.(full, 2)
{:ok, other_while_authored} = point.(half, 1, 35, [0.15, 0])
{:ok, other_ready} = point.(zero, 1, 35, [0.15, 0])
{:ok, other_fresh} = type.(other_ready, "S", 0)
{:ok, other_elected} = point.(other_fresh, 1, 35, [0.15, 0])
{:ok, other_bent} = interpolate.(other_elected, 2)
{:ok, back_without_edit} = point.(other_while_authored, -1, 25, [0, 0])

for cards <- [
      zero,
      one,
      blank,
      first,
      first_elected,
      half,
      full,
      half_again,
      other_while_authored,
      other_ready,
      other_fresh,
      other_bent,
      back_without_edit
    ] do
  assert is_nil(TheatreStanding.current_turn(cards))
end

proposal = &FurnishingSurface.ordinary_proposal/1

measure = fn cards ->
  p = proposal.(cards)
  road = FurnishingSurface.road_registration(p)
  path = road["path"]
  end_vector = sub(List.last(path), hd(path))

  %{
    revision: p["draftDigest"],
    source: road["identity"],
    registration: road["registration"],
    addresses: road["addresses"],
    bearing: p["bearing"],
    region: [p["pocket"], p["address"]],
    from: p["from"],
    text: FurnishingSurface.read(cards)["text"],
    first_head: get_in(cards, ["inaugural_coming_aboard", "firstHead"]),
    authored_interpolation: p["ordinaryInterpolation"],
    interpolation: p["control"]["interpolation"],
    developed: road["developed"],
    chord: road["chord"],
    developed_minus_chord: road["developed"] - road["chord"],
    presented: road["projection"]["presented"],
    endpoint_YT: Enum.at(end_vector, 2),
    road: road
  }
end

held = measure.(first_elected)
variance = measure.(half)
returned = measure.(full)
round_trip = measure.(half_again)
elsewhere = measure.(other_while_authored)
assert held.revision == variance.revision && variance.revision == returned.revision
assert returned.text == "G" && returned.first_head == held.first_head
assert held.road["path"] == returned.road["path"] && held.addresses == returned.addresses
assert_in_delta held.presented, returned.presented, tolerance
assert_in_delta held.developed, variance.developed, tolerance
assert_in_delta held.endpoint_YT, variance.endpoint_YT, tolerance
assert_in_delta held.presented - variance.presented, 0.06948195046056, tolerance
assert round_trip.registration == variance.registration
assert elsewhere.region != variance.region
assert elsewhere.authored_interpolation == variance.authored_interpolation
assert elsewhere.text == "G"
assert is_nil(measure.(blank).first_head)
assert measure.(back_without_edit).first_head == held.first_head
assert measure.(other_elected).region == elsewhere.region
assert measure.(other_bent).revision != variance.revision

sample = fn road, i ->
  path = road["path"]

  length =
    path
    |> Enum.take(i + 1)
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.reduce(0, fn [x, y], n -> n + norm(sub(y, x)) end)

  fraction = length / road["developed"]

  {fraction,
   AnchoredProjectioning.lettering_point(Enum.at(path, i), fraction, road["projection"])}
end

offsets =
  for i <- 0..(length(held.road["path"]) - 1) do
    {fraction, before} = sample.(held.road, i)
    {_, moved} = sample.(variance.road, i)
    {_, restored} = sample.(returned.road, i)
    near.(before, restored)
    delta = sub(moved, before)

    %{
      fraction: fraction,
      baseA: before,
      electedA: moved,
      returnedA: restored,
      deltaA: delta,
      deltaB: vector_b.(delta),
      max_return_error: norm(sub(restored, before))
    }
  end

peak = Enum.max_by(offsets, &norm(&1.deltaA))
assert norm(peak.deltaA) > 0.08

{:ok, elected} = command.(full, "ordinary_square", %{"index" => 3})
token = FurnishingSurface.token(elected, proposal.(elected))

assert {:error, unauthorized} =
         CardMotor.command(elected, :tf, "surface_open", %{"token" => token, "holding" => hold})

{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
receipt = turn["reciprocalSuccession"]
assert receipt["revision"] == returned.revision

{:ok, acquired_view_one} = point.(acquired, 0, 25, [0, 0])
{:ok, acquired_view_two} = point.(acquired_view_one, 1, 35, [0.15, 0])
{:ok, acquired_return} = point.(acquired_view_two, -1, 25, [0, 0])
{:ok, next_text} = type.(acquired_view_two, "S", 1)
# Typing changes which old revisions match; re-elect the distinct region on the new draft.
{:ok, next_region} = point.(next_text, 1, 35, [0.15, 0])
{:ok, next_bent} = interpolate.(next_region, 2)
{:ok, next_return} = interpolate.(next_bent, 4)

for state <- [
      acquired_view_one,
      acquired_view_two,
      acquired_return,
      next_text,
      next_region,
      next_bent,
      next_return
    ] do
  assert TheatreStanding.current_turn(state) == turn
  assert state["piece"] == acquired["piece"]
end

assert measure.(acquired_return).region == measure.(acquired_view_one).region
assert measure.(next_bent).revision == measure.(next_return).revision
assert measure.(next_return).text == "S"
assert_in_delta measure.(next_return).presented, measure.(next_region).presented, tolerance
assert measure.(next_bent).presented < measure.(next_return).presented

assert {:error, replay} = command.(acquired, "surface_open", %{"token" => token})

assert {:error, stale} =
         command.(other_bent, "ordinary_regarding", %{
           "action" => "interpolate",
           "index" => 4,
           "occasion" => FurnishingSurface.ordinary_occasion(half)
         })

assert {:error, outside_pocket} = point.(zero, 0, 30, [0.8, 0])

seat = TraversalingPurchase.medium()["seat"]
zeroeth = Bearingings.zeroeth("A")
here = ProjectioningManifold.reliable()["here"]
pan = [3.18, 1.10, -3.02]
pan_local = CardThreshold.chart(pan, seat, here["basis"])
near.(pan_local, [0.18, 0.02, 0.10])
near.(CardThreshold.resolve(pan_local, seat, here["basis"]), pan)
local_step = [0, 0, 0.15]

# Exercise actual finite native elections between the prior comparison PIVOT angles.
# These sample each bounded native receiver independently. The gap and constitutional bound identity are held.
cases = [
  {0, 25, [0, 0]},
  {0, 27.5, [-0.2, 0]},
  {0, 30, [-0.4, 0]},
  {1, 30, [0.4, 0]},
  {1, 32.5, [0.275, 0]},
  {1, 35, [0.15, 0]}
]

read_election = fn cards, {along, pivot, address} ->
  {:ok, elected} = point.(cards, along, pivot, address)
  p = proposal.(elected)
  native = p["plane"]
  basis = native["basis"]
  there = native["center"]
  eye = p["opticalPurchase"]["eye"]
  light = p["opticalPurchase"]["projection"]
  optical = TwoArrows.optical_meeting(p["opticalPurchase"])
  near.(optical["point"], there)
  near.(a.(optical["charts"]["B"]["point"]), there)
  seated_local = CardThreshold.chart(seat, there, basis)
  near.(CardThreshold.resolve(seated_local, there, basis), seat)
  near.(a.(b.(seat)), seat)
  span = sub(there, seat)
  # A seated candidate pin line and the prepared screen center are independent tests.
  [_x, _y, z_in_seat] = seat
  [_dx, _dy, dz] = span
  chart_t = (-1 - z_in_seat) / dz
  chart_hit = add(seat, scale(span, chart_t))
  screen = [3, 1.10, -1]
  chart_distance = norm(sub(chart_hit, screen))
  assert chart_distance > 2

  [xt, _, up] = here["basis"]
  [x, _, z] = span
  azimuth = Bearingings.signed_angle(xt, [x, 0, z], up)
  pan_from = CardThreshold.resolve(pan_local, there, basis)
  pan_to = CardThreshold.resolve(add(pan_local, local_step), there, basis)
  from_B = b.(pan_from)
  to_B = b.(pan_to)
  near.(CardThreshold.chart(a.(to_B), there, basis), add(pan_local, local_step))
  near.(CardThreshold.chart(a.(from_B), there, basis), pan_local)
  near.(sub(to_B, from_B), vector_b.(sub(pan_to, pan_from)))
  assert_in_delta norm(sub(pan_to, pan_from)), 0.15, tolerance
  assert eye["receiving"]["inside"] && light["receiving"]["inside"]
  assert TheatreStanding.current_turn(elected) == TheatreStanding.current_turn(cards)
  assert elected["piece"] == cards["piece"]

  %{
    pivot: pivot,
    address: [p["pocket"], address],
    thereA: there,
    thereB: b.(there),
    seatA: seat,
    seatB: b.(seat),
    seated_local: seated_local,
    spanA: span,
    spanB: vector_b.(span),
    span_length: norm(span),
    seated_line_screen_plane: %{
      parameter: chart_t,
      point: chart_hit,
      distance_from_center: chart_distance,
      finite: chart_t >= 0 and chart_t <= 1
    },
    plan_azimuth: azimuth,
    bearing: optical["signedBearing"],
    eye: eye,
    light: light,
    obstruction: optical["obstruction"],
    meeting_residual: optical["inverseResidual"],
    native_closing: native["materialTowardHERE"],
    framing_basis: basis,
    panA: [pan_from, pan_to],
    panB: [from_B, to_B],
    pan_spanA: sub(pan_to, pan_from),
    pan_spanB: sub(to_B, from_B)
  }
end

# The original TURN ZERO frame and an independent same-Holding acquired sweep.
# Sample both channels from the same base state so election ordinals remain relative to ONE.
sample_zero = Enum.map(cases, &read_election.(zero, &1))
sample_acquired = Enum.map(cases, &read_election.(acquired, &1))

reference = hd(sample_zero)
assert norm(sub(List.last(reference.native_closing), seat)) > 1
assert_in_delta norm(sub(List.last(reference.native_closing), seat)), 1.4, tolerance
near.(vector_b.(reference.spanA), reference.spanB)
reflected = scale(reference.spanB, -1)
refute norm(sub(vector_b.(reference.spanA), reflected)) < tolerance
[pan_from, pan_to] = reference.panA
overspan = add(pan_from, scale(sub(pan_to, pan_from), 1.1))
refute abs(norm(sub(overspan, pan_from)) - 0.15) < tolerance

coordinates = fn pocket -> Enum.map(pocket["footprint"], &hd/1) end
x_gap = Enum.min(coordinates.(pocket_two)) - Enum.max(coordinates.(pocket_one))
assert x_gap > 1
neutral = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
pivoted = EmbodiedRegarding.read(25, "monitorPlane", nil, "A")
mid = Enum.at(sample_zero, 2)
reverse = Map.update!(mid.light, "direction", &scale(&1, -1))
depth = Map.update!(mid.light, "origin", &add(&1, [0, 0.15, 0]))
reverse_result = TwoArrows.directed_incidence(mid.eye, reverse, :ray)
depth_result = TwoArrows.directed_incidence(mid.eye, depth, :ray)
assert is_nil(reverse_result["point"]) && is_nil(depth_result["point"])

summary = fn cards -> Map.drop(measure.(cards), [:road, :addresses]) end

names =
  ~w(prepared blank first elected half full half_again other_with_same_draft other_prepared other_fresh_before_reelection other_elected other_bent back_after_regarding occupied_other next_text next_elected next_bent next_return)

states = [
  one,
  blank,
  first,
  first_elected,
  half,
  full,
  half_again,
  other_while_authored,
  other_ready,
  other_fresh,
  other_elected,
  other_bent,
  back_without_edit,
  acquired_view_two,
  next_text,
  next_region,
  next_bent,
  next_return
]

authored = Map.new(Enum.zip(names, states), fn {name, state} -> {name, summary.(state)} end)

IO.puts(
  Jason.encode!(
    %{
      baseline: "ffc7b8de71f55165f14a887bb7c3415dbc220e52",
      sight: %{
        zeroeth: zeroeth,
        neutral: neutral["eye"],
        at_25: pivoted["eye"],
        conditioned_axis: neutral["axis"],
        sacral_pivot: neutral["sacral"],
        light: neutral["light"],
        pointing_bend: [3, 1.63, -2.59]
      },
      sweep: %{
        zero: sample_zero,
        after_acquisition: sample_acquired,
        receiver_x_gap_lower_bound: x_gap,
        pan_origin: pan,
        pan_local: pan_local,
        pan_step_local: local_step
      },
      regional: authored,
      reciprocal: %{
        offsets: offsets,
        peak: peak,
        identical_sample_positions_on_return: true,
        source_points_held: true,
        same_revision: returned.revision,
        presentation_delta: variance.presented - held.presented
      },
      authority: %{
        turn: turn["index"],
        material: receipt["material"],
        revision: receipt["revision"],
        holding: hold,
        exact_turn_held: true,
        authored_turn_zero_restep_count: 1,
        prepared_seated_screen_A: [3, 1.10, -1],
        unvanishing_A: [3, 6.13, 1.50]
      },
      controls: %{
        outside_native_footprint: outside_pocket,
        stale: stale,
        unauthorized: unauthorized,
        replay: replay,
        reversed: reverse_result,
        shifted_depth: depth_result,
        wrong_pin_native_gap: 1.4,
        wrong_local_span: norm(sub(overspan, pan_from)),
        reversed_reciprocal_error: norm(sub(vector_b.(reference.spanA), reflected))
      }
    },
    pretty: true
  )
)
