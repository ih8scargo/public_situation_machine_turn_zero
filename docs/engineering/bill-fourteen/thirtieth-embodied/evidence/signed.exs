alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  CardThreshold,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  OriginatingStanding,
  ProjectioningManifold,
  SheetAugmentation,
  UpstandingRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{RailRecovery, RoomRibbon}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, norm: 1, dot: 2, unit: 1]

near = fn a, b -> norm(sub(a, b)) < 1.0e-10 end
reliable = ProjectioningManifold.reliable()
here = reliable["here"]
prepared = UpstandingRegarding.prepared()
there = prepared["preparedThere"]
stations = ProjectioningManifold.wedging(here, there["center"])
six = length(stations)
6 = six
middle = Enum.map([1, 4], &Enum.at(stations, &1))
panels = SheetAugmentation.waistband("A").squares
other = SheetAugmentation.waistband("B").squares
4 = length(panels)

for {a, b} <- Enum.zip(panels, other) do
  for {pa, pb} <- Enum.zip(a["waistband"], b["waistband"]) do
    true = near.(pa, CardRelationings.native_point(pb, "B"))
  end
end

source_half = CardThreshold.source()["seam"]["halfSections"] |> Enum.map(& &1["extent"])
[0.5, 1, 1.5, 2, 2.5] = source_half

chest = FurnishingSurface.chest_reference()
terminal = FurnishingSurface.writing_reference()["center"]
embodied_basis = reliable["monitor"]["basis"]
direction = scale(List.last(embodied_basis), -1)
proposed_end = add(chest, scale(direction, 0.5))
translation = sub(terminal, proposed_end)
proposed_origin_ninth = add(chest, translation)
true = near.(sub(terminal, translation), proposed_end)
true = near.(sub(proposed_origin_ninth, translation), chest)
true = abs(norm(sub(terminal, proposed_origin_ninth)) - 0.5) < 1.0e-10
true = norm(sub(terminal, chest)) > 2

# Compare the constitutional HALF and a COB UP reference without moving native stock.
guide = reliable["guide"]["axis"]
local_half = sub(proposed_end, chest)
up_half = RoomRibbon.rotate(local_half, guide, -:math.pi() / 2)
true = near.(up_half, [0, 0.5, 0])
true = near.(RoomRibbon.rotate(up_half, guide, :math.pi() / 2), local_half)
cob_origin = Computatorium.registration().optics.structural_table
cob_half_end = add(cob_origin, up_half)
cob_b = CardRelationings.point(cob_half_end, "B")
true = near.(CardRelationings.native_point(cob_b, "B"), cob_half_end)

# Read the older monitor obstruction and keep the new reference separate.
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
eye = body["eye"]
plane = reliable["monitor"]
axis = List.last(plane["basis"])
at_glass = ProjectioningManifold.incidence(plane["corners"], eye["origin"], eye["direction"])

back =
  ProjectioningManifold.incidence(plane["corners"], eye["origin"], scale(eye["direction"], -1))

true = at_glass.inside and at_glass.parameter > 0
true = back.inside and back.parameter < 0
signed_angle_from_plane = :math.asin(dot(axis, unit(eye["direction"]))) * 180 / :math.pi()

ninth = Computatorium.ninth_join()
down = sub(ninth.opening, ninth.perch)
[ninth_from, ninth_to] = ninth.reciprocal
true = near.(sub(ninth_to, ninth_from), scale(down, -1))
[_, p7, _] = down
true = p7 < 0

# Existing OUT and UP vectors admit two ordered comparisons with the same endpoint.
axes = Computatorium.axes()
out = scale(axes.out, 0.5)
up = scale(axes.up, 0.5)
from = there["center"]
end_out_in = add(add(from, out), up)
end_up_out = add(add(from, up), out)
true = near.(end_out_in, end_up_out)

# Test the appointed HALF on the actual two source section charts.
# Keep the other section at its registered center for each alternative.
[near_square, far_square] = middle

section_point = fn square, extent ->
  CardThreshold.resolve([extent, 0, 0], square["center"], square["basis"])
end

section_probe = fn near_extent, far_extent ->
  from_here = here["center"]
  first = section_point.(near_square, near_extent)
  second = section_point.(far_square, far_extent)

  incidences =
    for {face, from_point, toward_point} <- [
          {near_square, from_here, first},
          {far_square, first, second}
        ] do
      direction = sub(toward_point, from_point)
      incidence = ProjectioningManifold.incidence(face["corners"], from_point, direction)
      angle = :math.asin(dot(List.last(face["basis"]), unit(direction))) * 180 / :math.pi()
      true = abs(incidence.parameter - 1) < 1.0e-10
      %{from: from_point, toward: toward_point, angle_from_plane: angle, incidence: incidence}
    end

  %{
    offsets: [near_extent, far_extent],
    ordered: [from_here, first, second, there["center"]],
    incidences: incidences
  }
end

near_half = section_probe.(0.5, 0)
far_half = section_probe.(0, 0.5)
true = Enum.all?(near_half.incidences, & &1.incidence.inside)
false = List.last(far_half.incidences).incidence.inside

wall = Enum.find(RailRecovery.apparatus(), &(&1.id == "RE-STEP-Wall-FOUR"))

[wx, wy, wz] = wall.center
[_, _, wall_half_z] = wall.half
face_four = [wx, wy, wz - wall_half_z]
face_five = [wx, wy, wz + wall_half_z]
four_basis = [[1, 0, 0], [0, -1, 0], [0, 0, -1]]
five_basis = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
wall_sample = [0.2, 0.3, 0.1]
world_sample = CardThreshold.resolve(wall_sample, face_four, four_basis)
other_chart = CardThreshold.chart(world_sample, face_five, five_basis)
true = near.(world_sample, CardThreshold.resolve(other_chart, face_five, five_basis))

# Exercise transfer of the held display reference without moving registered points.
frames = [here, hd(middle), there]
fixed_points = Enum.map(frames, & &1["center"])

lock_transfers =
  for {held, index} <- Enum.with_index(frames) do
    read = Enum.map(fixed_points, &CardThreshold.chart(&1, held["center"], held["basis"]))
    recovered = Enum.map(read, &CardThreshold.resolve(&1, held["center"], held["basis"]))

    true =
      Enum.zip(fixed_points, recovered)
      |> Enum.all?(fn {from, returned} -> near.(from, returned) end)

    %{held: index, stored_points: fixed_points, regarding: read, returned: recovered}
  end

result = %{
  candidate: "e384826060146fbc6b1d967ba479c1c58e369a52",
  scope: "Native readers and explicitly proposed charts, no installed fit or acquired event",
  wall: %{
    stock: wall,
    four: [face_four, four_basis],
    five: [face_five, five_basis],
    sample: [wall_sample, world_sample, other_chart]
  },
  lock_chart_transfers: lock_transfers,
  interpolation_probes: %{near_half: near_half, far_half_refused: far_half},
  aperture: %{
    here: here,
    there: there,
    middle: middle,
    chord_stations: stations,
    waistband_a: panels,
    waistband_b: other,
    source_half: source_half
  },
  embodied: %{
    chest_landmark: chest,
    writing_center: terminal,
    original_separation: norm(sub(terminal, chest)),
    basis: embodied_basis,
    over_across: direction,
    proposed_embodied_endpoint: proposed_end,
    proposed_ninth_origin: proposed_origin_ninth,
    proposed_translation: translation,
    origin_b: CardRelationings.point(proposed_origin_ninth, "B"),
    terminal_b: CardRelationings.point(terminal, "B"),
    proposed_cob_increment: up_half,
    table_anchor: cob_origin,
    proposed_cob_end: cob_half_end,
    proposed_cob_end_b: cob_b
  },
  finite: %{
    from: eye["origin"],
    direction: eye["direction"],
    normal: axis,
    incidence: at_glass,
    signed_angle_from_plane_degrees: signed_angle_from_plane,
    backward_refusal: back,
    original_p1: OriginatingStanding.read()["p1"]
  },
  returning: %{
    ninth: ninth,
    from: from,
    out_then_up: [from, add(from, out), end_out_in],
    up_then_out: [from, add(from, up), end_up_out],
    fitting: nil
  }
}

IO.puts(Jason.encode!(result, pretty: true))
