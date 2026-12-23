alias PublicSituationMachineTurnZero.Architecture.{
  BarLettering,
  CardMotor,
  CardRelationings,
  Computatorium,
  ResponsiveApproach,
  SeventhReference,
  TransverseRegarding,
  TraversalingPurchase,
  TwoZeroLocalities
}

alias PublicSituationMachineTurnZero.Workshop.{
  SnailBody,
  SnailEmergence,
  SnailWeave,
  SnailWeaveGeometry
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, scale: 2, sub: 2, norm: 1]

{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(sha)
tolerance = 1.0e-10
near = fn a, b -> true = norm(sub(a, b)) < tolerance end
medium = TraversalingPurchase.medium()
[lower, upper] = Computatorium.native_world()["stock"]["cb:square-axle"]["bounds"]
[x, _, z] = scale(add(lower, upper), 0.5)
foot = [x, Enum.at(lower, 1), z]
[eye, _] = hd(medium["machinePiece"]["fittings"]["human-bearing"])
seam = TraversalingPurchase.seam()

points = %{
  groundward_zero: medium["groundward"],
  axle_foot: foot,
  seat: medium["seat"],
  sacral: medium["sacral"],
  xt_hip: medium["hips"]["left"],
  yt_hip: medium["hips"]["right"],
  eye: eye,
  cup: medium["soundCup"],
  working_monitor: seam["common"]
}

near.(points.groundward_zero, foot)
true = Enum.at(points.xt_hip, 1) == Enum.at(points.yt_hip, 1)

body =
  for chart <- ~w(B A) do
    signed_foot = CardRelationings.point(foot, chart)

    offsets =
      Map.new(points, fn {office, native} ->
        signed = CardRelationings.point(native, chart)
        near.(native, CardRelationings.native_point(signed, chart))
        {office, %{point: signed, axle_offset: sub(signed, signed_foot)}}
      end)

    origins = TwoZeroLocalities.read("origins", chart, CardMotor.initial())
    true = is_nil(origins.human.issue_point) and is_nil(origins.machine.common_mount)
    {chart, %{known_offsets: offsets, human_voicing_issue_point: nil, nozzle_mount: nil}}
  end
  |> Map.new()

for {office, a} <- body["A"].known_offsets do
  [x, y, z] = a.axle_offset
  near.(body["B"].known_offsets[office].axle_offset, [x, z, -y])
end

# A changed pivot/anchor has a distinct offset even though it could be registered
# at the same display pixel. The working Monitor is a separate native datum.
wrong = sub(points.seat, points.working_monitor)
true = norm(sub(wrong, body["A"].known_offsets.seat.axle_offset)) > 1
reference = Computatorium.reference()
[seam_from, seam_toward] = reference.seam
mid = scale(add(seam_from, seam_toward), 0.5)
state = ResponsiveApproach.initial()
# These are the existing finite seam halves with one source point on each side.
# Move one half and retain the other, then inverse the original ordered points.
pair =
  for {side, source, step} <- [
        {"left", [seam_from, mid, points.xt_hip], -1},
        {"right", [mid, seam_toward, points.yt_hip], 1}
      ] do
    neutral = TransverseRegarding.move_section(reference, state, source)
    moved = TransverseRegarding.move_section(reference, %{state | bar_scan: step}, source)
    opposite = TransverseRegarding.move_section(reference, %{state | bar_scan: -step}, source)
    Enum.zip_with(neutral.points, source, near)
    Enum.zip_with(moved.inverse, source, near)
    Enum.zip_with(opposite.inverse, source, near)
    true = moved.points != opposite.points

    %{
      side: side,
      step: step,
      source: source,
      regarding: moved.points,
      inverse: moved.inverse,
      opposite: opposite.points
    }
  end

{:ok, woven} =
  SnailWeave.import(File.read!("docs/visual-witnesses/snail-weave/two-woven-turns.json"))

saved = SnailWeave.export(woven)
ribbon = SnailEmergence.model(woven, SnailWeaveGeometry.model(woven))
true = SnailWeave.export(woven) == saved
true = ribbon.registration.seat_motion == false
near.(Enum.at(ribbon.binding.prefix, 32), ribbon.registration.fixed_seat)
near.(List.last(ribbon.binding.prefix), ribbon.binding.join)
coil = Enum.map(SnailBody.reference_arc().samples, & &1.point)

repeated =
  for {[x, y, z], [xx, yy, zz]} <- Enum.zip(coil, Enum.drop(coil, 96)) do
    %{plan_gap: :math.sqrt((x - xx) ** 2 + (z - zz) ** 2), height_gap: abs(y - yy)}
  end

true = length(repeated) == 49
minimum_height_gap = Enum.min_by(repeated, & &1.height_gap).height_gap
greatest_plan_gap = Enum.max_by(repeated, & &1.plan_gap).plan_gap
true = abs(minimum_height_gap - 1) < tolerance and greatest_plan_gap < tolerance

lexical = [SeventhReference.inscription_ancestry() | SeventhReference.inscription_references()]
true = Enum.all?(lexical, &is_nil(&1["geometry"]))
true = "I" in BarLettering.letters()
false = "0" in BarLettering.letters()
false = "1" in BarLettering.letters()

IO.puts(
  Jason.encode!(
    %{
      build: build,
      axle_section: sub(upper, lower),
      body: body,
      held_and_moved_comparisons: pair,
      ribbon: %{
        prefix_points: length(ribbon.binding.prefix),
        prefix_addresses: ribbon.binding.prefix_addresses,
        seat: ribbon.registration.fixed_seat,
        entry: ribbon.registration.revised_aperture,
        join: ribbon.binding.join,
        width: ribbon.binding.material_width,
        seat_motion: ribbon.registration.seat_motion,
        historical_source_unchanged: SnailWeave.export(woven) == saved,
        repeated_plan_pairs: length(repeated),
        greatest_plan_gap: greatest_plan_gap,
        minimum_height_gap: minimum_height_gap
      },
      lexical_controls: Enum.map(lexical, &Map.take(&1, ~w(centering letters geometry))),
      appointment_only: ["HEAD 0", "TAIL I"]
    },
    pretty: true
  )
)
