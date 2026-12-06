defmodule PublicSituationMachineTurnZero.Architecture.HarborGauge do
  @moduledoc "Signed Tongue and Gauge comparisons for one appointed Horn pathway."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    Bearingings,
    CardRelationings,
    CardThreshold,
    HarborMouthing,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, scale: 2, sub: 2]

  @tolerance 1.0e-10

  def read(cards, appointment) do
    course = TraversalingPurchase.course(cards)
    turn = Enum.find(course["turns"], &(&1["index"] == appointment["turn"]))
    anchored = turn && turn["anchored"]

    if anchored && anchored["index"] == appointment["courseAddress"] &&
         anchored["six"] > @tolerance do
      trace =
        Enum.map(
          anchored["curvature"]["path"],
          &CardRelationings.native_point(&1, anchored["fromFace"])
        )

      {source, _, mouth} = HarborMouthing.inlet_mark()
      seam = ProjectioningManifold.reliable()["guide"]["origin"]
      seat = CardRelationings.source()["seat"]
      tongue = AnchoredProjectioning.tongue(seam, seat)
      ratio = norm(sub(seat, seam)) / anchored["six"]
      from_basis = ProjectioningManifold.chord_basis(sub(List.last(trace), hd(trace)))
      toward_basis = ProjectioningManifold.chord_basis(sub(seat, seam))

      transferred =
        Enum.map(trace, fn station ->
          station
          |> CardThreshold.chart(hd(trace), from_basis)
          |> scale(ratio)
          |> CardThreshold.resolve(seam, toward_basis)
        end)

      expected = station_references(tongue["path"])
      mouth_readings(source, mouth, anchored, trace, tongue, transferred, expected, ratio)
    end
  end

  defp station_references(tongue) do
    [head | rest] = CardThreshold.source()["seam"]["halfSections"]
    sections = Enum.scan([head | rest], 0, &(length(&1["path"]) - 1 + &2))
    Enum.map([0 | sections], &Enum.at(tongue, &1))
  end

  defp mouth_readings(source, mouth, anchored, trace, tongue, transferred, expected, ratio) do
    error = Enum.zip_with(transferred, expected, &norm(sub(&1, &2))) |> Enum.max()

    Map.new(["A", "B"], fn face ->
      project = &CardRelationings.point(&1, face)
      arc = Bearingings.arc(trace, face)
      stations = Bearingings.arc(transferred, face)
      original = Bearingings.arc(tongue["path"], face)
      fraction = anchored["seven"]["humanFraction"]

      {face,
       %{
         "mouth" => project.(mouth),
         "source" => source,
         "courseAddress" => anchored["index"],
         "horn" => arc,
         "tongueStations" => stations,
         "tongue" => original,
         "chordRatio" => ratio,
         "stationResidual" => error,
         "developedResidual" => abs(stations["developed"] - ratio * arc["developed"]),
         "seatResidual" => norm(sub(List.last(stations["path"]), project.(tongue["seat"]))),
         "chartResidual" => round_trip(arc["path"], trace, face),
         "segmentation" =>
           AnchoredProjectioning.variance(stations["developed"], stations["chord"], fraction),
         "operativeCoupling" => nil
       }}
    end)
  end

  defp round_trip(projected, trace, face) do
    projected
    |> Enum.zip_with(trace, &norm(sub(CardRelationings.native_point(&1, face), &2)))
    |> Enum.max()
  end
end
