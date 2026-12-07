# Read-only numerical recovery from the exact third corrective checkout.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClaspedSections,
  FurnishingSurface,
  InauguralComingAboard,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [cross: 2, dot: 2, norm: 1, sub: 2]

[letter | _] = InscriptionResolution.letters()
[cage | _] = InscriptionResolution.curved_cages()
assert cage["id"] == "inscription-letter-1" and cage["letter"] == "T"
assert cage["interval"] == [0.0, 0.04]
native = cage["native"]
from = native["from"]
u = hd(hd(native["ribbon"]))
v = hd(List.last(native["ribbon"]))

reciprocal = &CardRelationings.point(&1, "B")
inverse = &CardRelationings.native_point(&1, "B")

basis_at = fn origin, basis ->
  Enum.map(basis, fn axis ->
    translated = Enum.zip_with(origin, axis, &Kernel.+/2)
    sub(reciprocal.(translated), reciprocal.(origin))
  end)
end

[t, a, n] = basis_at.(from["origin"], from["basis"])
orientation = dot(cross(t, a), n)
assert_in_delta orientation, 1, 1.0e-9
points = hd(native["faces"]) ++ [u, v, native["leadingToe"], native["trailingToe"]]
reciprocal_residual = points |> Enum.map(&norm(sub(inverse.(reciprocal.(&1)), &1))) |> Enum.max()
assert reciprocal_residual < 1.0e-9

# A receiver chart change acts on presentation coordinates of an unchanged point.
origin_b = reciprocal.(from["origin"])
first_view = [t, a, n]
second_view = [a, Enum.map(t, &(-&1)), n]
toe_b = reciprocal.(native["leadingToe"])

readings =
  for basis <- [first_view, second_view] do
    Map.new([{"edge", reciprocal.(u)}, {"toe", toe_b}], fn {id, world} ->
      local = CardThreshold.chart(world, origin_b, basis)
      assert norm(sub(CardThreshold.resolve(local, origin_b, basis), world)) < 1.0e-9
      {id, local}
    end)
  end

assert hd(readings) != List.last(readings)

doors =
  for %{"id" => id, "threshold" => threshold, "bearing" => bearing, "source" => source} <-
        ResponsiveApproach.source()["doors"] do
    approach = ResponsiveApproach.command(ResponsiveApproach.initial(), "elect", %{"id" => id})
    assert approach.selected == id
    arrived = ResponsiveApproach.command(approach, "arrive", %{"id" => id})
    room = ResponsiveApproach.rooming_section(arrived)
    assert room.threshold == threshold and length(room.floor) == 6

    %{
      id: id,
      threshold: threshold,
      bearing: bearing,
      source: source,
      rooming_floor_start: hd(room.floor),
      native_pockets: Enum.map(InauguralComingAboard.pockets(id), & &1["key"])
    }
  end

assert length(doors) == 8
assert Enum.map(doors, &length(&1.native_pockets)) == [2, 0, 0, 0, 0, 0, 0, 0]
proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())
road = FurnishingSurface.road_registration(proposal)
assert hd(road["addresses"]) == cage["id"]

witness = %{
  source_specimen: %{
    road_identity: InscriptionResolution.road_identity(),
    cage: Map.take(cage, ~w(id letter index source allocation interval)),
    raw_source_purchase: [
      hd(letter["samples"])["purchase"],
      List.last(letter["samples"])["purchase"]
    ],
    native: Map.take(native, ~w(from toward leadingToe trailingToe)),
    leading_cap: hd(native["faces"]),
    ribbon_width: norm(sub(v, u)),
    carrier_thickness_registration: nil
  },
  prepared_ordinary_road: %{
    from: road["fromFrame"],
    receiving: road["receivingFrame"],
    developed: road["developed"],
    specimen_interval: [0, road["developed"] * 0.04],
    signed_here: ProjectioningManifold.reliable()["here"]["basis"]
  },
  reciprocal: %{
    origin_b: origin_b,
    basis_b: first_view,
    orientation_determinant: orientation,
    max_corner_and_toe_inverse_residual: reciprocal_residual,
    trial_receiver_readings: readings
  },
  native_station_24:
    ClaspedSections.seat_pan(ClaspedSections.valve().route.toward, "A")["nativeStation24"],
  gallery_doors: doors
}

IO.puts(Jason.encode!(witness, pretty: true))
