alias PublicSituationMachineTurnZero.Architecture.{AtRestHarbor, CardRelationings, HelicalNext, ProjectioningManifold, SituatedCamera, TheatreStanding}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [sub: 2, scale: 2]

[inverse_witness | candidate_modules] = System.argv()
{_, binding} = Code.eval_file(inverse_witness)
cards = Keyword.fetch!(binding, :third)
sources = Keyword.fetch!(binding, :sources)
turn = TheatreStanding.current_turn(cards)
receipt = turn["reciprocalSuccession"]
nil = receipt["needleFrom"]["fittedContact"]
materials = SituatedCamera.tamping_reference(cards, sources, turn["ship"]).material
foreign = SituatedCamera.tamping_reference(cards, sources, "foreign")
nil = foreign.material
a = materials["A"].seventh_assembly
b = materials["B"].seventh_assembly
true = a.material == b.material
true = a.road == b.road
[%{extent: "segment endpoint", parameter: parameter_a}] = a.ordered_opening
[%{extent: "segment endpoint", parameter: parameter_b}] = b.ordered_opening
true = abs(parameter_a - 1) < 1.0e-9 and abs(parameter_b - 1) < 1.0e-9
true = a.finite_road_section.binding == b.finite_road_section.binding
true = Enum.all?(a.issued, fn {_field, value} -> is_nil(value) end)
true = a.issued == b.issued
for {edge_a, edge_b} <- Enum.zip(a.finite_road_section.ribbon_edges, b.finite_road_section.ribbon_edges) do
  [] = edge_a.ordered_opening
  [] = edge_b.ordered_opening
  true = Enum.map(edge_a.points, &CardRelationings.point(&1, "B")) == edge_b.points
end
nil = HelicalNext.reference().gauge_station_binding
IO.puts(Jason.encode!(%{turn: turn["index"], finite_ribbon_edges: length(a.finite_road_section.ribbon_edges), centerline: [parameter_a, parameter_b], edge_opening_hits: [0, 0], fitted_contact: nil, issued: a.issued, gauge_station_binding: nil}))

harbor = AtRestHarbor.read(sources).harbor
[from, center, _] = harbor.r59
wall = harbor.four
direction = sub(center, from)
[a, b, c, d] = wall.face
to_b = &CardRelationings.point(&1, "B")
b_face = Enum.map(wall.face, to_b)
returned = ProjectioningManifold.incidence(b_face, to_b.(from), sub(to_b.(center), to_b.(from)))
mixed = ProjectioningManifold.incidence(b_face, from, direction)
reverse = ProjectioningManifold.incidence(wall.face, from, scale(direction, -1))
opposed = ProjectioningManifold.incidence([a, d, c, b], from, direction)
degenerate =
  try do
    ProjectioningManifold.incidence([a, a, c, d], from, direction)
  rescue
    ArithmeticError -> :arithmetic_error
  end
:arithmetic_error = degenerate
nil = ProjectioningManifold.incidence(wall.face, from, [0, 0, 0])
near = fn actual, expected -> Enum.zip(actual, expected) |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-9 end) end
true = wall.center.inside and wall.center.parameter > 0
true = near.(wall.center.uv, [0.5, 0.5])
false = wall.off_face.inside
true = near.(wall.off_face.uv, [1.0625, 0.5])
true = returned.inside and near.(returned.uv, wall.center.uv)
true = is_nil(mixed) or not mixed.inside or not near.(mixed.uv, wall.center.uv)
true = reverse.parameter < 0 and reverse.inside
true = opposed.signed * wall.center.signed < 0 and opposed.inside
true = wall.inverse_residual < 1.0e-9
IO.puts(Jason.encode!(%{wall: wall.source_id, center: wall.center, shifted: wall.off_face,
  reciprocal: returned, mixed_frame: mixed, reversed_ray: reverse, opposed_order: opposed,
  degenerate: degenerate, zero_direction: nil, inverse_residual: wall.inverse_residual}))

for candidate_module <- candidate_modules do
  Code.compile_file(candidate_module)

  for chart <- ["A", "B"] do
    %{source: source, center: contact, shifted: shifted, boundary: [pa, pb, _pc, pd],
      prepared_basis: [u, v, _w], fitted_contact: nil} =
      apply(AtRestHarbor, :issuing_reference, [sources, chart])

    true = source == sources["reciprocal-five"].source
    true = contact.inside and near.(contact.uv, [0.5, 0.5])
    false = shifted.inside
    true = near.(shifted.uv, [1.0625, 0.5])
    true = near.(sub(pb, pa), scale(u, 1.6))
    true = near.(sub(pd, pa), scale(v, 2.0))
    IO.puts(Jason.encode!(%{candidate_wall: chart, center: contact.uv, shifted: shifted.uv,
      fitted_contact: nil, boundary_basis_agreement: true}))
  end
end
