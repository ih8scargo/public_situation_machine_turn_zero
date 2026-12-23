defmodule PublicSituationMachineTurnZero.Architecture.AtRestHailingMarbleTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHailingMarble,
    AtRestScene,
    CardMotor,
    CardRelationings,
    ReceivedHailing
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

  test "binds the offered join only from the registered receiving review", context do
    geometry_a = %{from_five: [1, 2, 3], own_two: [2, 1, 3]}
    geometry_b = %{from_five: [4, 8.02, -1.6], own_two: [5, 8.02, -0.6]}
    scope = "projected Hailing FOR Regarding"

    reply = %{
      metadata: %{purpose: "harbor-regard"},
      visitor: %{chart: "B"},
      review: %{
        projected_hailing: %{
          registration: "current",
          scope: scope,
          charts: %{"A" => geometry_a, "B" => geometry_b}
        }
      }
    }

    shown = AtRestHailingMarble.present("metadata", reply, context.cards, context.sources)

    assert shown.marble.charts["A"].installed_join ==
             %{registration: "current", scope: scope, geometry: geometry_a}

    assert shown.marble.charts["B"].installed_join.geometry == geometry_b
  end

  test "finite following requires a common forward interior cut from all three rays" do
    screen = [[-1, -1, 0], [1, -1, 0], [1, 1, 0], [-1, 1, 0]]
    furnished = %{origin: [0, 0, -1], direction: [0, 0, 1]}
    eye = %{origin: [0, 0, -2], direction: [0, 0, 1]}
    light = %{origin: [0.5, 0, -1], direction: [-0.5, 0, 1]}

    assert %{common_forward_point: [0.0, 0.0, 0.0], cuts: cuts} =
             ReceivedHailing.finite_following(screen, furnished, %{"eye" => eye, "light" => light})

    assert cuts.own_ray.return_to_origin == [[0.0, 0.0, 0.0], eye.origin]

    for {changed, reason} <- [
          {%{eye | direction: [0, 0, -1]}, "behind or at origin"},
          {%{eye | direction: [1, 0, 0]}, "parallel"},
          {%{eye | direction: [0, 0, 0]}, "stopped"},
          {%{eye | origin: [2, 0, -2]}, "outside finite Screen"},
          {%{eye | origin: [0.5, 0, -2]}, "forward interior"}
        ] do
      reading =
        ReceivedHailing.finite_following(screen, furnished, %{"eye" => changed, "light" => light})

      assert reading.cuts.own_ray.standing == reason
      assert reading.common_forward_point == nil
    end
  end
end
