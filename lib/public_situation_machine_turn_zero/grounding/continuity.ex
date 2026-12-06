defmodule PublicSituationMachineTurnZero.Grounding.Continuity do
  @moduledoc "Operation-attributed trajectory, navigation and custody for the signed Groundward Holding."

  alias PublicSituationMachineTurnZero.Architecture.TraversalingPurchase

  @motor_operations ~w(take_seat puff_seat leave_seat open_pocket fashion appoint_needle_from stage_clasped take_receiving_purchase theatre_elect theatre_rule sheet_appoint sheet_panel sheet_fashion sheet_return sheet_offer sheet_withdraw conjoint_voice conjoint_valve_open)
  @cabinet_operations ~w(preserve consent horn)

  def motor(lane, role, operation, cards, now) do
    old = lane["cardMotor"] || %{}
    next = Map.put(lane, "cardMotor", cards)

    case disposition(old, cards, operation) do
      nil -> next
      kind -> record(next, kind, operation, face_for(role), cards, nil, now)
    end
  end

  def cabinet(before, after_lanes, scope, operation, selected, now) do
    lane = after_lanes[scope]

    if operation in @cabinet_operations and before != after_lanes do
      record(
        lane,
        "custody",
        operation,
        "A",
        lane["cardMotor"] || %{},
        custody_entry(lane, operation, selected),
        now
      )
    else
      lane
    end
  end

  def desk(lane, entries) do
    cards = lane["cardMotor"] || %{}

    files =
      Enum.map(entries, fn file ->
        Map.merge(Map.take(file.entry, ~w(reference material holding digest turn)), %{
          "availability" => Atom.to_string(file.status)
        })
      end)

    %{
      events: Enum.reverse(lane["continuity"] || []),
      files: files,
      manifest: Jason.encode!(files),
      scope: lane["folder"]["id"],
      turn: TraversalingPurchase.index(TraversalingPurchase.course(cards)),
      developed: cards["developed_pretend"] == true
    }
  end

  def withdrawal(desk, material) do
    %{
      standing: desk.scope,
      retained: Enum.map(desk.files, & &1["material"]),
      history: length(desk.events),
      material: material,
      resulting_posture: "Leave furnished Standing; preserve custody and inspectable history",
      actual: false
    }
  end

  defp custody_entry(lane, "horn", reference), do: get_in(lane, ["cabinet_files", reference])

  defp custody_entry(lane, "preserve", material) do
    Enum.find(Map.values(lane["cabinet_files"] || %{}), &(&1["material"] == material))
  end

  defp custody_entry(_, _, _), do: nil

  defp disposition(older, newer, operation) when operation in ["open_pocket", "surface_open"] do
    if TraversalingPurchase.course(older) != TraversalingPurchase.course(newer), do: "trajectory"
  end

  defp disposition(_, _, operation) when operation in ["theatre_nav", "conjoint_reference"],
    do: "navigation"

  defp disposition(older, newer, "observe") do
    if older["native"] != newer["native"], do: "navigation"
  end

  defp disposition(older, newer, operation)
       when operation in ["take_seat", "puff_seat", "leave_seat"] do
    if older["seat_equalization"] != newer["seat_equalization"], do: "trajectory"
  end

  defp disposition(_, _, operation) when operation in @motor_operations, do: "trajectory"
  defp disposition(_, _, _), do: nil

  defp record(lane, kind, operation, face, cards, selected, now) do
    history = lane["continuity"] || []
    event = List.first(cards["events"] || []) || %{}
    turn = TraversalingPurchase.current(TraversalingPurchase.course(cards))

    entry = %{
      "occasion" => length(history) + 1,
      "kind" => kind,
      "operation" => operation,
      "face" => if(kind == "navigation", do: event["side"] || face, else: face),
      "holding" => lane["folder"]["id"],
      "civilTime" => DateTime.to_iso8601(now),
      "turn" => if(turn, do: turn["index"], else: 0),
      "operatorPosture" =>
        if(kind == "custody", do: "registered custody", else: "signed Holding"),
      "authority" =>
        if(cards["developed_pretend"], do: "Developed PRETEND", else: "signed bounded operation"),
      "material" =>
        if(kind == "custody",
          do: selected && selected["material"],
          else: get_in(cards, ["piece", "id"])
        ),
      "secureReference" => selected && selected["reference"],
      "aperture" => turn && turn["aperture"],
      "origin" => turn && turn["origin"],
      "source" => event["source"],
      "operationOccasion" => event["occasion"]
    }

    Map.put(lane, "continuity", [entry | history])
  end

  defp face_for(:ft), do: "A"
  defp face_for(:tf), do: "B"
end
