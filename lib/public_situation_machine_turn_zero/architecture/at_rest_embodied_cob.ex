defmodule PublicSituationMachineTurnZero.Architecture.AtRestEmbodiedCob do
  @moduledoc "Owner-local PRETEND Finger, AT REST Sleeve datum and single-use native handoff."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestCornering,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    DirectedHarbor,
    FurnishingSurface,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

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
          eye: eye,
          seat_to_eye: seated_eye_offset(chart)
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

  @doc "Register the fixed MEDIUM Seat-to-Eye reference in either native chart."
  def seated_eye_offset(chart) when chart in ~w(A B) do
    body = TraversalingPurchase.medium()
    seat = body["seat"]
    eye = body["eye"]
    axes = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    basis = Enum.map(axes, &ClaspedSections.vector(&1, chart))
    origin = CardRelationings.point(seat, chart)
    target = CardRelationings.point(eye, chart)
    delta = sub(target, origin)
    ordinates = Enum.map(basis, &dot(&1, delta))

    reconstructed =
      Enum.zip(basis, ordinates)
      |> Enum.reduce(origin, fn {axis, amount}, point -> add(point, scale(axis, amount)) end)

    returned = CardRelationings.native_point(reconstructed, chart)

    %{
      id: "medium-seat-to-eye",
      source: "TraversalingPurchase.medium / CardRelationings",
      source_revision: DirectedHarbor.seal({seat, eye, CardRelationings.source()["chart"]}),
      chart: chart,
      origin: origin,
      target: target,
      parent_axes: ["native X", "Groundward +Y / UP", "native Z"],
      basis: basis,
      handedness: dot(cross(Enum.at(basis, 0), Enum.at(basis, 1)), Enum.at(basis, 2)),
      offset: ordinates,
      chart_vector: delta,
      units: "EX-TENTS",
      inverse: returned,
      residual: norm(sub(returned, eye)),
      standing: "PRETEND · fixed MEDIUM model",
      hold: "Actual Eye-to-Seat calibration and material support held"
    }
  end

  def seated_eye_offset(_), do: %{refusal: "Seat → Eye requires native chart A or B"}

  @doc "Read an already validated Harbor CENTER and the registered surface around it."
  def harbor_clip(stage, choice, pose \\ "straight")

  def harbor_clip(
        %{chart: chart, center: %{point: center, corners: [a, b, c, d] = corners}} = stage,
        choice,
        pose
      )
      when chart in ~w(A B) and choice in ~w(center toward-here out) and
             pose in ~w(straight upstanding) do
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    pointer = sign.(ResponsiveApproach.source()["pointer"]["point"])
    eye = sign.(TraversalingPurchase.medium()["eye"])
    monitor = ProjectioningManifold.reliable()["monitor"]
    u = unit(sub(b, a))
    v = unit(sub(d, a))
    normal = unit(cross(u, v))
    dimensions = [norm(sub(b, a)), norm(sub(d, a))]
    edges = Enum.map([{a, b}, {b, c}, {c, d}, {d, a}], fn {p, q} -> norm(sub(q, p)) end)
    center_residual = norm(sub(center, scale(Enum.reduce(corners, &add/2), 0.25)))
    toward = sub(pointer, center)
    tangent = sub(toward, scale(normal, dot(toward, normal)))

    with true <- center_residual < 1.0e-9,
         true <- Enum.all?(edges, &(abs(&1 - 4) < 1.0e-9)),
         true <- abs(dot(u, v)) < 1.0e-9,
         true <- norm(tangent) > 1.0e-9 do
      axis = unit(tangent)

      finite_limit =
        Enum.zip([u, v], dimensions)
        |> Enum.map(fn {edge, span} -> {abs(dot(edge, axis)), span / 2} end)
        |> Enum.filter(fn {alignment, _} -> alignment > 1.0e-9 end)
        |> Enum.map(fn {alignment, radius} -> radius / alignment end)
        |> Enum.min()

      distance = min(norm(tangent), finite_limit)
      extent = %{"center" => 0.0, "toward-here" => distance, "out" => -distance}[choice]
      tip = add(center, scale(axis, extent))
      inverse = fn p -> norm(sub(p, sign.(native.(p)))) end

      monitor_cut = fn point ->
        finite(monitor["corners"], native.(point), sub(native.(pointer), native.(point)), sign)
      end

      %{
        chart: chart,
        registration: stage.registration,
        receiver: stage.center.screen,
        term: stage.path.term,
        turn: stage.turn,
        pathway: DirectedHarbor.seal(stage.path),
        surface: %{
          office: "FIVE · Observationing Harbor Purchasing Surfacing",
          source: "ReceivedHailing.projected_hailing · ReSeatingThroughSix.stage/5",
          corners: corners,
          center: center,
          basis: [u, v, normal],
          edges: edges,
          area: Enum.product(dimensions),
          center_residual: center_residual,
          inverse: Enum.max(Enum.map([tip, center | corners], inverse))
        },
        clip: %{
          choice: choice,
          tip: tip,
          axis: axis,
          signed_extent: extent,
          finite_limit: finite_limit,
          returned: sub(tip, scale(axis, extent)),
          folding: "Installed Folding and Slate passage remain unbound."
        },
        visual: %{
          from: tip,
          via: pointer,
          toward: eye,
          source: "ProjectioningManifold.reliable/0#/monitor · finite Monitor",
          finite: monitor_cut.(tip),
          center_finite: monitor_cut.(center)
        },
        grounded: groundward_relation(center, sign, inverse),
        cob_pair: pair_read(stage, chart, pose),
        groundward_registration: stage[:groundward_registration],
        wrist_trial: wrist_trial(stage.receiving_here.center, chart)
      }
    end
  end

  def harbor_clip(_, _, _), do: nil

  defp groundward_relation(center, sign, inverse) do
    square = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
    here = sign.(square["center"])
    corners = Enum.map(Enum.take(square["boundary"], 4), sign)
    direction = sub(center, here)

    %{
      source: "lawful-relationings.json#/squares/grounded-HERE",
      office: square["office"],
      center: here,
      corners: corners,
      toward: center,
      delta: direction,
      return_delta: scale(direction, -1),
      bearing: unit(direction),
      span: norm(direction),
      inverse: Enum.max(Enum.map([here | corners], inverse)),
      camera: sign.(Computatorium.reference().camera)
    }
  end

  defp pair_read(%{paired_cob: %{ft: ft, tf: tf} = pair} = stage, chart, pose) do
    table = AtRestCornering.water_table(chart)
    sign = &CardRelationings.point(&1, chart)
    ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))
    from = sign.(ground["center"])
    optical = sign.(NinthPerch.read().optics.five_control.from)
    axis = unit(sub(optical, table.structural))
    fixed = functional_trial(table, chart, axis, axis, "straight")
    local_axis = if pose == "straight", do: axis, else: table.normal
    local = functional_trial(table, chart, axis, local_axis, pose)

    %{
      registration: stage.registration,
      chart: chart,
      ft: Map.merge(ft, %{ground_center: from, trial: fixed, directioning: "held comparison"}),
      tf: Map.merge(tf, %{ground_center: from, trial: local, directioning: "owner-local Regard"}),
      reference_course: pair.reference_course,
      traversaling_course: %{
        source: "ReSeatingThroughSix.stage/5 · retained authored pathway",
        receipt: DirectedHarbor.seal(stage.path),
        matched_arc: nil
      },
      dollop: nil,
      table_edge_opening: nil
    }
  end

  defp pair_read(_, _, _), do: nil

  defp functional_trial(table, chart, incoming, outgoing, pose) do
    joint = table.structural
    from = sub(joint, scale(incoming, 1.5))
    toward = add(joint, scale(outgoing, 1.5))

    curve = %{
      approaching: [from, joint, toward],
      held: joint,
      source: "XXV PRETEND trial · native structural Table and NINTH optical continuation",
      axis_source: if(pose == "straight", do: "NINTH optics", else: "native Water Table normal"),
      station: nil
    }

    result = AtRestCornering.bend(curve, chart, "forward", table)

    %{
      source: curve.source,
      axis_source: curve.axis_source,
      pose: pose,
      table: joint,
      table_source: table.source,
      incoming: %{from: from, toward: joint, bearing: incoming, developed: 1.5},
      reserved: %{from: joint, toward: toward, bearing: outgoing, developed: 1.5},
      developed: result.developed,
      chord: result.chord,
      bend: :math.acos(max(-1.0, min(1.0, dot(incoming, outgoing)))) * 180 / :math.pi(),
      inverse: result.inverse,
      cuts: result.cuts,
      wrist_origin: nil,
      fitted_clearance: nil
    }
  end

  defp wrist_trial(here, chart) do
    signed = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    perch = NinthPerch.read()
    table = signed.(Computatorium.registration().optics.structural_table)
    outer = signed.(perch.optics.five_control.from)
    normal = ClaspedSections.vector([0, 1, 0], chart)

    leg = fn from, toward ->
      vector = sub(toward, from)
      vertical = dot(vector, normal)

      %{
        from: from,
        toward: toward,
        bearing: unit(vector),
        developed: norm(vector),
        signed_normal: vertical,
        lateral: norm(sub(vector, scale(normal, vertical)))
      }
    end

    first = leg.(here, table)
    second = leg.(table, outer)
    cosine = max(-1.0, min(1.0, dot(first.bearing, second.bearing)))

    %{
      office: "Wrist proportion trial · source comparison",
      division: table,
      native_here:
        Map.put(
          first,
          :source,
          "ProjectioningManifold.reliable/0#/here/center → Computatorium structural Table"
        ),
      optical_beyond_table:
        Map.put(second, :source, "NinthPerch.read/0 · Eye-to-Table optical continuation"),
      developed: first.developed + second.developed,
      chord: norm(sub(outer, here)),
      bend: :math.acos(cosine) * 180 / :math.pi(),
      inverse: Enum.max(Enum.map([here, table, outer], &norm(sub(&1, signed.(native.(&1)))))),
      appointed: false,
      sleeve_clearance: nil,
      first_missing:
        "A registered same-owner 1.5 HERE-to-Table Wrist leg and a source-bound upstanding Wrist bearing are required."
    }
  end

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
