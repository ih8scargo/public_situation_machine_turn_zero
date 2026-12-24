defmodule PublicSituationMachineTurnZero.Architecture.AtRestEmbodiedCob do
  @moduledoc "Owner-local PRETEND Finger, AT REST Sleeve datum and single-use native handoff."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    CardRelationings,
    ClaspedSections,
    DirectedHarbor,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @targets ~w(projectioning-crossing cob)
  @poses ~w(filed forearm)

  def read(sources, restep, %{
        "target" => id,
        "chart" => chart,
        "side" => side,
        "pose" => pose,
        "pivot" => pivot
      })
      when id in @targets and chart in ~w(A B) and side in ~w(left right) and pose in @poses and
             pivot in [-9, 0, 9] do
    with %{origin: target, source: source} <- sources[id],
         %{registration: %{"corners" => face}} <- sources["projectioning-crossing"] do
      sign = &CardRelationings.point(&1, chart)
      pointer = ResponsiveApproach.source()["pointer"]
      joint = pointer["from"]
      pointer_axis = unit(sub(pointer["point"], joint))
      sleeve_entry = sub(joint, pointer_axis)
      monitor = ProjectioningManifold.reliable()["monitor"]
      body = TraversalingPurchase.medium()
      limbs = AtRestBodilySection.bilateral(target, face, chart)
      hand = if side == "left", do: limbs.left, else: limbs.right
      approach = if pose == "filed", do: hand.poses.filed, else: hand.poses.forearm
      radians = pivot * :math.pi() / 180
      axis = hd(hand.direction_basis)
      direction = RoomRibbon.rotate(approach.direction, axis, radians)
      pivoted_tip = add(approach.origin, scale(direction, approach.extent))
      returned = RoomRibbon.rotate(direction, axis, -radians)
      finger_origin = sub(sign.(joint), direction)
      pointer_direction = ClaspedSections.vector(pointer_axis, chart)
      cosine = min(1.0, max(-1.0, dot(direction, pointer_direction)))
      five = FurnishingSurface.fifth_projection(chart)
      input = sign.(target)
      eye = sign.(body["eye"])

      %{
        chart: chart,
        target: %{id: id, point: input, source: source},
        sleeve: %{
          reference: DirectedHarbor.seal({pointer, sleeve_entry, :sleeve_datum}),
          entry: sign.(sleeve_entry),
          exit: sign.(joint),
          axis: pointer_direction,
          radius: nil
        },
        finger: %{
          source: "CR-200 computational ONE posed from the registered HALF origin",
          origin: finger_origin,
          tip: sign.(joint),
          extent: 1,
          direction: direction
        },
        pointer: %{
          source: pointer["source"],
          origin: sign.(joint),
          tip: sign.(pointer["point"]),
          extent: pointer["extent"],
          seam: finite(monitor["corners"], joint, sub(pointer["point"], joint), sign)
        },
        comparison: %{
          developed: 1 + pointer["extent"],
          chord: norm(sub(sign.(pointer["point"]), finger_origin)),
          bend: :math.acos(cosine) * 180 / :math.pi(),
          inverse: norm(sub(returned, approach.direction))
        },
        body: %{
          source: limbs.source,
          left: limbs.left.landmarks,
          right: limbs.right.landmarks,
          groundward: sign.(body["groundward"]),
          zero: sign.(body["zero"]),
          seat: sign.(body["seat"]),
          sacral: sign.(body["sacral"]),
          hips: Map.new(body["hips"], fn {name, point} -> {name, sign.(point)} end),
          eye: eye
        },
        wrist: %{
          side: side,
          pose: pose,
          pivot: pivot,
          from: approach.origin,
          toward: pivoted_tip,
          axis: axis,
          reach_margin: hand.reach_margin,
          length: approach.extent,
          inverse: norm(sub(returned, approach.direction)),
          sleeve_clearance: nil,
          office: "XT TOWARD YT IS THE NOZZLE FOR THIS TURN"
        },
        outbound: %{
          from: sign.(pointer["point"]),
          toward: five.point,
          source: five.source,
          prepared:
            if(restep[:prepared],
              do: Map.take(restep.prepared, [:pocket, :address, :draft_revision, :preceding])
            )
        },
        receiving: %{
          source: source,
          target: id,
          from: input,
          via: sign.(pointer["point"]),
          toward: eye,
          body_vector: sub(eye, sign.(pointer["point"])),
          finite: finite(monitor["corners"], target, sub(body["eye"], target), sign),
          modality: :visual_regarding
        }
      }
    end
  end

  def read(_, _, _), do: nil

  def transition(nil, "hold", nil, binding, target),
    do: %{phase: :held, binding: binding, target: target, handoff: new_reference()}

  def transition(
        %{phase: :held, binding: binding, target: target, handoff: handoff} = state,
        "lift",
        handoff,
        binding,
        target
      ),
      do: %{state | phase: :lifted, handoff: new_reference()}

  def transition(
        %{phase: :lifted, binding: binding, target: target, handoff: handoff} = state,
        "tap",
        handoff,
        binding,
        target
      ),
      do: %{state | phase: :ready, handoff: new_reference()}

  def transition(_, _, _, _, _), do: nil

  def sweep_ready?(%{phase: :ready, binding: binding, handoff: handoff}, binding, handoff)
      when is_binary(handoff),
      do: true

  def sweep_ready?(_, _, _), do: false

  defp new_reference, do: Base.url_encode64(:crypto.strong_rand_bytes(18), padding: false)

  defp finite(face, origin, vector, sign) do
    with %{inside: inside, parameter: t, point: hit} <-
           ProjectioningManifold.incidence(face, origin, vector) do
      %{point: sign.(hit), parameter: t, finite: inside and t >= 0 and t <= 1}
    end
  end
end
