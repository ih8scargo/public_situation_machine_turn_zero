defmodule PublicSituationMachineTurnZero.Architecture.SeatEqualization do
  @moduledoc "Shared occupation and PUFFING before a qualified PRETEND succession."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    Computatorium,
    ConjointDiorama,
    TraversalingPurchase
  }

  def read(cards) do
    operation = cards["seat_equalization"] || %{}
    turn = TraversalingPurchase.current(TraversalingPurchase.course(cards))
    index = if turn, do: turn["index"], else: 0
    puffed = operation["puffTurn"] == index
    taken = operation["taken"] == true
    equalized = taken and puffed

    %{
      "available" => true,
      "standing" => if(taken, do: "Occupied by the Constitutioning Human", else: "Available"),
      "delegated" => nil,
      "taken" => taken,
      "puffed" => puffed,
      "equalized" => equalized,
      "seat" => CardRelationings.source()["seat"],
      "sacral" => CardRelationings.source()["pivot"],
      "airCourse" => %{
        "voice" => get_in(CardThreshold.source(), ["paths", "c-voice"]),
        "windbagPorts" => [[2.36, 0.76, -3.23], [2.36, 0.82, -2.94]],
        "cushionTrial" => [[2.66, 1.10, -3.34], [3.34, 1.28, -2.66]],
        "seatPan" => [[2.65, 1.04, -3.35], [3.35, 1.10, -2.65]],
        "occupiedDisplacement" => nil,
        "transmissionRatio" => nil
      },
      "monitor" => CardThreshold.source()["slate"]["monitorPlane"],
      "turn" => index,
      "prepared" =>
        if(equalized,
          do: %{"towardTurn" => index + 1, "wheelExtent" => Computatorium.measures().re_step}
        ),
      "qualified" => operation["qualified"],
      "physicalTransmission" => nil,
      "panRefusal" => CardThreshold.source()["tongue"]["pan"]
    }
  end

  def command(cards, "take_seat") do
    previous = cards["seat_equalization"] || %{}
    operation = Map.put(previous, "taken", true)

    operation =
      if previous["taken"] != true && ConjointDiorama.available?(cards),
        do: Map.put(operation, "conjointValve", "CLOSED"),
        else: operation

    Map.put(cards, "seat_equalization", operation)
  end

  def command(cards, "puff_seat") do
    operation = Map.put(cards["seat_equalization"] || %{}, "puffTurn", read(cards)["turn"])
    Map.put(cards, "seat_equalization", operation)
  end

  def command(cards, "leave_seat") do
    operation = Map.put(cards["seat_equalization"] || %{}, "taken", false)
    Map.put(cards, "seat_equalization", operation)
  end

  def qualify(cards, turn, new_tunnel?) do
    operation =
      Map.put(cards["seat_equalization"], "qualified", %{
        "turn" => turn["index"],
        "preceding" => turn["preceding"],
        "needle" => if(new_tunnel?, do: ["SIX", "EIGHT"]),
        "authority" => "Developed PRETEND"
      })

    Map.put(cards, "seat_equalization", operation)
  end
end
