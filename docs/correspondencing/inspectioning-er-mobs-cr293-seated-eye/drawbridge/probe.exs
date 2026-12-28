defmodule Drawbridge30Test do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGalleryCourse,
    AtRestQuadrangling,
    ClaspedSections,
    AtRestFiveStations,
    AtRestTableGauge,
    AtRestGroundwardGallery,
    CardMotor,
    CardThreshold
  }

  test "both signed reads preserve all station addresses and refuse detent inference" do
    g = AtRestGalleryCourse.read(%{})

    charts =
      Map.new(~w(A B), fn k ->
        r = g.charts[k].roundabout
        assert Enum.map(r.stations, & &1.station) == Enum.to_list(24..28)
        assert Enum.all?(r.stations, &is_nil(&1.detent))

        courses =
          Map.new(r.courses, fn {id, x} -> {id, Map.take(x, [:centered, :extended, :cob])} end)

        {k,
         %{
           stations: r.stations,
           square:
             Map.take(AtRestQuadrangling.comparison(k), [
               :center,
               :flat,
               :raised_b,
               :material_half_endpoints
             ]),
           stock: Map.take(ClaspedSections.table(k), [:center, :radius, :bore, :cob, :top]),
           courses: courses,
           table: AtRestFiveStations.table_frame(k),
           post: AtRestGroundwardGallery.bellows(CardMotor.initial(), k).slices
         }}
      end)

    IO.puts(
      "DATA " <>
        Jason.encode!(%{
          charts: charts,
          gauge: AtRestTableGauge.gauge().section,
          bellows: CardThreshold.source()["bellows"]
        })
    )
  end
end
