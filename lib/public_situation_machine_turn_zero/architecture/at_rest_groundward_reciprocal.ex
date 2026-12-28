defmodule PublicSituationMachineTurnZero.Architecture.AtRestGroundwardReciprocal do
  @moduledoc "Source-backed Groundward, CAP, historical Body and reciprocal Door comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    GalleryPlan,
    InauguralComingAboard,
    ProjectioningManifold,
    ResponsiveApproach
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, norm: 1, scale: 2]

  @archive_source "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
  @external_resource Path.expand("../../../" <> @archive_source, __DIR__)
  @archive @external_resource |> File.read!() |> Jason.decode!()

  def body_archive, do: {@archive_source, @archive}

  def read(chart, current) do
    world = Computatorium.native_world()
    native = Map.new(current, &{&1.id, &1.native})
    h = native["groundward"]
    seat = native["seat"]
    eye = native["seated-eye"]
    sign = &CardRelationings.point(&1, chart)
    [hx, _, hz] = h
    [[x0, _, z0], [x1, y, z1]] = world["stock"]["cb:seat-back"]["bounds"]
    cap = [[x0, y, z0], [x0, y, z1], [x1, y, z1], [x1, y, z0]]

    [here, next, circle] =
      for id <- ~w(HERE NEXT human-circle) do
        Enum.find(world["groundward"]["references"], &(&1["id"] == id))["points"]
      end

    [four, inclined] =
      for id <- ~w(grounded-HERE constitutional:HERE) do
        Enum.find(CardRelationings.source()["squares"], &(&1["id"] == id))
      end

    edge = Enum.filter(here, &(&1 in next))
    center = midpoint(edge)
    [[six_x, _, _], [six_right, _, _]] = world["six"]
    [mx, _, _] = midpoint(world["six"])
    [_, _, inclined_z] = inclined["center"]
    [circle_point | _] = circle
    [first, _, third | _] = four["boundary"]
    [here_from, _, here_toward, _] = here
    [next_from, _, next_toward, _] = next
    [left, _, front] = first
    [right, _, back] = third
    [here_left, _, here_back] = here_from
    [here_right, _, here_front] = here_toward
    cap_face = face(cap, chart)
    [zero, ground_one, seat_one] = world["fixed"]["zero_one"]

    %{
      chart: chart,
      up: vector([0, 1, 0], chart),
      groundward: %{
        source:
          "source-world.json#/groundward/references, /six, /eight, /fixed · lawful-relationings.json#/squares",
        here: face(here, chart),
        next: face(next, chart),
        here_center: sign.(midpoint([here_from, here_toward])),
        next_center: sign.(midpoint([next_from, next_toward])),
        common_edge: Enum.map(edge, sign),
        common_center: sign.(center),
        common_i: %{required_center: sign.(center), fitted_axis: nil},
        eye_projection: sign.(h),
        center_to_eye_projection: norm(sub(center, h)),
        length: norm(sub(hd(edge), List.last(edge))) * 2,
        four: face(Enum.take(four["boundary"], 4), chart),
        four_margins: [left - here_left, here_right - right, back - here_back, here_front - front],
        four_diagonal: norm(sub(third, first)),
        circle: %{center: sign.(h), radius: norm(sub(circle_point, h))},
        native_six: Enum.map(world["six"], sign),
        native_eight: Enum.map(world["eight"], sign),
        native_flat_six: Enum.map(world["fixed"]["flat"]["endpoints"], sign),
        reference_ones: %{
          forward: Enum.map([zero, ground_one, seat_one], sign),
          inverse: Enum.map([seat_one, ground_one, zero], sign)
        },
        transverse: %{
          h: Enum.map([[hx - 3, y, hz], [hx + 3, y, hz]], sign),
          m: Enum.map([[mx - 3, y, hz], [mx + 3, y, hz]], sign),
          h_overhang: six_x - (hx - 3),
          m_from_h: [six_x - hx, six_right - hx],
          fitted_corners: nil,
          support: nil,
          trigger:
            "File the elected center, ordered transverse Seat-back face and its finite supporting intersection."
        }
      },
      cap: %{
        source: "source-world.json#/stock/cb:seat-back/bounds",
        face: cap_face,
        columns:
          Enum.with_index(cap, 1)
          |> Enum.map(fn {[x, _, z] = top, ordinal} ->
            ground = [x, Enum.at(h, 1), z]
            from = sign.(ground)
            toward = sign.(top)
            returned = CardRelationings.native_point(from, chart)

            %{
              id: "#{chart}:cap-#{ordinal}",
              reciprocal_coordinate_id: "#{if chart == "A", do: "B", else: "A"}:cap-#{ordinal}",
              forward: [from, toward],
              inverse: [toward, from],
              native_return: returned,
              inverse_residual: norm(sub(returned, ground)),
              vector: sub(toward, from),
              cap_incidence:
                ProjectioningManifold.finite_incidence(cap_face.corners, from, sub(toward, from)),
              incidence_class: :stock_boundary,
              extent: norm(sub(top, ground)),
              appointed_role: nil,
              owner_local_mate: nil,
              finite_support: nil
            }
          end),
        inclined_four: face(Enum.take(inclined["boundary"], 4), chart),
        inclined_center: sign.(inclined["center"]),
        depth_gap: [inclined_z - z1, inclined_z - z0],
        arithmetic: %{four: 4 * y, eight: 8 * y},
        independent_b: nil,
        trigger:
          "Present the appointed role, owner-local endpoints and same-occurrence mate for each 1.750."
      },
      historical_body: historical(chart, current, h, seat),
      symmetric_references: %{groundward: sign.(h), seat: sign.(seat), eye: sign.(eye)}
    }
  end

  def roomings(plan) do
    one = Enum.find(plan.doors, &(&1.door == "ROOMING/01"))
    five = Enum.find(plan.doors, &(&1.door == "ROOMING/05"))
    [hx, _, hz] = plan.horse_plan
    [mx, _, mz] = plan.middle_plan
    [_, height, _] = eye = plan.charts["A"].eye
    turn = fn [x, y, z] -> [2 * mx - x, y, 2 * mz - z] end
    moved_eye = turn.([hx, height, hz])
    reverse = scale(five.opening.own.direction, -1)
    corners = Enum.map(one.corners, & &1.point)
    opposite_corners = Enum.map(five.corners, & &1.point)
    from_h = GalleryPlan.read_opening(corners, eye, reverse)
    from_turned_h = GalleryPlan.read_opening(corners, moved_eye, reverse)
    reversed_one = scale(one.opening.own.direction, -1)
    toward_five_from_h = GalleryPlan.read_opening(opposite_corners, eye, reversed_one)

    toward_five_from_turned_h =
      GalleryPlan.read_opening(opposite_corners, moved_eye, reversed_one)

    local_adjustment = angle_delta(one.entered_azimuth, from_h.azimuth)

    %{
      source: plan.source,
      first: first_receiver(one.door),
      reciprocal_first: first_receiver(five.door),
      next: Enum.at(InauguralComingAboard.pockets(one.door), 1)["key"],
      reciprocal_next: Enum.at(InauguralComingAboard.pockets(five.door), 1)["key"],
      trigger:
        "Present ROOMING/05's own qualified directed first receiver; its next needs the signed predecessor.",
      adjustments: %{
        h: plan.horse_plan,
        m: plan.middle_plan,
        t: plan.table_camera_plan,
        shell_residual: five.opposite.cut_residual,
        door_center_residual: five.opposite.center_residual,
        corner_residuals: five.opposite.corner_residuals,
        centered_bearings: [one.centered_azimuth, five.centered_azimuth],
        entered_bearings: [one.entered_azimuth, five.entered_azimuth],
        reversed_five_bearing: from_h.azimuth,
        local_adjustment: local_adjustment,
        reversed_one_bearing: toward_five_from_h.azimuth,
        reverse_local_adjustment: angle_delta(five.entered_azimuth, toward_five_from_h.azimuth)
      },
      charts:
        Map.new(~w(A B), fn chart ->
          sign = &CardRelationings.point(&1, chart)

          {chart,
           %{
             eye: sign.(eye),
             turned_h_at_eye_height: sign.(moved_eye),
             inverse_turned_h: sign.(turn.(moved_eye)),
             camera: plan.charts[chart].camera,
             camera_down: vector([0, -1, 0], chart),
             shell_cuts: Enum.map([one.cut.point, five.cut.point], sign),
             faces: [face(corners, chart), face(opposite_corners, chart)],
             door_centers: Enum.map([one.door_center, five.door_center], sign),
             own: Enum.map([one.opening.own, five.opening.own], &signed_ray(&1, chart)),
             own_camera_aim:
               Enum.map(
                 [one.opening.camera_door, five.opening.camera_door],
                 &signed_ray(&1, chart)
               ),
             turned_five_camera_aim: signed_ray(five.opposite.camera, chart),
             turned_one_camera_aim: signed_ray(one.opposite.camera, chart),
             reversed_five_from_h: signed_ray(from_h, chart),
             reversed_five_from_turned_h: signed_ray(from_turned_h, chart),
             reversed_one_from_h: signed_ray(toward_five_from_h, chart),
             reversed_one_from_turned_h: signed_ray(toward_five_from_turned_h, chart)
           }}
        end)
    }
  end

  @doc "Read the opposite Door bearing from the Camera plan at the original Eye height."
  def door_height_trial(plan, door) do
    row = Enum.find(plan.doors, &(&1.door == door))
    opposite = Enum.find(plan.doors, &(&1.door == row.opposite.door))
    [x, _, z] = plan.table_camera_plan
    [_, y, _] = plan.charts["A"].eye
    origin = [x, y, z]
    bearing = scale(opposite.opening.own.direction, -1)
    corners = Enum.map(row.corners, & &1.point)
    ray = GalleryPlan.read_opening(corners, origin, bearing)

    %{
      source: plan.source,
      door: row.door,
      opposite: opposite.door,
      finite_entry: ray.incidence && ray.incidence.inside && ray.incidence.parameter > 0,
      opening: first_receiver(door),
      independent_receiver: nil,
      charts: Map.new(~w(A B), &{&1, signed_ray(ray, &1)}),
      trigger:
        "Use the elected ROOMING’s own directed, authenticated opening and a qualified predecessor for its successor."
    }
  end

  def scissoring(adjustments) do
    angle = adjustments.local_adjustment
    slope = :math.tan(angle * :math.pi() / 180)
    half_width = 0.42

    %{
      angle: angle,
      tangent: slope,
      half_width: half_width,
      zero_at: half_width / slope,
      margins: Enum.map([1.50, 3.00, 4.60], &%{depth: &1, jamb_margin: half_width - slope * &1}),
      actual_pointing_issuer: nil,
      mounted: nil
    }
  end

  def survey(eye),
    do: GalleryPlan.read(Computatorium.native_world(), ResponsiveApproach.source()["doors"], eye)

  defp angle_delta(toward, from) do
    angle = (toward - from) * :math.pi() / 180
    :math.atan2(:math.sin(angle), :math.cos(angle)) * 180 / :math.pi()
  end

  defp first_receiver(door), do: Enum.at(InauguralComingAboard.pockets(door), 0)["key"]

  defp signed_ray(read, chart) do
    Map.merge(read.charts[chart], %{
      azimuth: read.azimuth,
      uv: read.incidence && read.incidence.uv,
      parameter: read.incidence && read.incidence.parameter,
      inside: read.incidence && read.incidence.inside,
      jamb_margin: read.jamb_margin
    })
  end

  defp face(corners, chart) do
    signed = Enum.map(corners, &CardRelationings.point(&1, chart))
    %{corners: signed, basis: ProjectioningManifold.finite_basis(signed)}
  end

  defp historical(chart, current, [_, ground_y, _] = ground, [sx, _, sz] = seat) do
    yaw = fn [x, y, z] -> [2 * sx - x, y, 2 * sz - z] end
    sign = &CardRelationings.point(&1, chart)

    %{
      source: @archive_source,
      provenance: @archive["sourceSHA256"],
      scope: @archive["scope"],
      count: map_size(@archive["landmarks"]),
      reciprocal_count: map_size(@archive["reciprocalLandmarks"]),
      relation: "Archived 180-degree yaw about Seat UP",
      point_association: nil,
      independently_filed_b: nil,
      landmarks:
        Map.new(@archive["landmarks"], fn {id, [_, y, _] = coordinate} ->
          filed = @archive["reciprocalLandmarks"][id]
          turned = yaw.(coordinate)
          signed = sign.(coordinate)
          signed_yaw = sign.(turned)
          native_yaw = CardRelationings.native_point(signed_yaw, chart)
          returned = yaw.(native_yaw)

          {id,
           %{
             archived_native: coordinate,
             archived_yaw: filed,
             yaw_source_residual: norm(sub(turned, filed)),
             signed: signed,
             signed_yaw: signed_yaw,
             inverse: returned,
             inverse_residual: norm(sub(returned, coordinate)),
             groundward_elevation: y - ground_y,
             from_groundward: vector(sub(coordinate, ground), chart),
             from_seat: vector(sub(coordinate, seat), chart),
             from_sacral: offset(coordinate, current, "sacral", chart),
             from_left_hip: offset(coordinate, current, "left-hip", chart),
             from_right_hip: offset(coordinate, current, "right-hip", chart),
             exact_coordinate_candidates:
               for(point <- current, point.native == coordinate, do: point.id),
             registered_current_identity: nil
           }}
        end)
    }
  end

  defp offset(point, current, id, chart) do
    reference = Enum.find(current, &(&1.id == id))
    vector(sub(point, reference.native), chart)
  end

  defp vector(value, chart),
    do: sub(CardRelationings.point(value, chart), CardRelationings.point([0, 0, 0], chart))

  defp midpoint([a, b]), do: Enum.zip_with(a, b, &((&1 + &2) / 2))
end
