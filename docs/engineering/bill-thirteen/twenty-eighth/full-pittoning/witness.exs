# Run at exact b7626d3 with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  ProjectioningManifold,
  TheatreStanding,
  TraversalingPurchase,
  TwoArrows
}

alias PublicSituationMachineTurnZero.Workshop.{LayeringZero, OpeningSliceProjection, SnailBody}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

eps = 1.0e-9
near = fn a, b -> assert norm(sub(a, b)) < eps end

signed = fn a ->
  b = CardRelationings.point(a, "B")
  near.(CardRelationings.native_point(b, "B"), a)
  %{a: a, b: b}
end

world = Computatorium.native_world()
medium = TraversalingPurchase.medium()
seat = medium["seat"]
pin = medium["sacral"]
[[xl, yl, zr], [xr, yf, zf]] = world["stock"]["cb:seat"]["bounds"]
span = sub([3, yf, zr], [3, yf, zf])
pin_from_pan = add([3, yf, zf], scale(span, 0.75))
near.(pin, pin_from_pan)

atlas =
  "docs/architecture/inspectioning/machine-atlas/third/measurements.json"
  |> File.read!()
  |> Jason.decode!()

cushion_bounds = get_in(atlas, ["reinspection", "staging", "cushion"])

[[cx0, cy0, cz0], [cx1, _cy1, cz1]] = cushion_bounds
cushion_trial = [3, cy0, cz1 + 0.75 * (cz0 - cz1)]
assert_in_delta norm(sub(cushion_trial, pin)), 0.005, eps

# Common FOUR HERE ordinates, with separately scoped support embeddings.
square = ProjectioningManifold.reliable()["here"]
assert square["extent"] == 4
[across, rearward, _up] = square["basis"]
near.(across, [1, 0, 0])
near.(rearward, [0, 0, -1])
local_ordinate = [0, 1, 0]
four_station = CardThreshold.resolve(local_ordinate, square["center"], square["basis"])

blend =
  for i <- 0..4 do
    t = i / 4
    size = xr - xl + t * (cx1 - cx0 - (xr - xl))
    support = [3, yf, -3]
    placed = add(support, scale(rearward, size / square["extent"]))
    near.(placed, add(pin_from_pan, scale(sub(cushion_trial, pin_from_pan), t)))
    %{comparison_weight: t, width_and_depth: size, pin: signed.(placed)}
  end

# An exact witness of the native anatomical sections, with no transfer of
# those coordinates into the newly appointed reliable Seat corners.
neutral = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
turned = EmbodiedRegarding.read(10, "monitorPlane", nil, "A")
turned_b = EmbodiedRegarding.read(10, "monitorPlane", nil, "B")
hip_xt = neutral["hips"]["left"]
hip_yt = neutral["hips"]["right"]
hip_span = norm(sub(hip_xt, hip_yt))
assert_in_delta hip_span, 0.35, eps
same_heights = Enum.map(["left", "right"], &Enum.at(turned["hips"][&1], 1))
assert Enum.uniq(same_heights) == [1.18]
near.(turned["sacral"], pin)

sections =
  Enum.zip([neutral["hipSections"], turned["hipSections"], turned_b["hipSections"]])
  |> Enum.map(fn {base, next, reverse} ->
    [a, b, c, _] = base["vertices"]
    normal = cross(sub(b, a), sub(c, a))
    [p, q, r, _] = next["vertices"]

    Enum.zip(next["vertices"], reverse["vertices"])
    |> Enum.each(fn {x, y} ->
      near.(CardRelationings.native_point(y, "B"), x)
    end)

    signed_area = norm(normal) / 2
    assert_in_delta norm(cross(sub(q, p), sub(r, p))) / 2, signed_area, eps

    %{
      source: base["materialAddress"],
      area: signed_area,
      normalA: unit(normal),
      a: base["vertices"],
      pivot10A: next["vertices"]
    }
  end)

# A conditional rigid one-pivot test: if XT and the sacrum are both held
# exactly, the axis must run through them. Its orbit cannot reach the
# prepared Crossing landmark as a body endpoint.
axis = unit(sub(hip_xt, pin))
tail = TwoArrows.held(nil)["landmark"]

orbit = fn p ->
  v = sub(p, pin)
  along = dot(v, axis)
  {along, norm(sub(v, scale(axis, along)))}
end

{ax, r} = orbit.(hip_yt)
{ax_tail, r_tail} = orbit.(tail)
assert abs(r - r_tail) > 1
tangent = cross(axis, sub(hip_yt, pin))

# Geometric comparison in the historical published OpeningSlice embedding.
# Solve analytic grid-plane intersections using the same local native helix.
[offset_x, offset_y, offset_z] = offset = OpeningSliceProjection.offset()
placed = fn t -> add(SnailBody.arc_point(t), offset) end
lo = hd(world["eight"])
p = :math.pi()
radius = OpeningSliceProjection.law().radius

roots = fn dim, level ->
  case dim do
    0 ->
      q = (level - offset_x) / radius
      if abs(q) < 1, do: [:math.acos(q), -:math.acos(q)], else: []

    1 ->
      [3 * p * (offset_y - 0.55 - level) / 1.5]

    2 ->
      q = (level - offset_z) / radius
      if abs(q) < 1, do: [:math.asin(q), p - :math.asin(q)], else: []
  end
end

address = fn point -> Enum.zip_with(point, lo, fn x, y -> floor(x - y) end) end

events =
  for dim <- 0..2,
      i <- 1..7,
      level = Enum.at(lo, dim) + i,
      root <- roots.(dim, level),
      k <- if(dim == 1, do: [0], else: -1..2),
      t = (root + 2 * p * k) / (3 * p),
      t > eps && t < 1 - eps do
    a = CageCensus.resolve(address.(placed.(t - 1.0e-7)))
    b = CageCensus.resolve(address.(placed.(t + 1.0e-7)))
    point = placed.(t)
    assert a && b && a["id"] != b["id"]
    face = Enum.find(a["faces"], &(&1["neighbor"] == b["id"]))
    opposite = Enum.find(b["faces"], &(&1["id"] == face["opposite"]))
    u = CardThreshold.chart(point, face["origin"], face["basis"])
    v = CardThreshold.chart(point, opposite["origin"], opposite["basis"])
    [x, y, z] = u
    near.(v, [x, -y, -z])
    assert abs(z) < eps && abs(x) < 0.5 && abs(y) < 0.5
    near.(CardThreshold.resolve(u, face["origin"], face["basis"]), point)
    assert_in_delta Enum.at(point, dim), level, eps
    local = SnailBody.arc_frame(t)

    %{
      t: t,
      native_developed: local.address,
      phase_degrees: 540 * t,
      interface: face["interface"],
      from: a["id"],
      toward: b["id"],
      point: signed.(point),
      from_local: u,
      toward_local: v,
      tangent: local.tangent,
      radial: local.radial,
      binormal: local.binormal
    }
  end

events = Enum.sort_by(events, & &1.t)
assert length(events) > 5 && length(Enum.uniq_by(events, & &1.t)) == length(events)

trial_volume = OpeningSliceProjection.resolve_point(0, [0.0, 0.1, -0.2])
{:ok, round_trip} = OpeningSliceProjection.inverse_point(0, trial_volume)
near.(round_trip, [0.0, 0.1, -0.2])

rail =
  "priv/floatationing/round-one-sources.json"
  |> File.read!()
  |> Jason.decode!()
  |> Map.fetch!("rail")

rail_y = Enum.map(rail, &Enum.at(&1["point"], 1))
rail_gap = Enum.at(placed.(1), 1) - Enum.max(rail_y)
assert rail_gap > 2

shell =
  LayeringZero.model().pieces |> Enum.find(&(&1.id == "snail:coil")) |> Map.fetch!(:paths) |> hd()

assert length(shell) == 145 && Enum.max(Enum.map(shell, &Enum.at(&1, 1))) == 0
vertical_line = Computatorium.vertical_rail()
assert vertical_line.direction == [0, 1, 0]
true_axis_gap = norm([offset_x - 3, 0, offset_z + 3]) - radius
assert true_axis_gap > 1

front = [3, 5.1, -1]

turn_samples =
  for index <- [72, 96] do
    fraction = index / 144
    point = placed.(fraction)

    %{
      sample: index,
      tangent: SnailBody.arc_frame(fraction).tangent,
      opening: signed.(point),
      layering: signed.(Enum.at(shell, index)),
      rises_toward_front: Enum.at(front, 1) > Enum.at(point, 1)
    }
  end

assert Enum.all?(turn_samples, & &1.rises_toward_front)

IO.puts(
  Jason.encode!(
    %{
      checkpoint: "b7626d36a3605f56e293aa49ecbb50a5939eebc4",
      seat: %{
        datum: signed.(seat),
        pan_bounds: world["stock"]["cb:seat"]["bounds"],
        four_here: square,
        normalized_three_quarters: local_ordinate,
        four_station: signed.(four_station),
        pan_factor: (xr - xl) / square["extent"],
        cushion_factor: (cx1 - cx0) / square["extent"],
        centered_support_interpolation: blend,
        cushion_trial_bounds: cushion_bounds,
        historical_anatomical: %{xt: signed.(hip_xt), yt: signed.(hip_yt), span: hip_span},
        pan_three_quarters: signed.(pin_from_pan),
        cushion_three_quarters: signed.(cushion_trial),
        pan_rear_lower_comparison: Enum.map([[xr, yl, zr], [xl, yl, zr]], signed),
        cushion_rear_lower_comparison: Enum.map([[cx1, cy0, cz0], [cx0, cy0, cz0]], signed),
        hip_thirds: sections,
        possible_fixed_xt_axis: axis,
        positive_yt_tangent_on_trial: tangent,
        tail_landmark: signed.(tail),
        hip_orbit: [ax, r],
        tail_test_orbit: [ax_tail, r_tail],
        zero: signed.(medium["zero"]),
        zero_to_seat: sub(seat, medium["zero"]),
        up_out_read: Computatorium.axes(),
        regard_eye: signed.(neutral["eye"]["origin"]),
        five: Enum.map(TheatreStanding.five_reference(), signed)
      },
      registration: %{
        opening_embedding: offset,
        cage_face_events: events,
        opening_unit_inverse: round_trip,
        flick_rail_max_y: Enum.max(rail_y),
        flick_rail_min_y: Enum.min(rail_y),
        opening_trial_rail_y_gap_lower_bound: rail_gap,
        layering_max_y: 0,
        vertical_axis_radial_gap_lower_bound: true_axis_gap,
        rail_post_addresses: vertical_line.stations,
        turn_samples: turn_samples,
        ceiling_front: signed.(front)
      }
    },
    pretty: true
  )
)
