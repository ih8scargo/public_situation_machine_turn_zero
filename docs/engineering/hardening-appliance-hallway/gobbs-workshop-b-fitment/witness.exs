alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleSection,
  AtRestSeamAccounts,
  AtRestTableGauge,
  CardRelationings,
  InauguralComingAboard,
  ProjectioningManifold,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.{
  CoBuilding,
  CoBuildingGeometry,
  LayeringZero,
  OneCubicalDoorway,
  RailRecovery,
  RoomFromHere,
  RoomRibbon,
  RoomToyBox
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

read = fn path -> Jason.decode!(File.read!(path)) end
near = fn a, b -> true = abs(a - b) < 1.0e-8 end
sign = &CardRelationings.point(&1, "B")
vector = fn d -> sub(sign.(d), sign.([0, 0, 0])) end
angle = fn radians -> radians * 180 / :math.pi() end

v13 = RoomFromHere.model(RoomFromHere.new())
door = OneCubicalDoorway.measurements(v13)
0 = door.acquired_delta
[] = Map.fetch!(door, :selected_COB_fixed_intersections)
true = Enum.all?(door.route, &(&1.intersections == []))
true = Enum.all?(Map.values(door.offloads) |> List.flatten(), &(&1.intersections == []))
17 = length(door.route) + Enum.sum(Enum.map(door.offloads, fn {_, rows} -> length(rows) end))
false = door.paired_computers.pretend_axle_interference
[] = door.paired_computers.real_fixed_intersections
face = Map.fetch!(door.intended_material_contacts, :COB_Table_support_face)
near.(face.gap, 0.0)
near.(face.contact_area, 1.0)
true = Map.fetch!(door.intended_material_contacts, :COB_to_brace)
true = Map.fetch!(door.intended_material_contacts, :brace_to_U)
native_table = AtRestTableGauge.table()
true = native_table.structural_table == v13.doorway.table.locality
rear_surface = Map.fetch!(v13.doorway.table, :COB_appointed_surface)
rear_offset = sub(rear_surface, native_table.finished_table)

axle = AtRestAxleSection.read()
near.(axle.width, 0.12)
near.(axle.bore, 0.20)
near.((axle.bore - axle.width) / 2, door.paired_computers.axle_side_clearance)
worst_yaw = (axle.bore - axle.width * :math.sqrt(2)) / 2
near.(worst_yaw, 0.0151471862576)
near.(axle.inverse_residual, 0)

co = CoBuilding.model(CoBuilding.new())
globe = CoBuilding.selected(co, "cb:globe")
adapter = CoBuilding.selected(co, "cb:globe-adapter")
pivot = CoBuilding.selected(co, "cb:pivot-three")
false = CoBuildingGeometry.collision?(globe.geometry, adapter.geometry)
false = CoBuildingGeometry.collision?(pivot.geometry, adapter.geometry)
true = co.clearance.axle_radial_margin > 0

rail = RailRecovery.model(1)
inverse_rail = RailRecovery.model(-1)
nil = rail.source_to_gallery
25 = length(rail.letters)

true =
  Enum.map(rail.ribbon.frames, & &1.point) == Enum.map(inverse_rail.ribbon.frames, & &1.point)

true = Enum.any?(rail.collisions, &(&1.a == "Square-Axle" and &1.b == "COB-stand"))

layer = LayeringZero.model()
true = layer.seat == co.one and layer.table == co.three
8 = length(layer.opening.doors)

mix = read.("docs/architecture/inspectioning/mixing-chamber-witness.json")

mix_calculation = Map.take(mix["seventh_sixth"], ~w(gates narrow_gates reversed_incidence scope))
true = Enum.all?(mix_calculation["reversed_incidence"], &(&1 < 0))
joints = read.("docs/architecture/inspectioning/machine-atlas/third/joints-witness.json")
gauge = joints["exchange"]["gauge"]
near.(gauge["centered_margin"], 0.240)
near.(gauge["offset_plus_width_025_margin"], -0.010)

atlas_path = "docs/architecture/inspectioning/machine-atlas/third/measurements.json"
operating_path = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
atlas = read.(atlas_path)
operating = read.(operating_path)
coil = operating["assembly"]["coil"]
at_zero = Enum.at(coil, 96)
[px, _, pz] = operating["datum"]["axleFoot"]
axis = [0, 1, 0]

rotate = fn point, pivot, axis, degrees ->
  add(pivot, RoomRibbon.rotate(sub(point, pivot), axis, degrees * :math.pi() / 180))
end

pivot_line = [px, 0, pz]
eight_rooms = ResponsiveApproach.source()["doors"]
8 = length(eight_rooms)

stations =
  for j <- 0..8 do
    source = 96 - 12 * j
    point = Enum.at(coil, source)
    rise = Enum.at(point, 1) - Enum.at(at_zero, 1)
    near.(rise, j / 8)
    rise_vector = [0, rise, 0]
    posed = add(rotate.(at_zero, pivot_line, axis, j * 45), rise_vector)
    true = norm(sub(posed, point)) < 1.0e-8

    true =
      norm(sub(rotate.(sub(point, rise_vector), pivot_line, axis, -j * 45), at_zero)) < 1.0e-8

    eye = add(atlas["eye"], rise_vector)
    door_reference = Enum.at(eight_rooms, j)
    historical_room = Enum.at(atlas["reinspection"]["roomings"], j)

    %{
      ordinal: j,
      sample: source,
      point_a: point,
      point_b: sign.(point),
      rise_a: rise_vector,
      rise_b: vector.(rise_vector),
      cylinder_degrees: j * 45,
      eye_a: eye,
      eye_b: sign.(eye),
      historical_edge: if(historical_room, do: add(historical_room["edge"], rise_vector)),
      surveyed: if(door_reference, do: Map.take(door_reference, ~w(id source threshold bearing))),
      native_material_routes:
        if(door_reference,
          do: Enum.map(InauguralComingAboard.pockets(door_reference["id"]), & &1["key"])
        )
    }
  end

1 =
  Enum.count(stations, &(is_list(&1.native_material_routes) and &1.native_material_routes != []))

false = operating["route"]["actualCourseAuthorized"]
nil = operating["route"]["receipt"]

atlas_fixture =
  "docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/reciprocal-workshop/approved-seat-operative-seam-witness.json"

{raw, 0} =
  System.cmd("git", ["show", "b912c1570e34c945c1e4e6b92dd1e6887972b45a:" <> atlas_fixture])

bound = Jason.decode!(raw)["A"]
stock_min = Enum.min(Enum.map(bound["offered_vertices_B"], &hd/1))
face_max = Enum.max(Enum.map(bound["receiver_vertices_B"], &hd/1))
x_deficit = stock_min - face_max
[_, [rear_max_x, rear_max_z]] = face.support_bounds
[v13_support_max_x_b, _, _] = sign.([rear_max_x, Enum.at(rear_surface, 1), rear_max_z])
v13_overlay_gap = stock_min - v13_support_max_x_b
true = v13_overlay_gap > x_deficit
leaf = Enum.find(v13.doorway.pieces, &(&1.id == "doorway:stage-leaf"))
side_port = Enum.find(v13.doorway.pieces, &(&1.id == "doorway:receiving-side-port"))
leaf_axis_a = leaf.evidence.hinge.axis
true = leaf_axis_a == [0, 1, 0]
true = vector.(leaf_axis_a) == [0, 0, -1]
near.(x_deficit, 0.241178470)
# X projections are invariant for the tested X-axis family, independent of angle or direction.
for degrees <- [-90, -45, 0, 45, 90], point <- bound["offered_vertices_B"] do
  near.(hd(point), hd(rotate.(point, sign.([3, 2.4, -3]), [1, 0, 0], degrees)))
end

[_, [_, axle_top, _]] = axle.stock["bounds"]
center = fn theta -> rotate.([4.5, 4, -2.5], [3, 2.4, -3], [1, 0, 0], theta) end
bottom = fn theta -> Enum.at(center.(theta), 1) - 2 end

contact =
  Enum.reduce(1..60, {0.0, 90.0}, fn _, {lo, hi} ->
    mid = (lo + hi) / 2
    if bottom.(mid) > axle_top, do: {mid, hi}, else: {lo, mid}
  end)
  |> elem(1)

near.(contact, 53.8537648883)
bore_drift = Enum.at(sub(center.(contact), center.(0)), 2)
near.(bore_drift, 1.086946754)
near.(bottom.(90), -0.10)

seam = AtRestSeamAccounts.local_roots("B", 0, %{}, nil)
nil = seam.optics.common_forward_light
nil = seam.road_and_gauge.realized_arrival
nil = seam.receiving.accepted_interval

IO.puts(
  Jason.encode!(
    %{
      v13: %{
        contacts: door.intended_material_contacts,
        aperture: door.aperture_clear_section,
        fixed_computers: door.paired_computers,
        rear_surface_a: rear_surface,
        rear_surface_b: sign.(rear_surface),
        rear_to_finished_offset_a: rear_offset,
        rear_to_finished_offset_b: vector.(rear_offset),
        tested_sweeps: 17,
        stage_leaf: %{
          id: leaf.id,
          a: leaf.evidence.hinge,
          b_origin: sign.(leaf.evidence.hinge.origin),
          b_axis: vector.(leaf_axis_a)
        },
        receiving_port: %{
          id: side_port.id,
          a: side_port.evidence,
          b_center: sign.(side_port.evidence.centre)
        },
        original_support_overlay_gap_x_b: v13_overlay_gap,
        acquired: door.acquired_delta
      },
      co_building: %{
        adapter: adapter.id,
        part: Map.take(adapter, [:id, :evidence, :revision]),
        clearance: co.clearance,
        globe_conflict: false,
        pivot_conflict: false
      },
      rail_recovery: %{
        letters: length(rail.letters),
        source: rail.source,
        source_to_gallery: rail.source_to_gallery,
        support:
          Map.take(rail.ribbon, [
            :support_half_width_candidate,
            :support_depth_candidate,
            :clearance
          ]),
        collisions: rail.collisions
      },
      mixing: %{ordered_gauge: gauge, independent_seventh_sixth: mix_calculation},
      layering_zero: %{seat: layer.seat, table: layer.table, doors: length(layer.opening.doors)},
      axle: %{
        read: axle,
        aligned_clearance: door.paired_computers.axle_side_clearance,
        worst_yaw_clearance: worst_yaw,
        carried_copy_drift: bore_drift,
        axle_contact_angle: contact
      },
      fitment: %{
        offered_stock_source: atlas_fixture,
        exact_stock_min_x_b: stock_min,
        exact_face_max_x_b: face_max,
        x_preserving_roll_gap: x_deficit,
        contacts_on_upright_carriage: bound["contacts"],
        bottom_at_90: bottom.(90),
        local_roots_b: seam
      },
      stationing: %{
        operating_source: operating_path,
        atlas_source: atlas_path,
        pivot_a: pivot_line,
        pivot_b: sign.(pivot_line),
        axis_a: axis,
        axis_b: vector.(axis),
        issued_stations: Enum.take(stations, 8),
        historical_level_closure: List.last(stations),
        phase: "historical appointed baseline; discrete mounting and material consequence held"
      },
      fixed_seam: ProjectioningManifold.reliable()["seam"]
    },
    pretty: true
  )
)
