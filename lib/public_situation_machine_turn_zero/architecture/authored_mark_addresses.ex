defmodule PublicSituationMachineTurnZero.Architecture.AuthoredMarkAddresses do
  @moduledoc "Ordered occurrence identities for accepted authored grapheme slots."

  alias PublicSituationMachineTurnZero.Architecture.{FurnishingSurface, SameMaterialSource}

  def revise(text, earlier, region, source) do
    revision = FurnishingSurface.digest(text)
    earlier = earlier || %{}

    previous =
      if earlier["region"] == region && earlier["source"] == source,
        do: Enum.group_by(earlier["marks"] || [], & &1["mark"]),
        else: %{}

    # Equal indistinguishable occurrences retain prior same-mark order.
    {marks, _} =
      text
      |> String.graphemes()
      |> Enum.with_index(1)
      |> Enum.map_reduce(previous, fn {mark, address}, available ->
        {identity, available} =
          case Map.get(available, mark, []) do
            [old | rest] -> {old["identity"], Map.put(available, mark, rest)}
            [] -> {digest({region, source, revision, address, mark}), available}
          end

        {%{
           "identity" => identity,
           "mark" => mark,
           "address" => address,
           "cumulativeCount" => address
         }, available}
      end)

    %{
      "revision" => revision,
      "region" => region,
      "source" => source,
      "count" => length(marks),
      "marks" => marks
    }
  end

  def bind(nil, _road, _prior), do: nil

  def bind(ledger, road, prior) do
    bound =
      Map.merge(ledger, %{
        "road" => Map.take(road, ~w(registration interval developed)),
        "priorMaterial" => prior,
        "reservedMarkAddresses" => Enum.map(ledger["marks"], & &1["address"]),
        "extentPerMark" => nil,
        "markDerivedExtent" => nil
      })

    case SameMaterialSource.reserve(ledger) do
      nil ->
        bound

      reservation ->
        Map.merge(bound, %{
          "extentPerMark" => 1,
          "markDerivedExtent" => reservation.extent,
          "cubicalReservation" => SameMaterialSource.reservation_fields(reservation)
        })
    end
  end

  defp digest(value),
    do: FurnishingSurface.digest(:erlang.term_to_binary(value, [:deterministic]))
end
