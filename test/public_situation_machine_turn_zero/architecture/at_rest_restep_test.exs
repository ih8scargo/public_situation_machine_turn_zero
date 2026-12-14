defmodule PublicSituationMachineTurnZero.Architecture.AtRestRestepTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, CardMotor}

  test "the Monitor sweep starts in the upper band and travels predominantly downward" do
    assert AtRestRestep.upper_sweep?([300, 60], [302, 120])
    refute AtRestRestep.upper_sweep?([300, 120], [302, 180])
    refute AtRestRestep.upper_sweep?([300, 60], [302, 91])
    refute AtRestRestep.upper_sweep?([300, 60], [302, 20])
    refute AtRestRestep.upper_sweep?([300, 60], [380, 120])
    refute AtRestRestep.upper_sweep?([300, 60], [302, 601])
    refute AtRestRestep.upper_sweep?([300, "60"], [302, 120])
  end

  test "AT REST has no material to acquire and refuses missing, stale and reciprocal locks" do
    cards = CardMotor.initial()
    refute AtRestRestep.synthetic?()
    assert %{prepared: nil, acquired: nil, token: nil} = AtRestRestep.read(cards, nil, nil)

    sweep = %{"token" => "current", "face" => "A", "from" => [300, 60], "toward" => [302, 120]}
    lock = %{token: "current", command: %{}}

    assert {:error, _} = AtRestRestep.sweep(nil, cards, nil, nil, sweep)
    assert {:error, _} = AtRestRestep.sweep(nil, cards, nil, lock, %{sweep | "token" => "stale"})
    assert {:error, _} = AtRestRestep.sweep(nil, cards, nil, lock, %{sweep | "face" => "B"})
    assert {:error, _} = AtRestRestep.sweep(nil, cards, nil, lock, sweep)
  end

  test "a historical material receipt retains its identity before Road filing existed" do
    cards =
      Map.put(CardMotor.initial(), "traversaling_purchase", %{
        "turns" => [
          %{
            "index" => 1,
            "aperture" => "historic-pocket",
            "reciprocalSuccession" => %{
              "material" => "earlier-material",
              "revision" => "earlier-draft"
            }
          }
        ]
      })

    assert %{acquired: %{turn: 1, material: "earlier-material", reservation: %{}}} =
             AtRestRestep.read(cards, nil, nil)
  end
end
