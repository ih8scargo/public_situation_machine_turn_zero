alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  InscriptionResolution,
  NinthPerch,
  ProjectioningManifold,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.RailRecovery

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

near = fn a, b -> norm(sub(a, b)) < 1.0e-9 end
to_b = &CardRelationings.point(&1, "B")
from_b = &CardRelationings.native_point(&1, "B")
basis_b = fn axis -> sub(to_b.(axis), to_b.([0, 0, 0])) end
geometry = Computatorium.native_world()
native = ProjectioningManifold.reliable()
scene = AtRestScene.read()
thing = fn id -> Enum.find(scene.things, &(&1.id == id)) end

[_, [_, _, glass_z]] = glass = geometry["stock"]["cb:glass"]["bounds"]
[[glass_left, glass_bottom, _], [glass_right, glass_top, _]] = glass
[hinge_start, hinge_end] = native["seam"]
[x, y, _] = scale(add(hinge_start, hinge_end), 0.5)
x_axis = unit(sub(hinge_end, hinge_start))
y_axis = [0, 1, 0]
glass_normal = cross(x_axis, y_axis)
h = [x, y, glass_z]
glass_frame = [x_axis, y_axis, glass_normal]

glass_face = [
  [glass_left, glass_bottom, glass_z],
  [glass_right, glass_bottom, glass_z],
  [glass_right, glass_top, glass_z],
  [glass_left, glass_top, glass_z]
]

post = add(h, y_axis)
true = near.(CardThreshold.chart(h, h, glass_frame), [0, 0, 0])
true = near.(from_b.(to_b.(h)), h)
true = abs(norm(sub(post, h)) - 1) < 1.0e-9
chest = FurnishingSurface.chest_reference()
chest_displacement = sub(h, chest)
working_seam = Computatorium.reference().seam
false = near.(h, scale(Enum.reduce(working_seam, &add/2), 0.5))

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = body["eye"]["origin"]
sight = body["eye"]["direction"]
[one_c, one_normal] = [body["cross"], scale(sight, -1)]
hip = sub(body["hips"]["right"], body["hips"]["left"])
horizontal = unit(sub(hip, scale(one_normal, dot(hip, one_normal))))
one_basis = [horizontal, cross(one_normal, horizontal), one_normal]
one = ProjectioningManifold.square(one_c, one_basis, 1)
one_hit = ProjectioningManifold.incidence(one["corners"], eye, sight)
true = one_hit.inside and one_hit.parameter > 0
true = near.(one_hit.point, one_c)
monitor_stock = geometry["stock"]["cb:monitor"]["bounds"]
[[mx0, my0, mz0], [mx1, my1, _]] = monitor_stock
monitor = [[mx0, my0, mz0], [mx1, my0, mz0], [mx1, my1, mz0], [mx0, my1, mz0]]
screen_hit = ProjectioningManifold.incidence(monitor, eye, sight)
true = screen_hit.inside and screen_hit.parameter > one_hit.parameter

[pocket | _] = CardThreshold.source()["pockets"]
c = pocket["center"]
[u, v, n] = two_basis = pocket["basis"]
two = ProjectioningManifold.square(c, two_basis, 2)
direction = sub(c, h)
receiver_a = ProjectioningManifold.incidence(pocket["footprint"], h, direction)

receiver_b =
  ProjectioningManifold.incidence(
    Enum.map(pocket["footprint"], to_b),
    to_b.(h),
    basis_b.(direction)
  )

true = receiver_a.inside and receiver_b.inside and receiver_a.signed < 0
true = near.(from_b.(receiver_b.point), receiver_a.point)
true = abs(receiver_a.parameter - 1) < 1.0e-9
reverse_hit = ProjectioningManifold.incidence(glass_face, c, scale(direction, -1))
true = reverse_hit.inside and reverse_hit.signed > 0
true = near.(reverse_hit.point, h)
direct_miss = ProjectioningManifold.incidence(two["corners"], eye, sight)
false = direct_miss.inside
aimed_eye = EmbodiedRegarding.receiving(pocket, [0, 0], 0, "A")
false = aimed_eye["monitorThrough"]
alt = CardThreshold.resolve([0.2, 0, 0], c, two_basis)
off_receiver = ProjectioningManifold.incidence(pocket["footprint"], h, sub(alt, h))
false = off_receiver.inside

# Address correspondence. ONE supplies centered local coordinates at its actual hit.
# The mounted receiver authorizes its own finite normalized address independently.
relay = fn [s, t] ->
  one_point = CardThreshold.resolve([s, t, 0], one_c, one_basis)
  glass_point = CardThreshold.resolve([s, t, 0], h, glass_frame)
  target_point = CardThreshold.resolve([s, t, 0], c, two_basis)

  geometry_hit =
    ProjectioningManifold.incidence(
      pocket["footprint"],
      glass_point,
      sub(target_point, glass_point)
    )

  returned = CardThreshold.chart(target_point, c, two_basis)
  true = near.(CardThreshold.resolve(returned, one_c, one_basis), one_point)
  true = near.(CardThreshold.resolve(returned, h, glass_frame), glass_point)

  %{
    address: [s, t],
    one: one_point,
    glass: glass_point,
    two: target_point,
    receiving: geometry_hit,
    inverse_address: returned
  }
end

relay_examples = Enum.map([[0, 0], [0.1, -0.05], [0.2, 0]], relay)
[central, interior, rejected] = relay_examples
true = central.receiving.inside and interior.receiving.inside
false = rejected.receiving.inside

# Engineering comparison of the issued side. The conceptual relay points back into stock.
mid_glass_z = (glass_z + List.last(hd(glass))) / 2
t_at_glass_mid = (mid_glass_z - glass_z) / List.last(direction)
glass_mid = add(h, scale(direction, t_at_glass_mid))
[gx, gy, gz] = glass_mid
true = t_at_glass_mid > 0 and t_at_glass_mid < 1
true = glass_left < gx and gx < glass_right and glass_bottom < gy and gy < glass_top
true = List.last(hd(glass)) < gz and gz < glass_z

# Same registered target and material face. Only the comparative Regarding changes.
transverse_eye = add(c, scale(n, 2))
face_on = abs(dot(n, unit(sub(c, transverse_eye))))
edge_on = abs(dot(n, u))
true = abs(face_on - 1) < 1.0e-9 and edge_on < 1.0e-9

nested =
  for {label, [lo, hi]} <- Enum.map(["eight", "six"], &{&1, geometry[&1]}) do
    center = scale(add(lo, hi), 0.5)
    [_, _, split_z] = center

    {_side, area, thickness, part} =
      case label do
        "eight" -> {8, 64, 4, 256}
        "six" -> {6, 36, 3, 108}
      end

    depth_points = [List.last(lo), split_z, List.last(hi)]

    %{
      label: label,
      bounds: [lo, hi],
      center: center,
      from_here_side: [0, 0, -1],
      toward_there_axis: [0, 0, 1],
      toward_there_axis_b: basis_b.([0, 0, 1]),
      depth_points: depth_points,
      half_depth: thickness,
      face_area: area,
      half_volume: part
    }
  end

two_stations =
  for depth <- [0, 0.5, 1, 1.5, 2] do
    a = add(c, scale(n, -depth))
    b = to_b.(a)
    true = near.(from_b.(b), a)
    %{depth: depth, reciprocal_depth: 2 - depth, center_a: a, center_b: b}
  end

[zero, blocked | _] = CardThreshold.source()["bellows"]
true = zero["rayFits"] and is_nil(zero["nativeOcclusion"])
false = is_nil(blocked["nativeOcclusion"])
# A common, source-defined Bellows section cuts both fixed enclosures independently.
snapshot_cut = fn slice ->
  [_, _, z] = slice["reference"]

  for label <- ["eight", "six"] do
    [[l, b, z0], [r, t, z1]] = geometry[label]
    true = z0 < z and z < z1
    ordered = [[l, b, z], [r, b, z], [r, t, z], [l, t, z]]
    true = Enum.all?(ordered, &near.(from_b.(to_b.(&1)), &1))
    %{volume: label, a: ordered, b: Enum.map(ordered, to_b)}
  end
end

five = thing.("reciprocal-five").registration
r59 = five.reciprocal_five
[five_start, four, three] = r59
axis = unit(sub(five_start, three))
true = near.(four, add(three, axis))
true = near.(five_start, add(three, scale(axis, 1.5)))
wall = Enum.find(RailRecovery.apparatus(), &(&1.id == "RE-STEP-Wall-FOUR"))
[half_width, half_height, half_thickness] = wall.half
[wall_x, wall_y, wall_z] = wall.center
[fu, fv, fnormal] = four_basis = ProjectioningManifold.chord_basis(axis)
true = near.(fnormal, axis)
wall_source_origin = [wall_x, wall_y, wall_z + half_thickness]

wall_local_face = [
  [-half_width, -half_height, 0],
  [half_width, -half_height, 0],
  [half_width, half_height, 0],
  [-half_width, half_height, 0]
]

wall_source_face = Enum.map(wall_local_face, &add(&1, wall_source_origin))
four_surface = Enum.map(wall_local_face, &CardThreshold.resolve(&1, four, four_basis))
four_hit = ProjectioningManifold.incidence(four_surface, five_start, sub(four, five_start))
true = four_hit.inside and four_hit.signed < 0
true = abs(four_hit.parameter - 1) < 1.0e-9
true = near.(four_hit.point, four)

four_miss =
  ProjectioningManifold.incidence(
    four_surface,
    five_start,
    sub(add(four, scale(fu, 0.9)), five_start)
  )

false = four_miss.inside

for {source_point, mapped} <- Enum.zip(wall_source_face, four_surface) do
  local = CardThreshold.chart(from_b.(to_b.(mapped)), four, four_basis)
  true = near.(add(local, wall_source_origin), source_point)
end

false = five.direct_miss.through
seat_back = thing.("seat-back")
perch = NinthPerch.read()
true = perch.optics.eye.through and perch.optics.aimed_light.through

letters =
  for cage <- InscriptionResolution.curved_cages() do
    local_glyph = cage["native"]["glyph"]
    n_glyph = List.last(local_glyph["basis"])
    true = abs(norm(n_glyph) - 1) < 1.0e-9

    %{
      source: cage["source"],
      id: cage["id"],
      index: cage["index"],
      interval: cage["interval"],
      word: cage["word"],
      letter: cage["letter"],
      glyph: local_glyph
    }
  end

true = length(letters) == 25
true = Enum.map_join(letters, & &1.letter) == "THEPUBLICSITUATIONMACHINE"
[3, 6, 9, 7] = letters |> Enum.chunk_by(& &1.word) |> Enum.map(&length/1)
initial = CardMotor.initial()
nil = TheatreStanding.current_turn(initial)

IO.puts(
  Jason.encode!(
    %{
      executable: "310f4240c4fb4b4e8b41c22e0843ba175f4aeb08",
      scope:
        "Source replay and bounded proposed projection correspondence. Empty material. No mounted or physically continuous optical path claimed.",
      scene_revision: scene.geometry_revision,
      glass: %{
        source_bounds: glass,
        face: glass_face,
        head: h,
        head_b: to_b.(h),
        basis: glass_frame,
        basis_b: Enum.map(glass_frame, basis_b),
        post: [h, post],
        chest: chest,
        chest_to_glass: chest_displacement,
        working_seam: working_seam,
        reliable_edge: [hinge_start, hinge_end],
        added_issuing_extent: 0
      },
      projection: %{
        eye_from: eye,
        eye_direction: sight,
        one: one,
        one_hit: one_hit,
        monitor_hit: screen_hit,
        two: two,
        native_pocket: pocket["key"],
        glass_output: h,
        outgoing_a: [h, c],
        outgoing_b: Enum.map([h, c], to_b),
        relay_examples: relay_examples,
        stock_interior_control: glass_mid,
        direction_change_degrees: :math.acos(dot(sight, unit(direction))) * 180 / :math.pi(),
        receiving_a: receiver_a,
        receiving_b: receiver_b,
        reverse: reverse_hit,
        miss: direct_miss,
        aimed_eye_monitor_through: aimed_eye["monitorThrough"],
        separately_aimed_light: aimed_eye["projection"],
        off_receiver: off_receiver,
        edge_on_cosine: edge_on,
        transverse_cosine: face_on
      },
      recursion: %{
        fixed: nested,
        two_stations: two_stations,
        two_local_basis: [u, v, n],
        two_half_available_volumes: [4, 4],
        half_extent_slab_available_volume: 2
      },
      bellows: %{
        clear_sample: zero,
        nested_cross_sections: snapshot_cut.(zero),
        blocked_sample: blocked
      },
      five: %{
        r59: r59,
        reverse_a: Enum.reverse(r59),
        r59_b: Enum.map(r59, to_b),
        direct_ninth_miss: five.direct_miss,
        seat_back: seat_back.registration,
        four_receiving_comparison: %{
          source: wall.id,
          source_face: wall_source_face,
          selected_a_face: four_surface,
          selected_b_face: Enum.map(four_surface, to_b),
          directions: [fu, fv, fnormal],
          center_hit: four_hit,
          off_face: four_miss
        },
        mounted_ninth_faces: perch.readable,
        eighth: perch.eighth_reference,
        separate_ninth_eye_light: Map.take(perch.optics, [:eye, :aimed_light])
      },
      letters: letters,
      road: InscriptionResolution.road_identity()
    },
    pretty: true
  )
)
