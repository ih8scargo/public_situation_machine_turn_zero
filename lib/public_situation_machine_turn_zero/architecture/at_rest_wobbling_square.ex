defmodule PublicSituationMachineTurnZero.Architecture.AtRestWobblingSquare do
  @moduledoc "Prepared registrations through the owner’s current Door ONE Bar."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestCenterRegarding,
    AtRestGoldRing,
    AtRestFiveStations,
    AtRestCenteredCourse,
    AtRestObservationaryNetting,
    AtRestPurchasingSurfacing,
    AtRestReadiness,
    AtRestWedgingNeedle,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    GroundwardUpstanding,
    HelicalNext,
    NeedleMixingRegarding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, sub: 2, unit: 1]

  @angle :math.pi() / 8
  @pinch 0.01
  @edge :math.sqrt(2)
  @axis [1 / @edge, -1 / @edge, 0]
  @pivot [0, 4, 0]
  @center [2, 2, 0]
  @upper_right [
    2 + :math.cos(@angle) - :math.sin(@angle),
    2 + :math.sin(@angle) + :math.cos(@angle),
    0
  ]
  @bend :math.asin(@pinch / (@edge * :math.cos(@angle)))

  def read(bar, touch, sense) when sense in [-1, 0, 1] do
    %{chart: chart, datum: datum, point: point, origin: origin, comparison: comparison} = bar
    [along, across, _] = datum.ordinates
    scope = Map.take(bar, [:occasion, :door, :door_source, :pocket, :address, :turn])
    square = square(along, across, chart, sense, comparison.return_course)
    prepared = AtRestBendingableOne.references(chart)

    %{
      scope: scope,
      authority: :current_owner_prepared,
      station: 24,
      halves: halves(touch, chart),
      five: AtRestPurchasingSurfacing.door_one(bar),
      square: Map.put(square, :structural_tips, prepared.sections.tip.first),
      netting: AtRestObservationaryNetting.door_one(bar, square.delta),
      body: body(chart, prepared.hips, scope),
      five_stations:
        AtRestFiveStations.read(
          chart,
          prepared.hips,
          Map.put(scope, :datum, datum.reference),
          datum.four
        ),
      body_from_one: AtRestGoldRing.body(chart),
      scissoring: AtRestGoldRing.scissoring(),
      cup: cup(chart, prepared.valve_order),
      seventh: seventh(chart),
      exact_return: %{
        point: point,
        center: origin,
        four: datum.four,
        diagonal_a: square.diagonal_a
      },
      material_effect: :none
    }
  end

  defp halves(touch, chart) do
    halves =
      Enum.map(touch["halves"] || [], fn half ->
        %{
          office: half["id"],
          extent: half["extent"],
          source: half["preparedReference"]["source"],
          ends: half["preparedReference"][chart],
          actual_endpoint: half["actualEndpoint"]
        }
      end)

    chain = get_in(touch, ["chaining", chart])

    %{
      offices: halves,
      joint: chain && Enum.at(chain, 1),
      one: chain && [hd(chain), List.last(chain)],
      inverse: chain && Enum.reverse(chain),
      extent: touch["extent"],
      physical_finger: touch["actualFinger"]
    }
  end

  def fold_image([along, across, _], chart, sense), do: square(along, across, chart, sense, nil)

  @doc "The centered TWO's local Detent and the fixed FOUR crease in the appointed fold."
  def particularizing_detent(chart) when chart in ~w(A B) do
    sideways = :math.sin(@angle)
    along = :math.cos(@angle)
    yt = [2 + along + sideways, 2 + sideways - along, 0]
    e = [2 + 2 * sideways, 2 - 2 * sideways, 0]
    xt = [2 - along + sideways, 2 - sideways - along, 0]
    midpoint = Enum.zip_with(yt, e, &((&1 + &2) / 2))
    points = [yt, midpoint, e, xt]
    [before, at_half, _, _] = folded_points = Enum.map(points, &fold(&1, @bend))

    [folded, boundary, fixed] =
      Enum.map([yt, e, xt], &fold_image(sub(&1, @center), chart, 1))

    tangents = [
      unit(sub(boundary.particular, folded.particular)),
      unit(sub(fixed.particular, boundary.particular))
    ]

    %{
      source: folded.source,
      trial_degrees: 22.5,
      fold_degrees: folded.angle_degrees,
      diagonal_b: [@pivot, [4, 0, 0]],
      local: points,
      local_e: e,
      local_folded: folded_points,
      local_inverse: Enum.map(Enum.reverse(folded_points), &fold(&1, -@bend)),
      directed_tangents: tangents,
      inverse_tangents:
        Enum.map(Enum.reverse(tangents), fn tangent -> Enum.map(tangent, &(-&1)) end),
      lower_right_depth: List.last(before),
      halfway_depth: List.last(at_half),
      toward_e: norm(sub(e, yt)),
      remaining_at_zero: norm(sub(xt, e)),
      upper_right_trial: folded.pinch.depth_each,
      receiving_normal: nil
    }
  end

  defp square(along, across, chart, sense, e_course) do
    filed = AtRestBendingableOne.filed_square("constitutional:HERE")
    origin = hd(filed["boundary"])
    basis = [filed["u"], filed["v"], filed["normal"]]
    sign = &CardRelationings.point(CardThreshold.resolve(&1, origin, basis), chart)

    # The 22½° TWO shares the filed center and its upper-right moves by .010
    # at the reference bend. Positive and negative trials start from the same FOUR.
    native = [2 + along, 2 + across, 0]
    angle = sense * @bend
    fixed = ClaspedSections.vector(filed["normal"], chart)
    moving_basis = RoomRibbon.rotate([0, 0, 1], @axis, angle)
    moving = sub(sign.(moving_basis), sign.([0, 0, 0]))

    side =
      cond do
        abs(along + across) < 1.0e-9 -> :crease
        along + across > 0 -> :moving
        true -> :fixed
      end

    before = [[0, 0, 0], [4, 0, 0], [4, 4, 0], [0, 4, 0]]
    after_fold = Enum.map(before, &fold(&1, angle))
    same_point = fold(native, angle)
    diagonal_a = Enum.map([hd(before), @center, Enum.at(before, 2)], sign)
    diagonal_b = Enum.map([@pivot, Enum.at(before, 1)], sign)

    [tip_before, plus, minus] =
      Enum.map([@upper_right, fold(@upper_right, @bend), fold(@upper_right, -@bend)], sign)

    %{
      source: filed["id"],
      units: "EX-TENT",
      standing: :pretend,
      local: %{before: before, after: after_fold, point: native, folded_point: same_point},
      before: Enum.map(before, sign),
      after: Enum.map(after_fold, sign),
      center: sign.(@center),
      particular: sign.(same_point),
      delta: sub(same_point, native),
      angle_degrees: angle * 180 / :math.pi(),
      sense: sense,
      face: side,
      normals: %{fixed: fixed, moving: moving, elected: nil},
      reference_marks:
        Enum.map(
          [near_tip: @upper_right, hinge: @center, stationary: hd(before)],
          fn {office, position} ->
            restored = fold(position, angle)

            %{
              office: office,
              original: sign.(position),
              image: sign.(restored),
              inverse: sign.(fold(restored, -angle))
            }
          end
        ),
      diagonal_a: diagonal_a,
      diagonal_a_reverse: Enum.reverse(diagonal_a),
      diagonal_b: diagonal_b,
      inverse: sign.(fold(same_point, -angle)),
      pinch: %{
        ordered: [minus, tip_before, plus],
        depth_each: @pinch,
        lever: @edge * :math.cos(@angle),
        span: %{from: minus, toward: plus, extent: norm(sub(plus, minus))},
        angles_degrees: [-@bend * 180 / :math.pi(), @bend * 180 / :math.pi()],
        center_to_tip: [sign.(@center), tip_before],
        hinge: diagonal_b,
        ball: :pretend_only
      },
      e_course: e_course,
      mounted: nil
    }
  end

  defp fold([u, v, _] = point, angle) when u + v > 4,
    do: add(@pivot, RoomRibbon.rotate(sub(point, @pivot), @axis, angle))

  defp fold(point, _), do: point

  defp body(chart, %{points: [left, right], sacral: sacral} = hips, scope) do
    wedge = AtRestWedgingNeedle.wedge()
    sign = &CardRelationings.point(&1, chart)

    %{
      hip: hips,
      ordered: [left, sacral, right],
      comparison:
        AtRestCenteredCourse.hip_trial(%{points: [left, sacral, right]}, 0, scope, chart),
      w_seam: Enum.map(wedge.seam, sign),
      reverse_w_seam: Enum.map(Enum.reverse(wedge.seam), sign),
      mounted_m: nil,
      w_m_refusal:
        "The directed M mate and five-stroke body coupling require the same signed occurrence.",
      support: nil,
      first_missing: "Seat and Stanchion attachment on this signed occasion."
    }
  end

  defp cup(chart, order) do
    medium = TraversalingPurchase.medium()
    sign = &CardRelationings.point(&1, chart)
    [[from, toward]] = get_in(medium, ~w(machinePiece fittings collar))
    cloth = CollarRegistration.sail_cloth(chart)
    valve = ClaspedSections.valve()

    %{
      order: order,
      collar_axis: [sign.(from), sign.(toward)],
      sailcloth: cloth.purchases,
      valve: Enum.map(valve.flap.outline, sign),
      pan_clearance: valve.native_margin,
      mixing: Enum.map([valve.route.origin, valve.flap.site, valve.route.toward], sign),
      terminal_orientation: NeedleMixingRegarding.terminal_orientation(chart),
      exact_return: cloth.purchases,
      first_missing: "Same-occurrence supported Cup, Collar, Valve and Pan transport."
    }
  end

  defp seventh(chart) do
    sign = &CardRelationings.point(&1, chart)
    frame = AtRestReadiness.framing(chart)
    reference = HelicalNext.reference()
    helix = HelicalNext.regarding(reference, chart)
    caging = AtRestCenterRegarding.caging_return(reference, chart)
    gauge = AtRestFiveStations.gauge(chart, frame, reference, caging)
    ordered = Enum.map(helix.stations, &Map.take(&1, [:index, :sample, :degrees, :point, :basis]))
    table = ClaspedSections.table("A")
    table_center = List.replace_at(table.center, 1, table.top)
    [[left, _, near], [_, _, far]] = Computatorium.native_world()["stock"]["cb:table"]["bounds"]
    left_edge = [[left, table.top, near], [left, table.top, far]]

    feet =
      for %{address: index, native: point} <- frame.points, index in 25..28 do
        foot = List.replace_at(point, 1, table.top)
        height = Enum.at(point, 1) - table.top
        radius = norm(sub(foot, table_center))

        %{
          station: index,
          from: sign.(foot),
          up: sign.(point),
          height: height,
          reverse: [sign.(point), sign.(foot)],
          left_edge_margin: hd(foot) - left,
          rim_margin: table.radius - radius,
          bore_margin: radius - table.bore,
          table_detent: nil,
          support: nil
        }
      end

    {intermediate, [landing]} = Enum.split(feet, 3)

    %{
      bridge: frame,
      gauge: gauge,
      groundward_feet: intermediate,
      bridge_landing: landing,
      table: %{
        center: sign.(table_center),
        radius: table.radius,
        bore: table.bore,
        structural_left_edge: Enum.map(left_edge, sign),
        structural_source: "Computatorium.native_world/0#/stock/cb:table",
        rim_source: "ClaspedSections.table/1"
      },
      table_source: "ClaspedSections.table/1 and Computatorium.table_support_marks/0",
      calibration: GroundwardUpstanding.calibration(),
      prepared_orders: %{
        furnishing: ~w(LARGE MEDIUM LITTLE),
        traversaling: ~w(LITTLE MEDIUM LARGE)
      },
      table_references: Enum.map(Computatorium.table_support_marks(), sign),
      first_missing:
        "Ordered LARGE, MEDIUM and LITTLE Table detent binding to these Station feet.",
      unsupported_transfer: [27, 28],
      native_receipt_slots: [nil, nil],
      re_standing: %{
        bell: nil,
        lanterning: nil,
        refusal:
          "This PRETEND trial has no qualified RE-STANDING occurrence for THREE/FOUR, the Bell or a permissioned Lanterning."
      },
      tail_pin: nil,
      succeeding_xt: nil,
      helix: %{
        source: helix.source,
        stations: ordered,
        interval_count: length(ordered) - 1,
        placed_sample_count: caging.dense_points,
        u13:
          Map.take(caging.u13, [:id, :point, :prepared_next, :centerline_residual, :native_return]),
        seam: Map.take(caging.n18, [:id, :trailing, :m19, :centerline_seam_residual]),
        ground_to_seat_turn: %{
          from: Enum.at(ordered, 8).point,
          toward: Enum.at(ordered, 16).point,
          reverse: [Enum.at(ordered, 16).point, Enum.at(ordered, 8).point]
        },
        reverse: Enum.reverse(ordered),
        pitch: helix.next_pitch,
        radius: helix.radius,
        fixed_eye: helix.fixed_eye,
        axis: unit(helix.next_pitch),
        step_degrees: helix.station_step.degrees,
        first_missing:
          "Signed installed coil axis and coupling from this FIVE to the source Line."
      }
    }
  end
end
