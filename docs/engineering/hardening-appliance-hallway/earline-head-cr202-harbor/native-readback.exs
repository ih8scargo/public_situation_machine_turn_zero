alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCornering, AtRestEmbodiedCob, AtRestScene, CardRelationings, CardThreshold,
  ClaspedSections, Computatorium, FurnishingSurface, NinthPerch, ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"83f6d13de4b16155d486600b68b6d30a748a1427" = build = String.trim(build)
prior = System.fetch_env!("EARLINE_HARBOR_ENTERING") |> File.read!() |> Jason.decode!()
^build = prior["served"]
saved = prior["same_owner_native_closure"]["a"]
stage_a = saved["stage"]["A"]
stage_b = saved["stage"]["B"]
centre = stage_a["center"]["point"]
points = stage_a["center"]["corners"]
points_b = stage_b["center"]["corners"]
[first, next, _, previous] = points
u = unit(sub(next, first))
v = unit(sub(previous, first))
normal = unit(cross(u, v))
mean = Enum.reduce(points, [0, 0, 0], &add/2) |> scale(0.25)
edges = fn p -> Enum.zip_with(p, tl(p) ++ [hd(p)], &norm(sub(&1, &2))) end
true = Enum.all?(edges.(points) ++ edges.(points_b), &(abs(&1 - 4) < 1.0e-12))
true = norm(sub(centre, mean)) < 1.0e-12 and abs(dot(u, v)) < 1.0e-12
reciprocal_points = Enum.zip_with(points, points_b, fn a, b ->
  max(norm(sub(CardRelationings.point(a, "B"), b)), norm(sub(a, CardRelationings.native_point(b, "B"))))
end)
true = Enum.max(reciprocal_points) < 1.0e-12
true = stage_a["source"] == stage_b["source"] and stage_a["acquisition"] == nil

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
input = %{"target" => "cob", "chart" => "A", "side" => "left", "pose" => "filed", "pivot" => 0}
left = AtRestEmbodiedCob.read(sources, %{}, input)
right = AtRestEmbodiedCob.read(sources, %{}, %{input | "side" => "right"})
nil = AtRestEmbodiedCob.read(sources, %{}, %{input | "target" => "center"})
nil = AtRestEmbodiedCob.read(sources, %{}, %{input | "target" => "hailing"})
receipt = stage_a["source"]["receipt"]
^left = AtRestEmbodiedCob.read(sources, %{}, Map.put(input, "receipt", receipt))

# Project the already sourced pointer endpoint onto the existing plane. The
# opposite sign and stationary CENTER are arithmetic controls, not a chosen clip.
pointing = left.receiving.via
delta = sub(pointing, centre)
tangent = sub(delta, scale(normal, dot(normal, delta)))
local = fn p ->
  delta = sub(p, centre)
  uv = [dot(delta, u), dot(delta, v)]
  %{point: p, local: uv, signed_plane: dot(delta, normal),
    inside: Enum.all?(uv, &(abs(&1) < 2)),
    inverse: norm(sub(p, CardRelationings.native_point(CardRelationings.point(p, "B"), "B")))}
end
tip_controls = Map.new([-1, 0, 1], fn s -> {Integer.to_string(s), local.(add(centre, scale(tangent, s)))} end)

monitor = ProjectioningManifold.reliable()["monitor"]["corners"]
incoming_cut = ProjectioningManifold.incidence(monitor, centre, sub(pointing, centre))
outgoing_cut = ProjectioningManifold.incidence(monitor, pointing, sub(left.receiving.toward, pointing))
true = incoming_cut.parameter > 0 and incoming_cut.parameter < 1 and not incoming_cut.inside
true = outgoing_cut.parameter < 0
perch = NinthPerch.read()
water = AtRestCornering.water_table("A")
table = perch.protected.table.center
ground = left.body.groundward
eye = left.body.eye
measures = Computatorium.measures()
unit_in = unit(sub(table, ground))
optical = unit(sub(table, eye))
ground_bounded_end = add(ground, scale(unit_in, measures.footing_here))
table_back = sub(table, scale(unit_in, measures.footing_here))
optical_end = add(table, scale(optical, measures.footing_there))
up_comparator = add(table, scale(Computatorium.axes().up, measures.footing_there))
leg = fn start, finish ->
  delta = sub(finish, start)
  signed = ClaspedSections.vector(delta, "B")
  b = [CardRelationings.point(start, "B"), CardRelationings.point(finish, "B")]
  horizontal = norm(sub(delta, scale(water.normal, dot(delta, water.normal))))
  %{a: [start, finish], b: b, delta_a: delta, delta_b: signed, length: norm(delta),
    elevation_degrees: :math.atan2(dot(delta, water.normal), horizontal) * 180 / :math.pi(),
    normal_a: dot(delta, water.normal), lateral_a: norm(sub(delta, scale(water.normal, dot(delta, water.normal)))),
    inverse: Enum.zip_with([start, finish], b, fn a, b -> norm(sub(a, CardRelationings.native_point(b, "B"))) end) |> Enum.max()}
end
water_cuts = fn start, finish -> Map.new([lower: water.lower, upper: water.upper], fn {face, stock} ->
  delta = sub(finish, start)
  t = dot(water.normal, sub(stock.plane, start)) / dot(water.normal, delta)
  point = add(start, scale(delta, t))
  centre_on_plane = add(table, scale(water.normal, dot(water.normal, sub(stock.plane, table))))
  radial = norm(sub(point, centre_on_plane))
  bore = norm(sub(hd(stock.bore), centre_on_plane))
  rim = norm(sub(hd(stock.rim), centre_on_plane))
  {face, %{parameter: t, radial: radial, bore: bore, rim: rim,
    finite_stock: t >= 0 and t <= 1 and radial >= bore and radial <= rim, point: point}}
end) end
wrist = fn read ->
  axis = read.sleeve.axis
  delta = sub(read.wrist.from, read.sleeve.exit)
  along = dot(delta, axis)
  %{from: read.wrist.from, side: read.wrist.side, pose: read.wrist.pose,
    beyond_exit: along, off_axis: norm(sub(delta, scale(axis, along))), clearance: read.wrist.sleeve_clearance,
    signed_inverse: read.wrist.inverse}
end

output = %{build: build, prior_direct_return: "d2debec80759056c0006cf321209e4e6c2a4eab1",
  harbor: %{edges_a: edges.(points), edges_b: edges.(points_b), area: 16,
    corners_a: points, corners_b: points_b, center_a: centre, center_b: stage_b["center"]["point"],
    centroid_residual: norm(sub(centre, mean)), basis_a: [u, v, normal], basis_b: Enum.map([u, v, normal], &ClaspedSections.vector(&1, "B")),
    inverse: Enum.max(reciprocal_points), native_five: FurnishingSurface.fifth_projection("A"),
    perch: Map.take(perch, [:id, :source, :origin]), structural_table: table, finished_table: water.finished,
    registered_here: Map.take(ProjectioningManifold.reliable()["here"], ~w(center basis extent)),
    own_body: Map.take(left.body, [:groundward, :zero, :seat, :sacral, :hips, :eye]),
    native_c_voice: CardThreshold.source()["paths"]["c-voice"],
    slate: Map.take(CardThreshold.source()["slate"], ~w(center monitorPlane)),
    monitor_reference_plane: hd(monitor), named_folding_to_stock_mapping: nil,
    candidate_tip_comparisons: tip_controls, candidate_tip_extent: norm(tangent),
    center_to_pointer_monitor_miss: incoming_cut, pointer_to_eye_monitor_miss: outgoing_cut,
    native_center_target_refused: true, native_hailing_target_refused: true, extra_receipt_does_not_bind_local_target: true},
  wrist_trial: %{scope: "bounded geometry. No installed Wrist relation established.",
    footing: Map.take(measures, [:footing, :footing_here, :footing_there]),
    true_groundward_to_table: leg.(ground, table), bounded_from_groundward: leg.(ground, ground_bounded_end),
    gap_after_first_bounded_leg: norm(sub(table, ground_bounded_end)),
    table_anchored_incoming: leg.(table_back, table), observed_optical_outgoing: leg.(table, optical_end),
    up_normal_comparison: leg.(table, up_comparator),
    developed_comparison: 3.0, chord: norm(sub(optical_end, table_back)),
    bend: :math.acos(dot(unit_in, optical)) * 180 / :math.pi(),
    here_leg_cuts: water_cuts.(table_back, table), optical_leg_cuts: water_cuts.(table, optical_end),
    vertical_leg_cuts: water_cuts.(table, up_comparator), left: wrist.(left), right: wrist.(right),
    archived_left_b: wrist.(AtRestEmbodiedCob.read(sources, %{}, %{input | "chart" => "B"})),
    archived_right_b: wrist.(AtRestEmbodiedCob.read(sources, %{}, %{input | "chart" => "B", "side" => "right"})),
    sleeve: left.sleeve, installed_transform: nil, agreed_dimension: nil},
  persisted_before_after: %{carried_same_authorized_center_and_private_return: saved["returned_to_issuer"],
    carried_exact_material_after_return: saved["post_return_material_cards_exact"],
    new_native_calls: "Read-only source and geometric functions. No application writer or private grant exercised."}}
File.write!(System.fetch_env!("EARLINE_HARBOR_OUTPUT"), Jason.encode!(output, pretty: true))
