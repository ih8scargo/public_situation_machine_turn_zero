defmodule PublicSituationMachineTurnZero.Architecture.GalleryPlan do
  @moduledoc "Read the filed EIGHT plan from the offset Horse Stanchion and its separate center."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    ProjectioningManifold,
    SeatBackCap
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1, unit: 1]

  @tolerance 1.0e-9

  def read(world, doors, eye) do
    [foot, _top] = post = world["fixed"]["post"]
    seat = List.last(world["fixed"]["zero_one"])
    camera = Computatorium.optics().invariant_camera
    eight = midpoint(world["eight"])
    six = midpoint(world["six"])
    [x, _, z] = eight
    height = Enum.at(eye, 1)
    center_on_plan = [x, height, z]
    halfway = [foot, camera] |> midpoint() |> plan()

    rows =
      Enum.map(doors, fn door ->
        bearing = door["bearing"]
        cut = first_cut(eye, bearing, world["eight"])
        recentered = first_cut(center_on_plan, bearing, world["eight"])
        centered_bearing = unit(sub(cut.point, center_on_plan))
        [a, _, c, _] = corners = door["points"]
        center = midpoint([a, c])
        door_distance = center |> sub(eye) |> plan() |> norm()

        %{
          door: door["id"],
          cut: cut,
          entered_azimuth: azimuth(bearing),
          centered_azimuth: azimuth(centered_bearing),
          door_center: center,
          door_distance: door_distance,
          before_door: cut.distance < door_distance - @tolerance,
          remaining_to_shell: cut.distance - door_distance,
          corners: footprint(corners, world["eight"]),
          recentered_offset: norm(sub(cut.point, recentered.point)),
          opening: %{
            own: read_opening(corners, eye, bearing),
            moved_origin: read_opening(corners, center_on_plan, bearing),
            centered_ray: read_opening(corners, center_on_plan, centered_bearing),
            camera_door: camera_read(corners, camera, center),
            camera_shell: camera_read(corners, camera, cut.point)
          }
        }
      end)

    fixed_and_cuts = post ++ [seat, eye, camera, six, eight] ++ Enum.map(rows, & &1.cut.point)

    %{
      source: "source-world.json#/eight · responsive-registration.json#/doors",
      units: "EX-TENT",
      horse_plan: plan(foot),
      table_camera_plan: plan(camera),
      middle_plan: plan(eight),
      six_center: six,
      eight_center: eight,
      half_vector: sub(halfway, plan(foot)),
      midpoint_residual: norm(sub(halfway, plan(eight))),
      doors: compare_rows(rows, eye, center_on_plan, camera),
      charts:
        Map.new(["A", "B"], fn chart ->
          sign = &CardRelationings.point(&1, chart)
          cuts = Map.new(rows, &{&1.door, sign.(&1.cut.point)})

          {chart,
           %{
             post: Enum.map(post, sign),
             seat: sign.(seat),
             eye: sign.(eye),
             camera: sign.(camera),
             six: sign.(six),
             eight: sign.(eight),
             cuts: cuts,
             returned_eye: CardRelationings.native_point(sign.(eye), chart),
             inverse_residual: inverse_residual(fixed_and_cuts, chart)
           }}
        end)
    }
  end

  defp compare_rows(rows, eye, middle, camera) do
    count = length(rows)

    rows
    |> Enum.with_index()
    |> Enum.map(fn {row, index} ->
      opposite = Enum.at(rows, rem(index + div(count, 2), count))
      corners = Enum.map(row.corners, & &1.point)
      opposite_corners = Enum.map(opposite.corners, & &1.point)
      target = turn_plan(row.door_center, middle)

      row =
        Map.put(row, :opposite, %{
          door: opposite.door,
          cut_residual: norm(sub(turn_plan(row.cut.point, middle), opposite.cut.point)),
          center_residual: norm(sub(target, opposite.door_center)),
          corner_residuals:
            Enum.zip_with(corners, opposite_corners, fn from, toward ->
              norm(sub(turn_plan(from, middle), toward))
            end),
          camera: read_opening(opposite_corners, camera, unit(sub(target, camera)))
        })

      if rem(index, 2) == 1 do
        prev = Enum.at(rows, index - 1)
        next = Enum.at(rows, rem(index + 1, count))
        edge_midpoint = midpoint([prev.cut.point, next.cut.point])
        linear = unit(sub(edge_midpoint, eye))
        angular = unit(add(unit(sub(prev.cut.point, eye)), unit(sub(next.cut.point, eye))))

        Map.put(row, :half, %{
          between: [prev.door, next.door],
          residual: norm(sub(row.cut.point, edge_midpoint)),
          half_angles: [
            angle_difference(prev.centered_azimuth, row.centered_azimuth) / 2,
            angle_difference(next.centered_azimuth, row.centered_azimuth) / 2
          ],
          linear: read_opening(corners, eye, linear),
          angular: read_opening(corners, eye, angular),
          separation: angle_difference(azimuth(linear), azimuth(angular))
        })
      else
        row
      end
    end)
  end

  defp camera_read(corners, origin, target) do
    vector = sub(target, origin)
    read = read_opening(corners, origin, unit(vector))

    charts =
      Map.new(read.charts, fn {chart, reading} ->
        {chart, Map.put(reading, :target, CardRelationings.point(target, chart))}
      end)

    Map.merge(read, %{
      charts: charts,
      target: target,
      target_distance: norm(vector),
      cap: SeatBackCap.read(origin, target),
      obstruction: ProjectioningManifold.monitor_between(origin, target)
    })
  end

  @doc "Read the ordered finite opening and reciprocal coordinates for a given ray."
  def read_opening([a, b, _, _] = corners, origin, direction) do
    incidence = ProjectioningManifold.finite_incidence(corners, origin, direction)

    %{
      azimuth: azimuth(direction),
      direction: direction,
      origin: origin,
      incidence: incidence,
      cap:
        if(incidence && incidence.parameter > @tolerance,
          do: SeatBackCap.read(origin, incidence.point)
        ),
      jamb_margin: jamb_margin(incidence, norm(sub(b, a))),
      charts:
        Map.new(["A", "B"], fn chart ->
          {chart, signed_ray(origin, direction, incidence, chart)}
        end)
    }
  end

  defp jamb_margin(%{uv: [u, _]}, width), do: min(u, 1 - u) * width
  defp jamb_margin(nil, _), do: nil

  defp signed_ray(origin, direction, incidence, chart) do
    sign = &CardRelationings.point(&1, chart)
    signed_origin = sign.(origin)
    signed_direction = sub(sign.(direction), sign.([0, 0, 0]))

    {point, returned, residual} =
      case incidence do
        %{point: point, parameter: length} ->
          signed_point = sign.(point)
          returned = sub(signed_point, scale(signed_direction, length))
          native = CardRelationings.native_point(returned, chart)
          {signed_point, native, norm(sub(native, origin))}

        nil ->
          {nil, nil, nil}
      end

    %{
      origin: signed_origin,
      direction: signed_direction,
      point: point,
      returned: returned,
      residual: residual
    }
  end

  defp turn_plan([x, y, z], [mx, _, mz]), do: [2 * mx - x, y, 2 * mz - z]

  defp angle_difference(first, second) do
    angle = (first - second) * :math.pi() / 180
    :math.atan2(:math.sin(angle), :math.cos(angle)) * 180 / :math.pi()
  end

  def first_cut([x, _, z] = origin, [u, _, v] = direction, [[left, _, back], [right, _, front]]) do
    faces =
      [{x, u, left, right, "X"}, {z, v, back, front, "Z"}]
      |> Enum.flat_map(fn
        {start, component, _, high, axis} when component > 0 ->
          [{(high - start) / component, "+#{axis}"}]

        {start, component, low, _, axis} when component < 0 ->
          [{(low - start) / component, "-#{axis}"}]

        _ ->
          []
      end)
      |> Enum.filter(fn {distance, _} -> distance > 0 end)

    {distance, _} = Enum.min_by(faces, &elem(&1, 0))

    %{
      distance: distance,
      point: add(origin, scale(direction, distance)),
      faces: for({offset, face} <- faces, abs(offset - distance) < @tolerance, do: face)
    }
  end

  def footprint(points, [[left, _, back], [right, _, front]]) do
    Enum.map(points, fn [x, _, z] = point ->
      %{
        point: point,
        outside:
          x < left - @tolerance or x > right + @tolerance or
            z < back - @tolerance or z > front + @tolerance
      }
    end)
  end

  defp inverse_residual(points, chart) do
    points
    |> Enum.map(fn point ->
      returned = point |> CardRelationings.point(chart) |> CardRelationings.native_point(chart)
      norm(sub(returned, point))
    end)
    |> Enum.max()
  end

  defp midpoint([a, b]), do: scale(add(a, b), 0.5)
  defp plan([x, _, z]), do: [x, 0, z]
  defp azimuth([x, _, z]) when abs(x) < @tolerance and z < 0, do: 180.0
  defp azimuth([x, _, z]), do: :math.atan2(x, z) * 180 / :math.pi()
end
