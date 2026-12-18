defmodule PublicSituationMachineTurnZero.Architecture.EighthTurnComparison do
  @moduledoc "Detached receiving-face comparisons at the prepared owner’s signed local references."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    DirectedSleeve,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def read(
        %{chart: chart, section: corners, traces: traces, phase: phase} = side,
        bounds,
        receiver
      ) do
    medium = TraversalingPurchase.medium()
    axle = AtRestAxleSection.read()
    axis = ClaspedSections.vector(ProjectioningManifold.bearing_axis(), chart)
    sign = &CardRelationings.point(&1, chart)
    sacral = sign.(medium["sacral"])
    axle_origin = sign.(axle.origin)
    turn = Computatorium.measures().footing_turn * 360

    original = comparison(corners, traces, side.rays, bounds, chart)

    trials =
      for {office, pivot, degrees} <- [
            {"saved-screen", receiver.receiver.origin, turn},
            {"seated-here", side.here, turn},
            {"sacral", sacral, turn},
            {"table", receiver.second_table.pivot, turn},
            {"sacral-opposite", sacral, -turn},
            {"sacral-half-angle", sacral, turn / 2}
          ],
          into: %{} do
        rotated = rotate(corners, pivot, axis, degrees)
        returned = rotate(rotated, pivot, axis, -degrees)

        {office,
         Map.merge(comparison(rotated, traces, side.rays, bounds, chart), %{
           degrees: degrees,
           pivot: pivot,
           inverse_residual: Enum.zip_with(corners, returned, &norm(sub(&1, &2))) |> Enum.max()
         })}
      end

    %{
      standing: "Prepared receiver · detached face trials",
      chart: chart,
      phase: phase,
      bounds: bounds,
      appointed_turn_degrees: turn,
      comparison_axis: axis,
      original: original,
      trials: trials,
      split: split(original, trials["sacral"], traces, bounds),
      native_references: %{
        axle_origin: axle_origin,
        axle_axis: ClaspedSections.vector(List.last(axle.basis), chart),
        gimbal_axis: ClaspedSections.vector(medium["gimbalizing"]["axis"], chart),
        sacral: sacral,
        sacral_off_axle: norm(cross(sub(sacral, axle_origin), axis)),
        hips: Map.new(medium["hips"], fn {side, point} -> {side, sign.(point)} end),
        own_door: receiver.second_table.door,
        own_bearing: receiver.bearing,
        doors: Enum.map(ResponsiveApproach.source()["doors"], &Map.take(&1, ~w(id bearing)))
      },
      required:
        "Elected local rail station, signed pivot and axis, both Arc attachments and loaded SEVENTH in one occurrence."
    }
  end

  defp rotate(corners, pivot, axis, degrees) do
    radians = degrees * :math.pi() / 180
    Enum.map(corners, &add(pivot, RoomRibbon.rotate(sub(&1, pivot), axis, radians)))
  end

  defp comparison([a, b, _, d] = face, traces, rays, [first, last], chart) do
    samples =
      Enum.map(traces, fn %{from: from, toward: toward} ->
        DirectedSleeve.trace(from, toward, face, chart)
      end)

    depths =
      Enum.map(samples, fn row ->
        if row.hit, do: first + (last - first) * row.hit.parameter
      end)

    nearest_early =
      samples
      |> Enum.zip(depths)
      |> Enum.with_index()
      |> Enum.flat_map(fn
        {{%{hit: %{inside: true}}, depth}, index} when depth < first ->
          [%{boundary: index + 1, depth: depth, gap: first - depth}]

        _ ->
          []
      end)
      |> Enum.min_by(& &1.gap, fn -> nil end)

    optics =
      Map.new(rays, fn {id, ray} ->
        {id, ProjectioningManifold.incidence(face, ray.origin, ray.direction)}
      end)

    %{
      face: face,
      normal: unit(cross(sub(b, a), sub(d, a))),
      traces: samples,
      depths: depths,
      nearest_early: nearest_early,
      through_selected_span: Enum.all?(samples, &(&1.position == "through")),
      rays: optics,
      forward_light_on_trial:
        match?(%{inside: true, parameter: parameter} when parameter > @epsilon, optics["light"])
    }
  end

  defp split(
         %{nearest_early: %{boundary: boundary, gap: original}},
         %{nearest_early: %{boundary: boundary, gap: trial}},
         traces,
         [first, last]
       ) do
    residual = original / 2 - trial
    %{from: from, toward: toward} = Enum.at(traces, boundary - 1)
    scale = norm(sub(toward, from)) / (last - first)

    %{
      unit: "selected source depth",
      boundary: boundary,
      original: original,
      trial: trial,
      original_half: original / 2,
      trial_half: trial / 2,
      residual: residual,
      each_unsigned_magnitude: abs(residual / 2),
      offered_edge_units_per_depth: scale,
      each_along_offered_edge: abs(residual / 2) * scale,
      signed_arc_conversion: nil,
      required:
        "Same-occurrence arc parameters, signed transport and inverse for both mounted PINNINGs."
    }
  end

  defp split(_, _, _, _), do: nil
end
