defmodule PublicSituationMachineTurnZero.Architecture.AtRestAgar do
  @moduledoc "Detached Agar cutaway and a reversible comparison of two possible YT outlets."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestStanchion,
    AtRestWobblingSquare,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    ThereHereRegard
  }

  alias PublicSituationMachineTurnZero.Workshop.GeometryExploration

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(chart) when chart in ~w(A B) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")

    [left, sacral, right] =
      triangle = [body["hips"]["left"], body["sacral"], body["hips"]["right"]]

    [foot, seat] = AtRestStanchion.reference_line("A")
    %{stock: axle_stock, axle: axle} = AtRestAxleSection.read()
    world = Computatorium.native_world()
    stock = world["stock"]
    [[_, _, glass_near], [_, _, glass_rear]] = stock["cb:glass"]["bounds"]
    [[_, _, monitor_near], [_, _, monitor_rear]] = stock["cb:monitor"]["bounds"]
    [ground, opposite] = world["groundward"]["references"] |> Enum.take(2)
    shared = Enum.filter(ground["points"], &(&1 in opposite["points"]))
    e = ThereHereRegard.detent_reference(chart)
    monitor_mid = (monitor_near + monitor_rear) / 2
    up = [0, 1, 0]
    front = [0, 0, 1]
    [[_, _, _], [_, pan_level, _]] = stock["cb:seat"]["bounds"]

    %{
      chart: chart,
      body: %{
        triangle: Enum.map(triangle, sign),
        eye: sign.(body["eye"]["origin"]),
        normal: vector.(unit(cross(sub(sacral, left), sub(right, left)))),
        apex: nil,
        first_missing:
          "Fourth supported point and its fitted faces; same-occurrence W/M and loaded support."
      },
      horse: Enum.map([foot, seat], sign),
      post: Enum.map(world["fixed"]["post"], sign),
      axle: %{
        native_stock: Enum.map(axle_stock["bounds"], sign),
        coupon: Enum.map(axle, sign),
        mounted_axis: nil,
        shared_aperture: nil,
        physical_pinnings: nil
      },
      trial_hip_axes: %{
        xt: %{origin: sign.(left), direction: vector.([1, 0, 0]), radius: nil},
        yt: %{origin: sign.(right), direction: vector.(up), radius: nil},
        separation: abs(dot(sub(right, left), cross([1, 0, 0], up))),
        mounted: nil
      },
      monitor: Enum.map(depth_face(stock["cb:monitor"]["bounds"], monitor_mid), sign),
      glass:
        Enum.map(
          [glass_near, glass_rear],
          &Enum.map(depth_face(stock["cb:glass"]["bounds"], &1), sign)
        ),
      pan: Enum.map(top_face(stock["cb:seat"]["bounds"]), sign),
      ground: Enum.map(ground["points"], sign),
      restep: Enum.map(shared ++ Enum.map(Enum.reverse(shared), &add(&1, [0, 6, 0])), sign),
      offset: %{forward: vector.(sub(foot, seat)), inverse: vector.(sub(seat, foot))},
      perpendiculars: %{
        seat_monitor: pair(up, front, [3, pan_level, monitor_mid], vector, sign),
        ground_restep:
          pair(up, front, scale(add(hd(shared), List.last(shared)), 0.5), vector, sign)
      },
      ribbon: %{e: e.forward, inverse: e.inverse, mounted: nil},
      prepared_mark: e.mark,
      cob: nil,
      detent: detent(chart, sub(foot, seat)),
      band: %{
        whole: [4, 5, 6],
        half: [2, 2.5, 3],
        offices: [
          "Groundward HERE HERE",
          "Constitutional HERE",
          "Monitor FOUR projected HERE",
          "field-side FOUR"
        ],
        ordered_three: nil
      },
      glass_trial: %{
        order: ["NEAR", "REAR", "REAR", "NEAR"],
        spans: [0.02, 0.02, 0.02, 0.02],
        signed_control: [0.02, 0.02, -0.02, -0.02],
        net_control: 0,
        face_origin: [-1.010, -0.990, -0.970],
        centered: [-1.020, -1.000, -0.980],
        stock_thickness: glass_rear - glass_near,
        actual_receiving: nil
      }
    }
  end

  defp detent(chart, offset) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    measure = GeometryExploration.current_turn_measure()
    a = Enum.find(GeometryExploration.references(), &(&1.id == "diagonal-A")).points
    center = measure.center
    corner = hd(a)
    normal = [0, 0, 1]
    source = AtRestWobblingSquare.particularizing_detent("A")
    degrees = source.trial_degrees
    radians = degrees * :math.pi() / 180
    forward = &rotate(&1, center, radians)
    turned = forward.(corner)
    terminal = List.last(measure.points)
    turned_terminal = forward.(terminal)
    inverse = rotate(turned, center, -radians)
    relative = sub(corner, center)
    direction = [0, 1, 0]
    next_direction = rotate(direction, [0, 0, 0], radians)
    shift = sub(turned, corner)
    translated = add(turned, offset)
    translated_inverse = rotate(sub(translated, offset), center, -radians)
    wrong_order = sub(rotate(translated, center, -radians), offset)

    %{
      frame: measure.frame,
      center: sign.(center),
      normal: vector.(normal),
      basis: Enum.map([[1, 0, 0], [0, 1, 0]], vector),
      source:
        "GeometryExploration.references/0 · Diagonal A/B · AtRestWobblingSquare.particularizing_detent/1 · detached angular comparison",
      angular_addresses: [0, degrees, 0],
      radius: norm(relative),
      radius_residual: abs(norm(sub(turned, center)) - norm(relative)),
      plane_residual: abs(dot(sub(turned, center), normal)),
      original_a: Enum.map(a, sign),
      turned_a: Enum.map(a, &sign.(forward.(&1))),
      reciprocal_a: Enum.map(Enum.reverse(a), sign),
      original_b: Enum.map(measure.points, sign),
      b_length: measure.actual_length,
      return_a: sign.(inverse),
      inverse_residual: norm(sub(inverse, corner)),
      fixed_outlet: %{
        origin: sign.(center),
        turned_origin: sign.(forward.(center)),
        direction: vector.(direction),
        turned_direction: vector.(next_direction)
      },
      eccentric_outlet: %{
        origin: sign.(corner),
        turned_origin: sign.(turned),
        displacement: vector.(shift)
      },
      original_terminal: sign.(terminal),
      turned_terminal: sign.(turned_terminal),
      terminal_to_center: vector.(sub(center, turned_terminal)),
      same_occurrence_join: nil,
      ordered_comparison: %{
        from: sign.(corner),
        turned: sign.(turned),
        translated: sign.(translated),
        inverse: sign.(translated_inverse),
        wrong_order: sign.(wrong_order),
        inverse_residual: norm(sub(translated_inverse, corner)),
        wrong_order_residual: norm(sub(wrong_order, corner))
      },
      xt_unit: Enum.map(measure.inherited_from.points, sign)
    }
  end

  defp rotate(point, center, a) do
    [x, y, z] = sub(point, center)
    cos = :math.cos(a)
    sin = :math.sin(a)
    add(center, [cos * x - sin * y, sin * x + cos * y, z])
  end

  defp pair(from, toward, pivot, vector, sign) do
    angle = :math.acos(dot(from, toward)) * 180 / :math.pi()

    %{
      directions: Enum.map([from, toward], vector),
      axis: vector.(cross(from, toward)),
      plane_intersection: sign.(pivot),
      degrees: angle,
      right_angle_residual: abs(angle - 90),
      finite_common_support: nil
    }
  end

  defp depth_face([[x, y, _], [u, v, _]], z), do: [[x, y, z], [u, y, z], [u, v, z], [x, v, z]]
  defp top_face([[x, _, z], [u, y, w]]), do: [[x, y, z], [u, y, z], [u, y, w], [x, y, w]]
end
