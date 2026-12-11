# Exact native ON-ON closure operator in a synthetic, in-memory reference state.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestClosure,
  AtRestFootings,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  NinthPerch,
  ProjectioningManifold
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]
require ExUnit.Assertions
import ExUnit.Assertions

footings = AtRestFootings.read(%{})
relations = [0 | Enum.map(footings.footings, & &1.station)]
assert relations == [0, 12, 24]

reference = %{
  native: footings.native,
  relations: relations,
  hold: "from",
  reclasp: false,
  held: %{source: "synthetic operator witness", turn: 0},
  selected: "first",
  half: 1,
  facet_direction: "toward45",
  body_regard: true
}

names = ~w(from through toward)

shift = fn state, relation, delta ->
  AtRestClosure.operate(state, %{"action" => "shift", "relation" => relation, "delta" => delta})
end

moves =
  Enum.map(Enum.with_index(names), fn {held_name, held_index} ->
    {:ok, held} = AtRestClosure.operate(reference, %{"action" => "hold", "value" => held_name})
    assert {:error, _} = shift.(held, held_name, 1)
    [other, last] = Enum.reject(names, &(&1 == held_name))
    {:ok, first_only} = shift.(held, other, 1)
    {:ok, last_only} = shift.(held, last, 1)
    {:ok, ordered} = shift.(first_only, last, 1)
    {:ok, reversed} = shift.(last_only, other, 1)
    refute first_only.relations == last_only.relations
    assert ordered == reversed
    assert Enum.at(ordered.relations, held_index) == Enum.at(relations, held_index)
    assert ordered.held == reference.held
    assert ordered.half == 0 && ordered.selected == nil
    {:ok, reclasped} = AtRestClosure.operate(ordered, %{"action" => "reclasp"})
    assert {:error, _} = shift.(reclasped, other, -1)

    %{
      held: held_name,
      start: relations,
      firstOnly: first_only.relations,
      secondOnly: last_only.relations,
      both: ordered.relations,
      heldShiftRefused: true,
      orderedBothWays: true,
      reclaspFreezes: true
    }
  end)

assert {:error, _} = shift.(%{reference | hold: "toward"}, "from", -1)
assert {:error, _} = shift.(%{reference | relations: [0, 1, 24], hold: "toward"}, "from", 1)

assert {:error, _} =
         shift.(%{reference | relations: [0, 12, length(reference.native) - 1]}, "toward", 1)

signed = fn ordered ->
  Enum.map(ordered, fn [x, y, z] = point ->
    opposite = CardRelationings.point(point, "B")
    assert norm(sub(CardRelationings.native_point(opposite, "B"), point)) < 1.0e-12
    %{a: [x, y, z], b: opposite}
  end)
end

nine = NinthPerch.read()
two = CivicInstrument.source()["cross"]["paths"] |> hd() |> Enum.take(4)
assert CardThreshold.source()["seam"]["tenthCorner"] == nil

IO.puts(
  Jason.encode!(
    %{
      fourInheritedHereWedges: signed.(ProjectioningManifold.reliable()["here"]["corners"]),
      nativeDownwardMonitorFour: signed.(ProjectioningManifold.reliable()["monitor"]["corners"]),
      civicTwoCross: signed.(two),
      fittedNinthFlat: signed.(nine.readable.corners),
      localNinthHeld: hd(signed.([nine.origin])),
      nativeTenthCorner: nil,
      independentlyElectedClosureHolds: moves,
      sampleCount: length(reference.native),
      lowerEndCollisionAndUpperEndRefused: true
    },
    pretty: true
  )
)
