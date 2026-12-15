alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, CardRelationings}
alias PublicSituationMachineTurnZero.Workshop.RoomRibbon
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2, unit: 1, norm: 1]

source_path =
  List.first(System.argv()) ||
    "docs/engineering/hardening-appliance-hallway/gobbs-cr006-semantical-loom/verification.json"

record = Jason.decode!(File.read!(source_path))
source = record["signedDesktop02Operands"] || record
scene = AtRestScene.read()
table = Enum.find(scene.things, &(&1.id == "table"))
seat = Enum.find(scene.things, &(&1.id == "seat"))
seam = Enum.find(scene.things, &(&1.id == "working-seam"))
source_a = source["readingA"]
%{"from" => from, "point" => toward} = source_a["road_tail"]
axis = unit(sub(toward, from))
face = source_a["receiver"]["corners"]
angle = :math.pi() / 4
rotate = fn point, radians -> add(from, RoomRibbon.rotate(sub(point, from), axis, radians)) end
moved = Enum.map(face, &rotate.(&1, angle))
returned = Enum.map(moved, &rotate.(&1, -angle))
endpoint_residual = max(norm(sub(rotate.(toward, angle), toward)), norm(sub(rotate.(from, angle), from)))
inverse_residual = Enum.zip_with(face, returned, fn a, b -> norm(sub(a, b)) end) |> Enum.max()
table_plane = Enum.at(table.origin, 1)
from_y = Enum.at(from, 1)
toward_y = Enum.at(toward, 1)
parameter = (table_plane - from_y) / (toward_y - from_y)
intersection = add(from, Enum.map(sub(toward, from), &(&1 * parameter)))
rim_radius = norm(sub(hd(hd(table.shapes).points), table.origin))
radial_distance = norm(sub(intersection, table.origin))
true = parameter < 0 and radial_distance > rim_radius and abs(Enum.at(intersection, 1) - table_plane) < 1.0e-12
true = endpoint_residual < 1.0e-12 && inverse_residual < 1.0e-12
ref = Map.take(source["file"], ["file", "folder", "authoredRevision", "entries"])
write = %{
  authority: "c088488641846923ca459e49d0df306c932e30b2",
  candidate: System.cmd("git", ["rev-parse", "HEAD"]) |> elem(0) |> String.trim(),
  held_operand_candidate: source["build"],
  scope: "Offline signed Road-axis comparison using the native rotation function and the retained Table survey",
  elected_file: ref,
  pocket: source_a["pocket"], address: source_a["address"], predecessor: source_a["predecessor"],
  road: source_a["road"],
  candidate_longitudinal_direction_a: axis,
  registered_road_bearing_axis_a: source_a["road_tail"]["axis"],
  axis_endpoints_a: [from, toward],
  axis_endpoints_b: Enum.map([from, toward], &CardRelationings.point(&1, "B")),
  table: %{source: table.source, point: table.origin, plane_y: table_plane, rim_radius: rim_radius, intersection_radius: radial_distance, line_parameter: parameter, extended_line_point: intersection,
    finite_axis_incidence: nil, reason: "The line intersects the Table plane behind the signed segment start and beyond the surveyed outer rim."},
  seat_source: seat.source, seat: seat.origin,
  oag: %{source: seam.source, endpoints: hd(seam.shapes).points},
  rotation: %{degrees: 45, scope: "comparison angle from Bill’s CR-008 OAG trial; no ordinary range",
    receiving_face_a: face, prospective_face_a: moved, returned_face_a: returned,
    endpoint_residual: endpoint_residual, inverse_residual: inverse_residual},
  condition: "Requires finite Table receiving and actually fitted Groundward and seated longitudinal attachment",
  out_pivoting_authority: nil
}
IO.puts(Jason.encode!(write, pretty: true))
