defmodule PublicSituationMachineTurnZero.Architecture.AtRestOutreading do
  @moduledoc "Reference-only center, Letter and finite course reads for the Common Diorama."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    InscriptionResolution,
    ProjectioningLaw,
    RoundaboutRegarding,
    SeventhReference
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @intervals [10, 12, 16, 24]
  @law "ac8d5a5bcce9098ab2936f61fbe6bc67d41e536d · Projectioning Law · N18/M19"
  @appointment "b34d3cf113af264b162250beb49ef6630dcb12df · CR-147 ONE through SEVEN"

  def read(helix) do
    source_letters = InscriptionResolution.letters()
    u13 = ProjectioningLaw.u13(source_letters)
    lettering = lettering(u13, source_letters)
    marks = AtRestTableGauge.table_marks()

    %{
      appointment: @appointment,
      law: @law,
      lettering: lettering,
      u13: u13,
      braining_stemming: %{
        inscriptions: [
          SeventhReference.inscription_ancestry() | SeventhReference.inscription_references()
        ],
        charts: Map.new(~w(A B), &{&1, face_references(&1, u13)})
      },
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

  @doc "Read the Card Motor's four filed square boundaries in their own signed frames."
  def face_references(chart, u13 \\ %{}) when chart in ~w(A B) do
    project = &CardRelationings.point(&1, chart)
    reference = historical_center(u13, chart)

    Enum.map(CardRelationings.source()["squares"], fn %{
                                                        "id" => id,
                                                        "office" => office,
                                                        "center" => center,
                                                        "boundary" => [a, b, _, d, a] = boundary
                                                      } ->
      origin = project.(center)
      u = unit(sub(b, a))
      v = unit(sub(d, a))
      basis = Enum.map([u, v, cross(u, v)], &ClaspedSections.vector(&1, chart))

      candidates =
        for {corner, index} <- Enum.with_index(Enum.take(boundary, 4), 1) do
          signed = project.(corner)
          local = CardThreshold.chart(signed, origin, basis)
          restored = CardThreshold.resolve(local, origin, basis)
          inverse = CardRelationings.native_point(restored, chart)

          %{
            boundary_index: index,
            point: signed,
            local: local,
            inverse: inverse,
            residual: norm(sub(inverse, corner)),
            center_comparison: center_comparison(reference, signed, basis),
            receiver: nil,
            resolutioning: nil
          }
        end

      %{
        id: id,
        office: office,
        source: "priv/grounding/twentieth/lawful-relationings.json#/squares",
        origin: origin,
        basis: basis,
        boundary: Enum.map(boundary, project),
        candidates: candidates,
        historical_center: reference,
        center_comparison: center_comparison(reference, origin, basis),
        mounted_receiver: nil,
        mounting_refusal:
          "Same-occurrence CENTER, independently oriented Bearing, transverse axis and two supported tine contacts are required in one owner-local finite receiver."
      }
    end)
  end

  defp historical_center(%{id: id, charts: charts, zeroeth: %{source: source}}, chart) do
    %{center: center, zeroeth: %{direction: bearing}} = Map.fetch!(charts, chart)
    %{id: id, source: source, point: center, bearing: bearing}
  end

  defp historical_center(_, _), do: nil

  defp center_comparison(nil, _, _), do: nil

  defp center_comparison(%{point: center}, point, basis) do
    forward = sub(point, center)
    reverse = sub(center, point)
    local_forward = CardThreshold.chart(point, center, basis)
    local_reverse = CardThreshold.chart(center, point, basis)
    restored = CardThreshold.resolve(local_reverse, point, basis)

    %{
      forward: forward,
      reverse: reverse,
      face_forward: local_forward,
      face_reverse: local_reverse,
      restored_center: restored,
      residual: norm(sub(restored, center))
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

  defp lettering(
         %{id: id, cage_center: cage_point, normalized_center: center, contrary: contrary},
         native
       ) do
    source = "civic-registration.json#/registration/inscription/letters"
    appointed = %{id: id, cage_point: cage_point, center: center}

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
      pretend: %{from: [18, 25], toward: id, mark: nil},
      actual: %{appointed: appointed, contrary: contrary, finite_line: nil}
    }
  end

  defp lettering(%{refusal: refusal}, _), do: %{refusal: refusal}

  defp pretend_returns(%{boundary: %{point: [_ | _] = origin}, actual: actual}, chart) do
    from = CardRelationings.point(origin, chart)

    for %{id: id, cage_point: [_ | _] = point} <- [actual.appointed] do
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
