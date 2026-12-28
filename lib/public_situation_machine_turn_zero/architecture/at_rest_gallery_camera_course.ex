defmodule PublicSituationMachineTurnZero.Architecture.AtRestGalleryCameraCourse do
  @moduledoc "Surveyed Camera bearings and reversible detached comparisons at fixed Gallery origins."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDrawbridge,
    AtRestEmbodying,
    CardRelationings,
    ClaspedSections,
    FurnishingSurface,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @up [0, 1, 0]
  @courses [[2, 4, 6], [8, 1, 2], [2, 3, 4, 5, 6, 7, 8, 1, 2]]

  def read(cards, surveyed, chart, deflection) do
    rows = Map.new(surveyed, fn {door, gallery} -> {door, row(gallery, chart)} end)
    lily = AtRestEmbodying.read(cards)
    paths = Enum.map(@courses, &Enum.map(&1, fn door -> "ROOMING/0#{door}" end))

    %{
      rows: rows,
      paths: paths,
      steps:
        Map.new(rows, fn {from, a} ->
          {from, Map.new(rows, fn {toward, b} -> {toward, delta(a, b)} end)}
        end),
      lily: %{
        order: [4, 3, 3, 4],
        endpoints: lily.charts[chart].lily_endpoints,
        source: lily.lily.source,
        correspondence: nil
      },
      bellows: AtRestDrawbridge.bellows_slices(chart, 0.005, true),
      fifth_controls: %{
        eye:
          Map.take(deflection.views["here"].charts[chart], [
            :residuals,
            :horizontal_span,
            :clipped_span,
            :ordered
          ]),
        table:
          Map.take(deflection.views["table"].charts[chart], [
            :residuals,
            :horizontal_span,
            :clipped_span
          ])
      },
      first_missing:
        "Independent owner-local TABLE to Upstanding registration and a fitted Lily Pad receiver."
    }
  end

  def editable(frame) do
    inverse = &CardRelationings.native_point(&1, frame.chart)
    target = inverse.(frame.second.center)
    outline = Enum.map(frame.second.outline, inverse)
    table = ProjectioningManifold.table_camera_regard(outline, target, "A")
    eye = inverse.(frame.eye)

    %{
      door: frame.door,
      target: frame.second.center,
      pivot: pivot(table, eye, frame.chart)
    }
  end

  def sense(test) when is_number(test) and test >= 0, do: 1
  def sense(test) when is_number(test), do: -1

  defp row(gallery, chart) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    [_, two] = gallery.pockets
    table = two.table_camera["A"]
    toward_table = gallery.own_aperture.table_camera["A"]
    eye = gallery.regarding.eye
    door = gallery.selected_plan.door_center
    [mx, _, mz] = gallery.plan.middle_plan
    middle = [mx, Enum.at(eye, 1), mz]
    shell = gallery.selected_plan.cut
    square = gallery.own_aperture.charts["A"].four
    %{normal: depth} = ProjectioningManifold.finite_basis(square)
    direction = unit(sub(door, eye))
    turned = pivot(table, eye, chart)
    eye_toward = unit(plan(sub(eye, two.center)))
    eye_right = RoomRibbon.rotate(eye_toward, @up, :math.pi() / 2)
    eye_left_offset = scale(eye_right, -2)
    eye_left = add(two.center, eye_left_offset)

    %{
      door: gallery.door,
      bearings: %{
        middle: azimuth(sub(shell.point, middle)),
        seated: azimuth(gallery.regarding.direction),
        door_table: azimuth(sub(table.mount.origin, door)),
        table_door: azimuth(sub(door, table.mount.origin)),
        raw: azimuth(table.aimed.forward),
        offset: turned.offset_bearing
      },
      middle: sign.(middle),
      shell: %{point: sign.(shell.point), faces: shell.faces},
      eye_trial: %{
        origin: sign.(two.center),
        unturned: vector.(eye_toward),
        right: vector.(eye_right),
        offset: vector.(eye_left_offset),
        left: sign.(eye_left),
        xt: sign.(add(eye_left, scale(@up, -2))),
        turn_inverse: vector.(RoomRibbon.rotate(eye_right, @up, -:math.pi() / 2))
      },
      pivot: turned,
      square: %{
        center: sign.(door),
        corners: Enum.map(square, sign),
        normal: vector.(depth),
        incident: vector.(direction),
        reciprocal: vector.(scale(direction, -1))
      },
      eye: pose(eye, door, square, "Seated EYE · surveyed Door", chart),
      eye_table:
        pose(eye, table.parent.anchor, square, "Seated EYE · structural TABLE comparison", chart),
      center_camera:
        pose(middle, shell.point, square, "Common CENTER · first enclosing EIGHT cut", chart),
      door_camera: camera(toward_table, chart),
      table: camera(table, chart)
    }
  end

  defp pose(origin, target, square, source, chart) do
    forward = unit(sub(target, origin))
    right = unit(cross(forward, @up))
    up = cross(right, forward)
    cut = ProjectioningManifold.finite_incidence(square, origin, forward)

    %{
      id: "seated-eye",
      source: source,
      origin: CardRelationings.point(origin, chart),
      target: CardRelationings.point(target, chart),
      axes: Enum.map([right, up, scale(forward, -1)], &ClaspedSections.vector(&1, chart)),
      forward: ClaspedSections.vector(forward, chart),
      pitch: pitch(forward),
      handedness: hand([right, up, scale(forward, -1)], chart),
      depth: cut && cut.parameter,
      state: if(cut && cut.inside, do: "finite HIT", else: "MISS"),
      obstruction: nil,
      render: %{origin: origin, target: target}
    }
  end

  defp camera(native, chart) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    ray = native.aimed.ray

    %{
      id: native.id,
      source: native.source,
      origin: sign.(native.mount.origin),
      target: sign.(native.target.point),
      axes: Enum.map(native.aimed.axes, vector),
      forward: vector.(native.aimed.forward),
      pitch: pitch(native.aimed.forward),
      handedness: hand(native.aimed.axes, chart),
      depth: ray.cut && ray.cut.parameter,
      state: ray.state,
      obstruction: ray.obstruction && sign.(ray.obstruction.point),
      structural_table: sign.(native.parent.anchor),
      finished_table: sign.(native.parent.finished_anchor),
      mount_inverse: native.mount.inverse_residual,
      render: native.aimed.render
    }
  end

  defp pivot(table, eye, chart) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    [right | _] = table.aimed.axes
    center = FurnishingSurface.fifth_projection("A").point
    candidate = RoomRibbon.rotate(right, @up, :math.pi() / 2)
    test = dot(candidate, sub(eye, center))
    sense = sense(test)
    turned = scale(candidate, sense)
    offset = scale(turned, -2)
    left = add(center, offset)
    xt = add(left, scale(@up, -2))
    right_end = add(center, scale(turned, 2))
    endpoint = [center, add(center, scale(turned, 4))]
    once = Enum.map(endpoint, &add(&1, offset))
    midpoint = [left, right_end]
    returned = Enum.map(once, &sub(&1, offset))

    %{
      center: sign.(center),
      left: sign.(left),
      xt: sign.(xt),
      right: vector.(right),
      up: vector.(@up),
      candidate: vector.(candidate),
      test: test,
      degrees: sense * 90,
      turned: vector.(turned),
      offset: vector.(offset),
      offset_bearing: azimuth(offset),
      endpoint: Enum.map(endpoint, sign),
      once: Enum.map(once, sign),
      midpoint: Enum.map(midpoint, sign),
      translated_inverse: Enum.map(returned, sign),
      turn_inverse: vector.(RoomRibbon.rotate(turned, @up, -sense * :math.pi() / 2)),
      residual: Enum.zip_with(once, midpoint, &norm(sub(&1, &2))) |> Enum.max(),
      receiving_transform: nil
    }
  end

  defp delta(a, b) do
    Map.new(a.bearings, fn {key, from} ->
      angle = b.bearings[key] - from

      {key,
       degrees(
         :math.atan2(:math.sin(angle * :math.pi() / 180), :math.cos(angle * :math.pi() / 180))
       )}
    end)
  end

  defp hand(axes, chart) do
    [right, up, back] = Enum.map(axes, &ClaspedSections.vector(&1, chart))
    dot(cross(right, up), back)
  end

  defp pitch(forward),
    do: degrees(:math.atan2(Enum.at(forward, 1), norm(plan(forward))))

  defp plan([x, _, z]), do: [x, 0, z]
  defp azimuth([x, _, z]), do: degrees(:math.atan2(x, z))
  defp degrees(angle), do: angle * 180 / :math.pi()
end
