defmodule PublicSituationMachineTurnZero.Architecture.AtRestDeflectioning do
  @moduledoc "Fixed paired PRETEND projection of a common gap and the seated reference marks."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestStagePlate,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @historical_half 0.24
  @eps 1.0e-9

  def read do
    monitor = AtRestStagePlate.first_touch_monitor()
    screen = monitor.faces["A"]
    [u, v, n] = screen.basis
    [width, height] = monitor.dimensions
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    eye = body["eyeBar"]["origin"]
    optics = Computatorium.optics()
    fold = AtRestBendingableOne.fold("A", 0)
    vertex = Enum.find(fold.vertices, &(&1.id == "vertex/1/3")).point
    [gap_u | _] = fold.basis

    ends =
      for {mark, delta} <- [{"L", -@historical_half}, {"CENTER", 0}, {"R", @historical_half}],
          do: {mark, add(vertex, scale(gap_u, delta))}

    corners =
      for {a, b} <- [{-1, -1}, {1, -1}, {1, 1}, {-1, 1}],
          do: add(screen.origin, add(scale(u, a * width / 2), scale(v, b * height / 2)))

    stock = Computatorium.native_world()["stock"]
    glass = stock["cb:glass"]["bounds"]

    cameras = [
      {"here", "Seated Eye origin · PRETEND Camera", eye},
      {"table", "Invariant Table Camera", optics.invariant_camera}
    ]

    %{
      screen_source: monitor.source,
      source:
        "Filed vertex/1/3 and constitutional:HERE U · historical Aperturing .240 HALF trial",
      screen_size: [width, height],
      filed_render: %{fov: 44, near: 0.025, optical_calibration: nil},
      installed_gap: nil,
      installed_camera_pair: nil,
      actual_directed_head: nil,
      physical_gaze: nil,
      glass_stock: glass,
      screen_center: monitor.center,
      walls: %{screen_normal: n, groundward_normal: [0, 1, 0], dot: dot(n, [0, 1, 0])},
      heights: marks(body),
      controls: %{
        six_straight: section(3 * :math.sqrt(2)),
        six_leg: section(6),
        one: section(1),
        extents: [0.003, 0.006, 0.009, 0.010],
        halves: [0.005, 0.005],
        folded_depths: [:math.sqrt(8), -:math.sqrt(8)],
        ribbon_sides: [0.020, 0.020],
        legacy_arms: 0.20,
        separately_named_gap: 0.20,
        historic_incidence: 0.009625,
        historic_remainder: 0.000375
      },
      views:
        Map.new(cameras, fn {id, name, origin} ->
          forward = unit(sub(screen.origin, origin))
          right = unit(cross(forward, [0, 1, 0]))
          up = unit(cross(right, forward))

          {id,
           %{
             name: name,
             charts:
               Map.new(~w(A B), fn chart ->
                 {chart, sight(origin, [right, up, forward], screen, corners, ends, glass, chart)}
               end)
           }}
        end)
    }
  end

  defp sight(origin, axes, screen, corners, ends, glass, chart) do
    sign = &CardRelationings.point(&1, chart)
    [right, up, _] = screen.basis
    [a, b, _, d] = corners
    width = norm(sub(b, a))
    height = norm(sub(d, a))

    rows =
      Enum.map(ends, fn {mark, edge} ->
        ray = unit(sub(edge, origin))
        cut = ProjectioningManifold.finite_incidence(corners, origin, ray)
        distance = norm(sub(edge, origin))
        terminal = cut.point
        reverse = unit(sub(origin, terminal))
        local = sub(terminal, screen.origin)
        u = dot(local, right)
        v = dot(local, up)
        receiver = ProjectioningManifold.monitor_between(origin, terminal)

        %{
          label: mark,
          edge: sign.(edge),
          screen: sign.(terminal),
          u: u,
          v: v,
          forward_depth: cut.parameter,
          camera_depth: dot(sub(terminal, origin), List.last(axes)),
          gap_depth: distance,
          after_gap: cut.parameter - distance,
          in_bounds:
            cut.parameter > 0 and abs(u) <= width / 2 + @eps and abs(v) <= height / 2 + @eps,
          glass: pane_cuts(glass, origin, ray, chart),
          blocker: receiver && %{point: sign.(receiver.point), depth: receiver.distance},
          inverse_gap: sign.(add(terminal, scale(reverse, cut.parameter - distance))),
          inverse_origin: sign.(add(terminal, scale(reverse, cut.parameter))),
          returned_normal: ClaspedSections.vector(scale(List.last(screen.basis), -1), chart)
        }
      end)

    [left, center, right] = rows
    {low, high} = Enum.min_max([left.u, right.u])
    half = width / 2
    full = abs(low + half) <= @eps and abs(high - half) <= @eps

    %{
      origin: sign.(origin),
      axes: Enum.map(axes, &ClaspedSections.vector(&1, chart)),
      ordered: rows,
      screen: Enum.map(corners, sign),
      forward_order: if(left.u <= right.u, do: ~w(L CENTER R), else: ~w(R CENTER L)),
      reciprocal_order: if(left.u <= right.u, do: ~w(R CENTER L), else: ~w(L CENTER R)),
      horizontal_span: (high - low) / width,
      clipped_span: clipped_span(left, right, width, height),
      residuals: [low + half, high - half],
      center_residual: center.u,
      full_width_trial:
        full and left.in_bounds and right.in_bounds and is_nil(left.blocker) and
          is_nil(right.blocker),
      admitted: nil
    }
  end

  defp clipped_span(left, right, width, height) do
    {ulo, uhi} = cut_interval(left.u, right.u, width / 2)
    {vlo, vhi} = cut_interval(left.v, right.v, height / 2)
    fraction = max(0, min(1, min(uhi, vhi)) - max(0, max(ulo, vlo)))
    fraction * abs(right.u - left.u) / width
  end

  defp cut_interval(from, toward, bound) when abs(toward - from) > @eps do
    Enum.min_max([(-bound - from) / (toward - from), (bound - from) / (toward - from)])
  end

  defp cut_interval(from, _, bound) do
    if abs(from) <= bound + @eps, do: {0, 1}, else: {1, 0}
  end

  defp pane_cuts([[x, y, near], [a, b, rear]], origin, ray, chart) do
    for {name, z} <- [{"NEAR Glass", near}, {"REAR Glass", rear}] do
      face = [[x, y, z], [a, y, z], [a, b, z], [x, b, z]]
      cut = ProjectioningManifold.finite_incidence(face, origin, ray)

      %{
        face: name,
        origin: CardRelationings.point(hd(face), chart),
        normal: ClaspedSections.vector([0, 0, 1], chart),
        reverse_normal: ClaspedSections.vector([0, 0, -1], chart),
        hit: cut && CardRelationings.point(cut.point, chart),
        depth: cut && cut.parameter,
        finite: cut && cut.inside && cut.parameter > 0,
        pin: nil
      }
    end
  end

  defp marks(body) do
    ground = [3, 0, -3]

    rows = [
      {"XT Hip", body["hips"]["left"], body["hips"]["left"]},
      {"YT Hip", body["hips"]["right"], add(body["hips"]["right"], [0, 0.05, 0])},
      {"Sacral PITTONING", body["sacral"], body["sacral"]}
    ]

    %{
      ground: ground,
      source:
        "EmbodiedRegarding.read/4 · neutral body · AtRestGroundwardGallery .05 PRETEND YT lift",
      charts:
        Map.new(~w(A B), fn chart ->
          sign = &CardRelationings.point(&1, chart)

          {chart,
           Enum.map(rows, fn {name, filed, elected} ->
             %{
               name: name,
               filed: sign.(filed),
               pretend: sign.(elected),
               filed_height: Enum.at(filed, 1),
               pretend_height: Enum.at(elected, 1)
             }
           end)}
        end),
      mounted: nil,
      eye_bar: body["eyeBar"]
    }
  end

  defp section(leg) do
    from = [3, 0, -3]
    toward = add(from, [0, leg, leg])
    %{from: from, toward: toward, up: leg, out: leg, developed: norm(sub(toward, from))}
  end
end
