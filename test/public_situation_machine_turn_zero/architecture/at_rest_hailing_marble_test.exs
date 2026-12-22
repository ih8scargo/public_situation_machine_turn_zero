defmodule PublicSituationMachineTurnZero.Architecture.AtRestHailingMarbleTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHailingMarble,
    AtRestScene,
    CardMotor,
    CardRelationings
  }

  setup_all do
    %{sources: Map.new(AtRestScene.read().things, &{&1.id, &1}), cards: CardMotor.initial()}
  end

  test "adds signed FIVE and inherited Elevator only to the authorized metadata", context do
    reply = %{
      metadata: %{purpose: "harbor-regard", pocket: "prepared-one"},
      visitor: %{chart: "B"}
    }

    presented = AtRestHailingMarble.present("metadata", reply, context.cards, context.sources)
    assert Map.delete(presented, :marble) == reply
    assert presented.marble.receiving_chart == "B"
    assert presented.marble.wharf.locality == "ENCOUNTERINGMENTING Wharf"
    %{"A" => a, "B" => b} = presented.marble.charts
    assert CardRelationings.point(a.fifth, "B") == b.fifth
    assert Enum.map(a.stations, & &1.index) == Enum.to_list(0..16)

    assert Enum.map(a.stations, &CardRelationings.point(&1.point, "B")) ==
             Enum.map(b.stations, & &1.point)

    assert a.installed_join == nil and b.installed_join == nil
  end

  test "leaves refusals, previews, stored responses and other exchanges untouched", context do
    reply = %{metadata: %{purpose: "harbor-regard"}, visitor: %{chart: "A"}}

    for {action, result} <- [
          {"metadata", %{refusal: "unavailable"}},
          {"metadata", %{preview: reply.metadata}},
          {"metadata", Map.put(reply, :hailingReceived, true)},
          {"metadata", %{receipt: %{}}},
          {"metadata", %{phase: %{office: "new-aperture"}}},
          {"outcome", reply},
          {"respond", reply}
        ] do
      assert AtRestHailingMarble.present(action, result, context.cards, context.sources) == result
    end
  end
end
