# Run from exact native b7626d36 with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  InauguralInspectioning,
  MorphologicalInspectioning,
  ProjectioningManifold,
  SeatEqualization,
  TraversalingPurchase,
  UpstandingRegarding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
assert String.trim(revision) == "b7626d36a3605f56e293aa49ecbb50a5939eebc4"

near = fn a, b -> assert norm(sub(a, b)) < 1.0e-9 end

signed = fn a ->
  b = CardRelationings.point(a, "B")
  near.(CardRelationings.native_point(b, "B"), a)
  %{a: a, b: b}
end

source_check = InauguralInspectioning.inspect_sources()
morphology = MorphologicalInspectioning.inspect_morphologies()
assert Enum.all?(source_check["sources"], & &1["verified"])
assert morphology["standing"] == "complete"

table = ClaspedSections.table("A")
measures = Computatorium.measures()
assert measures.footing_here == 1.5 and measures.footing_there == 1.5
assert measures.footing == measures.footing_here + measures.footing_there
refute SeatEqualization.read(%{})["equalized"]
seated = %{} |> SeatEqualization.command("take_seat") |> SeatEqualization.command("puff_seat")
assert SeatEqualization.read(seated)["equalized"]

reliable = ProjectioningManifold.reliable()
here = reliable["here"]
prepared = UpstandingRegarding.prepared()
there = prepared["preparedThere"]

# Same local address in the two prepared FOUR charts. Shared numeric
# ordinates do not identify the endpoints of a material join.
transfer = fn point, source, target ->
  local = CardThreshold.chart(point, source["center"], source["basis"])
  CardThreshold.resolve(local, target["center"], target["basis"])
end

assert here["extent"] == 4 and there["extent"] == 4

corner_courses =
  Enum.zip_with(there["corners"], here["corners"], fn from, toward ->
    near.(transfer.(from, there, here), toward)
    near.(transfer.(toward, here, there), from)
    %{from: signed.(from), toward: signed.(toward), delta_a: sub(toward, from)}
  end)

medium = TraversalingPurchase.medium()
sacrum = medium["sacral"]
zero = medium["zero"]
assert medium["hips"]["left"] |> Enum.at(0) > medium["hips"]["right"] |> Enum.at(0)
near.(sacrum, [3, 1.10, -3.175])
pan = SeatEqualization.read(%{})["airCourse"]["seatPan"]
[[xmin, ymin, zback], [xmax, ymax, zfront]] = pan
near.(sacrum, [3, ymax, zfront + 0.75 * (zback - zfront)])

# The rear underside stock edge is a comparison until ONE/TWO and
# the support face have been recovered in the same assembly.
[xt, _yt, _normal] = here["basis"]
edge = [[xmax, ymin, zback], [xmin, ymin, zback]]
near.(unit(sub(hd(edge), List.last(edge))), xt)

support_comparisons =
  Enum.map(edge, fn hip ->
    n = cross(sub(sacrum, hip), sub(zero, hip))
    assert norm(n) > 1.0e-9
    %{hip: signed.(hip), toward_zero_a: sub(zero, hip), area: norm(n) / 2, normal_a: unit(n)}
  end)

ray_comparison = fn ray ->
  p = ray["origin"]
  d = ray["direction"]
  t = dot(sub(sacrum, p), d)
  nearest = add(p, scale(d, t))

  %{
    origin: signed.(p),
    direction_a: d,
    nearest_parameter: t,
    sacral_miss: norm(sub(sacrum, nearest))
  }
end

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = ray_comparison.(body["eye"])
projectioning = ray_comparison.(body["light"])
assert eye.sacral_miss > 1.0e-9
assert projectioning.sacral_miss > 1.0e-9

result = %{
  revision: String.trim(revision),
  inherited_sources: length(source_check["sources"]),
  morphology_sources: length(morphology["sources"]),
  morphology_specimens: length(morphology["specimens"]),
  table: table,
  prepared_there: Map.take(prepared, ~w(source sourceDepths stageSignedDepths translation)),
  here: here,
  corner_courses: corner_courses,
  zero: signed.(zero),
  footing: get_in(medium, ["footing", "native"]) |> Enum.map(signed),
  seat: signed.(medium["seat"]),
  sacrum: signed.(sacrum),
  support_comparisons: support_comparisons,
  regarding: eye,
  projectioning: projectioning,
  monitor_center: signed.(reliable["monitor"]["center"]),
  screen_incidence:
    ProjectioningManifold.incidence(
      reliable["monitor"]["corners"],
      body["eye"]["origin"],
      body["eye"]["direction"]
    ),
  eye_sacral_ray_intersection: body["cross"],
  eye_sacral_ray_residual: body["residual"]
}

IO.puts(Jason.encode!(result, pretty: true))
