# Native seated/Bar inspection. Run with Mix from the exact Sixth checkpoint.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  ProjectioningManifold,
  ResponsiveApproach,
  SheetAugmentation,
  TheatreStanding,
  TransverseRegarding,
  TraversalingPurchase
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2]

composition =
  "docs/architecture/inspectioning/one-working-machine/composition.json"
  |> File.read!()
  |> Jason.decode!()

things = Map.new(composition["things"], &{&1["id"], &1})
[voice] = CardThreshold.source()["paths"]["c-voice"]
assert things["voice"]["paths"] == [voice]
assert Enum.all?(voice, &(hd(&1) == 3))

medium = TraversalingPurchase.medium()
reference = Computatorium.reference()
[left, right] = reference.seam
middle = scale(add(left, right), 0.5)
crossing = CivicInstrument.source()["cross"]["point"]
tail = ProjectioningManifold.prospective_tail(nil)
assert tail["center"] == crossing
assert_in_delta norm(sub(crossing, middle)), 1.30, 1.0e-10

proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())
state = ResponsiveApproach.initial()
limit = TransverseRegarding.limit()

readings =
  for station <- [-limit, 0, limit] do
    elected =
      ResponsiveApproach.command(state, "bar-regarding", %{
        "station" => Integer.to_string(station)
      })

    a = TransverseRegarding.read(reference, elected, proposal, "A")
    b = TransverseRegarding.read(reference, elected, proposal, "B")
    assert a["foldDegrees"] == station * 45 / limit
    assert a["lockings"] == %{"OUT" => "held", "UP" => "held", "ACROSS" => "free"}
    assert Enum.drop(a["grip"], 1) == Enum.drop(middle, 1)
    assert Map.has_key?(a["valve"], "prospective")
    assert Map.has_key?(a["valve"], "embodiedComparison")

    residual =
      Enum.zip_with(a["inner"], b["inner"], fn native, reciprocal ->
        norm(sub(native, CardRelationings.native_point(reciprocal, "B")))
      end)
      |> Enum.max()

    assert residual < 1.0e-9

    %{
      station: station,
      fold_degrees: a["foldDegrees"],
      grip: a["grip"],
      outline_inverse_residual: residual,
      valve:
        Map.take(a["valve"], ~w(nativeNeedle prospective embodiedComparison humanPivotDegrees))
    }
  end

assert Enum.map(readings, & &1.grip) == [left, middle, right]
assert hd(readings).valve["prospective"] != List.last(readings).valve["prospective"]

waistband = SheetAugmentation.waistband("A")
offices = Enum.map(waistband.wedges, & &1["office"])
assert offices == ["CLASPING", "UN-CLASPING", "COMMON ONWARD"]
assert Enum.all?(waistband.squares, &(&1["center"] == medium["sacral"]))

IO.puts(
  Jason.encode!(
    %{
      seated_reference: medium["seat"],
      sacral: medium["sacral"],
      voice_points: voice,
      windbag_anchor: things["wind-bag"]["anchor"],
      letter_cage_origin: things["cage"]["frame"]["origin"],
      mounted_seam_midpoint: middle,
      registered_tail_and_crossing_center: crossing,
      cross_minus_mounted_seam_midpoint: sub(crossing, middle),
      native_fold_and_valve: readings,
      developed_sheet: %{table: TheatreStanding.referent("table"), waistband_offices: offices}
    },
    pretty: true
  )
)
