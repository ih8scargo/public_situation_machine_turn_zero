alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CardMotor,
  CardRelationings,
  Computatorium,
  NinthInscription,
  NinthPerch,
  ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

build = "7e7f5057fac36bf552afa6a3144451fc51fb55e6"

{^build, 0} =
  case System.cmd("git", ["rev-parse", "HEAD"]) do
    {sha, status} -> {String.trim(sha), status}
  end

scene = AtRestScene.read()
seat = Enum.find(scene.things, &(&1.id == "seat"))
perch = NinthPerch.read()
readable = perch.readable
waistband = NinthInscription.read()
eye = perch.groundward.eye
[origin, along, _, across] = readable.corners
spans = [norm(sub(along, origin)), norm(sub(across, origin))]
reading_normal_offset = dot(sub(eye, perch.origin), readable.normal)
true = abs(reading_normal_offset - 2) < 1.0e-12
true = seat.origin == perch.groundward.seat

returned = Enum.map(perch.reciprocal.readable, &CardRelationings.native_point(&1, "B"))
inverse = Enum.zip_with(returned, readable.corners, &norm(sub(&1, &2))) |> Enum.max()
true = inverse < 1.0e-12

# The retained seated axis is a control for the source/receiving distinction.
nil = ProjectioningManifold.incidence(readable.corners, seat.origin, sub(eye, seat.origin))

%{parameter: t, inside: true} =
  ProjectioningManifold.incidence(readable.corners, eye, sub(perch.origin, eye))

true = abs(t - 1.0) < 1.0e-12
true = waistband.source == "waistband"

stations = Computatorium.vertical_rail().stations

cards =
  for position <- 0..9 do
    a = CardMotor.face(position, "A")
    b = CardMotor.face(position, "B")
    true = a["returnTo"] == b["id"] and b["returnTo"] == a["id"]

    %{
      position: position,
      a: Map.take(a, ~w(id source object)),
      b: Map.take(b, ~w(id source object)),
      height_reference: Enum.at(stations, position)
    }
  end

true = List.last(stations).point != perch.origin

IO.puts(
  Jason.encode!(
    %{
      build: build,
      card_pairs_alongside_height_references: cards,
      seat: Map.take(seat, [:id, :source, :origin]),
      seated_eye: eye,
      ninth: %{
        source: perch.source,
        receiving_face: readable,
        face_span: spans,
        inward_reading_offset: reading_normal_offset,
        reciprocal_inverse_residual: inverse,
        seated_axis_direct_incidence: nil,
        eye_to_plate_center_parameter: t,
        mounted_seat_presentationing: nil
      },
      native_waistband_antecedent: waistband
    },
    pretty: true
  )
)
