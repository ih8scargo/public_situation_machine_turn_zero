alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  HelicalNext,
  InauguralComingAboard,
  OriginatingStanding,
  ResponsiveApproach,
  SituatedCamera,
  TheatreStanding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [cross: 2, norm: 1, sub: 2]

[export_file, output] = System.argv()
export = export_file |> File.read!() |> Jason.decode!()
{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
true = build == "60e0268dc2843fab088ed995dec1ce427c2c3825"
true = build == export["build"]
cards = CardMotor.initial()
turn = TheatreStanding.current_turn(cards)
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
context = BoundedStageOne.context(build, scene.geometry_revision, "fixture", %{turn: 0}, cards)

groundward = %{
  folder: %{"id" => "synthetic-plate-root", "label" => "Synthetic Grounding Folder"},
  file: nil
}

basis = HelicalNext.reference()

distance = fn a, b -> norm(sub(a, b)) end
signed = fn p, chart -> CardRelationings.point(p, chart) end
inverse = fn p -> CardRelationings.native_point(p, "B") end
vector_b = fn v -> sub(signed.(v, "B"), signed.([0, 0, 0], "B")) end
body = OriginatingStanding.read()
landmarks = body["charts"]["A"]["landmarks"]
native_hips = Enum.map(~w(seatedLeftHip seatedSacral seatedRightHip), &landmarks[&1])
[left, sacral, right] = native_hips
hips_b = Enum.map(native_hips, &signed.(&1, "B"))
hip_inverse = Enum.zip_with(hips_b, native_hips, fn b, a -> distance.(inverse.(b), a) end)
true = Enum.max(hip_inverse) < 1.0e-12
true = abs(Enum.at(left, 1) - Enum.at(right, 1)) < 1.0e-12
hip_delta = sub(left, right)
hip_area = norm(cross(sub(left, sacral), sub(right, sacral))) / 2
true = abs(hip_area - 0.020427081) < 1.0e-9
components = fn [dx, dy, dz] -> [dx, dy - dz, :math.sqrt(2) * dz] end

plane_packet = fn packet, chart ->
  expected = export["charts"][chart]
  actual = Jason.decode!(Jason.encode!(packet.planes))
  true = actual == expected["plane_register"]

  true =
    Jason.decode!(
      Jason.encode!(Map.take(packet.state, [:build, :turn, :geometry_revision, :card]))
    ) == expected["context"]

  %{same_build: true, signed_packet_equal: true, context_equal: true}
end

plane_read =
  for chart <- ~w(A B), into: %{} do
    read = AtRestConjoint.read(cards, sources, chart, groundward, basis, context)
    {chart, plane_packet.(read.tupleship, chart)}
  end

# Exercise the two separately filed directions without turning them into furnishing controls.
pointing = body["pointing"]

candidates = [
  {"Cross-centered COB OUT", pointing["source"], pointing["outComparison"]},
  {"AR-08 seated near", pointing["inheritedPointing"]["source"],
   [pointing["inheritedPointing"]["from"], pointing["inheritedPointing"]["point"]]}
]

{_, _, [cross_origin, cross_tip]} = hd(candidates)
{_, _, [seat_origin, seat_tip]} = List.last(candidates)
true = distance.(cross_origin, seat_origin) > 2
true = distance.(cross_tip, seat_tip) > 1

read_pointing = fn {label, source, [from, toward]} ->
  first = signed.(from, "B")
  last = signed.(toward, "B")
  delta = sub(toward, from)
  true = distance.(inverse.(last), toward) < 1.0e-12
  true = distance.(inverse.(first), from) < 1.0e-12
  true = abs(norm(delta) - 0.5) < 1.0e-12

  {"#{label}",
   %{
     source: source,
     A: [from, toward],
     B: [first, last],
     B_first_return: [inverse.(last), inverse.(first)],
     delta_A: delta,
     delta_B: vector_b.(delta),
     extent: norm(delta),
     native_gauge_coefficients: components.(delta),
     native_gauge_reverse_coefficients: components.(sub(from, toward)),
     common_holding: nil,
     authorized_extension: nil
   }}
end

pointings = Map.new(candidates, read_pointing)

pockets = InauguralComingAboard.pockets(InauguralComingAboard.prepared())
addresses = [[0, 0], [0.25, -0.25]]

receivers =
  for pocket <- Enum.take(pockets, 2), into: %{} do
    readings =
      for address <- addresses do
        a = CardThreshold.pocket_reference(pocket, address, "A")
        b = CardThreshold.pocket_reference(pocket, address, "B")
        true = distance.(inverse.(b["localView"]), a["point"]) < 1.0e-10
        %{address: address, A: a["point"], B: b["localView"]}
      end

    {pocket["key"], readings}
  end

# Reversible mechanical reference in the PRETEND ROOMING placement.
approach = %{ResponsiveApproach.initial() | locality: "ROOMING/01"}
room = ResponsiveApproach.rooming_section(approach)
flat = ResponsiveApproach.table_section(approach, room)
tilted = ResponsiveApproach.command(approach, "tip-table", %{"delta" => 12})
moved = ResponsiveApproach.table_section(tilted, room)

returned =
  tilted
  |> ResponsiveApproach.command("tip-table", %{"delta" => -12})
  |> ResponsiveApproach.table_section(room)

true = moved.point == flat.point and moved.axis == flat.axis
true = moved.path != flat.path and returned == flat

# Fixture-only prepared Bar trials. Unequal edge travel has no rigid section election.
tamp = SituatedCamera.tamping_reference(cards, sources, nil)
before = SituatedCamera.tamping_comparison(tamp, "square", "A")
b_before = SituatedCamera.tamping_comparison(tamp, "square", "B")
{:ok, "tamp"} = SituatedCamera.tamping_step(tamp, "square", "away")
after_push = SituatedCamera.tamping_comparison(tamp, "tamp", "A")
b_after_push = SituatedCamera.tamping_comparison(tamp, "tamp", "B")
{:ok, "square"} = SituatedCamera.tamping_step(tamp, "tamp", "toward")
true = before == SituatedCamera.tamping_comparison(tamp, "square", "A")
{:error, push_twice} = SituatedCamera.tamping_step(tamp, "tamp", "away")
{:error, pull_beyond} = SituatedCamera.tamping_step(tamp, "square", "toward")

ref = Computatorium.reference()
corners = before.native_boundary

bar_pairs =
  for {l, r} <- [{0, 0}, {1, 0}, {0, 1}, {1, 1}, {-1, 1}, {1, -1}] do
    result =
      AtRestOnOn.wall_registration(
        Map.take(ref, [:seam, :bar]),
        l,
        r,
        corners,
        landmarks["seatedEye"]
      )

    result =
      result.registration
      |> Map.take([
        :common,
        :differential,
        :margins,
        :cuts,
        :corner_error,
        :residual,
        :width,
        :station_arrival
      ])
      |> Map.put(:stations, [l, r])

    true = result.residual < 1.0e-10
    true = result.cuts != nil == (l == r)
    true = result.width == nil and result.station_arrival == nil
    result
  end

# Compare exact ordered WHERE and a single displaced corner without electing either.
comparison = %{corners: corners, prior: corners, station: 0, contacts: [%{delta: 0}, %{delta: 1}]}
prepared = %{plane: %{"corners" => corners}, pocket: "prepared comparison", preceding: 0}
same = AtRestRestep.paired_line(comparison, prepared)

reordered =
  AtRestRestep.paired_line(%{comparison | corners: tl(corners) ++ [hd(corners)]}, prepared)

shifted =
  AtRestRestep.paired_line(
    %{comparison | corners: List.replace_at(corners, 2, Enum.at(after_push.native_boundary, 2))},
    prepared
  )

true =
  same.comparison.ordered_equal and not reordered.comparison.ordered_equal and
    not shifted.comparison.ordered_equal

true = Enum.all?([same, reordered, shifted], &is_nil(&1.result))
true = Enum.all?([same, reordered, shifted], &is_nil(&1.elected))

motor = AtRestRestep.read(cards, nil, nil)
%{prepared: nil, acquired: nil, token: nil} = motor

sweep = %{
  "token" => "synthetic fixture",
  "face" => "A",
  "from" => [300, 60],
  "toward" => [302, 120]
}

{:error, missing_lock} = AtRestRestep.sweep(nil, cards, nil, nil, sweep)

{:error, reciprocal_lock} =
  AtRestRestep.sweep(nil, cards, nil, %{token: "synthetic fixture", command: %{}}, %{
    sweep
    | "face" => "B"
  })

{:error, unbound_furnishing} =
  FurnishingSurface.command(cards, "surface_extent", %{
    "holding" => "unoccupied synthetic fixture",
    "axis" => "up",
    "pair" => "across-out",
    "value" => 0.25
  })

false = AtRestRestep.upper_sweep?([302, 120], [300, 60])
true = TheatreStanding.current_turn(cards) == turn
true = is_nil(cards["piece"])

rendered = %{
  scope: "Read-only startup-free public synthetic fixture; no session or material election",
  build: build,
  plane_register: plane_read,
  akimbo: %{
    ordered: ~w(L S R),
    A: native_hips,
    B: hips_b,
    B_first_recovery: Enum.map(hips_b, &inverse.(&1)),
    native_L_minus_R: hip_delta,
    area: hip_area,
    B_L_minus_R: vector_b.(hip_delta),
    inverse_residuals: hip_inverse,
    body_to_physical_handle: nil
  },
  pointings: pointings,
  distinct_origins_gap: distance.(cross_origin, seat_origin),
  signed_comparison_receivers: receivers,
  table: %{
    pivot_A: flat.point,
    pivot_B: signed.(flat.point, "B"),
    axis_A: flat.axis,
    axis_B: vector_b.(flat.axis),
    rim_changes: true,
    exact_pretend_return: true,
    trial_degrees: 12,
    support: nil,
    source: room.table_source
  },
  tamping: %{
    A: [before, after_push],
    B: [b_before, b_after_push],
    push_twice_refusal: push_twice,
    pull_at_start_refusal: pull_beyond
  },
  bar_candidates: bar_pairs,
  where: %{equal: same, reordered: reordered, shifted: shifted},
  controls: %{
    at_rest_acquisition: false,
    turn: (turn && turn["index"]) || 0,
    missing_lock_refusal: missing_lock,
    reciprocal_lock_refusal: reciprocal_lock,
    unbound_extent_refusal: unbound_furnishing,
    reverse_upper_sweep_accepted: false
  },
  commissioned_elections: %{
    left: %{prepared_read: true, bound_furnishing: nil},
    right: %{prepared_read: true, bound_furnishing: nil},
    simultaneous_material_furnishing: nil
  }
}

File.write!(output, Jason.encode!(rendered))
