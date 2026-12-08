# Run from exact Gobs d4c0654 with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  Bearingings,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  HarborMouthing,
  ResponsiveApproach,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.RoomToyBox

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, cross: 2, dot: 2, norm: 1, unit: 1]

eps = 1.0e-9
near = fn a, b -> assert norm(sub(a, b)) < eps end
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
b_vector = &sub(b.(&1), b.([0, 0, 0]))
radial = fn [x, _, z], [cx, _, cz] -> :math.sqrt((x - cx) ** 2 + (z - cz) ** 2) end
path_length = fn points -> Bearingings.arc(points, "A")["developed"] end

world = Computatorium.native_world()
[low, high] = world["six"]
[cx, _, cz] = midpoint = scale(add(low, high), 0.5)
[_, y0, _] = low
[_, y6, _] = high
up = [0, 1, 0]
base = [cx, y0, cz]
top = [cx, y6, cz]
near.(sub(high, low), [6, 6, 6])

ring = fn center ->
  for i <- 0..64 do
    t = i * 2 * :math.pi() / 64
    add(center, [3 * :math.cos(t), 0, 3 * :math.sin(t)])
  end
end

for center <- [base, top], point <- ring.(center) do
  assert_in_delta radial.(point, center), 3, eps
  assert Enum.all?(Enum.zip([point, low, high]), fn {p, m, n} -> p >= m - eps && p <= n + eps end)
  near.(a.(b.(point)), point)
end

survey =
  Jason.decode!(
    File.read!("docs/architecture/inspectioning/one-working-machine/composition.json")
  )

things = Map.new(survey["things"], &{&1["id"], &1})
[axle_low, axle_high] = world["stock"]["cb:square-axle"]["bounds"]
[ax, _, az] = scale(add(axle_low, axle_high), 0.5)
axle_bottom = [ax, Enum.at(axle_low, 1), az]
axle_top = [ax, Enum.at(axle_high, 1), az]
near.(axle_bottom, [3, 0, -3])
assert_in_delta Enum.at(sub(axle_high, axle_low), 0), 0.12, eps
assert_in_delta Enum.at(sub(axle_high, axle_low), 2), 0.12, eps
[axle_x_min, _, axle_z_min] = add(axle_bottom, [-3, 0, -3])
axle_center_overrun = sub([hd(low), 0, List.last(low)], [axle_x_min, 0, axle_z_min])
near.(axle_center_overrun, [1.5, 0, 0.5])
old_circle = hd(things["standing-sector-1"]["paths"])
assert_in_delta radial.(Enum.at(old_circle, 1), axle_bottom), 1.5, eps

table = Computatorium.registration().optics.finished_table
crossing = CivicInstrument.source()["cross"]["point"]
# The finite mouth authority is the CardThreshold opening, even if the atlas also illustrates it.
cage =
  PublicSituationMachineTurnZero.Architecture.RibbonSection.head(crossing, nil)["openingCenter"]

[edge | _] = hd(things["table-bore"]["paths"])
bore = norm(sub(edge, table))
assert_in_delta bore, 0.32, eps
near.(sub(b.(crossing), table), up)
near.(b_vector.([0, 0, -1]), [0, -1, 0])
near.(b_vector.(up), [0, 0, -1])
assert radial.(table, axle_bottom) > bore
assert_in_delta norm(sub(cage, crossing)), 3.007299772, eps

# Older EIGHT-region sections carry a recoverable local arc, independently
# of the exact ordinary signed Bar and of the unqualified cylindrical SEVENTH.
reference = [3, 3.6, -3]
legacy_points = world["seventh"] |> Enum.flat_map(& &1["points"]) |> Enum.dedup()
for p <- legacy_points, do: assert_in_delta(radial.(p, reference), 1.3, eps)

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
initial = ResponsiveApproach.initial()

bar =
  for station <- [-TransverseRegarding.limit(), 0, TransverseRegarding.limit()] do
    state = %{initial | bar_scan: station}
    aw = TransverseRegarding.locked_curve(Computatorium.reference(), state, proposal, "A")
    bw = TransverseRegarding.locked_curve(Computatorium.reference(), state, proposal, "B")
    Enum.zip_with(aw.approaching, bw.approaching, fn p, q -> near.(p, a.(q)) end)
    assert_in_delta aw.road.source_length, bw.road.source_length, eps

    %{
      station: station,
      a_axis: aw.axis,
      b_axis: bw.axis,
      signed_degrees: aw.degrees,
      held: aw.held,
      centerline_a: aw.approaching,
      prefix: aw.road.path,
      developed: aw.road.source_length
    }
  end

# Recover ordered R58 sections from the native ROOM constructor.
room = RoomToyBox.model(RoomToyBox.new())
ribbon = room.ribbon
collar_index = 55
collar = Enum.at(ribbon.frames, collar_index)
near.(collar.point, [3, 1.9, -1.95])

sections =
  for i <- 52..59 do
    frame = Enum.at(ribbon.frames, i)
    [p, q, r, _s] = shape = Enum.at(ribbon.geometry.sections, i)
    assert_in_delta norm(sub(q, p)), 0.12, eps
    assert_in_delta norm(sub(r, q)), 0.02, eps
    assert_in_delta norm(frame.tangent), 1, eps
    near.(cross(frame.tangent, frame.u), frame.v)
    Enum.each(shape, fn vertex -> near.(vertex, a.(b.(vertex))) end)
    %{index: i, center: frame.point, t: frame.tangent, u: frame.u, v: frame.v, vertices: shape}
  end

samples = Enum.map(sections, & &1.center)
[prior, vertex, next] = Enum.slice(samples, 2, 3)
l = norm(sub(vertex, prior))
m = norm(sub(next, vertex))
n = norm(sub(next, prior))
twice_area = norm(cross(sub(vertex, prior), sub(next, prior)))
circumradius = l * m * n / (2 * twice_area)

{harbor_source, wheel, inlet} = HarborMouthing.inlet_mark()
[cup, _] = hd(things["collar"]["paths"])

history =
  Jason.decode!(
    File.read!(Path.join(__DIR__, "../inhabitation/reservationing-harbor/history.json"))
  )

net = history["net_plane"]
net_approach = dot(collar.tangent, net["normal"])

closest =
  samples
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.with_index(52)
  |> Enum.map(fn {[p, q], i} ->
    d = sub(q, p)
    t = min(1, max(0, dot(sub(inlet, p), d) / dot(d, d)))
    point = add(p, scale(d, t))
    %{from: i, toward: i + 1, fraction: t, point: point, inlet_distance: norm(sub(inlet, point))}
  end)
  |> Enum.min_by(& &1.inlet_distance)

IO.puts(
  Jason.encode!(
    %{
      baseline: "d4c065464fc494e1a7265e148e2301e5892a4ec0",
      six: %{
        bounds: world["six"],
        center: midpoint,
        candidate_base: base,
        candidate_top: top,
        b_base: b.(base),
        b_top: b.(top),
        candidate_axis_a: up,
        candidate_axis_b: b_vector.(up),
        candidate_radius: 3,
        candidate_height: 6,
        parent_groundward_post: hd(things["groundward-column"]["paths"]),
        candidate_base_ring: ring.(base),
        candidate_top_ring: ring.(top),
        existing_zero_sector: old_circle,
        axle_centered_overrun: axle_center_overrun,
        cylinder_axis_to_axle: radial.(base, axle_bottom),
        cylinder_axis_to_table: radial.(base, table)
      },
      seventh: %{
        native_bar: bar,
        legacy_reference: reference,
        legacy_radius: 1.3,
        legacy_samples: legacy_points,
        legacy_sampled_length: path_length.(legacy_points),
        common_cage_leg_mount: nil,
        full_cylinder_geometry: nil
      },
      axle: %{
        bottom: axle_bottom,
        top: axle_top,
        bore: bore,
        stock_side: 0.12,
        centered_corner_margin: bore - 0.06 * :math.sqrt(2),
        unmounted_lateral_separation: radial.(table, axle_bottom),
        upper_to_table_rise: Enum.at(sub(table, axle_top), 1),
        axle_axis_b: b_vector.(up),
        crossing_a: crossing,
        crossing_b: b.(crossing),
        table: table,
        crossing_to_table_b: sub(table, b.(crossing)),
        crossing_normal_b: b_vector.([0, 0, -1]),
        cage: cage,
        cage_toward_cross: sub(crossing, cage),
        cage_to_cross: norm(sub(crossing, cage))
      },
      collar: %{
        source: ribbon.id,
        sections: sections,
        width: ribbon.width,
        thickness: ribbon.thickness,
        station_55: collar,
        local_turn_degrees:
          :math.acos(dot(unit(sub(vertex, prior)), unit(sub(next, vertex)))) * 180 / :math.pi(),
        local_three_sample_radius: circumradius,
        unmounted_net_normal_dot: net_approach,
        net_plane: net,
        staging_reference: cup,
        staging_separation: norm(sub(collar.point, cup)),
        inlet_source: harbor_source,
        wheel: wheel,
        inlet_a: inlet,
        inlet_b: b.(inlet),
        inlet_to_station_55: norm(sub(inlet, collar.point)),
        closest_sampled_collar_segment: closest
      }
    },
    pretty: true
  )
)
