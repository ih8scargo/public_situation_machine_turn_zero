defmodule PublicSituationMachineTurnZero.Architecture.ProjectioningLawU13Mount do
  @moduledoc "Signed CR-149 source placements and finite HERE with independent LOCKING."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    ClaspedSections,
    ProjectioningManifold
  }

  alias PublicSituationMachineTurnZero.Workshop.{Calibration, MaterialRibbon}

  import MaterialRibbon, only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @source "ProjectioningManifold.inherited_plane/1 · unshifted HERE"
  @workshop "Calibration.registry/2 · A04 HERE landing"
  @placement "RoomToyBox.model/1 · room:outer-u · ordered two-tine trial"
  @historical_face Calibration.registry(
                     Calibration.new(),
                     PublicSituationMachineTurnZero.Workshop.new()
                   )["items"]
                   |> Enum.find(&(&1["id"] == "HERE"))
                   |> Map.fetch!("points")
  @historical_return MaterialRibbon.return_register()

  def read(%{center: center, tines: tines, native_tines: native_tines, locking: locking}, chart)
      when chart in ["A", "B"] do
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    path = &Enum.map(&1, point)
    receiver = here(chart)
    placement = placement(center, tines, native_tines, chart)
    history = history(center, chart)
    guide = Bearingings.zeroeth(chart)
    trial_direction = scale(List.last(placement.basis), -1)
    locking_line = path.([sub(center, locking.direction), center])

    %{
      receiver: receiver,
      placement: placement,
      placement_bearing: %{
        direction: trial_direction,
        hit: ProjectioningManifold.incidence(receiver.corners, placement.origin, trial_direction),
        separation_from_here: gap(placement.origin, trial_direction, receiver.center)
      },
      history: history,
      guide_ray: %{
        origin: guide["from"],
        toward: guide["toward"],
        hit: ProjectioningManifold.incidence(receiver.corners, guide["from"], guide["axis"]),
        separation_from_here: gap(guide["from"], guide["axis"], receiver.center)
      },
      locking: %{
        source: "Steeling.model/1 · N18 → U13",
        line: locking_line,
        reciprocal_line: Enum.reverse(locking_line),
        direction: vector.(locking.direction),
        return_direction: vector.(scale(locking.direction, -1)),
        angle:
          Bearingings.signed_angle(
            vector.([1, 0, 0]),
            vector.(locking.direction),
            vector.([0, 0, 1])
          ),
        return_angle:
          Bearingings.signed_angle(
            vector.([1, 0, 0]),
            vector.(scale(locking.direction, -1)),
            vector.([0, 0, 1])
          ),
        operative: nil,
        missing:
          "Same-occurrence moving axis, phase, receiving face, swept clearance and same-Letter ASSENT."
      },
      actual_return: %{
        origin: nil,
        direction: nil,
        target: receiver.center,
        finite_line: nil,
        missing:
          "A supported signed placement of the appointed CENTER and both tines, with its elected HERE-directed Bearing."
      }
    }
  end

  @doc "Read a native HERE target on its finite source rectangle, retaining the exact reverse."
  def here(chart) when chart in ["A", "B"] do
    plane = ProjectioningManifold.inherited_plane(nil)
    guide = Bearingings.zeroeth(chart)
    center = ClaspedSections.return_reading(nil, chart).exact_return
    corners = Enum.map(plane["corners"], &CardRelationings.point(&1, chart))
    [a, b, _, d] = corners
    u = sub(b, a)
    v = sub(d, a)
    path = segment(guide["from"], center)
    inward = unit(path.vector)
    normal = unit(cross(u, v))

    %{
      source: @source,
      corners: corners,
      center: center,
      extent: [norm(u), norm(v)],
      center_uv: uv(center, a, u, v),
      seam_uv: uv(guide["from"], a, u, v),
      ordered_basis: [guide["axis"], inward, normal],
      signed_local: [dot(path.vector, guide["axis"]), path.extent],
      inverse_local: [dot(path.reverse, guide["axis"]), -path.extent],
      angle: Bearingings.signed_angle(guide["axis"], inward, normal),
      forward: path,
      incidence: dot(path.vector, normal)
    }
  end

  defp placement(center, tines, native_tines, chart) do
    [[left, tip], [right, _]] = native_tines
    across = unit(sub(right, left))
    up = unit(sub(tip, left))
    normal = unit(cross(across, up))
    [[a, _] | _] = Enum.map(tines, & &1.endpoints)
    [dx, dy, dz] = sub(center, a)
    origin = add(left, add(scale(across, dx), add(scale(up, dy), scale(normal, dz))))
    point = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    [x, y, z] = basis = Enum.map([across, up, normal], vector)
    center_world = point.(origin)

    tines =
      Enum.zip_with(tines, native_tines, fn %{office: office, endpoints: source}, native ->
        observed = Enum.map(native, point)

        predicted =
          Enum.map(source, fn p ->
            [a, b, c] = sub(p, center)
            add(center_world, add(scale(x, a), add(scale(y, b), scale(z, c))))
          end)

        back =
          Enum.map(observed, fn p ->
            delta = sub(p, center_world)
            add(center, Enum.map(basis, &dot(delta, &1)))
          end)

        %{
          office: office,
          source: source,
          endpoints: observed,
          segment: segment(hd(observed), List.last(observed)),
          restored: back,
          placement_residual: residual(predicted, observed),
          inverse_residual: residual(back, source)
        }
      end)

    %{
      source: @placement,
      origin: center_world,
      basis: basis,
      tines: tines,
      determinant: dot(cross(x, y), z),
      mounted: nil
    }
  end

  defp history(center, chart) do
    [_, ^center, waypoint, landing] = @historical_return.source_points
    signed = &CardRelationings.point(&1, chart)
    face = Enum.map(@historical_face, signed)
    origin = signed.(center)
    endpoint = signed.(landing)
    middle = signed.(waypoint)
    direction = ClaspedSections.vector([0, 0, -1], chart)
    final = segment(middle, endpoint)

    %{
      source: @workshop,
      landing: endpoint,
      fixed_bearing: %{
        hit: ProjectioningManifold.incidence(face, origin, direction),
        separation: gap(origin, direction, endpoint)
      },
      waypoint: %{
        source: @historical_return.id,
        forward: [origin, middle, endpoint],
        reverse: [endpoint, middle, origin],
        forward_cut: ProjectioningManifold.incidence(face, middle, final.vector),
        reciprocal_cut: ProjectioningManifold.incidence(face, endpoint, final.reverse)
      }
    }
  end

  defp uv(point, origin, u, v) do
    delta = sub(point, origin)
    [dot(delta, u) / dot(u, u), dot(delta, v) / dot(v, v)]
  end

  defp gap(origin, direction, point) do
    delta = sub(point, origin)
    norm(sub(delta, scale(direction, dot(delta, direction) / dot(direction, direction))))
  end

  defp segment(a, b) do
    direction = sub(b, a)

    %{
      endpoints: [a, b],
      reciprocal: [b, a],
      vector: direction,
      reverse: sub(a, b),
      extent: norm(direction)
    }
  end

  defp residual(a, b) do
    Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()
  end
end
