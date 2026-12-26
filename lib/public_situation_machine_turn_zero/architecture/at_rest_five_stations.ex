defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiveStations do
  @moduledoc "Read the five prepared Station addresses against the seated Sacral–Hip register."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenteredCourse,
    AtRestReadiness,
    AtRestStationRegistration,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    InscriptionResolution,
    ProjectioningLaw,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @gauge_path "docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json"
  @gauge_source Path.expand("../../../" <> @gauge_path, __DIR__)
  @external_resource @gauge_source
  @gauge @gauge_source |> File.read!() |> Jason.decode!()
  @register_path "docs/architecture/inspectioning/one-working-machine/register.json"
  @register Path.expand("../../../" <> @register_path, __DIR__)
  @external_resource @register
  @rise @register |> File.read!() |> Jason.decode!() |> Map.fetch!("deformationTrial")
  @addresses Enum.to_list(24..28)
  @region "cb:EIGHT-region-7"
  @epsilon 1.0e-9

  def read(chart, %{points: [left, right], sacral: sacral}, scope, four) do
    frame = AtRestReadiness.framing(chart)
    ring = AtRestStationRegistration.ring(chart)

    stations =
      Enum.filter(ring.stations, fn %{address: [_, address]} -> address in @addresses end)

    native = Map.new(frame.points, &{&1.address, &1})

    with %{source: @region, boundary: 28} <- frame,
         {:ok, rows} <- paired(stations, frame.points, ring.revision),
         true <- length(@rise) == length(rows) do
      pitches =
        Enum.map([0, 45, -45], fn angle ->
          AtRestCenteredCourse.hip_trial(%{points: [left, sacral, right]}, angle, scope, chart)
        end)

      up = ClaspedSections.vector(Computatorium.axes().up, chart)
      seat = CardRelationings.point(TraversalingPurchase.medium()["seat"], chart)

      readings =
        rows
        |> Enum.zip(@rise)
        |> Enum.map(fn {{station, address}, rise} ->
          point = station.point
          particulars = add(point, scale(up, rise))

          %{
            station: address,
            id: station.id,
            native: native[address].native,
            reference: point,
            trial: particulars,
            delta: sub(particulars, point),
            signed_up: dot(sub(particulars, point), up),
            magnitude: norm(sub(particulars, point)),
            from_seat: sub(point, seat),
            from_sacral: sub(point, sacral),
            from_left: from_hip(point, sacral, left),
            from_right: from_hip(point, sacral, right),
            native_inverse: CardRelationings.native_point(point, chart),
            a04_address: 3 * (address - hd(@addresses)),
            relative_degrees: station.azimuth - elem(hd(rows), 0).azimuth
          }
        end)

      %{
        region: @region,
        source_revision: ring.revision,
        trial_source: @register_path <> "#/deformationTrial",
        chart: chart,
        scope: scope,
        four: four,
        body: %{seat: seat, sacral: sacral, left_xt: left, right_yt: right, up: up},
        hip_pitches:
          Enum.map(pitches, &Map.take(&1, [:pitch, :axis, :sacral, :out_reading, :returned])),
        rows: readings,
        intervals: frame.segments,
        return_order: frame.return_order,
        maximum: Enum.max_by(readings, & &1.magnitude).station,
        first_missing:
          "Station 27 to 28 requires the directed mounted receiver, same-occurrence support and eligible LOCK.",
        hip_mount: nil,
        mounted_strokes: nil,
        w_m_first_missing:
          "Five ordered W/M stroke endpoints, supported common pin and signed inverse.",
        material_receipt: nil
      }
    else
      _ -> %{refusal: "The prepared source needs all five matched Stations from 24 through 28."}
    end
  end

  def gauge(chart, frame, coil, caging) do
    table = @gauge["table"]
    table_center = table["surface"]
    [axis, _, normal] = table["basis"]
    reference = Enum.find(@gauge["gauge"]["references"], &(&1["bearing"] == 6))
    [%{native: [_, plane, _]} | _] = frame.points
    [[x, _, z] | _] = Computatorium.native_world()["fixed"]["post"]
    arc_center = [x, plane, z]
    sign = &CardRelationings.point(&1, chart)
    rotate = &RoomRibbon.rotate/3

    turn = fn point, angle ->
      add(table_center, rotate.(sub(point, table_center), axis, angle))
    end

    lift = :math.pi() / 2
    zero = ProjectioningLaw.u13(InscriptionResolution.letters())

    rows =
      frame.points
      |> Enum.filter(&(&1.address in 25..27))
      |> Enum.map(fn row ->
        a04 = 3 * (row.address - hd(@addresses))
        overlay = Enum.at(reference["overlay"], a04)
        original = add(table_center, rotate.(sub(row.native, arc_center), normal, :math.pi()))
        raised = turn.(original, lift)
        raised_reference = turn.(overlay, lift)
        original_radial = sub(original, table_center)
        gauge_radial = sub(overlay, table_center)

        %{
          station: row.address,
          address: a04,
          aligned_reference: sign.(original),
          raised_traversal: sign.(raised),
          raised_gauge: sign.(raised_reference),
          inverse: sign.(turn.(raised, -lift)),
          radial_gap: norm(gauge_radial) - norm(original_radial),
          bearing_residual:
            norm(
              sub(
                scale(original_radial, 1 / norm(original_radial)),
                scale(gauge_radial, 1 / norm(gauge_radial))
              )
            )
        }
      end)

    sample = Enum.at(coil.roundabout.spatial, 42).a
    sample_offset = sub(sample, [x, Enum.at(sample, 1), z])
    raised_sample = rotate.(rotate.(sample_offset, normal, :math.pi()), axis, lift)
    aligned_peak = sub(Enum.at(rows, 1).raised_traversal, sign.(table_center))
    signed_sample = ClaspedSections.vector(raised_sample, chart)

    bearing_residual =
      norm(
        sub(
          scale(aligned_peak, 1 / norm(aligned_peak)),
          scale(signed_sample, 1 / norm(signed_sample))
        )
      )

    %{
      source: @gauge_path <> "#/gauge",
      chart: chart,
      center: sign.(table_center),
      axis: ClaspedSections.vector(axis, chart),
      pivot_degrees: 90,
      reciprocal_degrees: 180,
      comparisons: rows,
      sample_42: %{point: sign.(sample), bearing_residual: bearing_residual},
      u13: caging.u13.prepared_next,
      tines:
        Enum.map(
          zero.tines,
          &Map.update!(&1, :endpoints, fn points -> Enum.map(points, sign) end)
        ),
      zeroeth: %{source: zero.zeroeth.source, line: Enum.map(zero.zeroeth.line, sign)},
      first_missing:
        "Same-occurrence signed transfer through installed coil axis, pitch, phase and supported Gauge."
    }
  end

  defp paired(stations, points, revision) when is_binary(revision) do
    ids = Enum.map(stations, fn %{address: [_, address]} -> address end)

    same_points =
      Enum.zip_with(stations, points, fn registered, point ->
        registered.id == "cb:yt-pipe/station/#{point.address}" and
          norm(sub(registered.point, point.point)) < @epsilon
      end)

    if ids == @addresses and Enum.map(points, & &1.address) == @addresses and
         Enum.all?(same_points) do
      {:ok, Enum.zip(stations, ids)}
    else
      :error
    end
  end

  defp from_hip(point, sacral, hip) do
    difference = sub(sub(point, sacral), sub(hip, sacral))
    %{offset: difference, inverse: add(hip, difference)}
  end
end
