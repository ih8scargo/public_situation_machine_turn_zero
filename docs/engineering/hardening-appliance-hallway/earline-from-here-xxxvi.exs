alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRecursive,
  AtRestScene,
  TraversalingPurchase,
  Computatorium,
  CardRelationings
}

m = TraversalingPurchase.medium()
atlas = AtRestRecursive.atlas(Map.new(AtRestScene.read().things, &{&1.id, &1}))
true = atlas.cup == m["soundCup"]
true = atlas.seating.binding.ground == m["zero"]

points =
  Map.take(m, ~w(zero groundward sacral seat soundCup))
  |> Map.merge(%{
    "screen" => atlas.center,
    "W" => atlas.seating.issuing,
    "S" => atlas.seating.eye,
    "Q" => Enum.at(Enum.at(atlas.seating.binding.squares, 3).placed, 2)
  })

frames =
  for side <- ["A", "B"], into: %{} do
    {side,
     Map.new(points, fn {key, p} ->
       q = CardRelationings.point(p, side)
       restored = CardRelationings.native_point(q, side)
       true = Enum.zip(p, restored) |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-9 end)
       {key, q}
     end)}
  end

paths = Computatorium.registration().inscriptions |> Map.new(&{&1.id, &1.points})

IO.puts(
  Jason.encode!(%{
    frames: frames,
    cylinder: atlas.sweep.cylinder,
    axis: atlas.seating.sacral_axis,
    paths: Map.take(paths, ~w(xt-to-xt xt-to-yt yt-to-xt yt-to-yt six)),
    closure: PublicSituationMachineTurnZero.Architecture.ClosingFraming.offices(),
    cupStock: m["machinePiece"]["fittings"]["cup"],
    axle: PublicSituationMachineTurnZero.Architecture.AtRestAxleSection.read(),
    post: atlas.seating.excursion.post
  })
)
