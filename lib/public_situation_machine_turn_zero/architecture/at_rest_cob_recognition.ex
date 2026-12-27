defmodule PublicSituationMachineTurnZero.Architecture.AtRestCobRecognition do
  @moduledoc "Named, source-bound readings for an own Bar and an authorized reciprocal Hailing."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestWobblingSquare,
    CardRelationings,
    CardThreshold,
    DirectedHarbor,
    FirstXtLineage,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @bar_actions ~w(bar-preview bar-lock bar-return bar-cross bar-regard bar-chart bar-fold bar-find-cross bar-reclasp)

  def bar_action?(action), do: action in @bar_actions

  def available?(cards, owner, door) when is_binary(owner) and is_binary(door) do
    with [%{} | _] <- InauguralComingAboard.pockets(door),
         %{"firstTouch" => %{"holding" => holding, "occasion" => occasion}} = standing <-
           cards["inaugural_coming_aboard"],
         true <-
           is_binary(holding) and is_integer(occasion) and is_nil(standing["firstTouchRelease"]) do
      local_regarding?(InauguralComingAboard.phase(cards), cards, door, holding, occasion)
    else
      _ -> false
    end
  end

  def available?(_, _, _), do: false

  defp local_regarding?("within", cards, door, _, _),
    do: match?(%{"id" => ^door}, InauguralComingAboard.elected_rooming(cards))

  defp local_regarding?("confirmed", cards, door, holding, occasion) do
    is_nil(TheatreStanding.current_turn(cards)) and
      get_in(cards, ~w(inaugural_coming_aboard evidence door)) == door and
      match?(%{"seatOccasion" => ^occasion}, FirstXtLineage.issuing_origin(cards, holding))
  end

  defp local_regarding?(_, _, _, _, _), do: false

  def bar(cards, owner, selected, held) do
    with true <- available?(cards, owner, selected),
         %{point: point, binding: binding, phase: phase, ticket: ticket} <- held,
         ^binding <- binding(cards, owner, selected) do
      Map.merge(point, %{
        phase: phase,
        ticket: ticket,
        wobbling: held[:wobbling],
        appointed: held[:appointed] == true
      })
    else
      _ -> nil
    end
  end

  def operate(cards, owner, selected, held, %{"action" => "bar-preview"} = params) do
    with true <- available?(cards, owner, selected),
         true <- params["door"] == selected,
         chart when chart in ["A", "B"] <- params["chart"],
         [%{"key" => pocket} | _] <- InauguralComingAboard.pockets(selected),
         {:ok, prospect} <-
           InauguralComingAboard.prospect(
             selected,
             pocket,
             params["address"],
             ResponsiveApproach.initial()
           ) do
      case bar(cards, owner, selected, held) do
        %{phase: :locked} ->
          {:error, "Return the appointed Bar before choosing a different point."}

        _ ->
          {:ok,
           %{
             binding: binding(cards, owner, selected),
             prospect: prospect,
             phase: :preview,
             appointed: false,
             sense: 0,
             ticket: Ecto.UUID.generate()
           }
           |> with_wobbling(cards, point_chart: chart)}
      end
    else
      {:error, reason} -> {:error, reason}
      _ -> {:error, "Choose the current signed Door and its finite first Pocketing."}
    end
  end

  def operate(cards, owner, selected, held, %{"action" => "bar-lock", "ticket" => ticket}) do
    case bar(cards, owner, selected, held) do
      %{phase: phase, ticket: ^ticket} when phase in [:preview, :regarded] ->
        {:ok, %{held | phase: :locked, appointed: true}}

      _ ->
        {:error, "Recover the current own Bar point before confirming its LOCK."}
    end
  end

  def operate(cards, owner, selected, held, %{"action" => "bar-return", "ticket" => ticket}) do
    case bar(cards, owner, selected, held) do
      %{phase: phase, ticket: ^ticket} when phase in [:preview, :locked, :regarded] ->
        {:ok, with_wobbling(%{held | phase: :returned, sense: 0}, cards)}

      _ ->
        {:error, "Recover the current own Bar point before BACK HERE."}
    end
  end

  def operate(cards, owner, selected, held, %{"action" => "bar-regard", "ticket" => ticket}) do
    case bar(cards, owner, selected, held) do
      %{phase: :returned, ticket: ^ticket, appointed: true} ->
        {:ok, %{held | phase: :regarded, ticket: Ecto.UUID.generate()}}

      _ ->
        {:error, "Return the Bar before regarding its held point again."}
    end
  end

  def operate(cards, owner, selected, held, %{
        "action" => "bar-chart",
        "ticket" => ticket,
        "chart" => chart
      })
      when chart in ~w(A B) do
    case bar(cards, owner, selected, held) do
      %{ticket: ^ticket} ->
        {:ok, with_wobbling(held, cards, point_chart: chart)}

      _ ->
        {:error, "Recover the same Bar occurrence before changing chart."}
    end
  end

  def operate(cards, owner, selected, held, %{
        "action" => "bar-fold",
        "ticket" => ticket,
        "sense" => sense
      })
      when sense in [-1, 0, 1] do
    case bar(cards, owner, selected, held) do
      %{phase: phase, ticket: ^ticket, wobbling: %{five: %{point: [_ | _]}}}
      when phase in [:preview, :locked, :regarded] ->
        {:ok, with_wobbling(%{held | sense: sense}, cards)}

      _ ->
        {:error, "Recover the point on this Line before taking the PRETEND pinch."}
    end
  end

  def operate(_, _, _, _, _), do: {:error, "Use the current Bar election."}

  defp with_wobbling(held, cards, options \\ []) do
    point =
      case Keyword.fetch(options, :point_chart) do
        {:ok, chart} -> particular(cards, held.prospect, chart)
        :error -> held.point
      end

    wobbling =
      if point.door == "ROOMING/01" do
        AtRestWobblingSquare.read(
          point,
          get_in(cards, ~w(inaugural_coming_aboard firstTouch)),
          held.sense
        )
      end

    Map.merge(held, %{point: point, wobbling: wobbling})
  end

  defp binding(cards, owner, door) do
    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    {owner, touch["holding"], touch["occasion"], cards["sequence"], door}
  end

  defp particular(cards, prospect, chart) do
    reference = prospect["reference"]
    point = reference["point"]
    origin = reference["pocketCenter"]
    sign = &CardRelationings.point(&1, chart)
    direction = &sub(sign.(&1), sign.([0, 0, 0]))
    turn = TheatreStanding.current_turn(cards)
    [pocket | _] = InauguralComingAboard.pockets(prospect["door"])
    basis = Enum.map(reference["pocketBasis"], direction)
    four = Enum.map(pocket["footprint"], sign)
    line = purchase_line(origin, reference["nativeOrdinates"], pocket, sign)

    %{
      office: "WHAT FOR UPON WHAT FOR Bar · prepared locative appointment",
      source: "InauguralComingAboard.prospect/4 · CardThreshold.pocket_reference/3",
      appointed_by: :current_human,
      occasion: get_in(cards, ~w(inaugural_coming_aboard firstTouch occasion)),
      door: prospect["door"],
      door_source: prospect["doorSource"],
      pocket: prospect["pocket"],
      address: prospect["address"],
      chart: chart,
      origin: sign.(origin),
      point: sign.(point),
      exact_return: sign.(origin),
      native_return: origin,
      native_point: point,
      native_inverse: CardRelationings.native_point(sign.(point), chart),
      basis: basis,
      datum: %{
        source: reference["source"],
        road: reference["road"],
        turn: reference["sourceTurn"],
        reference:
          DirectedHarbor.seal({prospect["doorSource"], pocket, reference["sourceAddress"]}),
        origin: sign.(origin),
        basis: basis,
        four: four,
        line: line,
        ordinates: reference["nativeOrdinates"],
        units: "EX-TENT"
      },
      approach: direction.(reference["signedApproach"]),
      turn: if(turn, do: turn["index"], else: 0),
      comparison: through_alongs(chart),
      material_effect: :none,
      mounted_bar: nil,
      restep_inheritance: nil
    }
  end

  defp purchase_line(origin, [u, v, 0], pocket, sign) do
    [x, y] = if(u == 0 and v == 0, do: [1, 0], else: [u, v])
    [along, across, _normal] = pocket["basis"]
    [half_u, half_v] = pocket["halfSpans"]
    bound = max(abs(x) / half_u, abs(y) / half_v)
    extent = add(scale(along, x / bound), scale(across, y / bound))

    Enum.map([-1, 1], &sign.(add(origin, scale(extent, &1))))
  end

  def through_alongs(chart) when chart in ["A", "B"] do
    section = AtRestBendingableOne.references(chart).sections
    [start, _, joint, _, finish] = section.pretend.after
    start_angle = :math.pi() / 8
    cosine = :math.cos(start_angle)
    sine = :math.sin(start_angle)
    edge = :math.sqrt(2)
    length = 2 - edge
    depth = 0.01 * (edge - 1)
    yt = [2 + cosine + sine, 2 + sine - cosine]
    e = [2 + 2 * sine, 2 - 2 * sine]
    xt = add(e, scale([-cosine, -sine], edge))
    [u, v] = yt
    [x, y] = e
    [a, b] = xt
    from = [u, v, depth]
    joint_address = [x, y, 0]
    to = [a, b, 0]
    course = [from, joint_address, to]
    filed = AtRestBendingableOne.filed_square("constitutional:HERE")
    center = hd(filed["boundary"])
    basis = [filed["u"], filed["v"], filed["normal"]]

    signed =
      Enum.map(course, &CardRelationings.point(CardThreshold.resolve(&1, center, basis), chart))

    [axle_from, axle_to] = get_in(CardThreshold.source(), ~w(tongue axle))

    %{
      chart: chart,
      scope: :prepared_comparison,
      courses: [
        %{
          id: "XT-first",
          from: start,
          to: joint,
          office: :reliable_joint,
          stock: 0.020,
          lateral_origin: nil,
          adjoining_face: nil,
          face_normal: nil
        },
        %{
          id: "XT-second",
          from: joint,
          to: finish,
          office: :re_referenced_elevation,
          stock: 0.020,
          lateral_origin: nil,
          adjoining_face: nil,
          face_normal: nil
        },
        %{
          id: "YT-first",
          from: start,
          to: joint,
          office: :toward_elevation,
          stock: 0.020,
          lateral_origin: nil,
          adjoining_face: nil,
          face_normal: nil
        },
        %{
          id: "YT-second",
          from: joint,
          to: finish,
          office: :pretending_elevation,
          stock: 0.020,
          lateral_origin: nil,
          adjoining_face: nil,
          face_normal: nil
        }
      ],
      filed_centerline: %{
        source: section.monitor.source,
        origin: start,
        normal: unit(sub(joint, start)),
        points: [start, joint, finish],
        inverse: [finish, joint, start],
        distinct_lateral_faces: nil
      },
      displacement: section.pretend.offset,
      monitor_stock: section.monitor.extent,
      glass_stock: section.glass.extent,
      upright_axle: %{
        source: "CardThreshold.source/0 · tongue/axle",
        endpoints: Enum.map([axle_from, axle_to], &CardRelationings.point(&1, chart)),
        extent: norm(sub(axle_to, axle_from)),
        seat_to_glass_transform: nil
      },
      return_course: %{
        frame: "constitutional:HERE · centered TWO at 22½°",
        from: from,
        halfway: add(from, scale(sub(joint_address, from), 0.5)),
        e: joint_address,
        to: to,
        developed_to_e: length,
        lifted_chord_to_e: norm(sub(joint_address, from)),
        remaining_at_zero: edge,
        moving_fraction: length / 2,
        incoming_tangent: unit(sub(joint_address, from)),
        outgoing_tangent: unit(sub(to, joint_address)),
        inverse: Enum.reverse(course),
        signed: signed,
        signed_inverse: Enum.reverse(signed),
        detent: nil,
        predecessor_pin: nil,
        succeeding_xt: nil
      }
    }
  end

  def hailing(
        %{id: registration, issuing: offering, receiving: recipient},
        %{issuance: incoming, recipient: own}
      ) do
    %{
      office: "Receipt of Hailing · reciprocal Head comparison",
      producer: "ReceivedHailing.read/2 · registered Screen transport",
      receiving_office: :own_two,
      offering_office: :from_over_across,
      registration: registration,
      charts:
        Map.new(~w(A B), fn chart ->
          sign = &CardRelationings.point(&1, chart)
          from = sign.(own["center"])
          toward = sign.(incoming["center"])
          delta = sub(toward, from)
          vector = &sub(sign.(&1), sign.([0, 0, 0]))

          {chart,
           %{
             own: from,
             toward_offering: toward,
             direction: if(norm(delta) > 1.0e-9, do: unit(delta)),
             own_head_reference: vector.(List.last(own["basis"])),
             offered_head_reference: vector.(List.last(incoming["basis"])),
             screen: Enum.map(own["corners"], sign),
             return: Enum.map(own["corners"], sign),
             tail: %{own: not is_nil(recipient[:tail]), offering: not is_nil(offering[:tail])}
           }}
        end),
      head_appointment: nil,
      numeral_zero_confirmation: nil,
      numeral_one_confirmation: nil,
      material_effect: :none
    }
  end
end
