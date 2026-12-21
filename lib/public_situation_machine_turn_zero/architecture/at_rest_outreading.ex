defmodule PublicSituationMachineTurnZero.Architecture.AtRestOutreading do
  @moduledoc "Reference-only center, Letter and finite course reads for the Common Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    InscriptionResolution,
    ProjectioningLaw,
    RoundaboutRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @intervals [10, 12, 16, 24]
  @law "ac8d5a5bcce9098ab2936f61fbe6bc67d41e536d · Projectioning Law · N18/M19"
  @appointment "b34d3cf113af264b162250beb49ef6630dcb12df · CR-147 ONE through SEVEN"

  def read(helix) do
    source_letters = InscriptionResolution.letters()
    lettering = lettering(ProjectioningLaw.catalogue(source_letters), source_letters)
    marks = AtRestTableGauge.table_marks()

    %{
      appointment: @appointment,
      law: @law,
      lettering: lettering,
      boundaries:
        Enum.map(@intervals, fn count ->
          for index <- 0..count, do: boundary(count, index)
        end),
      termini: %{
        separate_positions: 13 + 13,
        conditional_shared_positions: 13 + 13 - 1,
        combined_intervals: 12 + 12,
        three_counts: 13 + 13 + 13,
        shared_endpoint: nil
      },
      charts:
        Map.new(~w(A B), fn chart ->
          points = Map.new(marks, &{&1.id, CardRelationings.point(&1.point, chart)})

          {chart,
           %{
             table_from: points["table-left"],
             table_toward: points["table-right"],
             table_center: points["table-center"],
             fixed_seat: CardRelationings.point(helix.seat, chart),
             pretend_returns: pretend_returns(lettering, chart),
             oag:
               Map.new(Computatorium.axes(), fn {k, v} ->
                 {k, ClaspedSections.vector(v, chart)}
               end),
             coil_source: helix.source,
             gallery: %{
               rail_destination: RoundaboutRegarding.rail_destination(chart),
               placed_terminal:
                 CardRelationings.point(List.last(helix.roundabout.spatial).a, chart),
               receiving: nil
             },
             stations: Enum.map(helix.stations, &CardRelationings.point(&1.point, chart)),
             coil: for(half_station <- 0..32, do: interpolate(helix, half_station / 2, chart))
           }}
        end)
    }
  end

  @doc "Keep the zero-based inherited boundary address and give it a signed centered reference."
  def boundary(count, index)
      when count in @intervals and is_integer(index) and index >= 0 and index <= count do
    center = div(count, 2)
    %{intervals: count, index: index, zero: center, signed: index - center}
  end

  def boundary(_, _), do: nil

  def boundary_return(count, signed) when count in @intervals and is_integer(signed),
    do: boundary(count, signed + div(count, 2))

  def boundary_return(_, _), do: nil

  @doc "Outread a chord between adjacent filed helical stations, including either terminal."
  def interpolate(%{stations: stations} = helix, address, chart)
      when is_number(address) and address >= 0 and address <= 16 and chart in ~w(A B) do
    first = min(floor(address), 15)

    [%{index: ^first, point: a, degrees: a_deg}, %{index: last, point: b, degrees: b_deg}] =
      Enum.slice(stations, first, 2)

    weight = address - first
    direction = sub(b, a)

    point =
      case weight do
        zero when zero == 0 -> a
        one when one == 1 -> b
        _ -> add(a, scale(direction, weight))
      end

    signed = CardRelationings.point(point, chart)
    restored = CardRelationings.native_point(signed, chart)
    reciprocal = scale(direction, -1)
    reverse_weight = dot(sub(restored, b), reciprocal) / dot(reciprocal, reciprocal)
    return_address = last - reverse_weight
    filed = placed_sample(helix, address)
    filed_point = CardRelationings.point(filed.point, chart)
    filed_inverse = CardRelationings.native_point(filed_point, chart)

    %{
      address: address,
      signed_address: address - 8,
      neighbors: [first, last],
      weight: weight,
      return_weight: reverse_weight,
      return_address: return_address,
      return_residual: abs(return_address - address),
      point: signed,
      degrees: a_deg + weight * (b_deg - a_deg),
      direction: ClaspedSections.vector(direction, chart),
      reverse: ClaspedSections.vector(reciprocal, chart),
      width: norm(direction),
      filed:
        Map.merge(filed, %{
          point: filed_point,
          chord_gap: norm(sub(filed.point, point)),
          inverse_residual: norm(sub(filed_inverse, filed.point))
        })
    }
  end

  def interpolate(_, _, _), do: nil

  defp placed_sample(%{stations: stations, roundabout: roundabout, next_pitch: pitch}, address) do
    [%{sample: origin}, %{sample: next} | _] = stations
    stride = origin - next
    %{index: index, ordinal: ordinal, sample: registered} = Enum.at(stations, floor(address))
    winding = div(index, div(origin, stride))
    sample = registered - stride * (address - index)
    left = floor(sample)
    right = ceil(sample)
    a = Enum.at(roundabout.spatial, left).a
    b = Enum.at(roundabout.spatial, right).a
    point = add(add(a, scale(sub(b, a), sample - left)), scale(pitch, winding))

    %{
      winding: winding,
      sample: sample,
      sample_bounds: [left, right],
      point: point,
      return_address: index - ordinal + (origin - sample) / stride
    }
  end

  defp lettering(%{source: source, letters: letters}, native) do
    candidates =
      for %{glyph: "U", interval: [first, last]} = letter <- letters do
        original = Enum.at(native, letter.index - 1)
        center_purchase = letter.index - 0.5
        sample = Enum.find(original["samples"], &(&1["purchase"] == center_purchase))

        Map.merge(letter, %{
          word: original["word"],
          center: (first + last) / 2,
          cage_purchase: center_purchase,
          cage_point: sample && sample["point"]
        })
      end

    [n, m] = Enum.slice(native, 17, 2)
    n_terminal = List.last(n["samples"])["point"]
    m_origin = hd(m["samples"])["point"]

    %{
      source: source,
      boundary: %{
        from: n["id"],
        toward: m["id"],
        point: if(n_terminal == m_origin, do: n_terminal)
      },
      appointed_reference: [18, 25],
      bodily_reference: [3, 4],
      pretend: %{from: [18, 25], toward: "U", mark: nil},
      actual: %{candidates: candidates, elected: nil, finite_line: nil}
    }
  end

  defp lettering(%{refusal: refusal}, _), do: %{refusal: refusal}

  defp pretend_returns(%{boundary: %{point: [_ | _] = origin}, actual: actual}, chart) do
    from = CardRelationings.point(origin, chart)

    for %{id: id, cage_point: [_ | _] = point} <- actual.candidates do
      toward = CardRelationings.point(point, chart)

      %{
        id: id,
        from: from,
        toward: toward,
        forward: sub(toward, from),
        reverse: sub(from, toward)
      }
    end
  end

  defp pretend_returns(_, _), do: []
end
