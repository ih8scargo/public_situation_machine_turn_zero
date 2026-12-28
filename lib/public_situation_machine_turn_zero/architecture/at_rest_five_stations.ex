defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiveStations do
  @moduledoc "Read the five prepared Station addresses against the seated Sacral–Hip register."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenteredCourse,
    AtRestReadiness,
    AtRestStationRegistration,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    CubicalFaceRegistration,
    InscriptionResolution,
    ProjectioningLaw,
    ResponsiveApproach,
    GalleryPlan,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  alias PublicSituationMachineTurnZero.Workshop.{RoomRibbon, SnailBody}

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
  @framing_authority "30b48560173fe5d985ff79b326ec81511291a046 · FIVE Relationings § THREE"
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
        prospective_framing: prospective_framing(chart, frame),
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

  def prospective_framing(chart), do: prospective_framing(chart, AtRestReadiness.framing(chart))

  defp prospective_framing(chart, %{source: native_source, points: native_points}) do
    native_by_station = Map.new(native_points, &{&1.address, &1.point})
    ordinate = if chart == "A", do: 1, else: 2

    rows =
      Enum.zip(@addresses, [1.205, 1.305, 1.405, 1.505, 1.605])
      |> Enum.map(fn {station, height} ->
        signed = CardRelationings.point([0, height, 0], chart)

        %{
          station: station,
          ordinate: Enum.at(signed, ordinate),
          native_ordinate: height,
          gauge_address: gauge_address(station),
          native: native_by_station[station]
        }
      end)

    %{
      source: @framing_authority,
      native_source: native_source,
      axis: if(chart == "A", do: "Y", else: "Z"),
      rows: rows,
      qualification: :prospective_framing,
      committed_extent: nil,
      first_missing: :directed_supported_receiver_and_eligible_lock
    }
  end

  defp gauge_address(station), do: 3 * (station - hd(@addresses))

  @doc "The signed native Table datum used by the raised traversal and Gauge comparisons."
  def table_frame(chart) when chart in ~w(A B) do
    table = @gauge["table"]

    %{
      source: @gauge_path <> "#/table",
      center: CardRelationings.point(table["surface"], chart),
      basis: Enum.map(table["basis"], &ClaspedSections.vector(&1, chart)),
      radius: table["radius"]
    }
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
      |> Enum.map(fn row ->
        a04 = gauge_address(row.address)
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
    aligned_peak = sub(Enum.at(rows, 2).raised_traversal, sign.(table_center))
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
      comparisons: Enum.slice(rows, 1, 3),
      sector: sector(chart, coil, rows),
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

  @doc "Compare the five prepared addresses through the placed chords and signed cages."
  def sector(chart, coil, rows) do
    path = Enum.map(coil.roundabout.spatial, & &1.a)
    chord_count = length(path) - 1
    distances = Enum.zip_with(path, tl(path), &norm(sub(&2, &1)))
    developed = Enum.sum(distances)
    index = div(chord_count * 7, 24)
    fraction = index / chord_count
    address = fn u -> List.last(SnailBody.prefix(path, u * developed)) end
    signed = &CardRelationings.point(&1, chart)
    letters = InscriptionResolution.letters()
    letter = fn u -> Enum.at(letters, trunc(u * length(letters))) end
    sample = Enum.at(path, index)
    exact = address.(fraction)
    baseline = Enum.at(path, 48)

    resolutions =
      Map.new([2, 4, 8], fn divisions ->
        transported = InscriptionResolution.transport(path, developed, divisions)
        center = Enum.at(transported, letter.(fraction)["index"] - 1)

        {a, b} =
          Enum.find(Enum.zip(center["samples"], tl(center["samples"])), fn {from, to} ->
            from["address"] <= fraction and to["address"] >= fraction
          end)

        blend = (fraction - a["address"]) / (b["address"] - a["address"])
        linear = add(a["point"], scale(sub(b["point"], a["point"]), blend))
        snap = if blend <= 0.5, do: a["point"], else: b["point"]

        cage =
          center
          |> InscriptionResolution.transported_cage(nil)
          |> CubicalFaceRegistration.read(chart)

        n18 =
          transported
          |> Enum.at(17)
          |> InscriptionResolution.transported_cage(nil)
          |> CubicalFaceRegistration.read(chart)

        {divisions,
         %{
           n18_leading: n18.toes.leading,
           n18_trailing: n18.toes.trailing,
           bracket: [a["address"], b["address"]],
           snapped_offset: norm(sub(snap, exact)),
           interpolated_offset: norm(sub(linear, exact)),
           occurrence: cage.occurrence,
           faces: length(cage.faces),
           toes: cage.toes
         }}
      end)

    %{
      source: coil.source,
      chord_count: chord_count,
      radius: coil.radius,
      winding_up: coil.next_pitch,
      phase_0_8_16: Enum.map([0, 8, 16], fn i -> signed.(Enum.at(coil.stations, i).point) end),
      rows:
        Enum.map(rows, fn row ->
          i = 48 - row.address
          point = Enum.at(path, i)
          u = i / chord_count
          occurrence = letter.(u)

          %{
            station: row.station,
            address: row.address,
            sample: i,
            chart_point: signed.(point),
            inverse: CardRelationings.native_point(signed.(point), chart),
            relative_up: Enum.at(sub(point, baseline), 1),
            radial_gap: row.radial_gap,
            bearing_residual: row.bearing_residual,
            fraction: u,
            occurrence: occurrence["id"],
            letter: occurrence["letter"]
          }
        end),
      address_26: %{
        fraction: fraction,
        exact: signed.(exact),
        inverse: CardRelationings.native_point(signed.(exact), chart),
        placed_sample_offset: norm(sub(sample, exact)),
        occurrence: letter.(fraction)["id"],
        resolutions: resolutions
      },
      n18_comparison: %{
        common_rim_center_error:
          norm(sub(resolutions[4].n18_leading.rim_center, resolutions[8].n18_leading.rim_center)),
        leading_toe_separation:
          norm(sub(resolutions[4].n18_leading.point, resolutions[8].n18_leading.point))
      },
      four_bearing: four_bearing(coil, rows, chart),
      seams:
        Enum.map(
          [0.32, 0.28],
          &%{
            address: &1,
            point: signed.(address.(&1)),
            descending_into: letter.(&1 - 1.0e-9)["id"],
            ascending_into: letter.(&1 + 1.0e-9)["id"]
          }
        ),
      first_missing:
        "The prepared chord and cage still need the original material attachment and signed, supported receiving transform."
    }
  end

  defp four_bearing(coil, rows, chart) do
    door = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == "ROOMING/04"))
    [x, _, z] = door["bearing"]
    actual = :math.atan2(x, z) * 180 / :math.pi()
    station = Enum.find(rows, &(&1.station == 25))
    aligned = -90 + coil.station_step.degrees * station.address / 12
    angle = aligned * :math.pi() / 180

    cut =
      GalleryPlan.read_opening(door["points"], coil.eye, [:math.sin(angle), 0, :math.cos(angle)])

    %{
      actual: actual,
      centered: -90,
      station_25: aligned,
      difference: actual - aligned,
      station_25_read: cut.incidence,
      station_25_signed_point: cut.charts[chart].point,
      inverse: cut.charts[chart].returned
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
