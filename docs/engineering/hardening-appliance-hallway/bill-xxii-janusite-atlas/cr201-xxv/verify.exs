alias PublicSituationMachineTurnZero.Architecture.{AtRestEmbodiedCob, AtRestOnOn, AtRestPurchasingSurfacing, AtRestRestep, AtRestScene, AtRestTableGauge, CardRelationings, ClaspedSections, FurnishingSurface}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, scale: 2, sub: 2]

Code.require_file("lib/public_situation_machine_turn_zero/architecture/at_rest_embodied_cob.ex")
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
params = %{"target" => "cob", "chart" => "A", "side" => "left", "pose" => "filed", "pivot" => 0}
read = fn fields -> AtRestEmbodiedCob.read(sources, %{}, Map.merge(params, fields)) end
a = read.(%{})
b = read.(%{"chart" => "B"})
right = read.(%{"side" => "right", "pivot" => 9})
shifted = read.(%{"target" => "projectioning-crossing"})
true = a.target.source != shifted.target.source
true = a.sleeve.reference == shifted.sleeve.reference
true = a.sleeve.reference == b.sleeve.reference and a.sleeve.reference == right.sleeve.reference
true = a.sleeve.entry == [3.0, 1.63, -4.0] and a.sleeve.exit == [3, 1.63, -3]
true = a.sleeve.axis == [0.0, 0.0, 1.0]
true = is_nil(a.sleeve.radius) and is_nil(right.wrist.sleeve_clearance)
true = a.pointer.seam.parameter == 4.0 and not a.pointer.seam.finite
true = a.finger.extent == 1 and a.pointer.extent == 0.5
true = abs(a.comparison.chord - 1.497546619) < 1.0e-9 and right.wrist.inverse < 1.0e-9
true = a.body == right.body and a.wrist.from != right.wrist.from
true = a.receiving.source == a.target.source and a.receiving.modality == :visual_regarding
native = &CardRelationings.native_point(&1, "B")
residuals =
  for {p, q} <- [
        {a.sleeve.entry, b.sleeve.entry}, {a.sleeve.exit, b.sleeve.exit},
        {a.receiving.from, b.receiving.from}, {a.receiving.via, b.receiving.via},
        {a.receiving.toward, b.receiving.toward}, {a.target.point, b.target.point}
      ],
    do: norm(sub(p, native.(q)))
true = Enum.max(residuals) < 1.0e-9
true = norm(sub(a.receiving.body_vector, sub(a.receiving.toward, a.receiving.via))) < 1.0e-9

x = {:source_a, :geometry_r1, :receiver_r1, :own_source, :no_lock}
other = put_elem(x, 0, :source_b)
changed = put_elem(x, 2, :receiver_r2)
t = &AtRestEmbodiedCob.transition/5
ready? = &AtRestEmbodiedCob.sweep_ready?/3
held = t.(nil, "hold", nil, x, "cob")
nil = t.(held, "tap", held.handoff, x, "cob")
false = ready?.(held, x, held.handoff)
lifted = t.(held, "lift", held.handoff, x, "cob")
nil = t.(lifted, "tap", held.handoff, x, "cob")
nil = t.(lifted, "tap", lifted.handoff, other, "cob")
nil = t.(lifted, "tap", lifted.handoff, changed, "cob")
nil = t.(lifted, "tap", lifted.handoff, x, "projectioning-crossing")
ready = t.(lifted, "tap", lifted.handoff, x, "cob")
true = ready?.(ready, x, ready.handoff)
false = ready?.(ready, x, lifted.handoff)
false = ready?.(ready, other, ready.handoff)
false = ready?.(ready, changed, ready.handoff)
false = ready?.(nil, x, ready.handoff)
nil = read.(%{"target" => "invalid"})
{:error, no_lock} = AtRestRestep.sweep(nil, %{}, "personal", nil, %{
  "face" => "A", "from" => [300, 0], "toward" => [300, 54]
})
five_a = FurnishingSurface.fifth_projection("A")
five_b = FurnishingSurface.fifth_projection("B")
true = abs(norm(five_a.offset) - :math.sqrt(8)) < 1.0e-12
purchasing = AtRestPurchasingSurfacing.read(%{}, %{})
pa = purchasing.charts["A"]
pb = purchasing.charts["B"]
true = pa.from == five_a.point and norm(sub(pa.returned, pa.from)) < 1.0e-9
true = abs(norm(pa.displacement) - 0.01) < 1.0e-12
true = norm(sub(pa.toward, native.(pb.toward))) < 1.0e-9
station = ClaspedSections.seat_pan(ClaspedSections.valve().references["Station 24"], "A")["nativeStation24"]
true = abs(station["margin"] + 0.15) < 1.0e-9
true = norm(sub(five_a.point, native.(five_b.point))) < 1.0e-9
true = a.outbound.toward == five_a.point
true = is_nil(a.outbound.prepared)
bar = AtRestOnOn.instrument(sources)
true = is_nil(bar.piton.mount)
shaft_distance = fn point ->
  v = sub(point, a.sleeve.exit)
  {dot(v, a.sleeve.axis), norm(sub(v, scale(a.sleeve.axis, dot(v, a.sleeve.axis))))}
end
{axial, lateral} = shaft_distance.(a.wrist.from)
true = axial > 0 and lateral > 0
IO.puts(Jason.encode!(%{
  executable: "bed480440067100e75a2c88f15a7bc3b2b7acc23",
  scope: "Exact new producer and state transitions on copied synthetic values, with no application server or writer",
  sleeve_a: Map.delete(a.sleeve, :reference), sleeve_b: Map.delete(b.sleeve,:reference),
  sleeve_reference_shared_across_targets: true, same_reference_reciprocal: true,
  max_point_inverse_residual: Enum.max(residuals),
  screen: a.pointer.seam, comparison: a.comparison, wrist_a: a.wrist, right_a: right.wrist,
  no_lock_refusal: no_lock,
  geometric_wrist_control: %{past_sleeve_exit: axial, radial_distance_to_axis: lateral},
  five: %{a: five_a, b: five_b, purchasing_a: Map.take(pa, [:from, :toward, :returned, :direction])}, station24: station,
  bar: %{reference: bar.bar, piton: bar.piton}, gauge_reference: AtRestTableGauge.gauge(),
  receiving_a: a.receiving, receiving_b: b.receiving,
  guards: ["tap-before-lift", "held sweep", "stale handoff", "foreign scope", "changed receiver revision", "substituted target", "consumed-state replay", "unregistered target"]
}, pretty: true))
