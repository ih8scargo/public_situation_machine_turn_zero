defmodule PublicSituationMachineTurnZero.Architecture.AtRestHailingMarble do
  @moduledoc "Read-only FIVE and Crystal Ball Elevator references for an already-authorized Hailing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNinthResolution,
    AtRestReadiness,
    AtRestRestep,
    AtRestStorybooking,
    HelicalNext,
    NinthPerch
  }

  @authority "7ad831bbd6cbb378330a2f1e81dfafa79299c413"

  def present(
        "metadata",
        %{metadata: %{purpose: "harbor-regard"}, visitor: %{chart: chart}} = reply,
        cards,
        %{"projectioning-crossing" => crossing}
      )
      when chart in ["A", "B"] do
    if reply[:receipt] || reply[:hailingReceived] do
      reply
    else
      reference = HelicalNext.reference()
      perch = NinthPerch.read()

      charts =
        Map.new(["A", "B"], fn face ->
          wharf = NinthPerch.wharf_regard(perch, crossing, face)
          coil = HelicalNext.regarding(reference, face)

          {face,
           %{
             fifth: AtRestStorybooking.following(cards, face).fifth,
             fifth_source: wharf.outing.tuple_source,
             down_from_ninth: wharf.down_from_ninth,
             through_four: wharf.through_four,
             stations:
               Enum.map(coil.stations, fn station ->
                 Map.merge(Map.take(station, [:index, :sample, :degrees]), %{
                   point: station.point.regarded
                 })
               end),
             elevator_source: coil.source,
             installed_join:
               case get_in(reply, [:review, :projected_hailing]) do
                 %{registration: reference, scope: scope, charts: charts} ->
                   %{registration: reference, scope: scope, geometry: Map.fetch!(charts, face)}

                 _ ->
                   nil
               end
           }}
        end)

      Map.put(reply, :marble, %{
        authority: @authority,
        charts: charts,
        receiving_chart: chart,
        wharf: AtRestRestep.wharf_receiving()
      })
    end
  end

  def present(
        "stage-center",
        %{stage: %{hairpin: %{}, chart: chart} = stage} = reply,
        cards,
        %{"projectioning-crossing" => crossing}
      )
      when chart in ["A", "B"] do
    reply
    |> put_in([:stage, :ninth_resolution], AtRestNinthResolution.read(stage, crossing))
    |> put_in([:stage, :readiness], AtRestReadiness.read(stage, cards))
  end

  def present(_, reply, _, _), do: reply
end
