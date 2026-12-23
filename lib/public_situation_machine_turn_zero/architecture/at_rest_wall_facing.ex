defmodule PublicSituationMachineTurnZero.Architecture.AtRestWallFacing do
  @moduledoc "Bind the native Wall Facing to the seated owner's elected FOUR and saved WEDGE."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    DirectedHarbor,
    FurnishingSurface,
    ProjectioningManifold,
    SeatEqualization,
    TwoZeroLocalities
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @epsilon 1.0e-9

  def read(source, frame, cards, receiver, proposal, facing, chart) do
    term = source.term
    bearing = proposal["bearing"]
    turn = receiver.turn

    with %{"square" => 3, "fourElection" => %{"bearing" => ^bearing, "revision" => ^term}} <-
           FurnishingSurface.read(cards),
         %{"taken" => true, "turn" => ^turn} <- SeatEqualization.read(cards),
         %{first: %{sequence: first}, successor: %{"occasion" => second} = successor} <-
           AtRestNativeIII.locative_receipts(cards),
         true <- same_wedge?(successor, first, frame, receiver),
         %{width_preserved: true, width: width, squares: %{wall: wall}} <- facing do
      binding =
        DirectedHarbor.seal(
          {source.id, source.file, frame["identity"], term, receiver.phase, first, second,
           bearing, wall.native, receiver.plane}
        )

      plane = Map.put(receiver.plane, "extent", width)

      corners =
        ProjectioningManifold.corner_regard(
          %{origin: plane["center"], source: binding, registration: plane},
          "lower-left",
          chart
        )

      passage = facing.approach.aperture.through_along

      %{
        chart: chart,
        reference: binding,
        source: source.id,
        frame: frame["identity"],
        holding: frame["holding"],
        file: source.file,
        authored_revision: term,
        phase: receiver.phase,
        turn: receiver.turn,
        bearing: bearing,
        groundward: TwoZeroLocalities.pointer(source.file),
        seat: %{sacral: facing.sacral, groundward: facing.groundward},
        wedge: %{from_occasion: first, toward_occasion: second, address: receiver.address},
        pivot: facing.facing,
        width: width,
        wall: Map.drop(wall, [:native]),
        receiver: Map.drop(facing.receiving, [:native]),
        four_squares: corners.local_registrations,
        circuit: corners.circuit,
        inverse_residual: Enum.max(Enum.map(corners.entrances, & &1.inverse_residual)),
        through: Map.put(facing.approach, :order, facing.order.receiving),
        disposition: if(passage, do: "prepared finite passage", else: "finite Wall passage held"),
        next_operation: "PENDING UN-BUTTONING · guarded RE-STEP",
        particular: nil,
        actual_tail_pinning: nil,
        receipt: nil,
        tone: nil,
        new_occupancy: 0
      }
    else
      _ -> nil
    end
  end

  defp same_wedge?(successor, first, frame, receiver) do
    successor["holding"] == frame["holding"] and receiver.pocket == successor["source"] and
      receiver.address == successor["address"] and successor["placement"] == "from-within" and
      get_in(successor, ["predecessor", "occasion"]) == first and
      nearby?(get_in(successor, ["through", "from"]), receiver.here) and
      nearby?(get_in(successor, ["through", "toward"]), receiver.plane["center"])
  end

  defp nearby?([_, _, _] = a, [_, _, _] = b), do: norm(sub(a, b)) < @epsilon
  defp nearby?(_, _), do: false
end
