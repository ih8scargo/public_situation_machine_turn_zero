alias PublicSituationMachineTurnZero.Architecture.{
  AtRestTableGauge,
  CageCensus,
  CardMotor,
  CardRelationings,
  HelicalNext,
  ProjectioningManifold
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon

revision = "ff746f71ea913991a5a50a8f864eb4df02fb0ebd"

path =
  "docs/architecture/inspectioning/one-working-machine/round-one/cr180-forward-junctions.json"

{source, 0} = System.cmd("git", ["show", revision <> ":" <> path])
evidence = Jason.decode!(source)
id = "EIGHT/face/Z/4/3/1"

witness =
  Enum.find(evidence["card_course"]["prepared_finite_card_cage_stops"], &(&1["interface"] == id))

[first, last] = witness["local_interval"]
[forth, back] = witness["oncoming_and_reciprocal"]
faces = CageCensus.inventory() |> Enum.flat_map(& &1["faces"]) |> Map.new(&{&1["id"], &1})
face = Map.fetch!(faces, forth)
opposite = Map.fetch!(faces, back)
true = face["opposite"] == back and opposite["opposite"] == forth
nil = face["office"]
nil = face["seam"]
nil = face["stitch"]

incidence = fn chart, corners, a, b ->
  sign = &CardRelationings.point(&1, chart)
  origin = sign.(a)
  direction = MaterialRibbon.sub(sign.(b), origin)
  ProjectioningManifold.incidence(Enum.map(corners, sign), origin, direction)
end

a = incidence.("A", face["corners"], first, last)
b = incidence.("B", face["corners"], first, last)
reverse = incidence.("A", opposite["corners"], last, first)
true = a.inside and b.inside and reverse.inside
true = abs(a.parameter - witness["a"]["parameter"]) < 1.0e-12
true = abs(a.parameter + reverse.parameter - 1) < 1.0e-12

true =
  MaterialRibbon.norm(MaterialRibbon.sub(a.point, CardRelationings.native_point(b.point, "B"))) <
    1.0e-12

[x, y, _z] = a.point
{xmin, xmax} = face["corners"] |> Enum.map(&Enum.at(&1, 0)) |> Enum.min_max()
{ymin, ymax} = face["corners"] |> Enum.map(&Enum.at(&1, 1)) |> Enum.min_max()
edge_margin = Enum.min([x - xmin, xmax - x, y - ymin, ymax - y])
true = edge_margin > 0

on_line = fn [_, height, depth], across -> [across, height, depth] end
edge = incidence.("A", face["corners"], on_line.(first, xmin), on_line.(last, xmin))

outside =
  incidence.("A", face["corners"], on_line.(first, xmin - 0.001), on_line.(last, xmin - 0.001))

false = edge.inside
false = outside.inside

nil = HelicalNext.reference().gauge_station_binding

{:error, cup_refusal} =
  AtRestTableGauge.table_reference(CardMotor.initial(), "table-center", "cup:seat-of-purchases")

File.write!(
  System.fetch_env!("PSM_CR181_GEOMETRY"),
  Jason.encode!(
    %{
      revision: revision,
      card: witness["card"],
      interface: id,
      faces: [forth, back],
      chart_a: a,
      chart_b: b,
      reverse: reverse,
      strict_edge_margin: edge_margin,
      boundary_control: edge,
      outside_control: outside,
      installed_office: nil,
      cup_mark_refusal: cup_refusal,
      helical_gauge_station_binding: nil
    },
    pretty: true
  ) <> "\n"
)
