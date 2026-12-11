# Run from d4c065464fc494e1a7265e148e2301e5892a4ec0 with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  OriginatingStanding,
  SheetAugmentation,
  TheatreStanding
}

import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

lengths = fn points ->
  points |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)
end

charts = fn points ->
  b = Enum.map(points, &CardRelationings.point(&1, "B"))
  recovered = Enum.map(b, &CardRelationings.native_point(&1, "B"))
  residual = Enum.zip_with(points, recovered, &norm(sub(&1, &2))) |> Enum.max()
  assert residual < 1.0e-9
  %{a: points, b: b, recovered: recovered, residual: residual}
end

[west, east] = Computatorium.native_world()["eight"]
[x0, y0, z0] = west
[x1, _, _] = east
assert_in_delta x1 - x0, 8, 1.0e-9

# Explicitly detached symmetric trial on the native rear-edge endpoints.
# The actual Gallery mount and developed Waistband endpoints are still held.
h = :math.sqrt(11) / 2
boundary = [[x0, y0, z0], [x0 + 2.5, y0 + h, z0], [x1 - 2.5, y0 + h, z0], [x1, y0, z0]]
assert Enum.all?(lengths.(boundary), &(abs(&1 - 3) < 1.0e-9))
assert_in_delta norm(sub(List.last(boundary), hd(boundary))), 8, 1.0e-9

band = SheetAugmentation.waistband("A")
assert length(band.squares) == 4
assert length(band.wedges) == 3

initial = CardMotor.initial()
proposal = FurnishingSurface.ordinary_proposal(initial)
road = FurnishingSurface.road_registration(proposal)
crossing = get_in(OriginatingStanding.read(), ["charts", "A", "landmarks", "crossing"])
table = TheatreStanding.referent("table")

IO.puts(
  Jason.encode!(
    %{
      trial: %{
        scope:
          "Detached feasibility trial on EIGHT rear reference. No mounted Gallery/Waistband correspondence.",
        endpoint_ids: ["left endpoint", "first THREE", "second THREE", "right endpoint"],
        developed_addresses: [0, 3, 6, 9],
        across_x_addresses: Enum.map(boundary, &hd/1),
        lengths: lengths.(boundary),
        reach: norm(sub(List.last(boundary), hd(boundary))),
        hinge_offset: h,
        signed_points: charts.(boundary)
      },
      actual_waistband: %{
        panel_count: length(band.squares),
        connector_lengths:
          Enum.map(band.wedges, fn row ->
            %{
              from: row["from"],
              toward: row["toward"],
              office: row["office"],
              lengths: Enum.map(row["edges"], fn [a, b] -> norm(sub(b, a)) end)
            }
          end)
      },
      actual_ordinary_road: Map.take(road, ~w(identity developed chord)),
      crossing_and_table: charts.([crossing, table]),
      independent_cabinet: Computatorium.intervening()
    },
    pretty: true
  )
)
