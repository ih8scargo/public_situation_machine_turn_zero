defmodule PublicSituationMachineTurnZero.Architecture.GalleryPlan do
  @moduledoc "Read the filed EIGHT plan from the offset Horse Stanchion and its separate center."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, Computatorium}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, scale: 2, norm: 1]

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
        [a, _, c, _] = door["points"]
        center = midpoint([a, c])
        door_distance = center |> sub(eye) |> plan() |> norm()

        %{
          door: door["id"],
          cut: cut,
          entered_azimuth: azimuth(bearing),
          centered_azimuth: azimuth(sub(cut.point, center_on_plan)),
          door_center: center,
          door_distance: door_distance,
          before_door: cut.distance < door_distance - @tolerance,
          remaining_to_shell: cut.distance - door_distance,
          corners: footprint(door["points"], world["eight"]),
          recentered_offset: norm(sub(cut.point, recentered.point))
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
      doors: add_halves(rows),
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

  defp add_halves(rows) do
    count = length(rows)

    rows
    |> Enum.with_index()
    |> Enum.map(fn {row, index} ->
      if rem(index, 2) == 1 do
        prev = Enum.at(rows, index - 1)
        next = Enum.at(rows, rem(index + 1, count))

        Map.put(row, :half, %{
          between: [prev.door, next.door],
          residual: norm(sub(row.cut.point, midpoint([prev.cut.point, next.cut.point]))),
          half_angles: [
            half_angle(prev.centered_azimuth, row.centered_azimuth),
            half_angle(next.centered_azimuth, row.centered_azimuth)
          ]
        })
      else
        row
      end
    end)
  end

  defp half_angle(neighbor, middle) do
    angle = (neighbor - middle) * :math.pi() / 180
    :math.atan2(:math.sin(angle), :math.cos(angle)) * 90 / :math.pi()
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
