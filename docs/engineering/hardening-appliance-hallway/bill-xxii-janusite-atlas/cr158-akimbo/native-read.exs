# Run from the exact Gobbs executable with MIX_ENV=test mix run --no-start --no-compile.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  AtRestOnOn,
  AtRestRestep,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  InauguralComingAboard,
  OriginatingStanding,
  ProjectioningManifold,
  ReciprocalRegistration,
  ResponsiveApproach,
  TransverseCircuit,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, dot: 2, norm: 1, scale: 2, unit: 1]

cross = fn [x, y, z], [a, b, c] -> [y * c - z * b, z * a - x * c, x * b - y * a] end
signed = fn p -> CardRelationings.point(p, "B") end
vector = fn [x, y, z] -> [x, z, -y] end
coeff = fn [x, y, z] -> [x, y - z, :math.sqrt(2) * z] end

read_course = fn a, b ->
  delta = sub(b, a)

  %{
    a: [a, b],
    b: Enum.map([a, b], signed),
    delta_a: delta,
    delta_b: vector.(delta),
    coefficients_a: coeff.(delta),
    coefficients_b_display: coeff.(vector.(delta)),
    return_a: [b, a],
    return_b: Enum.map([b, a], signed),
    return_coefficients_a: coeff.(sub(a, b)),
    return_coefficients_b_display: coeff.(vector.(sub(a, b))),
    extent: norm(delta)
  }
end

old =
  "docs/engineering/hardening-appliance-hallway/gobbs-camera-monitor-incidence/hip-sacral-verification.json"

historical = old |> File.read!() |> Jason.decode!() |> Map.fetch!("acquired")
[l, s, r] = historical["appointed_source_read"]["ordered_left_sacral_right"]
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
medium = TraversalingPurchase.medium()
[live_l, live_s, live_r] = [body["hips"]["left"], body["sacral"], body["hips"]["right"]]

true =
  Enum.all?(Enum.zip([l, s, r], [live_l, live_s, live_r]), fn {a, b} ->
    norm(sub(a, b)) < 1.0e-12
  end)

u = unit(sub(s, l))
n = unit(cross.(sub(s, l), sub(r, l)))
v = cross.(n, u)
basis = [u, v, n]
mid = scale(add(l, r), 0.5)
local = fn p -> Enum.map(basis, &dot(sub(p, s), &1)) end

initial = ResponsiveApproach.initial()
state = ResponsiveApproach.command(initial, "arrive", %{"id" => "ROOMING/01"})
room = ResponsiveApproach.rooming_section(state)

far = ResponsiveApproach.command(state, "tip-table", %{"delta" => 90})
returned = ResponsiveApproach.command(far, "tip-table", %{"delta" => -90})
true = returned == state

poses =
  for {name, angle} <- [
        {"entering", 0},
        {"pivot_trial", 12},
        {"receiving_comparison", 90},
        {"return", 0}
      ],
      into: %{} do
    pose =
      if name == "return",
        do: returned,
        else: ResponsiveApproach.command(state, "tip-table", %{"delta" => angle})

    section = ResponsiveApproach.table_section(pose, room)
    rims = ResponsiveApproach.table_boundaries(pose, room)

    {name,
     %{
       degrees: angle,
       pivot_a: section.point,
       pivot_b: signed.(section.point),
       axis_a: section.axis,
       axis_b: vector.(section.axis),
       upper_a: rims.upper,
       lower_a: rims.lower,
       upper_b: Map.new(rims.upper, fn {key, points} -> {key, Enum.map(points, signed)} end),
       lower_b: Map.new(rims.lower, fn {key, points} -> {key, Enum.map(points, signed)} end)
     }}
  end

true = poses["entering"] == poses["return"]

table = %{
  source: room.table_source,
  filed_pivot: ResponsiveApproach.source()["table"]["point"],
  room: "ROOMING/01",
  poses: poses,
  pivot_from_sacral: read_course.(s, room.table_point),
  pivot_body_local: local.(room.table_point),
  rim_12:
    read_course.(
      Enum.at(poses["entering"].upper_a.outer, 24),
      Enum.at(poses["pivot_trial"].upper_a.outer, 24)
    ),
  rim_90:
    read_course.(
      Enum.at(poses["entering"].upper_a.outer, 24),
      Enum.at(poses["receiving_comparison"].upper_a.outer, 24)
    ),
  supported_contact: nil
}

ref = Computatorium.reference()
reliable = ProjectioningManifold.reliable()
face = reliable["here"]["corners"]
eye = body["eye"]["origin"]

pairs =
  for {key, [left, right]} <- [
        {"neutral", [0, 0]},
        {"left_only", [1, 0]},
        {"right_only", [0, 1]},
        {"left_signed_inverse", [-1, 0]},
        {"right_signed_inverse", [0, -1]},
        {"both_same", [1, 1]},
        {"both_opposed", [-1, 1]}
      ],
      into: %{} do
    p = AtRestOnOn.wall_registration(ref, left, right, face, eye)

    paired =
      AtRestRestep.paired_line(
        %{
          corners: p.corners,
          prior: face,
          station: 0,
          contacts: [%{delta: left}, %{delta: right}]
        },
        %{plane: %{"corners" => face}}
      )

    {key, %{pose: p, paired: paired, courses: Enum.zip_with(face, p.corners, read_course)}}
  end

true = Enum.all?(pairs, fn {_, p} -> p.paired.elected == nil and p.paired.result == nil end)
true = pairs["left_only"].pose.registration.cuts == nil
true = pairs["right_only"].pose.registration.cuts == nil

single_edge_sweep =
  for k <- -5..5, k != 0, {office, stations} <- [{"left", [k, 0]}, {"right", [0, k]}] do
    [left, right] = stations
    %{registration: registration} = AtRestOnOn.wall_registration(ref, left, right, face, eye)
    true = registration.cuts == nil
    true = registration.residual < 1.0e-12
    %{office: office, stations: stations, registration: registration}
  end

circuit = TransverseCircuit.ordinary("A", "forward")
leg = Enum.find(circuit.legs, &(&1.id == "nozzle"))
true = is_map(leg)

controls =
  for name <- ~w(left right regard-toward-xt regard-toward-yt), into: %{} do
    {operation, args} = ResponsiveApproach.control(name, %{})
    {name, ResponsiveApproach.command(initial, operation, args).yaw}
  end

true = controls["left"] == controls["regard-toward-xt"]
true = controls["right"] == controls["regard-toward-yt"]
historical_face = historical["seventh"]["carried_corners"]
[p, q, _, t] = historical_face
historical_basis = [unit(sub(q, p)), unit(sub(t, p)), unit(cross.(sub(q, p), sub(t, p)))]
historical_center = scale(Enum.reduce(historical_face, &add/2), 0.25)

pockets = InauguralComingAboard.pockets("ROOMING/01")
[one, two] = Enum.filter(pockets, &String.starts_with?(&1["key"], "rooming:pretend/01/"))
address = [0, 0]
point_one = CardThreshold.pocket_reference(one, address, "A")["point"]
reference = CardThreshold.pocket_reference(two, address, "A")
target = reference["point"]

misses =
  for pivot <- [0, 30], into: %{} do
    aim = EmbodiedRegarding.receiving(two, address, pivot, "A")

    plan = %{
      "pocket" => two["key"],
      "address" => address,
      "plane" => %{"center" => target},
      "opticalPurchase" => aim
    }

    miss = AtRestHarbor.pretend_miss(plan, two, reference)
    true = is_map(miss)

    true =
      AtRestHarbor.pretend_miss(put_in(plan, ["plane", "center"], point_one), two, reference) ==
        nil

    {Integer.to_string(pivot),
     %{
       miss: miss,
       optical: aim,
       rays_b:
         Map.new(miss.rays, fn {name, ray} ->
           {name,
            %{
              origin: signed.(ray.origin),
              direction: vector.(ray.direction),
              hit: ray.hit && Map.update!(ray.hit, :point, signed),
              aimed: Map.update!(ray.aimed, "point", signed)
            }}
         end)
     }}
  end

true = misses["30"].miss.rays.eye.received == false
true = norm(sub(historical_center, target)) < 1.0e-12

inclined =
  Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

native_pointing = OriginatingStanding.read()["pointing"]
cards = CardMotor.initial()
true = AtRestRestep.read(cards, nil, nil).acquired == nil

checks = %{
  source: "60e0268dc2843fab088ed995dec1ce427c2c3825",
  synthetic: true,
  state_writes: 0,
  body: %{
    a: [l, s, r],
    b: Enum.map([l, s, r], signed),
    order: ["L", "S", "R"],
    hip_difference_r_to_l: read_course.(r, l),
    hip_midpoint: mid,
    midpoint_to_s: read_course.(mid, s),
    area: norm(cross.(sub(s, l), sub(r, l))) / 2,
    origin_a: s,
    origin_b: signed.(s),
    basis_a: basis,
    basis_b: Enum.map(basis, vector),
    signed_local: Enum.map([l, s, r], local),
    pivot_datum: medium["sacral"],
    camera_pose: nil
  },
  table: table,
  bar: %{
    reference: ref,
    diagnostic_origin_face: face,
    tests: pairs,
    single_edge_sweep: single_edge_sweep
  },
  pointing: %{
    originating: native_pointing,
    originating_out: then(native_pointing["outComparison"], &apply(read_course, &1)),
    viewers: controls,
    assigned_handle_endpoints: nil,
    executive_election: nil
  },
  passage: %{
    title: leg.title,
    source: leg.source,
    course: read_course.(leg.from, leg.toward),
    pocket_1_to_2: read_course.(point_one, target),
    seat_to_k: read_course.(medium["seat"], [3, 1.10, -1]),
    ground_to_k: read_course.([3, 0, -3], [3, 1.10, -1]),
    reliable_up_by: read_course.([3, 1.10, -1], [3, 2.40, -1]),
    t_amp_ground: read_course.([3, 0, -3], [3, 0, -4]),
    t_amp_inclined: read_course.([3, 1.75, -2.0875], add([3, 1.75, -2.0875], inclined["v"]))
  },
  where: %{
    filed_pocket: two["key"],
    comparison_address: address,
    target_a: target,
    target_b: signed.(target),
    finite_face_a: two["footprint"],
    finite_face_b: Enum.map(two["footprint"], signed),
    misses: misses,
    where_to_seated_eye: read_course.(target, eye),
    mark: nil
  },
  historical: %{
    file: old,
    acquired: historical,
    center_a: historical_center,
    center_b: signed.(historical_center),
    basis_a: historical_basis,
    basis_b: Enum.map(historical_basis, vector),
    corners_b: Enum.map(historical_face, signed),
    reciprocal_corner_read_a: Enum.reverse(historical_face),
    reciprocal_corner_read_b: historical_face |> Enum.reverse() |> Enum.map(signed),
    table_handle_pointing_occurrence: nil
  }
}

IO.puts(Jason.encode!(checks))
