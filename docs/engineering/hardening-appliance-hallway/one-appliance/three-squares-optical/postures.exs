alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestSeatBack,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  SheetAugmentation
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"241d61a88a580ba00dc1bfe206568cb56e92a969" = build = String.trim(build)
a = SheetAugmentation.waistband("A")
b = SheetAugmentation.waistband("B")

panels =
  Enum.zip_with(a.squares, b.squares, fn x, y ->
    paired = Enum.zip(x["waistband"], y["waistband"])

    max_error =
      paired
      |> Enum.map(fn {p, q} -> norm(sub(p, CardRelationings.native_point(q, "B"))) end)
      |> Enum.max()

    true = max_error < 1.0e-14
    %{a: x, b: y, inverse_residual: max_error}
  end)

[
  %{"from" => 0, "toward" => 1},
  %{"from" => 1, "toward" => 2},
  %{"from" => 2, "toward" => 3}
] = a.wedges

transitions =
  Enum.zip_with(a.wedges, b.wedges, fn from, toward ->
    %{
      office: FurnishingSurface.appointed_posture(from["office"]),
      legacy_office: from["office"],
      panel_order: [from["from"], from["toward"]],
      a_edges: from["edges"],
      b_edges: toward["edges"]
    }
  end)

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
seat = AtRestSeatBack.read(CardMotor.initial(), sources)

IO.puts(
  Jason.encode!(%{
    build: build,
    waist: %{panels: panels, transitions: transitions},
    seat_back:
      Map.take(seat, [
        :source,
        :from_here,
        :groundward,
        :over_across,
        :mounted,
        :seat_edge,
        :seat_chord
      ]),
    flats: AtRestTableGauge.flats(),
    gauge: AtRestTableGauge.gauge()
  })
)
