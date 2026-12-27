defmodule PublicSituationMachineTurnZero.Architecture.CapClosure do
  @moduledoc "Reversible comparisons from the CAP through the native fore-edge and NINTH references."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleRegarding,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    SeatBackCap
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9
  @section_depths [0.34, 0.36, 0.38, 0.39, 0.40]

  def read(door, eye, bearing, pockets) when door in ~w(ROOMING/05 ROOMING/06) do
    %{fore_edge: edge} = AtRestAxleRegarding.foot_restinging("A")
    [_zero, ground, _seat] = Computatorium.native_world()["fixed"]["zero_one"]
    [start, finish] = edge.forward
    parent = ResponsiveApproach.source()["screens"]["perch"]
    readable = NinthPerch.read().readable.corners
    frame = %{edge: start, edge_end: finish, axis: edge.axis, parent: parent, readable: readable}

    [[u1, v1], [u2, v2]] =
      Enum.map([hd(readable), Enum.at(readable, 2)], &coordinates(parent, &1))

    readable_outline = [[min(u1, u2), min(v1, v2)], [max(u1, u2), max(v1, v2)]]

    ground_z = List.last(ground)

    origin_at = fn depth ->
      add(eye, scale(bearing, (ground_z - depth - List.last(eye)) / List.last(bearing)))
    end

    from = origin_at.(0.39)

    %{
      door: door,
      source: "source-world.json#/stock/cb:seat-back · AtRestAxleRegarding.foot_restinging/1",
      depth_origin: ground,
      landmarks: landmarks(),
      fore_edge: %{
        points: [start, finish],
        direction: edge.axis,
        source: edge.source,
        turn: edge.turn
      },
      screen: %{readable_outline: readable_outline},
      sections: Enum.map(@section_depths, &%{depth: &1, row: row(origin_at.(&1), frame)}),
      depth: %{from: 0.39, closure: 0.38, available: 0.01},
      comparisons: %{
        fixed_x: course(from, [hd(from), Enum.at(from, 1), ground_z - 0.38], frame),
        bearing: course(from, origin_at.(0.38), frame)
      },
      pockets: Enum.map(pockets, &pocket_trials(eye, &1)),
      phase: :pretend,
      receiving: :held
    }
  end

  def read(_, _, _, _), do: nil

  defp landmarks do
    world = Computatorium.native_world()
    [_, ground, seat] = world["fixed"]["zero_one"]
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    sacral = body["sacral"]
    [[_, _, rear], [_, _, front]] = world["stock"]["cb:seat"]["bounds"]
    [_, [_, cap_height, _]] = world["stock"]["cb:seat-back"]["bounds"]
    point = %{ground: ground, seat: seat, sacral: sacral, eye: body["eye"]["origin"]}

    %{
      charts:
        Map.new(~w(A B), fn chart ->
          signed =
            Map.new(point, fn {key, value} -> {key, CardRelationings.point(value, chart)} end)

          {chart,
           Map.put(signed, :seat_to_sacral, ClaspedSections.vector(sub(sacral, seat), chart))}
        end),
      pan_depth: front - rear,
      front_to_sacral: front - List.last(sacral),
      sacral_to_rear: List.last(sacral) - rear,
      cap_height: cap_height
    }
  end

  defp course(from, toward, frame) do
    %{
      from: row(from, frame),
      toward: row(toward, frame),
      offset: sub(toward, from),
      distance: norm(sub(toward, from)),
      reverse: sub(from, toward)
    }
  end

  defp row([x, y, z] = original, %{
         edge: [left, _, edge_z],
         edge_end: [right, _, _],
         axis: axis,
         parent: parent,
         readable: readable
       }) do
    ground = [x, 0, z]
    pivot = [x, 0, edge_z]
    angle = :math.pi() / 2
    raised = add(pivot, RoomRibbon.rotate(sub(ground, pivot), axis, angle))
    front = List.last(hd(parent))
    projection = [x, Enum.at(raised, 1), front]
    unprojected = sub(projection, [0, 0, front - Enum.at(raised, 2)])
    unfolded = add(pivot, RoomRibbon.rotate(sub(unprojected, pivot), axis, -angle))
    returned = add(unfolded, [0, y, 0])

    %{
      a: original,
      ground: ground,
      raised: raised,
      axis_extension: pivot,
      overhang: max(0, max(left - x, x - right)),
      signed_overhang: x - min(right, max(left, x)),
      ninth: %{
        point: projection,
        parent_uv: coordinates(parent, projection),
        readable_uv: coordinates(readable, projection),
        distance: front - Enum.at(raised, 2)
      },
      inverse: returned,
      error: norm(sub(returned, original)),
      charts:
        Map.new(["A", "B"], fn chart ->
          sign = &CardRelationings.point(&1, chart)

          {chart,
           %{
             original: sign.(original),
             ground: sign.(ground),
             raised: sign.(raised),
             ninth: sign.(projection),
             inverse: sign.(returned)
           }}
        end)
    }
  end

  defp coordinates(corners, [x, y, z]) do
    %{uv: uv} = ProjectioningManifold.finite_incidence(corners, [x, y, z - 1], [0, 0, 1])
    uv
  end

  defp pocket_trials(eye, %{center: center, footprint: face, ordinal: ordinal}) do
    raised = add(eye, [0, 0.13, 0])

    %{
      ordinal: ordinal,
      horizontal_10: sight(face, add(eye, [0, 0.10, 0]), unit(sub(center, eye))),
      horizontal_13: sight(face, raised, unit(sub(center, eye))),
      center_reaim: sight(face, raised, unit(sub(center, raised))),
      upper_reaim: sight(face, raised, unit(sub(add(center, [0, 0.09975, 0]), raised)))
    }
  end

  defp sight(face, origin, direction) do
    cut = ProjectioningManifold.finite_incidence(face, origin, direction)
    cap = SeatBackCap.read(origin, cut.point)
    [[_, _, rear], [_, top, _]] = Computatorium.native_world()["stock"]["cb:seat-back"]["bounds"]
    rear_distance = (rear - Enum.at(origin, 2)) / Enum.at(direction, 2)
    rear_y = Enum.at(origin, 1) + rear_distance * Enum.at(direction, 1)

    %{
      uv: cut.uv,
      finite: cut.inside,
      edge: abs(List.last(cut.uv) - 1) < @tolerance,
      monitor: ProjectioningManifold.monitor_between(origin, cut.point),
      cap: cap && cap.state,
      rear_clearance: rear_y - top
    }
  end

  @doc "Read the registered NINTH reference from the same native SIX comparison, independently of a purchase."
  def ninth_reference do
    body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    eye = body["eye"]["origin"]

    %{"bearing" => bearing} =
      Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == "ROOMING/06"))

    reference = read("ROOMING/06", eye, bearing, [])
    parent = ResponsiveApproach.source()["screens"]["perch"]
    [left, right] = Computatorium.reference().seam
    seam_center = scale(add(left, right), 0.5)
    [_, _, z] = seam_center
    sacral = body["sacral"]

    %{
      reference: reference,
      parent: parent,
      readable: NinthPerch.read().readable.corners,
      landing: %{
        center: [hd(sacral), Enum.at(sacral, 1), z],
        radius: norm(sub(right, left)) / 2,
        sacral: sacral
      },
      purchase_binding: :held
    }
  end
end
