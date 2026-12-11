# In-memory native correspondences at exact Fourth checkpoint.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  ProjectioningManifold,
  ResponsiveApproach
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

axes = Computatorium.axes()
native_dot = dot(axes.up, axes.out)
assert_in_delta native_dot, :math.sqrt(0.5), 1.0e-9
chart_out = unit(sub(axes.out, scale(axes.up, native_dot)))
assert_in_delta dot(axes.up, chart_out), 0, 1.0e-9
assert_in_delta norm(axes.up), 1, 1.0e-9
assert_in_delta norm(axes.out), 1, 1.0e-9
rise = add(axes.up, chart_out)
assert_in_delta norm(rise), :math.sqrt(2), 1.0e-9

cards = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
receiver = road["receivingFrame"]["center"]
departure = road["fromFrame"]["center"]
reference = ProjectioningManifold.reliable()
tail = ProjectioningManifold.prospective_tail(nil)
crossing = CivicInstrument.source()["cross"]["point"]
assert tail["center"] == crossing
assert is_nil(tail["actualPinning"])

approach = ResponsiveApproach.initial()
roomed = ResponsiveApproach.command(approach, "arrive", %{"id" => "ROOMING/01"})
room = ResponsiveApproach.rooming_section(roomed)
tilted = ResponsiveApproach.command(roomed, "tip-table", %{"delta" => 45})
released = ResponsiveApproach.command(tilted, "tip-table", %{"delta" => -45})
table = ResponsiveApproach.table_section(roomed, room)
angled = ResponsiveApproach.table_section(tilted, room)
assert table.point == angled.point
assert table.axis == angled.axis
assert table.path != angled.path
assert table.path == ResponsiveApproach.table_section(released, room).path

radius_residual =
  Enum.zip_with(table.path, angled.path, fn a, b ->
    abs(norm(sub(a, table.point)) - norm(sub(b, table.point)))
  end)
  |> Enum.max()

assert radius_residual < 1.0e-9

pocket = hd(PublicSituationMachineTurnZero.Architecture.CardThreshold.source()["pockets"])
optics = EmbodiedRegarding.receiving(pocket, [0, 0], 9, "A")
assert optics["directedReceiving"]
assert optics["eye"]["origin"] != optics["projection"]["origin"]

reciprocal = EmbodiedRegarding.receiving(pocket, [0, 0], 9, "B")
assert reciprocal["directedReceiving"]
assert reciprocal["bearing"] == -optics["bearing"]
assert table.path == ResponsiveApproach.table_section(roomed, room).path

chart_checks =
  table.path ++
    [
      crossing,
      tail["center"],
      optics["target"],
      optics["eye"]["origin"],
      optics["projection"]["origin"]
    ]

chart_residual =
  chart_checks
  |> Enum.map(fn point ->
    reciprocal_point = CardRelationings.point(point, "B")
    norm(sub(CardRelationings.native_point(reciprocal_point, "B"), point))
  end)
  |> Enum.max()

assert chart_residual < 1.0e-9
assert reciprocal["target"] == CardRelationings.point(optics["target"], "B")
assert reciprocal["eye"]["origin"] == CardRelationings.point(optics["eye"]["origin"], "B")

assert reciprocal["projection"]["origin"] ==
         CardRelationings.point(optics["projection"]["origin"], "B")

developed = 2.4
chord = 2.0

samples =
  Map.new([{"prospective", nil}, {"zero", 0.0}, {"positive", 0.5}], fn {name, fraction} ->
    reading =
      AnchoredProjectioning.gauge(nil, nil, %{"developed" => developed, "six" => chord}, fraction)

    assert reading["particular"]["reciprocalResidual"] < 1.0e-9
    {name, reading["particular"]}
  end)

assert is_nil(samples["prospective"]["particular"])
assert samples["zero"]["particular"] == 0.0
assert_in_delta samples["positive"]["particular"], 0.2, 1.0e-9

point_line_residual = fn point, origin, direction ->
  norm(cross(sub(point, origin), unit(direction)))
end

[seam_from, seam_to] = reference["seam"]

data = %{
  registered_crossing: crossing,
  prepared_tail_comparator: tail,
  reliable_seam: reference["seam"],
  mounted_seam_comparison: Computatorium.reference().seam,
  cross_to_reliable_seam_line: point_line_residual.(crossing, seam_from, sub(seam_to, seam_from)),
  prepared_road: %{
    departure: departure,
    receiver: receiver,
    cross_to_endpoint_chord: point_line_residual.(crossing, departure, sub(receiver, departure))
  },
  eye_and_projection: Map.take(optics, ~w(eye projection target monitorObstruction)),
  reciprocal_comparison: %{
    source: optics["source"],
    facing_b:
      Map.take(reciprocal, ~w(face pocket target eye projection bearing directedReceiving)),
    facing_a_bearing: optics["bearing"],
    table_pose_held: true,
    native_round_trip_maximum_residual: chart_residual,
    exercised_native_points: length(chart_checks)
  },
  gauge_numeric_fixture: %{
    source: "AnchoredProjectioning.gauge/4 · constructed scalar input",
    developed: developed,
    chord: chord,
    readings: samples
  },
  table_tilt: %{
    pivot: table.point,
    axis: table.axis,
    off_axis_vertex_at_rest: Enum.at(table.path, 8),
    off_axis_vertex_at_45: Enum.at(angled.path, 8),
    maximum_radius_residual: radius_residual,
    exact_return: true
  },
  up_out: %{
    up: axes.up,
    registered_out_bearing: axes.out,
    dot_up_registered_out: native_dot,
    orthogonal_out_component: chart_out,
    diagonal: rise,
    length: norm(rise),
    angle_degrees: 45,
    measures: Computatorium.measures()
  }
}

IO.puts(Jason.encode!(data, pretty: true))
