defmodule PublicSituationMachineTurnZero.Architecture.RailContinuity do
  @moduledoc "Inspection of Chaining and Stringing through the retained Rail Line."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ProjectioningManifold,
    TraversalingPurchase
  }

  def read(cards, face, selected \\ nil) do
    course = TraversalingPurchase.course(cards)
    turns = (course && course["turns"]) || []
    current = List.last(turns)
    turn = Enum.find(turns, &(&1["index"] == selected)) || current
    chain = turn && turn["anchored"]
    guide = ProjectioningManifold.reliable()["guide"]
    pocket = if turn, do: turn["aperture"]

    string =
      cards["versions"]
      |> Enum.find(fn piece -> turn && get_in(piece, ["furnishing", "turn"]) == turn["index"] end)

    %{
      current: current && current["index"],
      selected: turn,
      turns: turns,
      chaining:
        chain &&
          Map.take(chain, ~w(index preceding inheritedLocal inheritedProjectioning chartResidual)),
      strings: Enum.filter(cards["versions"], &get_in(&1, ["furnishing", "via"])),
      string: string,
      needle: cards["needle_from"],
      seam: CardRelationings.point(guide["origin"], face),
      pittoning: CardRelationings.point(CardRelationings.source()["pivot"], face),
      needle_from:
        if(cards["needle_from"],
          do: CardRelationings.point(cards["needle_from"]["reference"], face)
        ),
      tunnel: get_in(cards, ["open_tunnels", pocket]),
      source_rail: get_in(CardThreshold.source(), ~w(tongue cup rail id)),
      placement:
        chain &&
          (get_in(chain, ["wordStanding", face]) ||
             Bearingings.word_standing(turn["precedingOrigin"], turn["origin"], face)),
      zeroeth: Bearingings.zeroeth(face),
      cards: Enum.map(0..9, &CardMotor.face(&1, face))
    }
  end
end
