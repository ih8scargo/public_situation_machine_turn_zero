defmodule PublicSituationMachineTurnZero.Architecture.AtRestGaugeStationing do
  @moduledoc "Signed filed Gauge and Ribbon sections carried by the current authorized CENTER."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    AtRestSeamRegarding,
    AtRestTableGauge,
    AtRestTransverseRegarding,
    AtRestTupleship,
    CardRelationings,
    ClaspedSections,
    DirectedHarbor
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  @witness "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
  @footing_source "ProjectioningManifold.one_tenth/0 · native Footing and Tongue correspondence"

  def read(chart, %{
        registration: registration,
        screen: screen,
        term: term,
        road: road,
        selected_section: section
      })
      when chart in ~w(A B) do
    groundward = AtRestAxleRegarding.yt_to_xt(chart)
    landing = ClaspedSections.landing_section(chart)
    footing = ClaspedSections.footing()
    sign = &CardRelationings.point(&1, chart)
    [pan_top] = Enum.take(landing.intervals, -1)
    [_first, terminal] = groundward.course
    beyond_pan = dot(sub(terminal, pan_top.toward), ClaspedSections.vector([0, 1, 0], chart))
    comparison = stationings(chart)
    extent = section && section.authored_extent

    %{
      office: "THIS ONE OSCILLATIONING AIRINESS GAUGE",
      reference: DirectedHarbor.seal({registration, screen, term, road, extent}),
      current: %{
        registration: registration,
        screen: screen,
        term: term,
        road: road,
        extent: extent
      },
      chart: chart,
      axial: %{
        wall: groundward,
        landing: landing,
        above_pan: beyond_pan,
        partition_sum: landing.total_extent + beyond_pan,
        first_required:
          "Recover the ordered same-occurrence bend at FOUR and its supported section."
      },
      footing_tongue: %{
        source: @footing_source,
        footing: Enum.map(footing.projection, sign),
        tongue: Enum.map(footing.here, sign),
        mapped: Enum.map(footing.mapped, sign),
        inverse_residual: footing.residual,
        fitted_support: nil
      },
      stationings: comparison,
      mixing: mixing_route(chart),
      bellows: %{
        source: @witness <> "#/assembly/ribbon",
        slices:
          chart |> AtRestTupleship.ribbon_sections() |> AtRestTransverseRegarding.bellows_slices(),
        station_transform: nil
      },
      monitor_entry: AtRestSeamRegarding.prepared_monitor_entry(),
      station_arrival: nil,
      first_required:
        "The same owner-local finite Gauge receiver, Road tangent and elected LOCK at this exact station."
    }
  end

  defp mixing_route(chart) do
    valve = ClaspedSections.valve()
    [from, pivot] = valve.route.closure_rail
    points = [from, pivot, valve.route.toward]

    extents =
      points |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [a, b] -> norm(sub(b, a)) end)

    signed = Enum.map(points, &CardRelationings.point(&1, chart))

    %{
      source: @witness <> "#/route/ribbon",
      addresses: valve.route.addresses,
      forward: signed,
      reciprocal: Enum.reverse(signed),
      segment_extents: extents,
      developed: Enum.sum(extents),
      installed_actuation: valve.installed_actuation
    }
  end

  defp stationings(chart) do
    case ClaspedSections.operating_stationings(chart) do
      [first, second] = stations ->
        native = Enum.map(stations, &CardRelationings.native_point(&1.center, chart))
        points = Enum.map(stations, & &1.center)
        chord = sub(second.center, first.center)
        up = ClaspedSections.vector([0, 1, 0], chart)
        vertical = dot(chord, up)
        horizontal = :math.sqrt(max(0.0, dot(chord, chord) - vertical * vertical))

        %{
          source: @witness <> "#/route/ribbon",
          scope: :filed_operating_ribbon,
          stations: stations,
          forward: points,
          reciprocal: Enum.reverse(points),
          extent: norm(chord),
          native_elevation_change: vertical,
          inclination: :math.atan2(vertical, horizontal) * 180 / :math.pi(),
          control: Enum.map(points, &AtRestTableGauge.station_reference(&1, chart)),
          finite_face_comparison: AtRestTableGauge.finite_station_course(native, chart),
          station_binding: %{
            phase: :registered_reference,
            road: @witness <> "#/route/ribbon",
            gauge: AtRestTableGauge.gauge().source,
            endpoints: points,
            reciprocal: Enum.reverse(points),
            installed: nil,
            first_missing: :same_occurrence_road_receiver_and_lock
          }
        }

      [] ->
        nil
    end
  end
end
