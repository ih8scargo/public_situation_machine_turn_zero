defmodule PublicSituationMachineTurnZero.Architecture.AtRestGroundwardGallery do
  @moduledoc "Read-only Ground-first and Bellows/FIVE PRETEND constructions with signed offset history."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEmbodying,
    AtRestStorybooking,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    FurnishingSurface,
    HelicalNext,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @source "Continuing CR-164 · Groundward Gallery and Wedding Ring"
  @up [0, 1, 0]
  @zero [0, 0, 0]
  @wedging_source "CivicInstrument.source/0 · civic-registration.json#/wedgings"

  @doc "Read the existing Bellows planes from the ordinary Groundward register."
  def bellows(cards, chart) when chart in ~w(A B) do
    rail = Computatorium.vertical_rail()
    reference = HelicalNext.reference()
    ground = reference.groundward["center"]
    point = &CardRelationings.point(&1, chart)
    vector = &sub(point.(&1), point.(@zero))

    projection(
      cards,
      chart,
      Enum.at(ground, 1),
      Enum.at(rail.stations, 3).elevation,
      List.last(rail.stations).elevation,
      point,
      vector
    )
    |> Map.drop([:native_five, :native_post, :native_normal])
    |> Map.put(:bearings, survey_bearings(reference.seat, point, vector))
  end

  def read(tuple, reference, cards) do
    chart = tuple.chart
    point = &CardRelationings.point(&1, chart)
    vector = &sub(point.(&1), point.(@zero))
    rail = Computatorium.vertical_rail()
    origin = reference.groundward["center"]
    ground = Enum.at(origin, 1)
    table = Enum.at(rail.stations, 3).elevation
    top = List.last(rail.stations).elevation
    below = ground - Computatorium.measures().re_step
    civic = CivicInstrument.source()
    placements = Enum.map(civic["wedgings"], &groundward(&1, origin, below, table, top))
    ring = Enum.take(reference.stations, 9)
    pitch_source = reference.source
    projection = projection(cards, chart, ground, table, top, point, vector)
    acquired = tuple.reseating_purchase.acquired

    resolved =
      if acquired, do: Map.take(acquired.section, [:source, :signed_degrees, :receiver, :tail])

    projection = Map.put(projection, :resolved_purchase, resolved)

    %{
      chart: chart,
      source: @source,
      origin: point.(origin),
      frame: tuple.frame,
      up: vector.(@up),
      turn: tuple.state.turn,
      levels: %{
        ground: point.(at_height(origin, ground)),
        Table: point.(at_height(origin, table)),
        Seat: point.(reference.seat),
        Monitor: point.(reference.monitor["center"]),
        SIX_roof: point.(rail.roof),
        EIGHT_rail: point.(at_height(origin, top)),
        room_boundary: nil,
        source: "Computatorium.vertical_rail/0 · grounded-HERE; structural Table; SIX and EIGHT"
      },
      wedgings:
        Enum.map(placements, fn ground_course ->
          ground_course
          |> Map.drop([:native])
          |> Map.put(:source, @wedging_source)
          |> Map.put(:points, Enum.map(ground_course.native, point))
          |> Map.put(:normal, vector.(ground_course.normal))
          |> Map.put(:face, Enum.map(ground_course.face, point))
          |> Map.update!(:plane, &Enum.map(&1, point))
          |> Map.put(:comparison, compare(ground_course, projection, vector))
        end),
      ring: %{
        source: pitch_source,
        helical: Enum.map(ring, &point.(&1.point)),
        table_rim: Enum.map(ring, &point.(at_height(&1.point, table))),
        top_rim: Enum.map(ring, &point.(at_height(&1.point, top))),
        rises:
          Enum.map(ring, &[point.(at_height(&1.point, table)), point.(at_height(&1.point, top))]),
        actual_envelope: nil,
        native_pitch: vector.(reference.next_pitch)
      },
      projection: Map.drop(projection, [:native_five, :native_post, :native_normal]),
      offsets: offset_history(reference, origin, point, vector),
      elevations: %{
        quarter: Computatorium.opening_degrees(),
        pretend: %{vector: vector.([1, 1, 0]), degrees: 45.0},
        cubical: %{vector: vector.([1, 1, 1]), degrees: degrees(:math.atan(1 / :math.sqrt(2)))}
      },
      lily: lily(cards, civic, tuple, point, vector),
      hips: hips(point, vector),
      authority: %{
        mode: :pretend,
        trigger: "Select a WEDGING or PRETEND history row for Regarding",
        consequential_trigger: "Seated and explicit native guarded RE-STEP",
        physical_move: nil,
        new_debit: 0,
        supplied: nil,
        gathered: nil,
        tether: nil,
        elected_physical_mount: nil
      }
    }
  end

  defp groundward(wedge, origin, below, table, top) do
    [a, b, c, d | _] = wedge["opening"]
    foot = scale(add(a, b), 0.5)
    center = scale(add(a, c), 0.5)
    radial = unit(sub(foot, at_height(origin, Enum.at(foot, 1))))
    table_point = at_height(foot, table)

    %{
      id: wedge["id"],
      native: [
        at_height(origin, below),
        at_height(foot, below),
        foot,
        table_point,
        at_height(foot, top),
        center
      ],
      normal: radial,
      plane: plane(table_point, radial),
      face: [a, b, c, d],
      from_table_to_rail: top - table,
      hand: dot(cross(cross(@up, radial), @up), radial),
      mount: nil
    }
  end

  defp projection(cards, chart, ground, table, top, point, vector) do
    source = FurnishingSurface.fifth_projection()
    following = AtRestStorybooking.following(cards, chart)
    readings = CardThreshold.source()["bellows"]
    [here, there] = Enum.map([0, 3], &Enum.at(readings, &1))
    {first_origin, first_normal} = section_plane(here["section"])
    {second_origin, normal} = section_plane(there["section"])
    intersection = cross(first_normal, normal)
    [first, second, vertical] = [cross(normal, @up), cross(@up, first_normal), intersection]
    determinant = dot(first_normal, first)

    foot =
      first
      |> scale(dot(first_normal, first_origin))
      |> add(scale(second, dot(normal, second_origin)))
      |> add(scale(vertical, ground))
      |> scale(1 / determinant)

    line = unit(if dot(intersection, @up) < 0, do: scale(intersection, -1), else: intersection)
    fifth_foot = at_height(source.point, ground)

    %{
      source:
        "CardThreshold.source/0 · Bellows0 and Bellows3; FurnishingSurface.fifth_projection/0",
      slices:
        Enum.map([{"FOR HERE", here}, {"FOR THERE", there}], fn {label, row} ->
          {origin, normal} = section_plane(row["section"])
          [from, toward] = row["sight"]
          sight = sub(toward, from)

          %{
            office: label,
            index: row["index"],
            angle: row["angle"],
            post_section: post_section(foot, line, row, point),
            sight: Enum.map(row["sight"], point),
            comparator: Enum.map(row["comparator"], point),
            section: Enum.map(row["section"], point),
            origin: point.(origin),
            normal: vector.(normal),
            opening: Enum.map(row["opening"], point),
            direction: vector.(unit(sight)),
            monitor_cut: monitor_cut(from, sight, point)
          }
        end),
      selection:
        "Existing 0° and 36° Bellows planes independently determine the comparison line.",
      from: point.(source.table.center),
      fifth: point.(source.point),
      pointer: following.tip,
      prepared_fifth: following.fifth,
      angle_degrees: degrees(source.angle),
      rotation_axis: vector.(source.axis),
      post: Enum.map([foot, post_at(foot, line, table), post_at(foot, line, top)], point),
      post_axis: vector.(line),
      fifth_drop: point.(fifth_foot),
      fifth_drop_residual: vector.(sub(fifth_foot, foot)),
      plane_normal: vector.(normal),
      plane: Enum.map(plane(post_at(foot, line, table), normal), point),
      hand: dot(cross(cross(@up, normal), @up), normal),
      native_five: source.point,
      native_post: foot,
      native_normal: normal,
      mounted_receiver: nil
    }
  end

  defp survey_bearings(seat, point, vector) do
    for door <- ResponsiveApproach.doors(%{locality: nil}) do
      from = door["first"]
      target = door["threshold"]

      %{
        address: door["id"],
        from: point.(from),
        toward: point.(target),
        direction: vector.(door["bearing"]),
        seat_offset: vector.(sub(seat, from)),
        monitor_cut: monitor_cut(from, sub(target, from), point)
      }
    end
  end

  defp monitor_cut(from, direction, point) do
    corners = ProjectioningManifold.reliable()["monitor"]["corners"]

    if cut = ProjectioningManifold.incidence(corners, from, direction) do
      %{
        point: point.(cut.point),
        parameter: cut.parameter,
        inside: cut.inside,
        finite: cut.inside and cut.parameter >= 0 and cut.parameter <= 1
      }
    end
  end

  defp section_plane([a, b, _, d | _]),
    do: {a, unit(cross(sub(b, a), sub(d, a)))}

  defp post_at(foot, line, height),
    do: add(foot, scale(line, (height - Enum.at(foot, 1)) / Enum.at(line, 1)))

  defp post_section(foot, line, row, point) do
    [a, b, _, d | _] = row["section"]
    contact = post_at(foot, line, Enum.at(row["reference"], 1))
    lateral = sub(b, a)
    up = sub(d, a)
    relative = sub(contact, a)
    across = dot(relative, unit(lateral))
    height = dot(relative, unit(up))

    %{
      point: point.(contact),
      margin: Enum.min([across, norm(lateral) - across, height, norm(up) - height])
    }
  end

  defp plane(center, normal) do
    side = scale(cross(@up, normal), 0.75)
    height = scale(@up, 0.75)
    left = sub(center, side)
    right = add(center, side)
    [sub(left, height), sub(right, height), add(right, height), add(left, height)]
  end

  defp compare(course, projection, vector) do
    [_, _, foot, _, _, target] = course.native
    delta = sub(projection.native_post, foot)
    turn = signed_angle(course.normal, projection.native_normal)

    %{
      post_residual: vector.(delta),
      post_distance: norm(delta),
      target_to_FIVE: vector.(sub(projection.native_five, target)),
      signed_plane_degrees: degrees(turn),
      hand_residual: projection.hand - course.hand,
      shared_registration: nil
    }
  end

  defp offset_history(reference, origin, point, vector) do
    stations = Enum.take_every(reference.stations, 2) |> Enum.take(6)
    [first, second | _] = stations
    direction = signed_angle(horizontal(first.point, origin), horizontal(second.point, origin))
    quarter = if direction < 0, do: -:math.pi() / 2, else: :math.pi() / 2
    first_offset = sub(second.point, rotate(first.point, origin, quarter))
    displaced = add(origin, [0.25, 0, 0])

    options = [
      {:zero, origin, @zero, :rotate_then_offset},
      {:applied, origin, first_offset, :rotate_then_offset},
      {:opposite_order, origin, first_offset, :offset_then_rotate},
      {:displaced_origin, displaced, first_offset, :rotate_then_offset},
      {:lateral_after, origin, add(first_offset, [0.25, 0, 0]), :rotate_then_offset},
      {:lateral_before, origin, add(first_offset, [0.25, 0, 0]), :offset_then_rotate}
    ]

    traces =
      Map.new(options, fn {mode, pivot, displacement, order} ->
        initial = %{origin: point.(pivot), order: order, initial: point.(first.point)}

        {rows, _} =
          Enum.map_reduce(Enum.drop(stations, 1), {first.point, @zero}, fn station,
                                                                           {before, inherited} ->
            rotated = rotate(before, pivot, quarter)

            {after_point, restore} =
              case order do
                :rotate_then_offset ->
                  result = add(rotated, displacement)
                  {result, rotate(sub(result, displacement), pivot, -quarter)}

                :offset_then_rotate ->
                  result = rotate(add(before, displacement), pivot, quarter)
                  {result, sub(rotate(result, pivot, -quarter), displacement)}
              end

            cumulative =
              sub(after_point, rotate(first.point, pivot, station.index / 2 * quarter))

            row = %{
              parent: station.index - 2,
              station: station.index,
              phase_degrees: station.degrees,
              before: point.(before),
              inherited_offset: vector.(inherited),
              new_offset: vector.(displacement),
              after: point.(after_point),
              cumulative: vector.(cumulative),
              exact_inverse: point.(restore),
              inverse_residual: norm(sub(restore, before)),
              registered_sample: point.(station.point),
              sample_residual: vector.(sub(after_point, station.point)),
              radial: norm(horizontal(after_point, pivot)),
              height_from_start: Enum.at(sub(after_point, first.point), 1)
            }

            {row, {after_point, cumulative}}
          end)

        {mode, Map.put(initial, :steps, rows)}
      end)

    %{
      source: reference.source,
      native_station_ids: Enum.map(stations, & &1.index),
      baseline: point.(first.point),
      pivot: point.(origin),
      signed_rotation_degrees: degrees(quarter),
      displacement: vector.(first_offset),
      modes: traces
    }
  end

  defp lily(cards, civic, tuple, point, vector) do
    body = AtRestEmbodying.read(cards)
    stick = body.charts["A"].pointer
    [stick_from, stick_toward] = stick.endpoints
    direction = unit(sub(stick_toward, stick_from))
    tube = hd(civic["card"]["paths"])
    [a, b] = [hd(tube), List.last(tube)]
    leaves = tuple.curved_leaves.hands.directed

    %{
      source:
        "AtRestEmbodying.read/1 · pointer and Lily intervals; CivicInstrument.source/0 · card paths/0",
      stick: Enum.map(stick.endpoints, point),
      tube_endpoints: Enum.map([a, b], point),
      tube_tangents:
        Enum.map([sub(Enum.at(tube, 1), a), sub(b, Enum.at(tube, -2))], &vector.(unit(&1))),
      tube_face_normals: nil,
      intervals: body.charts[tuple.chart].lily_endpoints,
      lily_points:
        Enum.map([a, b], fn endpoint ->
          %{point: point.(endpoint), pointing: vector.(direction)}
        end),
      appointed_pair_dot: dot(direction, direction),
      opposed_control_dot: dot(direction, scale(direction, -1)),
      leaf_terminal_tangents: %{
        issuing: List.last(leaves.issuing.stations).tangent,
        returning: List.last(leaves.returning.stations).tangent
      },
      mount: nil,
      transport_to_historical_pads: nil
    }
  end

  defp hips(point, vector) do
    means = TraversalingPurchase.medium()["hips"]
    xt = means["left"]
    yt = means["right"]
    appointment = add(yt, [0, 0.05, 0])
    midpoint = scale(add(xt, appointment), 0.5)
    original = scale(add(xt, yt), 0.5)
    centering = sub(original, midpoint)

    %{
      native: %{XT: point.(xt), YT: point.(yt), difference: Enum.at(sub(yt, xt), 1)},
      prepared: %{
        XT: point.(xt),
        YT: point.(appointment),
        difference: Enum.at(sub(appointment, xt), 1)
      },
      centered: %{
        XT: point.(add(xt, centering)),
        YT: point.(add(appointment, centering)),
        displacement: vector.(centering)
      },
      appointed_order: "YT above XT · YT ready FOR RE-STEPPING",
      comparator: "0.05 EX-TENT PRETEND YT lift",
      measured_difference: nil
    }
  end

  defp horizontal(point, pivot), do: at_height(sub(point, pivot), 0)
  defp at_height([x, _, z], y), do: [x, y, z]

  defp rotate(point, pivot, angle),
    do: add(pivot, RoomRibbon.rotate(sub(point, pivot), @up, angle))

  defp signed_angle(a, b), do: :math.atan2(dot(cross(a, b), @up), dot(a, b))
  defp degrees(radians), do: radians * 180 / :math.pi()
end
