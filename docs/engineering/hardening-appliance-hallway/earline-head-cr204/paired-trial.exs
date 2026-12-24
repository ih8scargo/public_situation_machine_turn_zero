alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCornering, AtRestEmbodiedCob, AtRestScene, CardRelationings, ClaspedSections,
  Computatorium, NinthPerch, ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"41d0ab63e94fcb0298da8241613aea6857cec0e9" = build = String.trim(revision)
root = System.fetch_env!("GOBBS_CONJOINT_SCRATCH")
read = fn name -> Path.join(root, name) |> File.read!() |> Jason.decode!() end
directed = read.("head-a-directed.json")
connected = read.("browser-done.json") |> Enum.reject(&(&1["side"] == "elector")) |> Map.new(&{&1["side"], &1})
native_witness = read.("native-result.json")
^build = native_witness["executable"]

ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
[_, _, _, _, closing] = boundary = ground["boundary"]
true = hd(boundary) == closing
edges = Enum.zip_with(boundary, tl(boundary), &norm(sub(&1, &2)))
true = Enum.all?(edges, &(abs(&1 - 4) < 1.0e-12))
table = Computatorium.registration().optics.structural_table
perch = NinthPerch.read()
optical = unit(sub(perch.optics.five_control.from, table))
up = Computatorium.axes().up
incoming = unit(sub(table, ground["center"]))
measures = Computatorium.measures()
start = sub(table, scale(incoming, measures.footing_here))
water = AtRestCornering.water_table("A")
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
parameters = %{"target" => "cob", "chart" => "A", "pose" => "filed", "pivot" => 0}

projection = fn points, from, to ->
  case ProjectioningManifold.incidence(points, from, sub(to, from)) do
    nil -> %{standing: "parallel"}
    cut -> Map.put(cut, :forward_finite, cut.inside and cut.parameter > 0 and cut.parameter < 1)
  end
end

trial = fn side, mode ->
  outgoing = %{"optical" => optical, "upstanding" => up}[mode]
  tip = add(table, scale(outgoing, measures.footing_there))
  input = directed[side]
  observed = connected[side]
  stage_a = input["stages"]["A"]
  stage_b = input["stages"]["B"]
  true = stage_a["path"] == stage_b["path"] and observed["signedAcquiredUnchanged"]
  local = AtRestEmbodiedCob.read(sources, %{}, Map.put(parameters, "side", if(side == "a", do: "left", else: "right")))

  chain = [start, table, tip]
  reciprocal = Enum.map(chain, &CardRelationings.point(&1, "B"))
  inverse = Enum.zip_with(chain, reciprocal, fn a, b -> norm(sub(a, CardRelationings.native_point(b, "B"))) end) |> Enum.max()
  [a, b, c] = chain
  [half_here, half_reserved] = [norm(sub(b, a)), norm(sub(c, b))]
  true = abs(half_here - 1.5) < 1.0e-12 and abs(half_reserved - 1.5) < 1.0e-12
  cosine = max(-1.0, min(1.0, dot(incoming, outgoing)))
  angle = :math.acos(cosine)
  chord = norm(sub(c, a))
  true = abs(chord - 3 * :math.cos(angle / 2)) < 1.0e-12
  wrist = local.wrist
  sleeve_delta = sub(wrist.from, local.sleeve.exit)
  beyond = dot(sleeve_delta, local.sleeve.axis)

  hits = Map.new([upper: water.upper, lower: water.lower], fn {name, stock} ->
    chart_center = add(table, scale(water.normal, dot(water.normal, sub(stock.plane, table))))
    bore = norm(sub(hd(stock.bore), chart_center))
    rim = norm(sub(hd(stock.rim), chart_center))
    comparisons = Enum.map([{a,b},{b,c}], fn {from, to} ->
      segment = sub(to, from)
      t = dot(water.normal, sub(stock.plane, from)) / dot(water.normal, segment)
      radial = norm(sub(add(from, scale(segment,t)), chart_center))
      %{parameter: t, radius: radial, annular_contact: t >= 0 and t <= 1 and radial >= bore and radial <= rim}
    end)
    {name, comparisons}
  end)
  surface = observed["records"]["A"]["surface"]
  from_ground = ground["center"]
  toward = surface["center"]
  raw_over_across = sub(toward, from_ground)
  [u, v, normal] = surface["basis"]
  from_toward = sub(from_ground, toward)

  %{owner: side, stage_path: stage_a["path"], turn: stage_a["turn"],
    own_origin: %{grounded: ground, elevated: stage_a["own_here"], seat: local.body.seat, sacral: local.body.sacral,
      cob: local.target, true_post_to_table: norm(sub(table, from_ground)), true_seat_to_table: norm(sub(table, local.body.seat))},
    harbor: %{center_a: toward, center_b: stage_b["center"]["point"], over_across_a: raw_over_across,
      over_across_b: ClaspedSections.vector(raw_over_across, "B"), center_span: norm(raw_over_across),
      ground_relative_to_harbor_basis: Enum.map([u,v,normal], &dot(from_toward, &1)),
      toward_here_distance: norm(sub(observed["records"]["A"]["toward"]["tip"], from_ground)),
      out_distance: norm(sub(observed["records"]["A"]["out"]["tip"], from_ground))},
    trial: %{mode: mode, a: chain, b: reciprocal, half_here: half_here, reserved_half_projectioning: half_reserved,
      incoming_axis: incoming, outgoing_axis: outgoing, signed_normal_incoming: dot(sub(b,a),up),
      signed_normal_outgoing: dot(sub(c,b),up), developed: half_here + half_reserved, chord: chord,
      bend_degrees: angle * 180 / :math.pi(), inverse: inverse, stock_faces: hits,
      finite_opening_checks: [projection.(surface["corners"], a,b), projection.(surface["corners"], b,c)],
      pretending_table_edge_binding: nil, original_ground_to_trial_start_gap: norm(sub(start, from_ground)),
      archived_wrist: %{side: wrist.side, point: wrist.from, beyond_exit: beyond,
        off_axis: norm(sub(sleeve_delta, scale(local.sleeve.axis,beyond))), clearance: wrist.sleeve_clearance},
      mounted: nil},
    reference_arc_to_course_binding: nil, dollop_binding: nil,
    carried_road: native_witness["studies"][side]["curve"] |> Map.take(~w(developed chord cuts inverse))}
end

initial = %{"a" => trial.("a", "optical"), "b" => trial.("b", "optical")}
a_moved = Map.put(initial, "a", trial.("a", "upstanding"))
b_moved = Map.put(initial, "b", trial.("b", "upstanding"))
true = initial["b"] == a_moved["b"] and initial["a"] == b_moved["a"]
true = initial["a"].own_origin == a_moved["a"].own_origin and initial["b"].own_origin == b_moved["b"].own_origin
true = initial["a"].trial.chord != a_moved["a"].trial.chord and initial["b"].trial.chord != b_moved["b"].trial.chord
true = Map.new(~w(a b), &{&1, trial.(&1, "optical")}) == initial
File.write!(Path.join(root,"paired-trial.json"), Jason.encode!(%{served: build, starting: initial,
  move_a: a_moved, move_b: b_moved, returned_exactly: true,
  scope: "Independent immutable PRETEND comparisons from the two directed synthetic owner records, no ordinary Wrist mutation."}, pretty: true))
