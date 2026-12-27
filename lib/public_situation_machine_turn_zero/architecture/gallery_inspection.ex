defmodule PublicSituationMachineTurnZero.Architecture.GalleryInspection do
  @moduledoc "Read a Gallery proposal against the filed Machine without a receiving election."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    GalleryPlan,
    ProjectioningManifold,
    SeatBackCap
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, unit: 1, dot: 2, norm: 1]

  def plan(world, eye, middle, doors) do
    [zero, foot, seat] = world["fixed"]["zero_one"]
    axis = unit([Enum.at(middle, 0) - hd(eye), 0, Enum.at(middle, 2) - Enum.at(eye, 2)])
    shell = GalleryPlan.first_cut(eye, axis, world["eight"])
    raised = add(eye, [0, 0.10, 0])
    displacement = sub(raised, eye)

    %{
      source: "source-world.json#/fixed/zero_one · responsive-registration.json#/doors",
      axis: %{
        bearing: axis,
        shell: shell,
        charts: signed_axis(eye, shell, axis),
        cuts: Map.new(doors, &{&1["id"], GalleryPlan.read_opening(&1["points"], eye, axis)})
      },
      elevations: %{
        groundward_zero: zero,
        foot: foot,
        seat: seat,
        eye: eye,
        wrong_foot_displacement: sub(zero, foot),
        raised: raised,
        horizontal_depths: Enum.map(doors, &dot(displacement, &1["bearing"])),
        charts:
          Map.new(["A", "B"], fn chart ->
            sign = &CardRelationings.point(&1, chart)
            signed_eye = sign.(eye)
            signed_raised = sign.(raised)
            offset = sub(signed_raised, signed_eye)

            {chart,
             %{
               groundward_zero: sign.(zero),
               foot: sign.(foot),
               seat: sign.(seat),
               eye: signed_eye,
               raised: signed_raised,
               offset: offset,
               inverse: CardRelationings.native_point(sub(signed_raised, offset), chart)
             }}
          end)
      }
    }
  end

  defp signed_axis(origin, shell, direction) do
    Map.new(["A", "B"], fn chart ->
      sign = &CardRelationings.point(&1, chart)
      bearing = sub(sign.(direction), sign.([0, 0, 0]))
      target = sign.(shell.point)
      inverse = CardRelationings.native_point(sub(target, scale(bearing, shell.distance)), chart)
      {chart, %{origin: sign.(origin), point: target, direction: bearing, inverse: inverse}}
    end)
  end

  def pretend(
        %{regarding: %{eye: eye}} = gallery,
        %{"yaw" => yaw, "pitch" => pitch, "offset" => [x, y, z] = offset, "target" => name}
      )
      when is_number(yaw) and abs(yaw) <= 360 and is_number(pitch) and abs(pitch) <= 90 and
             is_number(x) and abs(x) <= 1.0e8 and is_number(y) and abs(y) <= 1.0e8 and
             is_number(z) and abs(z) <= 1.0e8 do
    with %{corners: corners, center: center, name: target} <- target(gallery, name) do
      origin = add(eye, offset)
      heading = yaw * :math.pi() / 180
      elevation = pitch * :math.pi() / 180
      horizontal = :math.cos(elevation)

      direction = [
        horizontal * :math.sin(heading),
        :math.sin(elevation),
        horizontal * :math.cos(heading)
      ]

      reading = GalleryPlan.read_opening(corners, origin, direction)
      limit = forward_limit(reading.incidence, origin, direction, norm(sub(center, eye)))
      obstruction = ProjectioningManifold.monitor_between(origin, limit)
      first = first_limit(reading.incidence, obstruction)

      %{
        kind: :pretend,
        native_eye: eye,
        native_seat: gallery.pivot,
        door: gallery.door,
        target: target,
        yaw: yaw,
        pitch: pitch,
        offset: offset,
        reading: reading,
        first_limit: first,
        obstruction: obstruction,
        cap: SeatBackCap.read(origin, limit),
        render: %{origin: origin, aim: add(origin, direction), endpoint: limit},
        charts:
          Map.new(reading.charts, fn {chart, ray} ->
            sign = &CardRelationings.point(&1, chart)
            displacement = sub(ray.origin, sign.(eye))
            returned = CardRelationings.native_point(sub(ray.origin, displacement), chart)

            {chart,
             Map.merge(ray, %{
               seat: sign.(gallery.pivot),
               displacement: displacement,
               obstruction: if(obstruction, do: sign.(obstruction.point)),
               constitutional_return: returned
             })}
          end),
        receiver: nil,
        physical_support: nil
      }
    end
  end

  def pretend(_, _), do: nil

  defp target(gallery, 0) do
    own = gallery.own_aperture

    %{
      corners: own.charts["A"].four,
      center: gallery.selected_plan.door_center,
      name: "Door opening"
    }
  end

  defp target(gallery, ordinal) when ordinal in [1, 2] do
    pocket = Enum.at(gallery.pockets, ordinal - 1)
    %{corners: pocket.footprint, center: pocket.center, name: "Pocketing #{ordinal}"}
  end

  defp target(_, _), do: nil

  defp forward_limit(%{parameter: t, point: point}, _origin, _direction, _reach) when t > 1.0e-9,
    do: point

  defp forward_limit(_, origin, direction, reach), do: add(origin, scale(direction, reach))

  defp first_limit(_, %{}), do: :opaque_monitor
  defp first_limit(nil, nil), do: :parallel
  defp first_limit(%{parameter: t}, nil) when t < -1.0e-9, do: :behind
  defp first_limit(%{parameter: t}, nil) when t <= 1.0e-9, do: :at_origin
  defp first_limit(%{inside: true}, nil), do: :finite_hit

  defp first_limit(%{uv: [u, v]}, nil) do
    tolerance = 1.0e-9

    edge =
      u >= -tolerance and u <= 1 + tolerance and v >= -tolerance and v <= 1 + tolerance and
        Enum.any?([u, v, 1 - u, 1 - v], &(abs(&1) <= tolerance))

    if edge, do: :edge, else: :outside
  end
end
