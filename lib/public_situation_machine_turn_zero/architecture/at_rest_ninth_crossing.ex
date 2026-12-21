defmodule PublicSituationMachineTurnZero.Architecture.AtRestNinthCrossing do
  @moduledoc "The appointed PRETEND COB endpoint and the signed ordinary NINTH references."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHarbor,
    CardRelationings,
    CardThreshold,
    CollarRegistration,
    ConstitutionalAlignment,
    FurnishingSurface,
    InauguralComingAboard,
    NinthPerch,
    ProjectioningManifold,
    TheatreStanding,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "4fe7546f8a69a87484371b8f151b6ef3574a1a89"

  def read(reading, tuple, cards) do
    chart = tuple.chart
    sign = &CardRelationings.point(&1, chart)
    proposal = FurnishingSurface.ordinary_proposal(cards)

    native =
      CollarRegistration.prospective(proposal, ConstitutionalAlignment.read(cards, chart), chart)

    current = TheatreStanding.current_turn(cards)
    turn = current && current["index"]
    perch = NinthPerch.read()
    [near, far] = perch.aperture
    near = Enum.map(near, sign)
    far = Enum.map(far, sign)
    [a, b, _, d] = near
    machine = tuple.center.frames.machine
    ground = machine.origin
    [xt, _, up] = machine.axes
    [_, forward, _] = machine.axes
    monitor = tuple.transverse.across.center
    raised = add(ground, up)
    crossing = reading.placed_inscriptions.crossing

    footing =
      ProjectioningManifold.projected_footing(ProjectioningManifold.reliable()["here"])

    %{"from" => here, "purchase" => purchase, "toward" => across, "basis" => footing_basis} =
      footing["reliable"]

    medium = TraversalingPurchase.medium()
    body = tuple.akimbo.body

    %{
      authority: @authority,
      chart: chart,
      turn: turn || 0,
      pinning: endpoint(native, chart),
      acquired_pinning: if(reading.collar["openedAt"], do: endpoint(reading.collar, chart)),
      squares: %{
        reliable: crossing.native_squares,
        crossing: crossing.circuit,
        groundward: machine.boundary
      },
      one: %{
        source: "CR-159 Projectioning appointment · Groundward normal",
        groundward: ground,
        monitor_projected: raised,
        from_monitor_stock_center: sub(raised, monitor),
        direction: up,
        actual_monitor_stock_center: monitor,
        actual_monitor_lower_y: 1.5,
        separate_groundward_to_seat: tuple.planes.frame.landmarks.seat,
        separate_k_to_w_extent: 1.30,
        projection_only: true
      },
      allocations: %{
        source: "ProjectioningManifold.projected_footing/1 · reliable HERE · footing tolerances",
        footing: Map.take(footing, ~w(index section)),
        basis:
          Enum.map(
            footing_basis,
            &PublicSituationMachineTurnZero.Architecture.ClaspedSections.vector(&1, chart)
          ),
        here: directed(sign.(here), sign.(purchase)),
        over_across: directed(sign.(purchase), sign.(across)),
        crossing_chord_reference: crossing.diagonals.a
      },
      aperture: %{
        source: "NinthPerch.read/0 · aperture/0 · ordered Near Aperture",
        near: near,
        far: far,
        basis: [unit(sub(b, a)), unit(sub(d, a))],
        area: norm(sub(b, a)) * norm(sub(d, a)),
        scale: [norm(sub(b, a)), norm(sub(d, a))],
        axial_depth: norm(sub(hd(far), a)),
        groundward_offset: sub(a, ground),
        return: Enum.map(near, &CardRelationings.native_point(&1, chart)),
        material_through: nil
      },
      reference_lines: %{
        regarding: reading.ray_line.regarding,
        projectioning: reading.ray_line.projectioning,
        near_eye: ray(tuple.zeros.eye, near),
        near_light: ray(tuple.zeros.light, near),
        near_voicing: ray(tuple.zeros.voicing, near),
        camera: sign.([6, 6, -2]),
        standing_from: directed(ground, raised)
      },
      body: %{
        source: "CR-148 · TraversalingPurchase.medium/0 · Seat and medium Groundward ZERO",
        offset: directed(sign.(medium["zero"]), sign.(medium["seat"])),
        akimbo: body,
        basis: %{across: xt, up: up, forward: scale(forward, -1)},
        holding: tuple.akimbo.holding,
        appointed_mounted_transform: nil
      },
      where: where(proposal, body, chart),
      retained: retained(current, chart),
      ancestry: %{
        left_writing: sign.(FurnishingSurface.writing_reference()["from"]),
        transverse_center: monitor,
        groundward_zero: ground,
        ordered: [
          "LEFT writing origin",
          "ARC sweep",
          "Stringing from Head toward Tail",
          "CENTER-PINNING"
        ],
        actual_center_transfer_to_p: nil
      },
      physical_receipt: nil
    }
  end

  defp endpoint(
         %{
           "xtTowardYt" => [first, p],
           "ytToXt" => [return_from, return_toward],
           "ytTowardYt" => [terminal, terminal_end]
         } = collar,
         chart
       ) do
    vector = sub(terminal_end, terminal)
    difference = sub(terminal, p)

    %{
      source: "CollarRegistration · xtTowardYt, ytToXt, ytTowardYt",
      pocket: collar["pocket"],
      opening_turn: collar["openedAt"],
      p: p,
      standing_from: directed(first, p),
      return: directed(return_from, return_toward),
      native_continuation: directed(terminal, terminal_end),
      pretend_continuation: directed(p, add(p, vector)),
      native_endpoint_displacement: difference,
      native_endpoint_residual: norm(difference),
      reciprocal_residual: max(norm(sub(p, return_from)), norm(sub(first, return_toward))),
      native_a: CardRelationings.native_point(p, chart),
      appointed_pretend: true,
      mounted_joint: nil
    }
  end

  defp endpoint(_, _), do: nil

  defp ray(%{origin: origin, direction: direction}, face) do
    %{
      origin: origin,
      direction: direction,
      finite: ProjectioningManifold.incidence(face, origin, direction)
    }
  end

  defp ray(_, _), do: nil

  defp where(
         %{"plane" => %{"center" => center, "corners" => corners, "basis" => basis}} = plan,
         body,
         chart
       ) do
    sign = &CardRelationings.point(&1, chart)

    pocket =
      InauguralComingAboard.prepared()
      |> InauguralComingAboard.pockets()
      |> Enum.find(&(&1["key"] == plan["pocket"]))

    address = plan["address"]

    miss =
      with %{"footprint" => _} <- pocket,
           %{} = reference <- CardThreshold.pocket_reference(pocket, address, "A"),
           %{} = comparison <- AtRestHarbor.pretend_miss(plan, pocket, reference) do
        %{
          office: comparison.office,
          source: comparison.source,
          native_chart: "A",
          rays: comparison.rays
        }
      else
        _ -> nil
      end

    %{
      source: "FurnishingSurface.ordinary_proposal/1 · prepared-only",
      source_address: plan["pocket"],
      address: address,
      center: sign.(center),
      sacral_to_where: directed(body.origin, sign.(center)),
      corners: Enum.map(corners, sign),
      basis:
        Enum.map(
          basis,
          &PublicSituationMachineTurnZero.Architecture.ClaspedSections.vector(&1, chart)
        ),
      signed_authored_source: is_map(plan["authoringFrame"]),
      pretend_miss: miss
    }
  end

  defp where(_, _, _), do: nil

  defp retained(
         %{"index" => turn, "plane" => %{"corners" => corners}, "reciprocalSuccession" => receipt} =
           current,
         chart
       )
       when is_map(receipt) do
    %{
      turn: turn,
      address: current["address"],
      corners: Enum.map(corners, &CardRelationings.point(&1, chart)),
      writing: get_in(receipt, ["writing", chart]),
      writing_source: get_in(receipt, ["writing", "source"]),
      mark_count: get_in(receipt, ["authoredMarks", "count"]),
      notional_pin: receipt["pinning"],
      optical_target: get_in(receipt, ["opticalPurchase", "target"]),
      mounted_receipt: nil
    }
  end

  defp retained(_, _), do: nil

  defp directed(from, toward) do
    direction = sub(toward, from)
    [x, y, z] = direction

    %{
      from: from,
      toward: toward,
      displacement: direction,
      length: norm(direction),
      oag: %{across: x, up_by: y - z, out_by: :math.sqrt(2) * z},
      return: [toward, from]
    }
  end
end
