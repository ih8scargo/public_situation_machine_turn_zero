defmodule PublicSituationMachineTurnZero.Architecture.J06ReferenceIncidence do
  @moduledoc "Compare the filed J06 reference and the receiver's prepared Cloth without replacing either."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    ClaspedSections,
    DirectedSleeve,
    EighthTurnComparison,
    ProjectioningManifold,
    WorkshopNeedleCollar
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9

  def read(%{j06_reference: %{} = reference} = registration, issuing, receiving, bounds, pairs) do
    purchase = registration.purchase.origin

    %{
      filed_reference: filed_reference(reference, issuing),
      owner_local: %{
        "A" => local(issuing, purchase),
        "B" =>
          Map.put(local(receiving, purchase), :bearing, registration.prepared_receiver.bearing)
      },
      receiving_cloth: cloth_comparison(registration.prepared_cloth, pairs, receiving, bounds),
      eighth_turn: EighthTurnComparison.read(receiving, bounds, registration.prepared_receiver),
      mounted_seventh: nil
    }
  end

  def read(_, _, _, _, _), do: nil

  defp filed_reference(reference, issuing) do
    charts =
      Map.new(~w(A B), fn chart ->
        frame = fn %{"point" => point, "basis" => basis, "address" => address} ->
          %{
            origin: CardRelationings.point(point, chart),
            basis: Enum.map(basis, &ClaspedSections.vector(&1, chart)),
            address: address
          }
        end

        {chart, %{from: frame.(reference.from), toward: frame.(reference.toward)}}
      end)

    near = get_in(issuing, [:seams, :near_aperture])
    monitor = get_in(issuing, [:seams, :monitor_stock_near])
    four = get_in(issuing, [:seams, :projected_four])
    screen = surface(reference.screen)

    %{
      source: reference.source,
      turn: reference.turn,
      phase: issuing.phase,
      road: reference.road,
      charts: charts,
      screen: screen,
      literal_near: plane_comparison(screen, charts["A"], near),
      monitor_stock: plane_comparison(screen, charts["A"], monitor),
      projected_four: plane_comparison(screen, charts["A"], four)
    }
  end

  defp plane_comparison(screen, frames, %{corners: corners, source: source}) do
    right = surface(corners)
    alignment = dot(screen.normal, right.normal)
    signed_distance = &dot(sub(&1, hd(corners)), right.normal)
    distances = Enum.map(screen.corners, signed_distance)

    %{
      face: right,
      source: source,
      normal_alignment: alignment,
      signed_corner_distances: distances,
      j06_frames:
        Map.new(frames, fn {end_of_road, %{origin: origin, basis: [_, _, normal]}} ->
          {end_of_road,
           %{
             signed_distance: signed_distance.(origin),
             normal_alignment: dot(normal, right.normal)
           }}
        end),
      coincident:
        abs(abs(alignment) - 1) < @tolerance and
          Enum.all?(distances, &(abs(&1) < @tolerance))
    }
  end

  defp plane_comparison(_, _, _), do: nil

  defp local(side, purchase) do
    target = CardRelationings.point(purchase, side.chart)

    %{
      chart: side.chart,
      turn: side.turn,
      phase: side.phase,
      here: side.here,
      saved_screen: surface(side.screen),
      seventh: surface(side.section),
      screen_rays: side.rays,
      seventh_rays:
        Map.new(side.rays, fn {name, ray} ->
          {name,
           %{
             retained: ProjectioningManifold.incidence(side.section, ray.origin, ray.direction),
             toward_purchase:
               ProjectioningManifold.incidence(side.section, ray.origin, sub(target, ray.origin))
           }}
        end)
    }
  end

  defp cloth_comparison(nil, _, _, _), do: nil

  defp cloth_comparison(
         %{"transported" => corners, "sailclothSource" => source} = cloth,
         pairs,
         receiving,
         bounds
       ) do
    chart = receiving.chart
    sign = &CardRelationings.point(&1, chart)
    prepared = face_comparison(Enum.map(corners, sign), pairs, receiving, bounds)

    trials =
      Enum.map(WorkshopNeedleCollar.cloth_elevation_trials(corners, sign), fn trial ->
        comparison = face_comparison(trial.corners_after, pairs, receiving, bounds)

        shifts =
          Enum.zip_with(prepared.depths, comparison.depths, fn from, toward ->
            if is_number(from) and is_number(toward), do: toward - from
          end)

        trial
        |> Map.put(:comparison, comparison)
        |> Map.put(:depth_changes_from_prepared, shifts)
      end)

    %{
      source: source,
      chart: chart,
      phase: receiving.phase,
      collar: %{
        source: cloth["collarSource"],
        origin: sign.(cloth["collar"]),
        basis: Enum.map(cloth["collarBasis"], &ClaspedSections.vector(&1, chart)),
        inverse_residual: cloth["inverseResidual"]
      },
      interpretation: "Prepared Collar registration and scoped rigid Cloth rail comparisons",
      prepared: prepared,
      trials: trials
    }
  end

  defp face_comparison(corners, pairs, receiving, [first, last]) do
    chart = receiving.chart
    sign = &CardRelationings.point(&1, chart)

    traces =
      Enum.map(pairs, fn {from, toward} ->
        DirectedSleeve.trace(sign.(from), sign.(toward), corners, chart)
      end)

    %{
      face: surface(corners),
      traces: traces,
      depths:
        Enum.map(traces, fn row ->
          if row.hit, do: first + row.hit.parameter * (last - first)
        end),
      through_selected_span: Enum.all?(traces, &(&1.position == "through")),
      rays:
        Map.new(receiving.rays, fn {name, ray} ->
          {name, ProjectioningManifold.incidence(corners, ray.origin, ray.direction)}
        end)
    }
  end

  defp surface([a, b, _, d] = corners) do
    %{corners: corners, normal: unit(cross(sub(b, a), sub(d, a)))}
  end
end
