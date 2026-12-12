alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge,
  AtRestScene,
  CardMotor,
  CardRelationings,
  CivicInstrument,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  NinthPerch,
  ResponsiveApproach,
  StandingLandinging,
  UpstandingRegarding,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.SnailBody

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [norm: 1, sub: 2, add: 2, scale: 2, dot: 2, unit: 1]

{:ok, cards} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "fixture"})

proposal = FurnishingSurface.ordinary_proposal(cards)

approach =
  ResponsiveApproach.initial() |> Map.put(:fifth_regarding, UpstandingRegarding.initial())

a = StandingLandinging.read(cards, approach, proposal, "A")
b = StandingLandinging.read(cards, approach, proposal, "B")

pair = fn a, b ->
  residual = norm(sub(a, CardRelationings.native_point(b, "B")))
  true = residual < 1.0e-12
  %{a: a, b: b, return_residual: residual}
end

points = fn values -> Enum.map(values, &pair.(&1, CardRelationings.point(&1, "B"))) end
# Recover the registered R01 operands upstream of its chart-specific projector.
[left, right] = Computatorium.reference().seam
seam_center = scale(add(left, right), 0.5)
normal = CivicInstrument.source()["registration"]["monitor"]["normal"]
sacral = EmbodiedRegarding.read(approach.human_pivot, approach.seated_plane, nil, "A")["sacral"]
origin = add(sacral, scale(normal, dot(sub(seam_center, sacral), normal)))
radial = unit(sub(right, left))
up = Computatorium.axes().up
radius = norm(sub(right, left)) / 2

circle =
  points.(
    for index <- 0..64 do
      angle = 2 * :math.pi() * index / 64

      add(
        origin,
        add(scale(radial, radius * :math.cos(angle)), scale(up, radius * :math.sin(angle)))
      )
    end
  )

gauge = AtRestTableGauge.gauge()
volume = VolumetricStanding.registration()["landinging"]
coil = SnailBody.reference_arc()
first = hd(coil.samples)
station = Enum.at(coil.samples, 96)
145 = length(coil.samples)
6 = length(coil.purchases)
true = volume["diameter"] == 6
true = abs(coil.length - 8.150282364) < 1.0e-9

things = Map.new(AtRestScene.read().things, &{&1.id, &1})
seat = things["seat"]
crossing = things["projectioning-crossing"]
eye = things["regarding-eye"]
perch = NinthPerch.read()

IO.puts(
  Jason.encode!(%{
    fixture:
      "Detached prepared ordinary state from native Card Motor. No signed Holding write or TURN opening.",
    gauge: %{
      source: gauge.source,
      canonical: "THIS ONE OSCILLATIONING AIRINESS GAUGE",
      established_label: gauge.title,
      section: points.(gauge.section),
      held_table: points.([AtRestTableGauge.table().finished_table]),
      signed_half: AtRestTableGauge.signed_half(),
      installed_sensor_or_station_transfer: nil
    },
    r01: %{
      source: "StandingLandinging.read/4",
      origin: hd(points.([origin])),
      radius: radius,
      facing_points: Enum.take(circle, 2),
      projected_sizes: [length(a.circle), length(b.circle)],
      max_inverse_residual: Enum.max(Enum.map(circle, & &1.return_residual))
    },
    standing_six: %{
      source: volume["source"],
      centers: points.([volume["base"], volume["top"]]),
      radius: volume["diameter"] / 2,
      axis_a: volume["axisA"],
      axis_b: volume["axisB"]
    },
    coil: %{
      source: "SnailBody.reference_arc/0",
      chart: "Snail-local",
      samples: length(coil.samples),
      purchases: length(coil.purchases),
      length: coil.length,
      angular_extent_radians: 3 * :math.pi(),
      native_station: 96,
      station_angle_radians: 2 * :math.pi(),
      basis: station,
      direct_from_first: norm(sub(station.point, first.point)),
      world_transform: nil
    },
    required_common_operand:
      "The signed common Gauge held-reference to Snail-local station frame, with invariant source origin, station zero, handedness and finite receiver.",
    toy_box: %{
      seat: %{id: seat.id, source: seat.source, point: hd(points.([seat.origin]))},
      ninth: %{source: perch.source, point: hd(points.([perch.origin]))},
      independent_eye: %{id: eye.id, source: eye.source, point: hd(points.([eye.origin]))},
      pointing_comparison: %{
        id: crossing.id,
        source: crossing.source,
        corners: points.(crossing.registration["corners"]),
        installed_pointing_grasp: nil
      }
    },
    material_receipt: nil
  })
)
