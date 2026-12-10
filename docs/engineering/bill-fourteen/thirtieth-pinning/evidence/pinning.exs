alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CollarRegistration,
  Computatorium,
  FurnishingSurface,
  HarborMouthing,
  OriginatingStanding,
  ProjectioningManifold,
  SeamContacts,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

epsilon = 1.0e-9
near = fn a, b -> norm(sub(a, b)) < epsilon end
b = &CardRelationings.point(&1, "B")
return = &CardRelationings.native_point(&1, "B")
direction_b = fn v -> sub(b.(v), b.([0, 0, 0])) end
reliable = ProjectioningManifold.reliable()
here = reliable["here"]
toward = reliable["monitor"]
[xt, outward, up] = here["basis"]
chest = FurnishingSurface.chest_reference()
seat = get_in(OriginatingStanding.read(), ~w(charts A landmarks seatedSupport))
crossing = FurnishingSurface.writing_reference()["center"]
opening = FurnishingSurface.geometry(0).seam_center
into = scale(List.last(toward["basis"]), -1)
seat_end = add(seat, scale(into, 0.5))
transfer = sub(opening, seat_end)
pin_origin = add(seat, transfer)
true = near.(sub(pin_origin, transfer), seat)
true = near.(sub(opening, transfer), seat_end)
true = near.(return.(b.(pin_origin)), pin_origin)
true = near.(return.(b.(opening)), opening)

[first | _] = CardThreshold.source()["pockets"]
center = first["center"]
[u, v, n] = basis = first["basis"]
true = near.(cross(u, v), n)
true = near.(CardThreshold.pocket_reference(first, [0, 0], "A")["point"], center)
purchase = CardThreshold.resolve([-1, -1, 0], center, basis)
offset = sub(purchase, center)
true = near.(offset, scale(add(u, v), -1))
true = abs(norm(offset) - :math.sqrt(2)) < epsilon
true = near.(CardThreshold.chart(return.(b.(purchase)), center, basis), [-1, -1, 0])
[half_u, half_v] = first["halfSpans"]
true = half_u < 1 and half_v < 1

ordered = [[-1, -1, 0], [1, -1, 0], [1, 1, 0], [-1, 1, 0]]

corners = fn side, origin, frame ->
  Enum.map(ordered, &CardThreshold.resolve(scale(&1, side / 2), origin, frame))
end

families =
  for side <- [8, 6, 4, 2] do
    points = corners.(side, center, basis)

    for point <- points do
      true = abs(norm(sub(point, center)) - side / 2 * :math.sqrt(2)) < epsilon
      true = near.(return.(b.(point)), point)
    end

    %{
      side: side,
      centered_corner_distance: side / 2 * :math.sqrt(2),
      ordered_a_comparison: points,
      ordered_b_comparison: Enum.map(points, b)
    }
  end

rotation = fn p, pivot, axis, radians ->
  add(pivot, RoomRibbon.rotate(sub(p, pivot), axis, radians))
end

half_turn = :math.pi()
quarter_turn = half_turn / 2
tail = opening
head = add(tail, outward)
planar = [tail, add(tail, xt), add(head, xt), head]

twists =
  for {twist_axis, lift} <- [{xt, -quarter_turn}, {xt, quarter_turn}, {up, -quarter_turn}] do
    pose = fn p ->
      p |> rotation.(tail, twist_axis, half_turn) |> rotation.(tail, xt, lift)
    end

    undo = fn p ->
      p |> rotation.(tail, xt, -lift) |> rotation.(tail, twist_axis, -half_turn)
    end

    vertices = Enum.map(planar, pose)

    for {original, carried} <- Enum.zip(planar, vertices) do
      true = near.(undo.(return.(b.(carried))), original)
    end

    true = near.(pose.(tail), tail)
    final_head = pose.(head)
    original_normal = sub(pose.(add(tail, up)), tail)

    %{
      twist_axis: twist_axis,
      lift_axis: xt,
      lift_radians: lift,
      held_tail: tail,
      head: final_head,
      up_component: dot(sub(final_head, tail), up),
      final_normal: original_normal,
      final_normal_b: direction_b.(original_normal),
      vertices: vertices,
      vertices_b: Enum.map(vertices, b)
    }
  end

[raising, lowering, other_axis] = twists
true = abs(raising.up_component - 1) < epsilon
true = abs(lowering.up_component + 1) < epsilon
true = abs(other_axis.up_component - 1) < epsilon
true = dot(raising.final_normal, other_axis.final_normal) < -0.999999

cards = CardMotor.initial()
nil = TheatreStanding.current_turn(cards)
nil = HarborMouthing.read(cards, "A")["tailPinning"]
seam = Computatorium.reference().seam
contacts = SeamContacts.read(seam, "A")
1 = contacts["distinctContacts"]
proposal = FurnishingSurface.ordinary_proposal(cards)
fitting = proposal["plane"]["center"]
alignment = %{"nativePin" => here["center"]}
collar_a = CollarRegistration.prospective(proposal, alignment, "A")
collar_b = CollarRegistration.prospective(proposal, alignment, "B")

for key <- ~w(xtTowardYt ytTowardYt) do
  for {a, reciprocal} <- Enum.zip(collar_a[key], collar_b[key]) do
    true = near.(return.(reciprocal), a)
  end
end

nil = CollarRegistration.acquired([], nil, "A")
[match_origin | _] = collar_a["ytTowardYt"]
unfitted_residual = norm(sub(opening, match_origin))
true = unfitted_residual > epsilon

# A front-center mathematical interval in the elected chart, with inward normal.
inward = scale(n, -1)
rear_center = add(center, scale(inward, 2))
rear_face = corners.(2, rear_center, basis)
inside = ProjectioningManifold.incidence(rear_face, center, inward)
reverse = ProjectioningManifold.incidence(rear_face, center, scale(inward, -1))
rear_b = Enum.map(rear_face, b)
inside_b = ProjectioningManifold.incidence(rear_b, b.(center), direction_b.(inward))
true = near.(return.(b.(rear_center)), rear_center)
true = inside.inside and inside_b.inside
true = abs(inside.parameter - 2) < epsilon
true = abs(inside_b.parameter - 2) < epsilon
true = reverse.parameter < 0
monitor_ray = ProjectioningManifold.incidence(toward["corners"], center, inward)
false = monitor_ray.inside

IO.puts(
  Jason.encode!(
    %{
      candidate: "e384826060146fbc6b1d967ba479c1c58e369a52",
      scope:
        "Native readback and explicitly unmounted analytical comparisons. No material write.",
      half_pinning: %{
        seat: seat,
        seat_end: seat_end,
        translation: transfer,
        a: [pin_origin, opening],
        b: Enum.map([pin_origin, opening], b),
        direction_a: into,
        direction_b: direction_b.(into),
        raw_world_distance: norm(sub(opening, seat)),
        chest: chest,
        writing_cross: crossing,
        chest_to_cross: norm(sub(crossing, chest)),
        native_acquired_tail: nil,
        unfitted_working_opening_to_prepared_collar_start: unfitted_residual
      },
      collar: %{
        a: Map.take(collar_a, ~w(pocket xtTowardYt ytTowardYt pinning)),
        b: Map.take(collar_b, ~w(pocket xtTowardYt ytTowardYt pinning))
      },
      pocket: %{
        pocket: first["key"],
        source_turn: first["turn"],
        road: first["road"],
        elected_center: center,
        center_b: b.(center),
        basis_a: basis,
        basis_b: Enum.map(basis, direction_b),
        native_receiver_half_spans: [half_u, half_v],
        ordered_full_face: corners.(2, center, basis),
        lower_left: purchase,
        lower_left_b: b.(purchase),
        offset: offset,
        offset_b: direction_b.(offset),
        radial_extent: norm(offset),
        empty_proposal_plane_center: fitting
      },
      families: families,
      source_bounds: Map.take(Computatorium.native_world(), ~w(eight six)),
      reliable_flats: %{here: here, toward: toward, edge: reliable["seam"]},
      twist_comparisons: twists,
      tamping_comparison: %{
        origin: center,
        receiver: rear_center,
        inward: inward,
        inward_b: direction_b.(inward),
        a: inside,
        b: inside_b,
        reversed_direction: reverse,
        monitor_ray: monitor_ray
      },
      rail: %{
        stations: Computatorium.vertical_rail(),
        seam_contacts: contacts,
        collar_module: inspect(CollarRegistration)
      }
    },
    pretty: true
  )
)
