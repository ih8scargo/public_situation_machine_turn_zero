alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor, AtRestScene, CardMotor, CardRelationings, CardThreshold, CivicInstrument,
  CollarRegistration, ConstitutionalAlignment, Computatorium, FurnishingSurface, NinthPerch,
  ProjectioningManifold, ResponsiveApproach
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, cross: 2, dot: 2, norm: 1, scale: 2, unit: 1]

require ExUnit.Assertions
import ExUnit.Assertions

rev = "98d4c1040a9bc1f0f9d188003b0faec6ee75e169"
read_at = fn ref, path ->
  {bytes, 0} = System.cmd("git", ["show", "#{ref}:#{path}"])
  Jason.decode!(bytes)
end
read = &read_at.(rev, &1)
p = &CardRelationings.point(&1, "B")
q = &CardRelationings.native_point(&1, "B")
v = &sub(p.(&1), p.([0, 0, 0]))
pair = fn point ->
  residual = norm(sub(q.(p.(point)), point))
  assert residual < 1.0e-12
  %{a: point, b: p.(point), inverse: residual}
end
face_basis = fn [a, b, _, d | _] ->
  u = unit(sub(b, a))
  w = unit(sub(d, a))
  [u, w, cross(u, w)]
end
center_of = fn points -> scale(Enum.reduce(points, [0, 0, 0], &add/2), 1 / length(points)) end
incidence = fn corners, origin, direction ->
  in_b = ProjectioningManifold.incidence(Enum.map(corners, p), p.(origin), v.(direction))
  in_a = ProjectioningManifold.incidence(corners, origin, direction)
  if in_a do
    assert in_a.inside == in_b.inside
    assert abs(in_a.parameter - in_b.parameter) < 1.0e-12
    assert norm(sub(in_b.point, p.(in_a.point))) < 1.0e-12
  else
    assert in_b == nil
  end
  %{a: in_a, b: in_b}
end

perch = NinthPerch.read()
two = CivicInstrument.source()["cross"]["paths"] |> hd() |> Enum.take(4)
atlas = "docs/architecture/inspectioning/one-working-machine/"
wall = read.(atlas <> "vamp-sources.json")["crossing"]
road = read.("docs/architecture/constitutional-invariants/ninth-geometry-witness.json")["road"]
r58 = read.("docs/architecture/geometry/diagrams/room-from-here-v12-witness.json")
scene = Map.new(AtRestScene.read().things, &{&1.id, &1})
harbor = AtRestHarbor.read(scene).harbor
reliable = ProjectioningManifold.reliable()
guide = reliable["guide"]["origin"]
folding = [
  {"two", "TWO Projectioning Cross", "CivicInstrument.source/cross/paths/0", two},
  {"monitor", "Monitor-centered FOUR", "Seventeenth C: monitor-FOUR-projected-HERE",
   ProjectioningManifold.square(guide, [[1, 0, 0], [0, 1, 0], [0, 0, 1]], 4)["corners"]},
  {"flat", "NINTH rectangular Flat", "NinthPerch.read/readable", perch.readable.corners},
  {"inscribed", "NINTH inscribed square", "Bill Fifteenth .74 comparison, in NinthPerch.read/readable",
   ProjectioningManifold.square(perch.origin, perch.readable.basis, 0.74)["corners"]}
]
canonical = reliable["here"]

standings =
  for {id, label, source, [a, b, corner, d] = corners} <- folding do
    basis = face_basis.(corners)
    [u, w, normal] = basis
    center = center_of.(corners)
    widths = [norm(sub(b, a)), norm(sub(d, a))]
    half = Enum.map(widths, &(&1 / 2))
    related =
      for {reference, index} <- Enum.with_index(canonical["corners"]) do
        [x, y, depth] = CardThreshold.chart(reference, canonical["center"], canonical["basis"])
        [h, k] = half
        local = [x * h / 2, y * k / 2, depth]
        result = CardThreshold.resolve(local, center, basis)
        assert norm(sub(result, Enum.at(corners, index))) < 1.0e-12
        [s, t, n] = CardThreshold.chart(result, center, basis)
        recovered = CardThreshold.resolve([s * 2 / h, t * 2 / k, n], canonical["center"], canonical["basis"])
        assert norm(sub(reference, recovered)) < 1.0e-12
        %{index: index, reference: pair.(reference), result: pair.(result)}
      end
    # Eye positions here are read-only trial positions in each inherited ordered face basis.
    offset = add(scale(normal, max(1.2, hd(widths) * 1.6)), add(scale(u, 0.24), scale(w, 0.32)))
    out_from = add(center, offset)
    in_from = sub(center, offset)
    corner_hit = incidence.(corners, out_from, sub(corner, out_from))
    center_hit = incidence.(corners, in_from, sub(center, in_from))
    assert center_hit.a.inside && !corner_hit.a.inside
    to_corner = sub(corner, center)
    inside = add(center, scale(to_corner, 0.9))
    assert incidence.(corners, out_from, sub(inside, out_from)).a.inside
    direction = sub(corner, out_from)
    %{
      id: id, label: label, source: source, basis: %{a: basis, b: Enum.map(basis, v)},
      width: hd(widths), height: List.last(widths), center: pair.(center),
      corners: Enum.map(corners, pair), transported_wedging_corners: related,
      upper_right: pair.(corner), angle: :math.atan2(List.last(widths), hd(widths)) * 180 / :math.pi(),
      route: %{
        from: %{eye: pair.(out_from), focus: pair.(center)},
        through: %{eye: pair.(out_from), focus: pair.(corner), direction: %{a: unit(direction), b: v.(unit(direction))}, hit: corner_hit},
        toward: %{eye: pair.(in_from), focus: pair.(center), direction: %{a: unit(offset), b: v.(unit(offset))}, hit: center_hit},
        return: %{eye: pair.(out_from), focus: pair.(center), restore_exact_entering_context: true}
      }
    }
  end
assert CardThreshold.source()["seam"]["tenthCorner"] == nil

cards = CardMotor.initial()
alignment = ConstitutionalAlignment.read(cards, "A")
proposal = FurnishingSurface.ordinary_proposal(cards)
collar = CollarRegistration.prospective(proposal, alignment, "A")
collar_b = CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, "B"), "B")
circuit =
  for key <- ~w(xtToXt xtTowardYt ytTowardYt ytToXt) do
    [from, toward] = collar[key]
    native_b = collar_b[key]
    assert Enum.zip_with([from, toward], native_b, &norm(sub(p.(&1), &2))) |> Enum.max() < 1.0e-12
    %{id: key, path: Enum.map([from, toward], pair), extent: norm(sub(toward, from)),
      in_pinned_wall_chart: Enum.map([from, toward], &CardThreshold.chart(&1, wall["center"], wall["basis"]))}
  end
assert Enum.at(circuit, 1).path == Enum.reverse(List.last(circuit).path)

[l, r] = Computatorium.reference().bar
[s0, s1] = Computatorium.reference().seam
pocket = hd(CardThreshold.source()["pockets"])
terminal_turn = pocket["turn"]
eye = pocket["sourceEye"]
ray = pocket["signedRay"]
zero = pocket["center"]
near = add(l, scale(sub(r, l), dot(sub(zero, l), sub(r, l)) / dot(sub(r, l), sub(r, l))))
radial = norm(sub(zero, near))
gap = norm(sub(r, l)) - 2 * radial
assert_in_delta radial, 1.1763081999326115, 1.0e-12
assert_in_delta gap, 0.047383600134777, 1.0e-12
toward_three = unit(sub(guide, zero))
delta = scale(toward_three, gap)
rooming = ResponsiveApproach.rooming("ROOMING/01")
pinned_face = wall["corners"]
native_through = incidence.(pinned_face, eye, ray)
native_from_zero = incidence.(pinned_face, zero, ray)
toward_wall = incidence.(pinned_face, zero, toward_three)
harbor_through = incidence.(harbor.four.face, eye, ray)
surveyed_door = incidence.(rooming["points"], eye, ray)
assert native_through.a.inside && native_from_zero.a.parameter < 0
assert surveyed_door.a.inside && abs(surveyed_door.a.parameter - 4.6) < 1.0e-9
assert abs(norm(delta) - gap) < 1.0e-12
assert !harbor_through.a.inside

tuple = read.("docs/architecture/geometry/diagrams/tuple-excursion-inheritance-v1.json")
six = tuple["correspondences"] |> Enum.find(&(&1["tuple_office"] == "tuple:six-return-reference"))
six = six["stand"]["point"]
ground_zero = pocket["zero"]
toward_zero = unit(sub(ground_zero, six))
axis_read = fn point ->
  distance = dot(sub(point, six), toward_zero)
  residual = norm(sub(point, add(six, scale(toward_zero, distance))))
  %{along_six_toward_zero: distance, lateral_residual: residual}
end
turn = fn incoming, outgoing, axis ->
  a = unit(incoming)
  b = unit(outgoing)
  ap = sub(a, scale(axis, dot(a, axis)))
  bp = sub(b, scale(axis, dot(b, axis)))
  turning_axis = unit(cross(a, b))
  %{
    unsigned_degrees: :math.atan2(norm(cross(a, b)), dot(a, b)) * 180 / :math.pi(),
    angle_axis: %{a: turning_axis, b: v.(turning_axis)},
    chart_signed_degrees: :math.atan2(dot(cross(ap, bp), axis), dot(ap, bp)) * 180 / :math.pi()
  }
end
path_metrics = fn points ->
  lengths = for [x, y] <- Enum.chunk_every(points, 2, 1, :discard), do: norm(sub(y, x))
  chord = norm(sub(List.last(points), hd(points)))
  %{points: Enum.map(points, pair), segments: lengths, developed: Enum.sum(lengths), chord: chord, excess: Enum.sum(lengths) - chord}
end
r58_legs = Enum.slice(r58["material_assessment"]["legs"], 61..63)
r58_points = [hd(r58_legs)["from"] | Enum.map(r58_legs, & &1["toward"])]
r58_bends = for [a, b, c] <- Enum.chunk_every(r58_points, 3, 1, :discard) do
  turn.(sub(b, a), sub(c, b), List.last(wall["basis"]))
end
quarter_source = read_at.(
  "11643b9aa1a506ec9bdd71df797140e2bce7ad56",
  "docs/engineering/hardening-appliance-hallway/view-b-remainders/geometry.json"
)
quarter_points = quarter_source["join"]["ordered"]
[tiny_tangent, medium_tangent] = quarter_source["join"]["tangentsA"]
quarters =
  for [from, toward] <- Enum.chunk_every(quarter_points, 2, 1, :discard) do
    chord = norm(sub(toward, from))
    radius = chord / :math.sqrt(2)
    %{from: pair.(from), toward: pair.(toward), chord: chord, radius: radius, developed: :math.pi() * radius / 2,
      excess: :math.pi() * radius / 2 - chord}
  end
bellows = CardThreshold.source()["bellows"]
last_bellows = List.last(bellows)
bellows_chord = norm(sub(last_bellows["reference"], hd(bellows)["reference"]))
bellows_length = 0.90 * :math.pi() / 5

# R05 plan in the ordered basis of the Seventeenth pinned FOUR. Preserve native extent.
plan = [[-3, -3, 0], [3, -3, 0], [3, 3, 0], [-3, 3, 0]]
transport = &CardThreshold.resolve(&1, wall["center"], wall["basis"])
square = Enum.map(plan, transport)
[ll, lr, ur, ul] = square
[pl, pr, pt, pu] = wall["corners"]
_ = {pr, pu}
assert norm(sub(pl, road["from"])) > 0 && norm(sub(pt, road["from"])) > 0
assert norm(sub(Enum.at(wall["corners"], 3), road["from"])) < 1.0e-12
assert norm(sub(Enum.at(wall["corners"], 1), road["toward"])) < 1.0e-12

result = %{
  exact_source: rev,
  ninth: pair.(perch.origin),
  elected_tenth_mount: nil,
  standings: standings,
  tunnel: %{
    prepared_turn_address: terminal_turn,
    wall: %{
      pinned: %{source: "Seventeenth: tuple:re-step-wall / Diagonal B", origin: pair.(wall["center"]),
        basis: %{a: wall["basis"], b: Enum.map(wall["basis"], v)}, corners: Enum.map(wall["corners"], pair),
        diagonal_b: path_metrics.([road["from"], road["toward"]]), installed_transform: nil},
      harbor: %{source: harbor.four.source_id, face: Enum.map(harbor.four.face, pair),
        structural_course: path_metrics.(harbor.r59), center_ray: harbor.four.center,
        off_face_ray: harbor.four.off_face, installed_screen: harbor.screen_mount},
      rooming_ray: %{from: pair.(eye), toward: %{a: ray, b: v.(ray)},
        stations: for(s <- [0, 1.5, 3, 4.6, pocket["limit"]], do: %{s: s, point: pair.(add(eye, scale(ray, s)))})},
      from_eye_at_pinned: native_through, from_tail_at_pinned: native_from_zero,
      from_tail_toward_three_at_pinned: toward_wall, from_eye_at_harbor: harbor_through, surveyed_door: surveyed_door
    },
    circuit: circuit,
    unfolding: %{six_perimeter: path_metrics.([ll, lr, ur, ul, ll]),
      diagonal_a: path_metrics.([ll, ur]), diagonal_b: path_metrics.([ul, lr]),
      reverse_a: path_metrics.([ur, ll]), chord: 6 * :math.sqrt(2)},
    circle_controls: %{wider_seam_radius: norm(sub(s1, s0)) / 2,
      wider_seam_circumference: :math.pi() * norm(sub(s1, s0)),
      wider_seam_circle_center: pair.(scale(add(s1, s0), 0.5)),
      chart_sampling_degrees: Enum.to_list(0..360//45),
      wider_seam_circle_in_wall_chart:
        (for degrees <- 0..360//45 do
          angle = degrees * :math.pi() / 180
          point = add(scale(add(s1, s0), 0.5),
            scale([:math.cos(angle), :math.sin(angle), 0], norm(sub(s1, s0)) / 2))
          %{a_b: pair.(point), local: CardThreshold.chart(point, wall["center"], wall["basis"])}
        end),
      radius_if_tail_distance_were_radius: radial, hypothetical_circumference: 2 * :math.pi() * radial},
    proposed_offset: %{
      tail: pair.(zero), closest: pair.(near), radial: radial, doubled: 2 * radial, bar: norm(sub(r, l)),
      extent: gap, toward_three: pair.(guide), direction: %{a: toward_three, b: v.(toward_three)},
      endpoint: pair.(add(zero, delta)), vector: %{a: delta, b: v.(delta)},
      along_pinned_wall: CardThreshold.chart(delta, [0, 0, 0], wall["basis"]),
      along_rooming_axis: dot(delta, ray),
      end_signed_wall_depth: dot(sub(add(zero, delta), wall["center"]), List.last(wall["basis"])),
      actual_terminal_incidence: nil
    },
    bend_comparisons: %{
      axis: %{zero: pair.(ground_zero), six: pair.(six), direction: %{a: toward_zero, b: v.(toward_zero)},
        length: norm(sub(ground_zero, six)), scope: "native SIX reference-arc Standing Stand to native Groundward ZERO"},
      harbor_four: axis_read.(Enum.at(harbor.r59, 1)),
      tiny_medium: quarters,
      tiny_medium_join: axis_read.(guide),
      tiny_medium_tangent_change: turn.(tiny_tangent, medium_tangent, [1, 0, 0]),
      r58: %{course: path_metrics.(r58_points), tangent_changes: r58_bends,
        aligned_comparisons: Enum.map(r58_points, axis_read)},
      bellows: %{radius: 0.90, section_side: 0.62, analytic_developed: bellows_length, chord: bellows_chord,
        excess: bellows_length - bellows_chord,
        sections: Enum.map(bellows, &%{angle: &1["angle"], center: pair.(&1["reference"]),
          corners: Enum.map(Enum.take(&1["section"], 4), pair), occlusion: &1["occlusions"]})}
    }
  }
}
IO.puts(Jason.encode!(result, pretty: true))
