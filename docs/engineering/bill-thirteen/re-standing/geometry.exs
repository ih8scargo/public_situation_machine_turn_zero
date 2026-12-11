# Read-only inspection at exact fb962df. No mounted fit or material acquisition is created.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  Bearingings,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FurnishingSurface,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach,
  RibbonSection,
  StandingLandinging,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

cards = CardMotor.initial()
state = ResponsiveApproach.initial()
reference = Computatorium.reference()
[left, right] = reference.seam
center_seam = scale(add(left, right), 0.5)
body = EmbodiedRegarding.read(state.human_pivot, state.seated_plane, nil, "A")
normal = CivicInstrument.source()["registration"]["monitor"]["normal"]
sacral = body["sacral"]
circle_center = add(sacral, scale(normal, dot(sub(center_seam, sacral), normal)))
circle_axis = unit(sub(right, left))
up = Computatorium.axes().up
radius = norm(sub(right, left)) / 2

base = FurnishingSurface.ordinary_proposal(cards, 0)

initial =
  StandingLandinging.read(cards, state |> Map.put(:seventh_reference, true), base, "A")

assert initial.evidence.central == circle_center
assert radius == 2.0
assert length(InscriptionResolution.curved_cages()) == 25

reciprocal = fn point ->
  point |> CardRelationings.point("B") |> CardRelationings.native_point("B")
end

receiving = base["plane"]
axis = ProjectioningManifold.bearing_axis()
prior = %{"index" => 1, "plane" => receiving, "origin" => receiving["center"]}
degrees = fn p, q, n -> :math.atan2(dot(n, cross(p, q)), dot(p, q)) * 180 / :math.pi() end

controls =
  for signed <- [-18, 0, 18] do
    proposal = FurnishingSurface.ordinary_proposal(cards, signed)
    candidate = proposal["plane"]
    comparison = ConstitutionalAlignment.purchase(prior, candidate)
    a = comparison["charts"]["A"]
    b = comparison["charts"]["B"]
    assert_in_delta a["signedDegrees"], degrees.(a["inherited"], a["toward"], a["axis"]), 1.0e-9
    assert_in_delta abs(a["signedDegrees"]), abs(b["signedDegrees"]), 1.0e-9
    assert_in_delta abs(a["signedDegrees"]), abs(signed), 1.0e-9

    road = FurnishingSurface.road_registration(proposal)
    record = RibbonSection.section(road)
    head = RibbonSection.head(proposal["receiving"]["point"], nil)
    native = record["native"]
    toes = [native["leadingToe"], native["trailingToe"]]
    inverse_residual = Enum.map(toes, &norm(sub(&1, reciprocal.(&1)))) |> Enum.max()

    %{
      test_input_degrees: signed,
      receiver_center: candidate["center"],
      purchase: comparison,
      carrier_toes: toes,
      sourced_inscription_position: record["id"],
      road_developed: road["developed"],
      head_opening_center: head["openingCenter"],
      head_voice_to_opening_extent: head["voiceToOpeningResidual"],
      toe_chart_inverse_residual: inverse_residual
    }
  end

bar =
  for station <- [-5, 0, 5] do
    view =
      ResponsiveApproach.command(state, "bar-regarding", %{
        "station" => Integer.to_string(station)
      })

    reading = TransverseRegarding.read(reference, view, base, "A")
    %{station: station, degrees: reading["foldDegrees"], order: reading["order"]}
  end

quarter =
  CardThreshold.source()["paths"]["c-seam-quarter"] |> hd() |> Enum.take(2) |> Enum.reverse()

[origin, endpoint] = quarter
crossing = CivicInstrument.source()["cross"]
[opening | _] = crossing["paths"]
cage = initial.ribbon_section["reservation"]["opening"] |> Enum.take(4)
quarter_axis = sub(endpoint, origin)
cross_incidence = ProjectioningManifold.incidence(Enum.take(opening, 4), origin, quarter_axis)
cage_incidence = ProjectioningManifold.incidence(cage, origin, quarter_axis)
assert cross_incidence.inside && cross_incidence.parameter == 1

refute cage_incidence && cage_incidence.inside && cage_incidence.parameter >= 0 &&
         cage_incidence.parameter <= 1

seams = initial.seventh_reference["seams"]
assert Enum.all?(~w(sixth seventh commonPoint), &is_nil(seams[&1]))
assert is_nil(initial.seventh_reference["cageOccupancy"]["latticeAddress"])
assert is_nil(initial.seventh_reference["four"]["stitch"])

IO.puts(
  Jason.encode!(
    %{
      ordinary_circle: %{
        center: circle_center,
        basis: [circle_axis, up, cross(circle_axis, up)],
        radius: radius,
        distinct_sacral: sacral
      },
      purchase_axis: axis,
      stroke_same_axis_control:
        Bearingings.signed_angle(
          circle_axis,
          RoomRibbon.rotate(circle_axis, axis, :math.pi() / 4),
          axis
        ),
      prospective_tail: ProjectioningManifold.prospective_tail(nil),
      detached_purchase_controls: controls,
      bar_controls: bar,
      existing_quarter_through_cross: cross_incidence,
      same_quarter_in_registered_cage_chart: cage_incidence,
      carrier_comparators:
        Map.new(~w(three four), &{&1, initial.seventh_reference[&1]["carrier"]})
    },
    pretty: true
  )
)
