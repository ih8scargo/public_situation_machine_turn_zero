alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestSeatBack,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  FurnishingSurface,
  NinthPerch,
  ResponsiveApproach,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

draft = FurnishingSurface.ordinary_proposal(CardMotor.initial())
road = FurnishingSurface.road_registration(draft)
ordinary = Computatorium.ordinary_road_measures(road)
reference = Computatorium.reference()
perch = NinthPerch.read()
tongue = CardThreshold.source()["tongue"]

[first, last] = tongue["footing"]
[lower, upper] = tongue["axle"]
angle = tongue["rotation"]["degrees"] * :math.pi() / 180
axis = tongue["rotation"]["axis"]

forward = &add(lower, RoomRibbon.rotate(sub(&1, first), axis, angle))
reverse = &add(first, RoomRibbon.rotate(sub(&1, lower), axis, -angle))

# Replay the ordinary Road's named +90 chart, preserving its original origin and axis.
quarter = ordinary.opening
q = quarter.degrees * :math.pi() / 180
rotated = RoomRibbon.rotate(quarter.from, quarter.axis, q)
returned = RoomRibbon.rotate(rotated, quarter.axis, -q)

zero = ResponsiveApproach.initial()
one = ResponsiveApproach.command(zero, "bar-regarding", %{"station" => "1"})
from = TransverseRegarding.move_section(reference, zero, reference.seam)
toward = TransverseRegarding.move_section(reference, one, reference.seam)
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])

chart_b = &CardRelationings.point(&1, "B")
signed = fn points -> Enum.map(points, fn p -> %{a: p, b: chart_b.(p)} end) end

seat_back =
  AtRestSeatBack.read(CardMotor.initial(), Map.new(AtRestScene.read().things, &{&1.id, &1}))

[[xmin, ymin, zmin], [xmax, ymax, zmax]] = perch.protected.boxes["cb:square-axle"]
[x, y, z] = [3, 0.995468430488955, -2.9377087646302873]
overlap = fn from, to, low, high -> max(0, min(to, high) - max(from, low)) end

direct_down_overlap =
  overlap.(x - 0.06, x + 0.06, xmin, xmax) * overlap.(y - 0.5, y, ymin, ymax) *
    overlap.(z - 0.01, z + 0.01, zmin, zmax)

IO.puts(
  Jason.encode!(%{
    executable: String.trim(sha),
    reference: %{
      terms: [0.125, 0.100],
      differential: 0.125 - 0.100,
      four: [4 * 0.125, 4 * 0.100, 4 * (0.125 - 0.100)],
      squared: [0.30 ** 2, 0.40 ** 2, 0.50 ** 2],
      authored_road_developed_eighth: road["developed"] / 8,
      notation: ["4–0", "3–0", "1–6", "5–0"],
      notation_to_native_address: nil
    },
    tongue: %{
      source_rotation: tongue["rotation"],
      intervals: signed.([first, last, lower, upper]),
      endpoint_residual: norm(sub(forward.(last), upper)),
      inverse_residual: norm(sub(reverse.(forward.(last)), last))
    },
    quarter:
      Map.merge(quarter, %{
        direction_residual: norm(sub(rotated, quarter.toward)),
        inverse_residual: norm(sub(returned, quarter.from))
      }),
    bar: %{
      stations: [0, 1],
      grips: signed.([from.grip, toward.grip]),
      delta: sub(toward.grip, from.grip),
      angles: [from.fold, toward.fold],
      inverse_residual:
        Enum.zip_with(reference.seam, toward.inverse, &norm(sub(&1, &2))) |> Enum.max()
    },
    down_comparison: %{
      from: [x, y, z],
      toward: [x, y - 0.5, z],
      profile: [0.12, 0.02],
      axle_overlap: direct_down_overlap
    },
    seat_back:
      Map.take(seat_back, [:source, :over_across, :wedgings, :toward_wedgings, :mounted, :pocket]),
    perch: %{
      origin: signed.([perch.origin, perch.groundward.origin, perch.groundward.seat]),
      anchors: signed.(perch.readable.corners),
      chart_basis: perch.readable.basis,
      normal: perch.readable.normal
    }
  })
)
