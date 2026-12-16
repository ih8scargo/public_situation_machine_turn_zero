alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint, AtRestScene, BoundedStageOne, CardMotor, CardRelationings,
  ConjointZero, FurnishingSurface, HelicalNext, ResponsiveApproach, TheatreStanding
}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2, unit: 1]

holding = "isolated CR-090 prepared AT REST comparison"
cards = CardMotor.initial()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
basis = HelicalNext.reference()
phase = BoundedStageOne.phase_registration(sources)

read = fn state, chart ->
  turn = get_in(TheatreStanding.current_turn(state), ["index"]) || 0
  context = BoundedStageOne.context("cr090", scene.geometry_revision, holding, %{turn: turn}, state)
  AtRestConjoint.read(state, sources, chart, %{folder: nil, file: nil}, basis, context)
end

a = read.(cards, "A")
b = read.(cards, "B")
true = a === read.(cards, "A")
for reading <- [a, b] do
  true = reading.ray_line.closed_crossing_witness
  nil = reading.ray_line.mounted_common_pittoning
  nil = reading.ray_line.line.mounted_transfer
  nil = reading.ray_line.material_permission
  nil = reading.conjoint_zero.upper.mounted_ray_origin
  nil = reading.needle_mixing.cushion.fitted_contact
  nil = reading.needle_mixing.cushion.fitted_support
  nil = reading.collar["valve"]["matchedAttachment"]
  true = reading.needle_mixing.cushion.plan_separation > 1.31
end

roundtrip = fn points_a, points_b ->
  Enum.zip_with(points_a, points_b, fn p, q ->
    max(norm(sub(CardRelationings.point(p, "B"), q)),
        norm(sub(p, CardRelationings.native_point(q, "B"))))
  end)
  |> Enum.max()
end

origin_a = [a.ray_line.regarding.origin, a.ray_line.projectioning.origin]
origin_b = [b.ray_line.regarding.origin, b.ray_line.projectioning.origin]
true = Enum.uniq(origin_a) == origin_a
origin_inverse = roundtrip.(origin_a, origin_b)
shaft_inverse = roundtrip.(a.needle_mixing.chains.needle.path, b.needle_mixing.chains.needle.path)
xt_inverse = roundtrip.(a.collar["xtTowardYt"], b.collar["xtTowardYt"])
true = Enum.max([origin_inverse, shaft_inverse, xt_inverse]) < 1.0e-9

directed = fn [from, toward] -> unit(sub(toward, from)) end
line = directed.(a.collar["xtTowardYt"])
back = directed.(a.collar["ytToXt"])
xt = directed.(a.collar["xtToXt"])
normal = List.last(FurnishingSurface.ordinary_proposal(cards)["plane"]["basis"])
true = abs(dot(line, normal)) < 1.0e-9
true = abs(dot(line, xt)) < 1.0e-9
true = abs(dot(line, back) + 1) < 1.0e-9

# Foreign custody is intentionally supplied to the comparison function alone.
# Unchanged optical geometry must not be interpreted as a custody check.
p = a.string_regarding
foreign = %{p | source: "foreign source control", material_identity: "foreign material control"}
control = ConjointZero.ray_line(phase, foreign, "A")
true = control.regarding === a.ray_line.regarding
true = control.projectioning === a.ray_line.projectioning
"foreign material control" = control.line.material_identity
nil = control.line.mounted_transfer
nil = control.material_permission

guard = BoundedStageOne.context("cr090", scene.geometry_revision, holding, %{turn: 0}, cards)
packet =
  Map.new(guard, fn {key, value} -> {Atom.to_string(key), value} end)
  |> Map.merge(%{
    "chart" => "A", "receiver" => phase.receiver, "elected" => true, "pending" => true,
    "source" => phase.source, "action" => "opening"
  })
{:ok, %{phase: "opening-refused", opened: false}} = BoundedStageOne.read(packet, guard, %{phase: phase})
{:error, :stale_turn} = BoundedStageOne.read(Map.put(packet, "turn", -1), guard, %{phase: phase})
{:error, :stale_draft} = BoundedStageOne.read(Map.put(packet, "draft_digest", "obsolete"), guard, %{phase: phase})
{:error, :wrong_receiver} = BoundedStageOne.read(Map.put(packet, "receiver", "elsewhere"), guard, %{phase: phase})

state = ResponsiveApproach.initial()
request = %{"id" => "lower-door"}
^state = ResponsiveApproach.command(state, "advance", request)
selected = ResponsiveApproach.command(state, "elect", request)
^selected = ResponsiveApproach.command(selected, "advance", request)
locked = ResponsiveApproach.command(selected, "lock", request)
reseated = ResponsiveApproach.command(locked, "advance", request)
"re-seated" = reseated.phase
^reseated = ResponsiveApproach.command(reseated, "step", %{})

support = a.workshop_fitment.active_fitment.conjoint_investigation.support
true = support.inside_cushion_face
false = support.inside_projected_support
nil = support.actual_contact
true = support.parameter > 1

IO.puts(Jason.encode!(%{
  native_origins: a.optical_origins.native,
  closed_ray_origins_a: origin_a, closed_ray_origins_b: origin_b,
  closed_eye_hit: a.ray_line.regarding.hit.inside, closed_light_hit: a.ray_line.projectioning.hit.inside,
  inverse_residuals: %{optical: origin_inverse, historical_shaft: shaft_inverse, directed_xt: xt_inverse},
  distinct_optical_origins: Enum.uniq(origin_a) == origin_a,
  xt: xt, xt_toward_yt: line, yt_to_xt: back, receipt_normal: normal,
  signed_comparisons: %{line_vs_normal: dot(line, normal), line_vs_xt: dot(line, xt), line_vs_inverse: dot(line, back)},
  shaft_plan_separation: a.needle_mixing.cushion.plan_separation,
  trial: Map.take(support, [:point, :parameter, :support_edge_margins, :inside_cushion_face, :inside_projected_support, :actual_contact]),
  ordinary_a_return_exact: true, wrong_source_geometry_unchanged: true, wrong_source_permission: nil,
  finite_opening: "opening-refused", phase_refusals: ["stale_turn", "stale_draft", "wrong_receiver"],
  reseating: %{phase: reseated.phase, prelock_advance: "unchanged", step_probe: "unchanged"},
  mounted_ray_origin: nil, mounted_transfer: nil, mounted_common_pittoning: nil,
  fitted_contact: nil, fitted_support: nil
}))
