# Run from the exact native checkout. This script writes only its JSON readback.
alias PublicSituationMachineTurnZero.Architecture.{
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  ProjectioningManifold,
  ResponsiveApproach,
  SeatEqualization,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.{CoBuilding, RoomRibbon}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

revision = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == revision
world = Computatorium.native_world()
[lo, hi] = world["six"]
[6, 6, 6] = Enum.map(sub(hi, lo), &round/1)
ref = Computatorium.reference()
here = ProjectioningManifold.reliable()["here"]
4 = here["extent"]
crossing = CivicInstrument.source()["cross"]
seated = SeatEqualization.read(%{})
slate = CardThreshold.source()["slate"]

{:ok, cards} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{
    "holding" => "engineering-witness"
  })

proposal = FurnishingSurface.ordinary_proposal(cards)
state = ResponsiveApproach.initial()

folds =
  for station <- [-TransverseRegarding.limit(), 0, TransverseRegarding.limit()] do
    ref
    |> TransverseRegarding.waistband(%{state | bar_scan: station}, proposal)
    |> Map.take(
      ~w(station fold grip bar seam outline squares target crossing comparison sources)a
    )
  end

flat = ResponsiveApproach.table_section(state, nil)
upstanding = ResponsiveApproach.table_section(%{state | table_tilt: 90}, nil)
axis = Bearingings.zeroeth("A")["axis"]

inverse =
  Enum.map(upstanding.path, fn p ->
    add(flat.point, RoomRibbon.rotate(sub(p, flat.point), axis, -:math.pi() / 2))
  end)

table_error = Enum.zip_with(flat.path, inverse, &norm(sub(&1, &2))) |> Enum.max()
true = table_error < 1.0e-9

center = crossing["point"]
center_b = CardRelationings.point(center, "B")
true = norm(sub(center, CardRelationings.native_point(center_b, "B"))) < 1.0e-9

IO.puts(
  Jason.encode!(
    %{
      native: revision,
      platform: world["six"],
      stock: Map.take(world["stock"], ~w(cb:seat cb:seat-back cb:square-axle)),
      footing: world["fixed"]["zero_one"],
      bearing: CoBuilding.seat_bearing(),
      cushion: seated["airCourse"]["cushionTrial"],
      seat: seated["seat"],
      sacral: seated["sacral"],
      here: here,
      screen: Map.take(slate, ~w(center native monitorPlane nearPlane farPlane)),
      seam: ref.seam,
      bar: ref.bar,
      crossing: Map.take(crossing, ~w(registeredAddress point paths filing)),
      crossing_b: center_b,
      gallery_doors:
        Enum.map(ResponsiveApproach.source()["doors"], &Map.take(&1, ~w(id threshold bearing))),
      lower_threshold: ref.cylinder["threshold"],
      waistband_folds: folds,
      table: %{flat: flat, upstanding: upstanding, inverse_residual: table_error}
    },
    pretty: true
  )
)
