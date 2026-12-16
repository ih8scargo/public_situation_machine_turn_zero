defmodule PublicSituationMachineTurnZero.Architecture.HeldPurchase do
  @moduledoc """
  Non-recording Regarding of the current signed occurrence. The surveyed
  perimeter and the two embodied control axes supply comparisons only.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestStorybooking,
    CardRelationings,
    ClaspedSections,
    CommonPittoning,
    FurnishingSurface,
    ResponsiveApproach,
    SameMaterialSource
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, norm: 1, dot: 2, cross: 2, unit: 1, scale: 2]

  @epsilon 1.0e-9

  def current(cards, chart, restep), do: current(cards, chart, restep, false)

  def current(cards, chart, %{acquired: %{} = a}, sections?) when chart in ~w(A B) do
    with %{binding: b, turn: t} = source <- SameMaterialSource.read(cards),
         true <-
           {b.turn, b.material, b.term, b.address, b.pocket} ==
             {a.turn, a.material, a.draft_revision, a.address, a.pocket},
         receipt = t["reciprocalSuccession"],
         true <-
           a.marks == receipt["authoredMarks"] and
             Map.get(a, :saved_rooming) == receipt["savedRooming"] and
             Map.get(a, :authored_origin) == receipt["authoredOrigin"] and
             a.stringing_custody == receipt["stringingCustody"],
         true <- a.tail == get_in(receipt, ["headTail", "tail"]),
         true <- a.plane == Map.take(t["plane"], ~w(center basis corners)),
         true <- a.seventh_phase == AtRestStorybooking.phase(t),
         %{} = held <- bound(cards, chart, source, false) do
      # Only the verified present occurrence has a transported first cap.
      cap = signed_cap(source, chart)
      carried = Enum.map(t["deformation"]["carried"], &CardRelationings.point(&1, chart))
      held = Map.put(held, :rim, CommonPittoning.rim(cap, carried))
      if sections?, do: Map.merge(held, %{cap: cap, seventh: carried}), else: held
    else
      _ -> %{state: "unavailable"}
    end
  end

  def current(_, "A", %{acquired: nil, prepared: %{preceding: n}}, _),
    do: %{state: "prospective", after_turn: n}

  def current(_, _, _, _), do: %{state: "unavailable"}

  def signed_cap(%{frame: %{faces_and_toes: [front | _]}}, chart),
    do: Enum.map(front, &CardRelationings.point(&1, chart))

  def describe(%{state: "unavailable"}), do: "No current signed SEVENTH for this view."

  def describe(%{state: "prospective", after_turn: n}),
    do: "Prospective after TURN #{n}. No acquisition."

  def describe(%{state: "acquired"} = hold) do
    section =
      case hold.incidence do
        nil -> "No centered transverse cut."
        cut -> "Screen ∩ SEVENTH #{decimal(cut.length)} at H [#{point(cut.center)}]."
      end

    pointer =
      case hold.pointer do
        nil ->
          "No qualified Pointer election."

        p ->
          margin =
            cond do
              is_nil(p.margin) -> "ROOMING clearance unavailable."
              p.margin < -@epsilon -> "Outside ROOMING by #{decimal(-p.margin)}."
              true -> "ROOMING plan margin #{decimal(p.margin)}."
            end

          "Held Pointer [#{point(p.origin)}] → [#{point(p.tip)}]. #{margin}"
      end

    "Acquired TURN #{hold.turn} · carried phase #{hold.phase.carried}. #{section} #{pointer} " <>
      AcquiredTail.describe(hold.continuity) <>
      " " <>
      "Pivot unavailable. Loaded FIVE contact, carried Table axis and SIDE-SIDE limits unverified." <>
      rim_text(hold)
  end

  defp rim_text(%{rim: %{corners: corners, clearance: margin}}) do
    depths = Enum.map(corners, &List.last/1)

    " First civic rim in VII · signed depths #{decimal(Enum.min(depths))} to #{decimal(Enum.max(depths))}" <>
      " · projected edge margin #{decimal(margin)}. Receiving attachment held."
  end

  defp rim_text(%{rim: nil}), do: " First civic rim unavailable."
  defp rim_text(_), do: ""

  defp decimal(x), do: :erlang.float_to_binary(x * 1.0, decimals: 6)
  defp point(p), do: Enum.map_join(p, ", ", &decimal/1)

  def read(cards, chart, token) do
    with {_, held} <- resolve(cards, chart, token), do: held
  end

  # A single call owns the signed source and the comparison. There is no
  # client-supplied source, retained memo or cross-request lookup.
  def resolve(cards, chart, token) when chart in ~w(A B) and is_binary(token) do
    with %{binding: %{token: ^token}} = source <- SameMaterialSource.read(cards) do
      {source, bound(cards, chart, source, true)}
    else
      _ -> nil
    end
  end

  def resolve(_, _, _), do: nil

  defp bound(cards, chart, %{binding: b, turn: t}, compare?) do
    with %{} = phase <- AtRestStorybooking.phase(t),
         {:ok, %{"carried" => corners}} <- AtRestStorybooking.replay(t) do
      sign = &CardRelationings.point(&1, chart)
      screen = Enum.map(t["plane"]["corners"], sign)
      seventh = Enum.map(corners, sign)
      pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

      held = %{
        state: "acquired",
        chart: chart,
        turn: b.turn,
        phase: phase,
        incidence: CommonPittoning.read(screen, seventh),
        continuity: AcquiredTail.course(cards, t, chart),
        pointer: pointer(pose, chart),
        pivot: nil
      }

      if compare?, do: Map.put(held, :comparison, comparison(held, corners)), else: held
    else
      _ -> nil
    end
  end

  defp pointer(%{pointer: %{cob: origin, tip: tip, extent: extent}} = pose, chart) do
    delta = sub(tip, origin)

    if extent == ResponsiveApproach.source()["pointer"]["extent"] and
         abs(norm(delta) - extent) < @epsilon do
      direction = ClaspedSections.vector(unit(delta), chart)
      [p, q] = Enum.map([origin, tip], &CardRelationings.point(&1, chart))

      residual =
        Enum.max([
          norm(sub(q, add(p, scale(direction, extent)))),
          norm(sub(origin, CardRelationings.native_point(p, chart))),
          norm(sub(tip, CardRelationings.native_point(q, chart)))
        ])

      if residual < @epsilon do
        %{
          origin: p,
          tip: q,
          direction: direction,
          extent: extent,
          inverse: residual,
          locality: pose.locality,
          margin: margin(pose, origin, tip)
        }
      end
    end
  end

  defp pointer(_, _), do: nil

  # Signed plan clearance of both endpoints against each ROOMING edge.
  # Containment of a segment gives no bound on swept or loaded stock.
  defp margin(%{locality: "ROOMING/" <> _} = pose, p, q) do
    if ResponsiveApproach.doors(pose) != [] do
      [a, b, c, _] = boundary = ResponsiveApproach.perimeter(pose)
      normal = unit(cross(sub(b, a), sub(c, a)))

      for [from, to] <- Enum.chunk_every(boundary, 2, 1, :discard),
          inward = unit(cross(normal, sub(to, from))),
          point <- [p, q] do
        dot(sub(point, from), inward)
      end
      |> Enum.min()
    end
  end

  defp margin(_, _, _), do: nil

  # Conditional PRETEND only. Rotate the second control direction with the
  # first frame. Never use this result as a Table mounting or a new election.
  defp comparison(%{state: "acquired", chart: chart, pointer: pointer}, seventh) do
    controls = CardRelationings.continuing()["pivot"]
    upper = controls["upper"]
    lower = controls["lower"]
    pivot = CardRelationings.point(controls["sacral"], chart)
    axis = ClaspedSections.vector(upper["axis"], chart)
    second = ClaspedSections.vector(lower["axis"], chart)
    a = upper["step"] * :math.pi() / 180
    b = lower["step"] * :math.pi() / 180
    carried = RoomRibbon.rotate(second, axis, a)
    swing = fn p, n, r -> add(pivot, RoomRibbon.rotate(sub(p, pivot), n, r)) end
    forward = fn p -> swing.(swing.(p, axis, a), carried, b) end
    reverse = fn p -> swing.(swing.(p, carried, -b), axis, -a) end
    wrong = fn p -> swing.(swing.(p, axis, a), second, b) end
    corners = Enum.map(seventh, &CardRelationings.point(&1, chart))
    ends = if pointer, do: [pointer.origin, pointer.tip], else: []
    seam = FurnishingSurface.geometry(0).seam_center |> CardRelationings.point(chart)

    %{
      office: "PRETEND",
      carried_control: carried,
      table_axis: nil,
      bar_distance: norm(cross(sub(pivot, seam), axis)),
      inverse: Enum.max(for p <- corners ++ ends, do: norm(sub(p, reverse.(forward.(p))))),
      wrong_order: Enum.max(for p <- corners, do: norm(sub(forward.(p), wrong.(p)))),
      trial_endpoints: Enum.map(ends, forward)
    }
  end
end
