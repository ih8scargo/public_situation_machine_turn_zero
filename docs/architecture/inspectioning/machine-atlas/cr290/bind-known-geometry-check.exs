# Run on the exact ordinary checkout. Emits public source and prepared/refusal witnesses only.
# MIX_ENV=test mix run --no-start this_file output.json
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestAxleRegarding,
  AtRestCenterThrough,
  AtRestFiveAttachment,
  AtRestGroundwardIncidence,
  AtRestNettingSweep,
  AtRestPreparedCrossing,
  AtRestRibbonRegistration,
  AtRestStationRegistration,
  AtRestTableGauge,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  GroundwardUpstanding,
  NinthPerch,
  ProjectioningManifold,
  ReciprocalRegistration,
  SeventhPivot,
  ThereHereRegard,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, dot: 2, norm: 1, scale: 2, unit: 1]

[output] = System.argv()
epsilon = 1.0e-12

require_close = fn name, observed, expected ->
  if abs(observed - expected) > epsilon, do: raise("#{name} residual exceeds #{epsilon}")
end

witness = System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim()

shared =
  Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == "constitutional:HERE"))

here = CardThreshold.source()["here"]
unless here["center"] == shared["center"], do: raise("Historical HERE origins differ")
corners = Enum.take(shared["boundary"], 4)
source_center = shared["center"]
%{center: calculated_center, normal: winding} = AtRestPreparedCrossing.registration(corners)
require_close.("filed center", norm(sub(source_center, calculated_center)), 0)

square =
  Map.new(~w(A B), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    [a, b, c, d] = ordered = Enum.map(corners, sign)
    registration = AtRestPreparedCrossing.registration(ordered)
    cross = AtRestRibbonRegistration.crossing(chart)
    same_corners = Enum.zip_with(ordered, cross.corners, &norm(sub(&1, &2)))
    same_center = norm(sub(registration.center, cross.point))
    basis = ProjectioningManifold.finite_basis(ordered)
    normal = basis.normal
    edges = [sub(b, a), sub(c, b), sub(d, c), sub(a, d)]
    measures = Enum.map(edges, &norm/1)
    diagonals = [norm(sub(c, a)), norm(sub(d, b))]
    Enum.each(measures, &require_close.("FOUR edge", &1, 4))
    Enum.each(diagonals, &require_close.("FOUR diagonal", &1, 4 * :math.sqrt(2)))
    require_close.("adjacent orthogonality", dot(hd(edges), Enum.at(edges, 1)), 0)
    require_close.("native shared ordered corners", Enum.max(same_corners), 0)
    require_close.("native shared center", same_center, 0)

    verify_inverse = fn point ->
      CardRelationings.native_point(point, chart) |> sign.() |> sub(point) |> norm()
    end

    {chart,
     %{
       center: registration.center,
       corners: ordered,
       basis: basis,
       sides: measures,
       diagonals: diagonals,
       adjacent_dot: dot(hd(edges), Enum.at(edges, 1)),
       winding: normal,
       common_crossing_source: cross.source,
       common_binding: cross.receipt,
       crossing_center_error: same_center,
       crossing_corner_errors: same_corners,
       inverse_errors: Enum.map(ordered ++ [registration.center], verify_inverse)
     }}
  end)

# Use the explicitly filed NEAR/FAR glass stock for the public finite test.
# The opposed winding comparison leaves the original FAR winding with its own source.
paths = CardThreshold.source()["paths"]

placed_faces = %{
  near: paths["c-pane-near"] |> hd() |> Enum.take(4),
  far: paths["c-pane-far"] |> hd() |> Enum.take(4)
}

reg_frame = fn corners ->
  %{center: center, normal: normal} = AtRestPreparedCrossing.registration(corners)
  basis = ProjectioningManifold.finite_basis(corners)
  %{center: center, basis: [basis.u, basis.v, normal]}
end

faces =
  Map.new(~w(A B), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    near = Enum.map(placed_faces.near, sign)
    far = Enum.map(placed_faces.far, sign)
    [p, q, r, s] = far
    opposed = [q, p, s, r]
    from = reg_frame.(near)
    to = reg_frame.(far)
    back = reg_frame.(opposed)

    local_transfer = fn point, a, b ->
      point |> CardThreshold.chart(a.center, a.basis) |> CardThreshold.resolve(b.center, b.basis)
    end

    directed = sub(to.center, from.center)
    outside = add(from.center, scale(hd(from.basis), 1.0))
    hit = ProjectioningManifold.finite_incidence(far, from.center, directed)
    miss = ProjectioningManifold.finite_incidence(far, outside, directed)
    reverse = ProjectioningManifold.finite_incidence(near, to.center, scale(directed, -1))
    backward = ProjectioningManifold.finite_incidence(far, from.center, scale(directed, -1))
    parallel = ProjectioningManifold.finite_incidence(far, from.center, hd(from.basis))
    unless backward.parameter < 0 && parallel == nil, do: raise("Wrong directed hit")

    unless hit.inside && reverse.inside && not miss.inside,
      do: raise("Finite glass control failed")

    # Synthetic interior point deliberately off CENTER; this checks a rigid
    # signed mate and inverse only. It is never an authorized authored Point.
    off_center = CardThreshold.resolve([0.31, -0.18, 0], from.center, from.basis)
    translated = local_transfer.(off_center, from, to)
    turned = local_transfer.(off_center, from, back)
    returned = local_transfer.(turned, back, from)
    error = norm(sub(returned, off_center))
    require_close.("opposite winding", dot(List.last(from.basis), List.last(back.basis)), -1)
    require_close.("signed prepared round trip", error, 0)
    if norm(sub(turned, back.center)) < 0.1, do: raise("The point was substituted by CENTER")
    require_close.("center-to-center distance", norm(directed), 0.009)

    # The existing ordinary reader: known finite source frames, a separate
    # opposite-face binding slot. No new assignment is made to that slot.
    frame_read =
      AtRestNettingSweep.centered(
        %{entering: from, original: back},
        %{crossing: %{corners: near}, seat: sign.([3, 1, -3])},
        %{corners: opposed}
      )

    unless frame_read.opposite_face_correspondence == nil,
      do: raise("New native binding appeared")

    {chart,
     %{
       scope: "prepared finite glass stock and an adverse control; no author or recipient",
       near: from,
       far: to,
       opposite_winding: back,
       opposite_order: [2, 1, 4, 3],
       center_hit: hit,
       finite_outside: miss,
       backward_parameter: backward.parameter,
       parallel: parallel,
       reverse_hit: reverse,
       off_center: %{
         from: off_center,
         translated: translated,
         turned: turned,
         inverse: returned,
         residual: error
       },
       native_opposite_binding: frame_read.opposite_face_correspondence,
       native_ordered_face_count: frame_read.ordered_face_references
     }}
  end)

# The ordinary finite aperture is a different producer from the two glass
# panes. Preserve its authored order, center, signed inward/outward tests.
perch = NinthPerch.read()
[near_opening, rear_opening] = Enum.map(perch.aperture, &Enum.take(&1, 4))

perch_aperture =
  Map.new(~w(A B), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    near = Enum.map(near_opening, sign)
    rear = Enum.map(rear_opening, sign)
    nf = reg_frame.(near)
    rf = reg_frame.(rear)
    towards = sub(rf.center, nf.center)
    receive = ProjectioningManifold.finite_incidence(rear, nf.center, towards)
    back = ProjectioningManifold.finite_incidence(near, rf.center, scale(towards, -1))

    unless receive.inside && back.inside,
      do: raise("Native finite Perch center comparison failed")

    {chart,
     %{
       near: %{ordered: near, frame: nf},
       rear: %{ordered: rear, frame: rf},
       directed: towards,
       inverse_direction: scale(towards, -1),
       incidence: receive,
       reciprocal_incidence: back,
       camera: sign.(Computatorium.registration().optics.invariant_camera),
       authority: "native prepared NINTH aperture; owner occurrence and support separate"
     }}
  end)

# This public test point retains its label and datum. The lack of a held Door
# forces the existing reader to return the first actual missing joint.
authored_fixture = %{
  chart: "A",
  receipt: "public-verification-operand",
  purchase_section: %{
    engaging_menting: %{
      material_point: [0.125, -0.25, 0.375],
      material_datum: %{reference: "public-verification-datum", normal: [0, 0, 1], chart: "A"},
      authored_placement: %{scope: %{}, authored_occurrence: %{"address" => 7}}
    },
    zero_i: %{}
  }
}

five_fixture =
  Map.new(~w(A B), fn chart ->
    read = AtRestFiveAttachment.door_card_read(authored_fixture, %{first_touch: nil}, chart)

    unless read.original.datum == "public-verification-datum" &&
             read.placement == nil && read.fifth_point == nil &&
             read.first_missing == :held_door_cross,
           do: raise("Changed original Door fixture guard")

    require_close.("author chart inverse", read.original.residual, 0)

    {chart,
     %{
       original: Map.take(read.original, [:point, :normal, :inverse, :residual]),
       first_missing: read.first_missing,
       placement: read.placement,
       fifth_point: read.fifth_point
     }}
  end)

legs =
  Map.new(~w(A B), fn chart ->
    ring = AtRestStationRegistration.ring(chart)
    points = Map.new(ring.stations, fn row -> {List.last(row.address), row.point} end)

    read = fn first, last ->
      path = Enum.map(first..last, &Map.fetch!(points, &1))
      deltas = Enum.zip_with(tl(path), Enum.drop(path, -1), &sub/2)

      %{
        address: ["cb:yt-pipe", first, last],
        path: path,
        inverse_order: Enum.reverse(path),
        intervals: last - first,
        degrees: (last - first) * ring.interval_degrees,
        developed: Enum.sum(Enum.map(deltas, &norm/1)),
        chord: sub(List.last(path), hd(path))
      }
    end

    {chart,
     %{
       sixth: read.(20, 24),
       seventh: read.(24, 28),
       shared_24: points[24],
       from_fixed_22_to_resting_26: sub(points[26], points[22]),
       mounted: ring.physical_join
     }}
  end)

require_close.(
  "fixed 22 to resting 26",
  legs["A"].from_fixed_22_to_resting_26 |> List.last(),
  0.9949769241492343
)

pivot = SeventhPivot.reference()

[%{eight_interference: true}, %{eight_interference: false}] =
  Enum.filter(pivot.ring_stock_trials, &(&1.angle in [6.84, 6.85]))

axes = Computatorium.axes()
ground = here["ground"]
height = TraversalingPurchase.medium()["sacral"] |> Enum.at(1)
unit_remainder = 1 - 1 / :math.sqrt(2)
bound = 1

offsets =
  for r <- [0, 0.5, bound], into: %{} do
    {to_string(r),
     %{
       run: r,
       retained: r / :math.sqrt(2),
       remainder: r * unit_remainder,
       inverse_direction: -r * unit_remainder
     }}
  end

require_close.("conditional height model", height * unit_remainder, 0.3221825406947978)

world = Computatorium.native_world()
[world_zero | _] = world["fixed"]["zero_one"]
medium = TraversalingPurchase.medium()
[foot_from, foot_to] = CardRelationings.source()["foot"]["comparison"]
[native_from, native_to] = CardRelationings.source()["foot"]["native"]
require_close.("filed FOOT unit", norm(sub(foot_to, foot_from)), 1)
require_close.("filed FOOT .90", norm(sub(native_to, native_from)), 0.90)

projection =
  Map.new(~w(A B), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    up = ClaspedSections.vector([0, 1, 0], chart)
    out = ClaspedSections.vector([0, 0, 1], chart)
    require_close.("XT ZERO projection axes", dot(up, out), 0)
    pivot_ref = sign.(world_zero)
    foot = AtRestAxleRegarding.foot_restinging(chart)
    xt_cut = foot.xt_to_xt.finite_face
    require_close.("native XT stock boundary parameter", xt_cut.incidence.parameter, 0.94)

    unless xt_cut.disposition == :boundary_not_interior && xt_cut.actual_pin == nil,
      do: raise("Boundary control was incorrectly accepted as an actual Pin")

    foot_diagonal = unit(sub(sign.(foot_to), sign.(foot_from)))
    normalized_45 = scale(add(up, out), 1 / :math.sqrt(2))
    require_close.("declared signed 45 degrees", norm(sub(normalized_45, foot_diagonal)), 0)
    candidate = add(pivot_ref, normalized_45)
    inverse = sub(candidate, normalized_45)
    require_close.("fixed-origin round trip", norm(sub(inverse, pivot_ref)), 0)
    oblique = ClaspedSections.vector(axes.out, chart)
    double_count = unit(add(up, oblique))
    false_angle = :math.acos(dot(up, double_count)) * 180 / :math.pi()
    require_close.("using oblique OUT would count the inclination twice", false_angle, 22.5)

    near_stock = perch_aperture[chart].near.ordered
    pivot_miss = ProjectioningManifold.finite_incidence(near_stock, pivot_ref, normalized_45)

    ground_miss =
      ProjectioningManifold.finite_incidence(near_stock, sign.(ground), normalized_45)

    unless not pivot_miss.inside && pivot_miss.parameter > 1 &&
             not ground_miss.inside && ground_miss.parameter > 1,
           do: raise("A comparison ray was incorrectly treated as an actual Near hit")

    required =
      %{
        near_actual: "current owner-local gallery threshold, bounded Near and directed incidence",
        down_under_originating_actual:
          "Groundward CENTER to the actual originating face with signed incidence",
        down_under_upstanding_actual:
          "reliable HERE PREPARED and separately mounted own UPSTANDING face"
      }

    {chart,
     %{
       world_xt_zero: pivot_ref,
       native_xt_course: Map.take(foot.xt_to_xt, [:source, :path, :return, :finite_face]),
       medium_zero: sign.(medium["zero"]),
       medium_sacral: sign.(medium["sacral"]),
       ring_24: legs[chart].shared_24,
       physical_shaft_registration: nil,
       upper_limit: add(pivot_ref, up),
       incidence_comparison_endpoint: candidate,
       reconstructed_pivot: inverse,
       orthonormal_up: up,
       orthonormal_out: out,
       signed_foot_45: foot_diagonal,
       normalized_forward: normalized_45,
       reciprocal_displacement: scale(normalized_45, -1),
       conditional_up: height / :math.sqrt(2),
       conditional_out: height / :math.sqrt(2),
       distinct_native_out_operand: oblique,
       erroneous_double_count_angle: false_angle,
       from_xt_zero_to_prepared_near: pivot_miss,
       from_groundward_to_prepared_near: ground_miss,
       near_prepared_reference: perch_aperture[chart].near,
       actual_requirements: required,
       actual_owner_occurrence: nil
     }}
  end)

receiving_one = %{
  appointment: bound,
  magnitude_only: true,
  scale_candidate: height,
  source_dimension: "height",
  conditional_remainder: height * unit_remainder,
  unit_remainder: unit_remainder,
  span_comparisons: offsets,
  groundward_to_historical_here: sub(source_center, ground),
  sources: %{
    xt_zero: "Computatorium.joining_lines/0 · XT TO XT · source-world.json#/fixed/zero_one/0",
    diagonal: "lawful-relationings.json#/foot/comparison",
    world_axes:
      "normalized A +Y/+Z, signed with the native chart; native Computatorium OUT kept separately"
  },
  signed_fixed_origin: projection,
  installed_scale: nil,
  installed_interpolation_law: nil
}

gauge =
  Map.new(~w(A B), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    [o, s] = AtRestTableGauge.gauge().section
    shared_parameter = 40 / 49
    reference = add(s, scale(sub(o, s), shared_parameter))
    roadside = [5.039479, 1.63, -1.331336]
    coincident = AtRestTableGauge.station_reference(sign.(reference), chart)
    adverse = AtRestTableGauge.station_reference(sign.(roadside), chart)
    reverse = AtRestTableGauge.finite_station_course([roadside, reference], chart)

    unless coincident.station_binding == nil && coincident.station_arrival == nil &&
             adverse.station_binding == nil && reverse.station_binding == nil &&
             adverse.distance > 2.6,
           do: raise("Unexpected Gauge binding")

    require_close.("reference coincidence", coincident.distance, 0)

    require_close.(
      "reference reciprocal parameter",
      coincident.control.reciprocal_parameter,
      shared_parameter
    )

    {chart,
     %{
       point_control: coincident,
       equal_parameter_miss: adverse,
       next: adverse.first_required,
       finite_course: reverse
     }}
  end)

opening = ThereHereRegard.opening()
e = opening.e
unless e.addresses == [3] && opening.mounted == nil, do: raise("Incorrect native E office")
require_close.("THE to PUBLIC shared point", opening.boundary_gap, 0)
require_close.("THE to PUBLIC tangent", opening.tangent_difference, 0)
calibration = GroundwardUpstanding.calibration()
# Detached control of the CR-288 strict threshold; no current receipt is issued.
section = %{finite: true, travel: 8.4, scores: [-4.4, -4.4, -4.4, -4.4], last_contact: 4.4}
touch = AtRestNettingSweep.sample(section, 4.39, 4.4)
advance = AtRestNettingSweep.sample(section, 4.4, 4.4001)
rest = AtRestNettingSweep.sample(section, 4.4, 4.4)
reverse = AtRestNettingSweep.sample(section, 4.4001, 4.4)
nonfinite = AtRestNettingSweep.sample(%{section | finite: false}, 4.4, 4.4001)

unless not touch.meeting && advance.meeting && not rest.meeting && not reverse.meeting &&
         nonfinite == nil,
       do: raise("Strict finite Detent control changed")

detents = %{
  native_e: e,
  opening_source: opening.source,
  mounted: opening.mounted,
  boundary_gap: opening.boundary_gap,
  tangent_difference: opening.tangent_difference,
  distinct_developed_comparison: %{total: 2, remaining: :math.sqrt(2), extent: 2 - :math.sqrt(2)},
  calibration: Map.take(calibration, [:source, :stations, :boundaries, :offices]),
  crisp_outline_public_control: AtRestGroundwardIncidence.e_outline(0.5),
  threshold_control: %{
    last_contact: 4.4,
    touch: touch,
    advance: advance,
    rest: rest,
    reverse: reverse,
    nonfinite: nonfinite
  },
  shared_e_receiver: nil,
  exact_current_detent_receipt: nil
}

result = %{
  executable: witness,
  units: "EX-TENT; angles in degrees",
  tolerance: epsilon,
  cross_source:
    "nineteenth-registration.json#/planes/constitutional:HERE and twentieth-c-relationings.json#/here",
  source_winding: winding,
  square: square,
  prepared_finite_faces: faces,
  native_perch_aperture: perch_aperture,
  authored_transport_control: five_fixture,
  station_legs: legs,
  pivot: Map.take(pivot, [:source, :ring_stock_trials, :fifth_available, :mounted_half]),
  deterministic_one: receiving_one,
  structural_five: Map.new(~w(A B), &{&1, AtRestCenterThrough.fifth_endpoint_comparison(&1)}),
  road_gauge: gauge,
  e_detent: detents,
  scope:
    "Public geometric readback and finite negative controls. Authorized fixture and source-seal witnesses retain their own scope."
}

File.write!(output, Jason.encode!(result))
