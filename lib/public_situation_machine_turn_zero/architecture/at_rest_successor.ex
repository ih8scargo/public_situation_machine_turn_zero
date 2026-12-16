defmodule PublicSituationMachineTurnZero.Architecture.AtRestSuccessor do
  @moduledoc "Separate Ceiling and successor Flooring conditions for a prepared recursive ROOMING."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardRelationings,
    ClosingFraming,
    ConjointDiorama,
    InauguralComingAboard,
    OrdinaryFraming,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomFromHere

  def read(cards, holding) do
    course = TraversalingPurchase.course(cards) || %{}
    turns = course["turns"] || []
    current = if course["ship"] == holding, do: cards, else: []
    frame = ConjointDiorama.framing(current, "A")
    comparison_a = ClosingFraming.read("A")
    comparison_b = ClosingFraming.read("B")
    staircase = RoomFromHere.staircase()
    receipts = AtRestNativeIII.locative_receipts(cards)
    preceding = TheatreStanding.current_turn(cards)

    pockets =
      for pocket <- InauguralComingAboard.pockets(InauguralComingAboard.prepared()) do
        key = pocket["key"]

        %{
          key: key,
          center: pocket["center"],
          ordinal: pocket["ordinal"],
          native_receipt:
            key in [
              receipts.first && receipts.first.pocket,
              receipts.successor && receipts.successor["source"]
            ],
          material:
            Enum.filter(turns, &(&1["pocket"] == key))
            |> Enum.map(&Map.take(&1, ~w(index revision material)))
        }
      end

    %{
      frame: Map.take(frame, [:floor, :ceiling, :approaching_floor, :completed]),
      offices: ClosingFraming.offices(),
      local_out: Enum.at(staircase.references, 2),
      local_up: %{extent: 1, mounted: nil},
      ceiling: %{
        a: comparison_a["acquiredCeiling"],
        b: comparison_b["acquiredCeiling"],
        normal: [0, 1, 0],
        qualification: closure(cards, holding)
      },
      opening: %{
        a: comparison_a["approachingFloor"],
        b: comparison_b["approachingFloor"],
        normal: [0, -1, 0],
        next_approaching_ceiling: comparison_a["nextApproachingCeiling"],
        eligible_native: OrdinaryFraming.available?(cards),
        mounted_entry: nil
      },
      inherited_room: InauguralComingAboard.prepared(),
      receipt_present: is_map(receipts.first),
      pockets: pockets,
      prior_turn: preceding && preceding["index"],
      prior_boundary_b: CardRelationings.point(frame.ceiling, "B"),
      computational_framing:
        Map.take(
          if(preceding && Enum.any?(frame.completed, &(&1.turn == preceding["index"])),
            do: preceding["wholeFraming"],
            else: %{}
          ),
          ~w(standing actualAcquired receipt)
        ),
      acquired: false
    }
  end

  defp closure(cards, holding) do
    case OrdinaryFraming.inspect(cards, holding) do
      {:ok, _, _, record} -> %{qualified: true, source: record["source"]}
      {:error, reason} -> %{qualified: false, refusal: reason}
    end
  end
end
