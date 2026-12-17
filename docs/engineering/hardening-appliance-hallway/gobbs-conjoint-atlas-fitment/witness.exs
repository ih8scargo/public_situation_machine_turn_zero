alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  AtRestScene,
  CardRelationings,
  ProjectioningManifold
}

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
crossing = sources["projectioning-crossing"]
names = ~w(lower-left upper-left upper-right lower-right)

charts =
  for chart <- ~w(A B), into: %{} do
    rows = Enum.map(names, &ProjectioningManifold.corner_regard(crossing, &1, chart))
    [first | _] = rows
    true = length(Enum.uniq_by(rows, & &1.selected.from)) == 4
    true = Enum.all?(rows, &(&1.regard == first.regard and &1.selected.inverse_residual < 1.0e-9))
    true = Enum.all?(first.local_registrations, &(&1.extent == 4))
    true = first.diagonals.a.from != first.diagonals.b.toward

    %{inside: true, parameter: parameter} =
      AtRestHarbor.issuing_reference(sources, chart).prepared_through.wall

    true = parameter > 0 and parameter < 1
    {chart, %{crossing: rows, wall: AtRestHarbor.issuing_reference(sources, chart)}}
  end

nil = ProjectioningManifold.corner_regard(crossing, "foreign-corner", "A")
nil = ProjectioningManifold.corner_regard(crossing, hd(names), "C")

for {a, b} <- Enum.zip(charts["A"].crossing, charts["B"].crossing) do
  true =
    a.selected.from == CardRelationings.native_point(b.selected.from, "B") or
      Enum.zip(a.selected.from, CardRelationings.native_point(b.selected.from, "B"))
      |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-9 end)
end

File.write!(System.fetch_env!("PSM_EVIDENCE"), Jason.encode!(charts, pretty: true) <> "\n")
