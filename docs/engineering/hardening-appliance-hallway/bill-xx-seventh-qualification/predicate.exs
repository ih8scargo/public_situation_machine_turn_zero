defmodule Bill.SeventhQualification do
  @moduledoc """
  Detached inspection of authenticated inputs. The writer must retrieve the
  current issue, pairing and grant independently. This module does not issue a
  Needle, authorize a grant, attest a mount or write a TURN.
  """

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestOnOn,
    CardRelationings,
    CardThreshold,
    ProjectioningManifold,
    SensoryRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, dot: 2, cross: 2, norm: 1, unit: 1]

  # Existing incidence comparison precision. No stock or mounting allowance.
  @epsilon 1.0e-9
  @required ~w(holding file_revision term material turn opening needle head tail phase)a

  def check(issue, pairing, receiver, chart) when chart in ["A", "B"] do
    with {:ok, occurrence} <- carried_source(issue, pairing, receiver),
         {:ok, offices} <- offices(issue, pairing, occurrence),
         {:ok, sign} <- reciprocal(chart, source_points(offices, receiver)),
         {:ok, result} <- passage(offices, pairing, receiver, sign) do
      {:ok, result}
    end
  end

  def check(_, _, _, _), do: {:error, :unknown_chart}

  @doc "Read an authenticated completed closure and an independently elected Tone."
  def closure_tone(
        %{
          id: id,
          occurrence: %{phase: :carried} = occurrence,
          outcome: :completed,
          extent: %{chord: chord, developed: developed, resolved: resolved}
        },
        %{guard: guard, occurrence: occurrence, elected: true, hz: _, level: _} = tone,
        %MapSet{} = emitted
      )
      when is_binary(id) and byte_size(id) > 0 and is_binary(guard) and byte_size(guard) > 0 do
    key = {occurrence.holding, occurrence.term, occurrence.turn, id}

    with false <- MapSet.member?(emitted, key),
         %{"eligible" => true} = measurement <-
           SensoryRegarding.ratio(chord, developed, resolved),
         {:ok, sound} <- AtRestOnOn.comparison(measurement, tone) do
      {:ok, %{event_key: key, tone_guard: guard, comparison: sound}}
    else
      true -> {:error, :closure_already_emitted}
      _ -> {:error, :no_eligible_resolved_extent}
    end
  end

  def closure_tone(_, _, _), do: {:error, :missing_completed_closure_or_elected_tone}

  # Called only for exact records read from their own record authorities.
  defp carried_source(
         %{occurrence: %{phase: :carried} = occurrence, frame_id: source},
         %{occurrence: paired, source_frame: source, fold_event: fold},
         %{authorization: grant, incoming: incoming, phase: :receiving} = receiver
       ) do
    cond do
      Enum.any?(@required, &is_nil(occurrence[&1])) or is_nil(source) ->
        {:error, :missing_issuing_source}

      occurrence != paired or occurrence != incoming ->
        {:error, :different_material_occurrence}

      is_nil(fold) ->
        {:error, :missing_fold}

      not authorized?(grant, occurrence, receiver, source) ->
        {:error, :receiving_authority}

      true ->
        {:ok, occurrence}
    end
  end

  defp carried_source(nil, _, _), do: {:error, :missing_issuing_source}
  defp carried_source(_, _, _), do: {:error, :missing_carried_correspondence}

  defp authorized?(
         %{event: event, owner: owner, source: source, incoming: incoming},
         incoming,
         %{owner: owner, frame_id: source, mode: mode},
         issuing_frame
       )
       when is_binary(event) and byte_size(event) > 0 and is_binary(source) and
              byte_size(source) > 0 do
    case mode do
      :same_holding -> owner == incoming.holding
      :independent -> owner != incoming.holding and source != issuing_frame
      _ -> false
    end
  end

  defp authorized?(_, _, _, _), do: false

  defp offices(
         %{
           tip_patch: %{id: tip_id, occurrence: tip_source} = tip,
           traversaling_subarc: %{id: arc_id, occurrence: arc_source} = arc
         },
         %{tip_patch: tip_id, traversaling_subarc: arc_id},
         occurrence
       )
       when is_binary(tip_id) and is_binary(arc_id) and tip_id != arc_id do
    cond do
      occurrence != tip_source or occurrence != arc_source ->
        {:error, :foreign_office_source}

      not tip_patch?(tip) ->
        {:error, :terminal_patch_measure_or_order}

      not subarc?(arc) ->
        {:error, :subarc_measure_or_order}

      true ->
        {:ok, %{tip_patch: tip.boundary, traversaling_subarc: arc.points}}
    end
  end

  defp offices(_, _, _), do: {:error, :distinct_ordered_offices_required}

  # The issuing authority identifies the actual measured edge of this patch.
  # This synthetic comparator makes no appointment of area, arc or clearance.
  defp tip_patch?(%{
         boundary: [a, b, c, d] = corners,
         measured_edge: edge,
         tangent: tangent,
         normal: normal
       })
       when edge in 0..3 do
    edges = Enum.zip(corners, [b, c, d, a])
    {from, toward} = Enum.at(edges, edge)

    with true <- Enum.all?(corners, &point?/1) and point?(tangent) and point?(normal),
         true <- close?(norm(sub(toward, from)), 0.01),
         true <- close_vector?(unit(sub(toward, from)), tangent),
         true <- rectangle?(corners) do
      close_vector?(unit(cross(sub(b, a), sub(d, a))), normal)
    else
      _ -> false
    end
  end

  defp tip_patch?(_), do: false

  # Samples, developed parameters and endpoint tangents are all source inputs.
  # For a curved native interval, replace the polyline witness with its source
  # evaluator. This comparator verifies an explicit piecewise-linear witness.
  defp subarc?(%{points: [_, _ | _] = points, parameters: params, tangents: [first, last]}) do
    if Enum.all?(points, &point?/1) and Enum.all?(params, &is_number/1) and
         length(points) == length(params) and point?(first) and point?(last) do
      vectors = Enum.zip_with(tl(points), points, &sub/2)
      intervals = Enum.zip_with(tl(params), params, &Kernel.-/2)
      segment_measures = Enum.zip_with(vectors, intervals, &close?(norm(&1), &2))

      Enum.all?(intervals, &(&1 > @epsilon)) and close?(Enum.sum(intervals), 0.01) and
        Enum.all?(segment_measures) and
        close_vector?(unit(hd(vectors)), first) and close_vector?(unit(List.last(vectors)), last)
    else
      false
    end
  end

  defp subarc?(_), do: false

  defp source_points(offices, receiver) do
    offices.tip_patch ++
      offices.traversaling_subarc ++
      List.wrap(receiver[:entry][:corners]) ++ List.wrap(receiver[:exit][:corners])
  end

  defp reciprocal(chart, points) do
    sign = &CardRelationings.point(&1, chart)

    if Enum.all?(points, fn p ->
         point?(p) and close_vector?(p, CardRelationings.native_point(sign.(p), chart))
       end) do
      {:ok, sign}
    else
      {:error, :reciprocal_source}
    end
  end

  defp passage(offices, %{from: from, to: to, travel: travel}, receiver, sign) do
    with true <- frame?(from) and frame?(to) and point?(travel) and norm(travel) > @epsilon,
         true <- boundary?(receiver[:entry]) and boundary?(receiver[:exit]) do
      place = fn p ->
        local = CardThreshold.chart(p, from.origin, from.basis)
        mapped = CardThreshold.resolve(local, to.origin, to.basis)
        reverse = CardThreshold.chart(mapped, to.origin, to.basis)
        {mapped, close_vector?(CardThreshold.resolve(reverse, from.origin, from.basis), p)}
      end

      checks =
        Map.new(offices, fn {kind, points} ->
          hits =
            Enum.map(points, fn p ->
              {start, start_ok} = place.(p)
              {ending, end_ok} = place.(add(p, travel))

              if start_ok and end_ok do
                ray = sub(sign.(ending), sign.(start))
                first = hit(receiver.entry, sign.(start), ray, sign)
                last = hit(receiver.exit, sign.(start), ray, sign)

                with %{parameter: t1} <- first, %{parameter: t2} <- last, true <- t1 < t2 do
                  %{entry: first, exit: last}
                else
                  _ -> nil
                end
              end
            end)

          {kind, hits}
        end)

      if Enum.all?(checks, fn {_, hits} -> Enum.all?(hits, &is_map/1) end),
        do: {:ok, checks},
        else: {:error, {:finite_material_passage, checks}}
    else
      false -> {:error, :missing_or_invalid_finite_frame}
    end
  end

  defp passage(_, _, _, _), do: {:error, :missing_or_invalid_finite_frame}

  defp hit(boundary, source, direction, sign) do
    corners = Enum.map(boundary.corners, sign)

    case ProjectioningManifold.incidence(corners, source, direction) do
      %{inside: true, parameter: t, signed: signed} = hit
      when t > @epsilon and t < 1 - @epsilon ->
        if boundary.direction_sign * signed > @epsilon, do: hit

      _ ->
        nil
    end
  end

  defp boundary?(%{corners: corners, direction_sign: sign}) when sign in [-1, 1],
    do: rectangle?(corners)

  defp boundary?(_), do: false

  defp rectangle?([a, b, c, d] = corners) do
    if Enum.all?(corners, &point?/1) do
      u = sub(b, a)
      v = sub(d, a)

      norm(u) > @epsilon and norm(v) > @epsilon and close?(dot(unit(u), unit(v)), 0) and
        close_vector?(add(b, v), c)
    else
      false
    end
  end

  defp rectangle?(_), do: false

  defp frame?(%{origin: origin, basis: [x, y, z]}) do
    Enum.all?([origin, x, y, z], &point?/1) and
      Enum.all?([x, y, z], &close?(norm(&1), 1)) and close?(dot(x, y), 0) and
      close_vector?(cross(x, y), z)
  end

  defp frame?(_), do: false
  defp point?([x, y, z]), do: Enum.all?([x, y, z], &is_number/1)
  defp point?(_), do: false
  defp close?(a, b), do: abs(a - b) < @epsilon
  defp close_vector?(a, b), do: norm(sub(a, b)) < @epsilon
end
