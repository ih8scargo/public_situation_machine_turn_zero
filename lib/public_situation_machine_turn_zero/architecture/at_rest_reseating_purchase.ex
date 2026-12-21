defmodule PublicSituationMachineTurnZero.Architecture.AtRestReseatingPurchase do
  @moduledoc "Separate prepared RE-SEATING from the same owner's filed Purchasing Angle."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    CardRelationings,
    ClaspedPassage,
    ClaspedSections,
    FurnishingSurface,
    HeadTailRegistration,
    OperativeStringing,
    ProjectioningManifold,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [dot: 2, sub: 2]

  @authority "eeffc8238df809411484da1af3ddd1a80319ffb8"

  def read(tuple, cards) do
    chart = tuple.chart
    plan = FurnishingSurface.ordinary_proposal(cards)
    current = TheatreStanding.current_turn(cards)
    frame = tuple.center.frames.seated
    screen = tuple.transverse.across.center
    offset = local(screen, frame)
    datum = tuple.ninth_crossing.body.offset
    road = FurnishingSurface.road_registration(plan)
    section = HeadTailRegistration.read(plan, road, current)

    custody =
      OperativeStringing.read(plan, road, section, FurnishingSurface.read(cards)["draftSource"])

    approach = plan["opticalPurchase"] || %{}

    %{
      authority: @authority,
      chart: chart,
      chart_transform: tuple.frame,
      body: %{
        source: "CR-160 · 180° opposed NINTH appointment; CR-159 Body Model",
        native_seated_frame: frame,
        screen: screen,
        monitor_stock_extents: tuple.transverse.across.monitor.extents,
        local_screen_offset: offset,
        original_offset: datum,
        same_apparatus_comparison: %{
          degrees: 180,
          local_axis: [0, 0, 1],
          forward_columns: [[-1, 0, 0], [0, -1, 0], [0, 0, 1]],
          inverse_columns: [[-1, 0, 0], [0, -1, 0], [0, 0, 1]],
          opposed_screen_offset: opposite(offset),
          restored_screen_offset: opposite(opposite(offset)),
          installed_pose: nil
        },
        required:
          "Survey B's own seated origin, supported pivot and up axis, and its same-occurrence screen receiver."
      },
      holding: %{
        source: "FurnishingSurface.ordinary_proposal/1 · working Table and AKIMBO",
        rooming: get_in(plan, ["workingTable", "door"]),
        table: get_in(plan, ["workingTable", "table"]) |> signed_point(chart),
        handle: tuple.akimbo.holding,
        pointings: tuple.akimbo.elections,
        authorized_pointing: nil
      },
      prepared: %{
        office: "AT APPROACH · RE-SEATING affords Regard",
        turn: plan["from"],
        pocket: plan["pocket"],
        address: plan["address"],
        authored: is_map(plan["authoringFrame"]),
        source: plan["bearingSource"],
        bearing: plan["bearing"],
        origin: signed_point(get_in(approach, ["eye", "origin"]), chart),
        direction: signed_vector(get_in(approach, ["eye", "direction"]), chart),
        eye_target: signed_point(approach["target"], chart),
        body_to_head_viewpoint: nil,
        section: geometry(section, plan["plane"], chart),
        budget: budget(custody, road, :prepared),
        held_budget: budget(custody, road, :held)
      },
      acquired: acquired(cards, current, chart),
      clasped_purchase: clasped_purchase(cards, current, chart),
      correspondence: %{
        source: "ReceivedHailing.bind_reseating/4 · authorized Observationing Harbor",
        approaching_role: "TF · elected Hailing",
        receiving_role: "FT · explicit owner-local receiving",
        local_authorization:
          "Recover the actual Hailing and receiving election in the existing Harbor.",
        toe_twist: %{degrees_appointed: 180, axis: nil, pivot: nil, mounted_receipt: nil},
        purchasing_point: nil,
        required:
          "Recover the same Hailing, owner-specific accepted receiver, signed loop axis/pivot and the finite contact in one occurrence."
      },
      advances_on_regard: false
    }
  end

  @doc "Read the filed Clasped Purchase or its explicitly carried successor."
  def clasped_purchase(cards, %{"index" => turn} = current, chart) do
    record = ClaspedPassage.active(cards)

    case {get_in(record, ["aperture", "index"]), record && record["receivingPurchase"],
          current["claspedPurchaseFrom"]} do
      {^turn, %{} = purchase, _} ->
        filed_clasped(purchase, chart, turn, record["standing"], record["purchaseTaken"])

      {_, _, %{} = purchase} ->
        filed_clasped(purchase, chart, turn, "Retained exact taken Purchase", true)

      _ ->
        nil
    end
  end

  def clasped_purchase(_, _, _), do: nil

  defp filed_clasped(purchase, chart, turn, standing, taken) do
    bearings = get_in(purchase, ["charts", chart])

    %{
      source: "ClaspedPassage.advance/3 · ClaspedSections.receiving_purchase/1",
      turn: turn,
      preceding: purchase["preceding"],
      preceding_bearing: purchase["precedingBearing"],
      standing: standing,
      taken: taken,
      chart: bearings,
      reverse_degrees: reverse_angle(bearings["signedDegrees"]),
      ordered_toe_addresses: [purchase["contact"], purchase["departure"]],
      through_fit: purchase["throughFit"]
    }
  end

  defp acquired(_cards, nil, _chart), do: nil

  defp acquired(cards, turn, chart) do
    with %{"turn" => index, "headTail" => %{"result" => %{"turn" => index}} = section} = receipt <-
           turn["reciprocalSuccession"],
         true <- index == turn["index"],
         %{} = phase <- AtRestStorybooking.phase(turn),
         {:ok, _} <- AtRestStorybooking.replay(turn) do
      road = FurnishingSurface.acquired_road(turn)

      preceding =
        Enum.find(get_in(cards, ["traversaling_purchase", "turns"]), &(&1["index"] == index - 1))

      %{
        office: "RE-STEP · filed computational purchase",
        turn: index,
        preceding: preceding && preceding["index"],
        preceding_bearing: preceding && preceding["bearing"],
        phase: phase,
        pocket: turn["aperture"],
        address: turn["address"],
        locked_bearing: receipt["bearing"],
        bearing_source: receipt["bearingSource"],
        section: geometry(section, turn["plane"], chart),
        budget: budget(receipt["stringingCustody"], road, :filed),
        writing: get_in(receipt, ["writing", chart]),
        marks: get_in(receipt, ["authoredMarks", "count"]),
        mounted_head_tail: nil,
        debit_on_reciprocal_read: 0
      }
    else
      _ -> nil
    end
  end

  defp geometry(section, plane, chart) do
    receiver = section["receiving"] || %{}
    head = section["head"] || %{}
    tail = section["tail"] || %{}
    directed = get_in(tail, ["charts", chart])
    leading = get_in(section, ["carrier", "nativeToes"]) || []
    [axis | _] = plane["basis"]

    %{
      source:
        "HeadTailRegistration · ordered terminal Road direction to signed receiver U about bearing axis",
      head: %{
        source: head["source"],
        point: signed_point(get_in(head, ["projected", "point"]), chart),
        toward: signed_point(get_in(head, ["projected", "toward"]), chart),
        direction: signed_vector(get_in(head, ["projected", "direction"]), chart)
      },
      tail: directed,
      toes: Enum.map(leading, &signed_point(&1, chart)),
      receiver: %{
        pivot: signed_point(plane["center"], chart),
        axis: signed_vector(ProjectioningManifold.bearing_axis(), chart),
        toward: signed_vector(axis, chart),
        corners: Enum.map(plane["corners"], &signed_point(&1, chart))
      },
      signed_degrees: get_in(receiver, ["signedTailPurchase", chart]),
      reversed_degrees: reverse_angle(get_in(receiver, ["signedTailPurchase", chart])),
      finite: signed_contact(receiver["finite"], chart)
    }
  end

  defp signed_contact(%{"contact" => %{"point" => point} = contact} = finite, chart),
    do: Map.put(finite, "contact", Map.put(contact, "point", signed_point(point, chart)))

  defp signed_contact(%{"contact" => %{point: point} = contact} = finite, chart),
    do: Map.put(finite, "contact", %{contact | point: signed_point(point, chart)})

  defp signed_contact(finite, _chart), do: finite

  defp budget(custody, road, phase) do
    case OperativeStringing.budget(custody, road, phase) do
      nil -> nil
      read -> Map.drop(read, [:head, :tail])
    end
  end

  defp reverse_angle(degrees) when is_number(degrees), do: -degrees
  defp reverse_angle(_), do: nil
  defp opposite([x, y, z]), do: [-x, -y, z]
  defp local(point, frame), do: Enum.map(frame.axes, &dot(sub(point, frame.origin), &1))
  defp signed_point(nil, _), do: nil
  defp signed_point(point, chart), do: CardRelationings.point(point, chart)
  defp signed_vector(nil, _), do: nil
  defp signed_vector(direction, chart), do: ClaspedSections.vector(direction, chart)
end
