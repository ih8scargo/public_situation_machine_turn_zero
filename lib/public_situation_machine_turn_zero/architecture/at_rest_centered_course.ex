defmodule PublicSituationMachineTurnZero.Architecture.AtRestCenteredCourse do
  @moduledoc "A source-bound, read-only course through the current authorized Harbor CENTER."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    AtRestBilateralPurchasing,
    AtRestCenterThrough,
    AtRestFivePocketing,
    AtRestFoldSupport,
    AtRestStationRegistration,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    ProjectioningManifold,
    TransverseCircuit
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @framing_source "composed-at-rest/specificationings.md · initial aimed line and Framing ONE/TWO"
  @table_source "one-working-machine/composition.json#/things/table-supports"
  @fold_source "CR-248 · .10 OUT and .10 UP · prepared comparison"

  def read(
        %{chart: chart, surface: surface, grounded: grounded} = clip,
        %{station_registration: %{scope: scope} = station} = stage,
        target,
        center_through
      ) do
    targets = AtRestCenterThrough.five_targets(surface)
    selected = Enum.find(targets, &(&1.id == target))
    scope = Map.merge(scope, %{target: target, pathway: clip.pathway, receiver: clip.receiver})
    up = ClaspedSections.vector([0, 1, 0], chart)

    %{
      scope: scope,
      chart: chart,
      held_center: surface.center,
      ordered_four: surface.corners,
      selected: selected,
      sides: AtRestBilateralPurchasing.centered(surface.center, targets, scope, chart),
      optical: %{
        gallery_to_selected: center_through.selected.five.ray,
        eye_and_light: stage.incidence_plate.origins.rays,
        finite_optics: optics(stage.incidence_plate.origins.rays, chart),
        actual_occupied_passage: nil
      },
      ribbon_registration: station.ribbon_registration,
      fore_edge: station[:fore_edge],
      table: table(chart, scope),
      fold: fold(chart, scope, selected.point, stage),
      remainder: remainder(station),
      elevation: %{
        offices: center_through.cob.elevation_offices,
        original_frames: %{
          monitor:
            Map.take(station.monitor_reference, [:source, :address, :point, :corners, :basis]),
          groundward: Map.take(grounded, [:source, :center, :corners]),
          upstanding:
            Map.put(
              stage.incidence_plate.pretend.square_pair.here,
              :source,
              "ProjectioningManifold.reliable/0#/here"
            )
        },
        stanchion: stanchion(station, grounded, chart, up),
        hip: get_in(station, [:bodies, :hip, :sections]),
        hip_trial:
          hip_trial(get_in(station, [:bodies, :hip]), clip[:hip_pitch] || 0, scope, chart),
        appointed_sail_cloth: stage.incidence_plate.folds.two_zero_comparison,
        actual_mounted_support: nil
      },
      down_under: down_under_paths(station, stage, grounded, selected.point, chart, scope),
      prepared_head: %{
        office: :receiving_head_toward_hailing_before_reseating,
        source: "ResoundingReadiness.twist/1 and AtRestFivePocketing.twist/2",
        direction: stage.direction,
        prepared: get_in(station, [:head_tail, :tf_prepared, :interim_head]),
        own_tail: get_in(station, [:head_tail, :tf_prepared, :interim_interim_tail]),
        supplying_tail: get_in(station, [:head_tail, :ft_disclosed_tail]),
        actual_applied: nil
      },
      return: surface.corners,
      material_effect: :none,
      restep: :held
    }
  end

  def read(_, _, _, _), do: nil

  @doc "The already elected owner-local B58 supplies the prepared 180-degree Head comparison."
  def head_first(
        %{local_four: face, scope: scope, head_tail: tail},
        %{receipt: receipt, seat: %{signed: seat, occasion: occasion}},
        chart
      ) do
    preview = %{
      status: :preview,
      binding: scope.reference,
      comparison: %{choice: "center"},
      seat: %{point: seat, occasion: occasion},
      b58: %{
        receipt: receipt,
        center: face.center,
        corners: face.corners,
        seat: seat,
        seat_occasion: occasion
      }
    }

    comparison = AtRestFivePocketing.twist(preview, chart).twist

    %{
      office: :receiving_head_toward_hailing_before_reseating,
      receipt: receipt,
      scope: Map.put(scope, :receipt, receipt),
      source: "AtRestFivePocketing.twist/2",
      comparison: comparison,
      same_pin: %{
        own_prepared_tail: get_in(tail, [:tf_prepared, :interim_interim_tail]),
        own_acquired_tail: tail.tf_acquired_tail,
        supplying_tail: tail.ft_disclosed_tail,
        provisional: nil,
        confirmed: nil,
        next_pin: nil
      },
      head_applied: false,
      first_missing: :authorized_same_owner_head_response_before_reseating,
      actual_receiver: nil,
      material_effect: :none,
      restep: :held
    }
  end

  @doc "A change of Regard binds the previous and current signed targets to one retained FOUR."
  def pivot(%{scope: scope, chart: chart, ordered_four: four}, prior, current, basis)
      when prior.id != current.id do
    read =
      AtRestStationRegistration.out_read(scope, chart, :regard_pivot, [prior.point], [
        current.point
      ])

    %{prior: prior, current: current, basis: basis, exact_four: four, out_reading: read}
  end

  def pivot(_, _, _, _), do: nil

  @doc "Replay a filed CR-213 trial from the same unaltered signed Hip–Sacral THREE."
  def hip_trial(%{points: [xt, sacral, yt] = before}, pitch, scope, chart)
      when chart in ~w(A B) and pitch in [-45, 0, 45] do
    axis = ClaspedSections.vector([1, 0, 0], chart)
    up = ClaspedSections.vector([0, 1, 0], chart)
    radians = pitch * :math.pi() / 180
    rotated = &add(sacral, RoomRibbon.rotate(sub(&1, sacral), axis, &2))
    [next_xt, _, next_yt] = after_read = Enum.map(before, &rotated.(&1, radians))
    source = "Gobbs CR-213 · held sacral, native upper X and counter-pitch"

    %{
      source: source,
      pitch: pitch,
      axis: axis,
      sacral: sacral,
      original_relative_height: dot(sub(yt, xt), up),
      relative_height: dot(sub(next_yt, next_xt), up),
      returned: Enum.map(after_read, &rotated.(&1, -radians)),
      out_reading:
        AtRestStationRegistration.out_read(
          Map.put(scope, :source, source),
          chart,
          :prepared_hip_pitch,
          before,
          after_read
        ),
      physical_turn: nil
    }
  end

  def hip_trial(_, _, _, _), do: nil

  defp table(chart, scope) do
    sign = &CardRelationings.point(&1, chart)
    center = Computatorium.registration().optics.structural_table
    [x, _, z] = center
    radius = ClaspedSections.table("A").radius
    marks = Enum.map(Computatorium.table_support_marks(), sign)

    square =
      for {dx, dz} <- [{radius, radius}, {-radius, radius}, {-radius, -radius}, {radius, -radius}],
          do: sign.([x + dx, Enum.at(center, 1), z + dz])

    up = add(center, scale(Computatorium.axes().up, Computatorium.measures().cob_up))
    origins = List.duplicate(sign.(center), length(marks))

    %{
      source: @table_source,
      center: sign.(center),
      radius: radius,
      around_about: marks,
      surrounding_square: square,
      mounted_support: nil,
      structural_up_one: AtRestStationRegistration.offset(chart, sign.(center), sign.(up)),
      framed_up_by_out: %{
        source: @framing_source,
        relation:
          AtRestStationRegistration.offset(
            chart,
            sign.([4.5, 1.10, -2.09]),
            sign.([4.5, 2.10, -1.09])
          ),
        signed_frame_angle: -90,
        axis: ClaspedSections.vector([0, 1, 0], chart)
      },
      out_reading:
        AtRestStationRegistration.out_read(
          Map.put(scope, :source, @table_source),
          chart,
          :around_about,
          origins,
          marks
        )
    }
  end

  defp fold(chart, scope, origin, stage) do
    axes = Computatorium.axes()
    signed = &ClaspedSections.vector(&1, chart)
    out = unit(signed.(axes.out))
    up = unit(signed.(axes.up))
    elbow = add(origin, scale(out, 0.1))
    tip = add(elbow, scale(up, 0.1))
    paths = [[origin, elbow], [elbow, tip]]
    five = FurnishingSurface.fifth_projection("A")
    one = CardRelationings.point(five.point, chart)
    two = add(one, scale(unit(signed.(five.offset)), 0.01))

    %{
      source: @fold_source,
      qualification: :prepared,
      axis_sources: %{
        out: "twentieth-c-relationings.json#/direction/out/bearing",
        up: "twentieth-c-relationings.json#/direction/up/bearing"
      },
      path: [origin, elbow, tip],
      inverse: [tip, elbow, origin],
      arms: Enum.map(paths, fn [a, b] -> AtRestStationRegistration.offset(chart, a, b) end),
      developed: norm(sub(elbow, origin)) + norm(sub(tip, elbow)),
      direct: norm(sub(tip, origin)),
      signed_axis_dot: dot(out, up),
      dimensionless_fold: %{
        value: 1 - norm(sub(out, up)) / :math.sqrt(2),
        source: "CR-282 · signed .10 axes and CR-161 SIX Handle comparison",
        actual_handle: nil
      },
      perpendicular_reference_direct: :math.sqrt(2) * 0.1,
      handover: AtRestFoldSupport.read(),
      out_reading:
        AtRestStationRegistration.out_read(
          Map.put(scope, :source, @fold_source),
          chart,
          :prepared_fold,
          [origin, elbow],
          [elbow, tip]
        ),
      structural_purchase: %{
        source: five.source,
        offset: AtRestStationRegistration.offset(chart, one, two),
        mounted_receiver: nil
      },
      paired_needle_purchase:
        Map.take(get_in(stage, [:readiness, :needle_purchases]) || %{}, [
          :source,
          :faces,
          :finite_pair,
          :separation,
          :actual_purchases
        ])
    }
  end

  defp remainder(station) do
    q = station.quarter_comparison
    sampled = Enum.sum_by(q.quarters, & &1.sampled)

    %{
      source: q.source,
      revision: q.revision,
      original_run: q.toward,
      inverse_run: q.reciprocal,
      sampled_developed: sampled,
      sampled_rounded: Float.round(sampled, 2),
      analytic_developed: q.analytic_developed,
      analytic_rounded: Float.round(q.analytic_developed, 2),
      direct: q.direct_chord,
      historical_half_fraction: AnchoredProjectioning.variance(sampled, q.direct_chord, 0.5),
      current_filed_seventh:
        get_in(station, [:out_readings, :filed_seventh, :scope, :filed_seventh]),
      matched_table_occurrence: nil
    }
  end

  defp stanchion(station, grounded, chart, up) do
    reference = station.station_24.horse_stanchion
    [foot, seat] = reference.source_points
    monitor = station.monitor_reference

    %{
      source: reference.source,
      fixed_reference_seat: seat,
      groundward_section: section(grounded.center, foot, grounded.source, chart, up),
      monitor_section: section(monitor.point, seat, monitor.source, chart, up),
      own_seat: station.station_24.seat,
      mounted: nil
    }
  end

  defp section(from, toward, source, chart, up) do
    offset = AtRestStationRegistration.offset(chart, from, toward)
    height = dot(offset.vector, up)
    transverse = norm(sub(offset.vector, scale(up, height)))
    degrees = :math.atan2(height, transverse) * 180 / :math.pi()

    %{
      source: source,
      offset: offset,
      height: height,
      degrees: degrees,
      reciprocal_degrees: -degrees
    }
  end

  defp optics(%{eye: eye, light: light}, chart) do
    native = &CardRelationings.native_point(&1, chart)

    as_native = fn ray ->
      origin = native.(ray.origin)
      %{ray | origin: origin, direction: sub(native.(add(ray.origin, ray.direction)), origin)}
    end

    faces = ProjectioningManifold.aperture_widths(as_native.(eye), as_native.(light), chart).faces

    %{
      glass: Map.take(faces, [:near, :far]),
      slate: faces.slate,
      opaque_monitor: [faces.monitor_near, faces.monitor_far]
    }
  end

  defp down_under_paths(station, stage, grounded, target, chart, scope) do
    wall = TransverseCircuit.longhouse_wall()
    axial = stage.oag_station.stationing.axial.wall
    [foot, _seat] = station.station_24.horse_stanchion.source_points
    sign = &CardRelationings.point(&1, chart)
    wall_center = sign.(wall.face["center"])
    wall_corners = Enum.map(wall.face["corners"], sign)

    [
      toward(
        :appointmenting,
        grounded.source,
        grounded.center,
        target,
        scope.screen,
        chart,
        scope
      )
      |> Map.put(
        :prepared_cut,
        AtRestBilateralPurchasing.bounded_cut(stage.center.corners, grounded.center, target)
      ),
      toward(
        :longhouse_gallery_wall,
        station.station_24.horse_stanchion.source,
        foot,
        wall_center,
        wall.source,
        chart,
        scope
      )
      |> Map.merge(%{
        wall_face: wall_corners,
        prepared_cut: AtRestBilateralPurchasing.bounded_cut(wall_corners, foot, wall_center),
        separate_axial_wall: Map.take(axial, [:source, :course])
      })
    ]
  end

  defp toward(office, source, from, target, receiver, chart, scope) do
    %{
      office: office,
      source: source,
      receiver: receiver,
      direction: AtRestStationRegistration.offset(chart, from, target),
      out_reading:
        AtRestStationRegistration.out_read(
          Map.merge(scope, %{source: source, receiver: receiver}),
          chart,
          office,
          [from],
          [target]
        ),
      actual_incidence: nil,
      qualification: :prepared_reference
    }
  end
end
