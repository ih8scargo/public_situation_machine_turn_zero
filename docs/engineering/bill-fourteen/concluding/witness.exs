# Run from the exact native checkout. The witness issues no material events.
alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach
}

alias PublicSituationMachineTurnZero.Workshop.{OpeningSliceProjection, SnailBody}

revision = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == revision

world = Computatorium.native_world()
[lo, _hi] = world["six"]
ref = Computatorium.reference()
here = ProjectioningManifold.reliable()["here"]
xt_gap = abs(Enum.min(Enum.map(here["corners"], &hd/1)) - hd(lo))
0.5 = xt_gap
rise_one_delta = :math.sqrt(2) - 1
true = rise_one_delta < xt_gap

cage = CageCensus.resolve("EIGHT/2/1/3")
census = CageCensus.summary()
512 = census["addresses"]
1_344 = census["interiorInterfaces"]
25 = length(InscriptionResolution.letters())
cross = CivicInstrument.source()["cross"]
center = cross["point"]
true = CardRelationings.native_point(CardRelationings.point(center, "B"), "B") == center
face = Enum.find(cage["faces"], & &1["neighbor"])

reciprocal =
  CageCensus.resolve(face["neighbor"])["faces"] |> Enum.find(&(&1["id"] == face["opposite"]))

true = MapSet.new(face["corners"]) == MapSet.new(reciprocal["corners"])

arc = SnailBody.reference_arc()
offset = OpeningSliceProjection.offset()

historical_coil =
  Enum.map(arc.samples, fn %{point: point} -> Enum.zip_with(point, offset, &+/2) end)

stock = Map.take(world["stock"], ~w(cb:seat cb:seat-back cb:square-axle))
rail = world["rail"]
41 = length(rail)
rail_points = Enum.map(rail, & &1["point"])
rail_y = Enum.max(Enum.map(rail_points, &Enum.at(&1, 1)))
coil_y = Enum.min(Enum.map(historical_coil, &Enum.at(&1, 1)))
true = coil_y - rail_y > 0

IO.puts(
  Jason.encode!(
    %{
      native: revision,
      platform: world["six"],
      here: here,
      stock: stock,
      native_seam: ref.seam,
      native_bar: ref.bar,
      cage: cage,
      sample_shared_face: [face, reciprocal],
      census: census,
      crossing: Map.take(cross, ~w(point paths registeredAddress filing)),
      flat_table: ResponsiveApproach.table_section(ResponsiveApproach.initial(), nil),
      helix: Map.take(arc, [:version, :length]),
      historical_opening_slice_offset: offset,
      historical_opening_slice_trace: historical_coil,
      native_rail: %{
        source: world["rail_source"],
        source_sample_count: world["rail_sample_count"],
        from: hd(rail),
        toward: List.last(rail),
        points: rail_points,
        sampled_y_separation: coil_y - rail_y
      },
      half_extents: %{
        center_to_extent: [1, 1.5, 2],
        differences: [0.5, 0.5],
        xt_overhang: xt_gap,
        angle_difference_degrees: 45 - :math.atan(1 / :math.sqrt(2)) * 180 / :math.pi(),
        rise_one_reach_difference: rise_one_delta,
        unsigned_difference_from_half: xt_gap - rise_one_delta
      }
    },
    pretty: true
  )
)
