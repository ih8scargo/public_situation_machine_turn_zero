defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryCourse do
  @moduledoc "Read-only tuple course from ROOMING TWO through the surveyed bearings and back."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestDeflectioning,
    AtRestGalleryCameraCourse,
    AtRestRoundaboutGallery,
    AtRestStagePlate,
    AtRestStanchion,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @two "ROOMING/02"
  @five "ROOMING/05"
  @up [0, 1, 0]

  def read(cards) do
    tuple = Enum.map(ResponsiveApproach.source()["doors"], & &1["id"])
    absolutes = Map.new(tuple, &{&1, CardThreshold.gallery_rotation(&1)})
    {first, later} = Enum.split_while(tuple, &(&1 != @two))
    sequence = later ++ first ++ [@two]
    beginning = absolutes[@two]
    [one | _] = beginning.pockets
    direction = direction(beginning)
    deflection = AtRestDeflectioning.read()
    hip_trial = centered_hips(deflection.heights.charts["A"])
    owning_room = get_in(cards, ~w(inaugural_coming_aboard evidence door))

    reads =
      Map.new(~w(A B), fn chart ->
        start = %{camera: beginning.regarding.eye, one: one.center, bearing: direction}

        {relatives, ending} =
          Enum.map_reduce(Enum.chunk_every(sequence, 2, 1, :discard), start, fn [a, b], pose ->
            compose(pose, absolutes[a], absolutes[b], chart)
          end)

        sign = &CardRelationings.point(&1, chart)

        {chart,
         %{
           tuple: Map.new(tuple, &{&1, row(absolutes[&1], chart, owning_room)}),
           legs: relatives,
           roundabout: AtRestRoundaboutGallery.references(tuple, absolutes, chart),
           return_two: %{
             source: @two,
             beginning: sign.(one.center),
             ending: sign.(ending.one),
             position_residual: norm(sub(ending.one, start.one)),
             angular_residual: degrees(angular(ending.bearing, start.bearing))
           },
           five: five_trial(absolutes[@five], chart, deflection),
           camera_courses: AtRestGalleryCameraCourse.read(cards, absolutes, chart, deflection),
           marks: Enum.map(hip_trial, fn m -> Map.update!(m, :point, sign) end)
         }}
      end)

    %{
      source:
        "CardThreshold.gallery_rotation/1 · responsive-registration.json#/doors · Pocket centers",
      tuple_order: tuple,
      sequence: sequence,
      charts: reads,
      owner_local_first: owning_room,
      installed_five_receiver: nil,
      transverse_alongside: nil,
      acquired_pocket: nil,
      directed_head: nil,
      constitutional_two: "Projectioning CROSS TWO, distinct from ROOMING /02 and Pocket TWO"
    }
  end

  defp row(gallery, chart, own) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    [one, two] = gallery.pockets
    bearing = direction(gallery)
    [x, _, z] = bearing
    table = gallery.own_aperture.table_camera[chart]
    eye = gallery.regarding.eye
    eye_aim = unit(sub(gallery.regarding.toward, eye))
    [foot, seat] = AtRestStanchion.reference_line(chart)

    %{
      door: gallery.door,
      door_source: gallery.door_source,
      eye: sign.(eye),
      target: sign.(gallery.regarding.toward),
      up: vector.(@up),
      bearing: vector.(bearing),
      gallery_degrees: degrees(:math.atan2(x, z)),
      native_degrees: degrees(:math.atan2(z, x)),
      eye_target_direction: vector.(eye_aim),
      survey_to_eye_degrees: degrees(angular(bearing, eye_aim)),
      groundward: foot,
      horse: [foot, seat],
      pockets:
        Enum.map(
          [one, two],
          &%{
            point: sign.(&1.center),
            origin: &1.antecedent,
            depth: norm(sub(&1.center, eye)),
            face_normal: vector.(List.last(&1.basis))
          }
        ),
      separation: norm(sub(two.center, one.center)),
      table: table_read(table),
      table_pockets: Enum.map([one, two], &table_read(&1.table_camera[chart])),
      local_first:
        if(own == gallery.door, do: List.first(InauguralComingAboard.pockets(gallery.door))),
      acquired_receiver: nil
    }
  end

  defp compose(pose, from, toward, chart) do
    a = direction(from)
    b = direction(toward)
    delta = :math.atan2(dot(cross(a, b), @up), dot(a, b))
    pivot = toward.pivot
    spin = fn point, angle -> add(pivot, RoomRibbon.rotate(sub(point, pivot), @up, angle)) end
    [one, two] = toward.pockets
    offset = sub(two.center, one.center)

    next = %{
      camera: spin.(pose.camera, delta),
      one: spin.(pose.one, delta),
      bearing: RoomRibbon.rotate(pose.bearing, @up, delta)
    }

    pocket_two = add(next.one, offset)
    undo = spin.(sub(pocket_two, offset), -delta)
    sign = &CardRelationings.point(&1, chart)

    {%{
       from: from.door,
       toward: toward.door,
       delta_degrees: degrees(delta),
       relative_sequence: Enum.map([pose.one, next.one, pocket_two], sign),
       inverse: Enum.map([pocket_two, sub(pocket_two, offset), undo], sign),
       inverse_residual: norm(sub(undo, pose.one)),
       eye_residual: norm(sub(next.camera, toward.regarding.eye)),
       one_residual: norm(sub(next.one, one.center)),
       two_residual: norm(sub(pocket_two, two.center)),
       angular_residual: degrees(angular(next.bearing, b))
     }, next}
  end

  defp five_trial(gallery, chart, deflection) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    [one, two] = gallery.pockets
    read = two.table_camera["A"]
    [right | _] = read.aimed.axes
    origin = FurnishingSurface.fifth_projection("A").point
    to_human = sub(gallery.regarding.eye, origin)
    quarter = :math.pi() / 2
    candidate = RoomRibbon.rotate(right, @up, quarter)
    sense = if dot(candidate, to_human) >= 0, do: 1, else: -1
    turned = scale(candidate, sense)
    left = scale(turned, -2)
    endpoint = [origin, add(origin, scale(turned, 4))]
    recentered = Enum.map(endpoint, &add(&1, left))
    midpoint = [add(origin, scale(turned, -2)), add(origin, scale(turned, 2))]
    screen = AtRestStagePlate.first_touch_monitor()
    screen_axis = screen.faces["A"].basis |> hd()

    %{
      purchase_source: FurnishingSurface.fifth_projection(chart).source,
      native_screen: screen.dimensions,
      centered_square: %{size: [4, 4], field: 6, margin_each: 1},
      purchase: sign.(origin),
      up: vector.(@up),
      quarter_degrees: 90 * sense,
      screen_right: vector.(screen_axis),
      camera_one: table_read(one.table_camera[chart]),
      camera: table_read(two.table_camera[chart]),
      boundaries: five_boundaries(read, deflection, chart),
      clipping:
        deflection.views["table"].charts[chart]
        |> Map.take([:residuals, :horizontal_span, :clipped_span]),
      signed_left: vector.(left),
      endpoint: Enum.map(endpoint, sign),
      recentered: Enum.map(recentered, sign),
      midpoint: Enum.map(midpoint, sign),
      inverse: Enum.map(recentered, &sign.(sub(&1, left))),
      recentered_residual: Enum.zip_with(recentered, midpoint, &norm(sub(&1, &2))) |> Enum.max(),
      depth: norm(sub(two.center, one.center)),
      human_reference: 1.72,
      depth_residual: norm(sub(two.center, one.center)) - 1.72,
      outstanding: nil,
      receiver: nil,
      directed_purchase: nil
    }
  end

  defp five_boundaries(camera, deflection, chart) do
    forward = camera.aimed.forward
    from = camera.mount.origin
    original = deflection.views["table"].charts["A"]
    [[_, _, _] = ll, lr, ur, ul] = original.screen
    middle = fn a, b -> scale(add(a, b), 0.5) end
    boundary = [middle.(ll, ul), middle.(lr, ur)]
    source = AtRestBendingableOne.filed_square("constitutional:HERE")
    [left, _, right] = original.ordered
    normal = source["normal"]
    sign = &CardRelationings.point(&1, chart)

    Enum.zip_with(boundary, [left, right], fn screen, mark ->
      toward = unit(sub(from, screen))
      denominator = dot(toward, normal)

      reverse_depth =
        if abs(denominator) > 1.0e-9, do: dot(sub(mark.edge, screen), normal) / denominator

      reverse_gap = if reverse_depth, do: add(screen, scale(toward, reverse_depth))

      %{
        id: mark.label,
        screen_boundary: sign.(screen),
        reverse_gap: reverse_gap && sign.(reverse_gap),
        reverse_depth: reverse_depth,
        gap_residual: reverse_gap && norm(sub(reverse_gap, mark.edge)),
        camera_depth: dot(sub(mark.edge, from), forward),
        forward_mark: sign.(mark.screen),
        first_obstruction: mark.blocker && sign.(mark.blocker.point)
      }
    end)
  end

  defp table_read(table) do
    %{
      origin: table.mount.origin,
      axes: table.aimed.axes,
      forward: table.aimed.forward,
      target: table.target.point,
      depth: table.aimed.ray.cut && table.aimed.ray.cut.parameter,
      cut: table.aimed.ray.state,
      obstruction: table.aimed.ray.obstruction
    }
  end

  defp centered_hips([xt, yt, sacral]) do
    [
      Map.put(xt, :point, add(xt.filed, [0, -0.025, 0])),
      Map.put(yt, :point, add(yt.filed, [0, 0.025, 0])),
      Map.put(sacral, :point, sacral.filed)
    ]
  end

  defp direction(gallery) do
    [one | _] = gallery.pockets
    [x, _, z] = sub(one.center, gallery.regarding.eye)
    unit([x, 0, z])
  end

  defp angular(a, b), do: :math.atan2(norm(cross(a, b)), dot(a, b))
  defp degrees(angle), do: angle * 180 / :math.pi()
end
