alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  InscriptionResolution,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach,
  SeamContacts,
  TheatreStanding,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, norm: 1, dot: 2]

near = fn a, b -> norm(sub(a, b)) < 1.0e-10 end
reliable = ProjectioningManifold.reliable()
here = reliable["here"]
toward = reliable["monitor"]
edge = reliable["seam"]
true = Enum.take(here["corners"], 2) == edge
true = Enum.take(toward["corners"], 2) == edge
true = abs(dot(List.last(here["basis"]), List.last(toward["basis"]))) < 1.0e-10
hinge = reliable["guide"]["origin"]
axis = reliable["guide"]["axis"]

fold = fn point, angle -> add(hinge, RoomRibbon.rotate(sub(point, hinge), axis, angle)) end
quarter = :math.pi() / 2

corner_map =
  for {a, b} <- Enum.zip(here["corners"], toward["corners"]) do
    true = near.(fold.(a, -quarter), b)
    true = near.(fold.(b, quarter), a)
    b_view = CardRelationings.point(b, "B")
    true = near.(CardRelationings.native_point(b_view, "B"), b)
    %{from_flat: a, toward_flat: b, toward_view_b: b_view}
  end

# An origin-qualified prospective normal partition, with all four vertices retained.
prospective =
  for {corner, index} <- Enum.with_index(here["corners"]) do
    [u, v, n] = CardThreshold.chart(corner, hinge, here["basis"])
    changed = FurnishingSurface.coupled_corner([u, v, n], hinge, here["basis"], 0.5)
    [u1, v1, n1] = CardThreshold.chart(changed, hinge, here["basis"])
    restored = CardThreshold.resolve([u1, v1, n1 - 0.5 * v1 / 2], hinge, here["basis"])
    true = near.(corner, restored)
    transformed = CardRelationings.point(changed, "B")
    true = near.(changed, CardRelationings.native_point(transformed, "B"))

    %{
      order: index,
      original: corner,
      prospect_a: changed,
      prospect_b: transformed,
      inverse: restored
    }
  end

for reading <- Enum.take(prospective, 2), do: true = near.(reading.original, reading.prospect_a)

start = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(start)
nil = TheatreStanding.current_turn(start)
nil = proposal["authoringFrame"]
view = ResponsiveApproach.initial()
reference = Computatorium.reference()
limit = TransverseRegarding.limit()

swing =
  for station <- [-limit, 0, limit] do
    approach =
      ResponsiveApproach.command(view, "bar-regarding", %{"station" => to_string(station)})

    true = approach.bar_scan == station
    a = TransverseRegarding.waistband(reference, approach, proposal)
    b = TransverseRegarding.read(reference, approach, proposal, "B")
    true = near.(a.grip, CardRelationings.native_point(b["grip"], "B"))
    true = abs(a.fold) <= 45

    %{
      station: station,
      a: Map.take(a, [:grip, :bar, :seam, :target, :fold, :fraction, :remaining]),
      b: Map.take(b, ~w(grip bar seam foldDegrees))
    }
  end

^view = ResponsiveApproach.command(view, "bar-regarding", %{"station" => to_string(limit + 1)})

leading_letter =
  Map.take(InscriptionResolution.leading_cage(), ~w(id interval source allocation letter))

native_contacts = SeamContacts.read(reference.seam, "A")
1 = native_contacts["distinctContacts"]
originating = OriginatingStanding.read()
body = originating["charts"]["A"]
chest = FurnishingSurface.chest_reference()
cage_opening = body["landmarks"]["cageOpeningCenter"]
[cx, cy, cz] = chest
[_, _, gz] = cage_opening
[_plane_x, _plane_y, z_plane] = reliable["monitor"]["center"]
cage_crosses_monitor = min(cz, gz) <= z_plane and z_plane <= max(cz, gz)
false = cage_crosses_monitor

seat = body["landmarks"]["seatedSupport"]
opening = FurnishingSurface.geometry(0).seam_center
seat_half = add(seat, [0, 0, 0.5])
translation = sub(opening, seat_half)
projected_seat = add(seat, translation)
true = abs(norm(sub(opening, projected_seat)) - 0.5) < 1.0e-10
true = near.(sub(opening, translation), seat_half)
true = near.(sub(projected_seat, translation), seat)
half_b_origin = CardRelationings.point(projected_seat, "B")
half_b_opening = CardRelationings.point(opening, "B")
true = near.(CardRelationings.native_point(half_b_origin, "B"), projected_seat)
true = near.(CardRelationings.native_point(half_b_opening, "B"), opening)

result = %{
  candidate: "e384826060146fbc6b1d967ba479c1c58e369a52",
  scope: "Native registered comparisons. No acquired TURN, mechanical drive or mounted passage.",
  flats: %{here: here, toward: toward, seam: edge, corner_map: corner_map},
  four_point_prospect: prospective,
  working_swing: swing,
  native_contacts: native_contacts,
  proposed_fashioning_half: %{
    original_seat: seat,
    working_opening: opening,
    seat_local_terminus: seat_half,
    translation: translation,
    opening_chart_origin: projected_seat,
    reciprocal: [half_b_origin, half_b_opening],
    raw_distance: norm(sub(opening, seat))
  },
  embodied: %{
    chest: [cx, cy, cz],
    seat: body["landmarks"]["seatedSupport"],
    seam: reference.seam,
    cage_opening: cage_opening,
    leading_letter_cage: leading_letter,
    direct_segment_crosses_monitor: cage_crosses_monitor,
    monitor_z: z_plane,
    p1: originating["p1"],
    ninth: Computatorium.ninth_join(),
    pointing: originating["pointing"]
  }
}

IO.puts(Jason.encode!(result, pretty: true))
