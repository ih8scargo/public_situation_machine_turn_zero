defmodule PublicSituationMachineTurnZero.Architecture.AtRestRestepTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, CardMotor, CardRelationings}

  test "ordered Bar comparison retains both signed Returns without electing even an equal plane" do
    corners = [[1, 0, -1], [5, 0, -1], [5, 4, -1], [1, 4, -1]]
    pair = %{corners: corners, prior: corners, station: 1, contacts: [%{delta: 0}, %{delta: 1}]}
    prepared = %{plane: %{"corners" => corners}, pocket: "ordinary", preceding: 2}

    assert %{comparison: nil, ordinary: nil, elected: nil, result: nil} =
             AtRestRestep.paired_line(pair, nil)

    equal = AtRestRestep.paired_line(pair, prepared)
    assert equal.ordered_stations == [1, 2]
    assert equal.comparison.ordered_equal
    assert equal.comparison.maximum == 0
    assert equal.charts["A"].reliable == equal.charts["A"].return
    assert equal.charts["B"].return == Enum.map(corners, &CardRelationings.point(&1, "B"))
    assert is_nil(equal.elected)
    assert is_nil(equal.result)

    moved = List.replace_at(corners, 1, [5, 0, -1 + 1.0e-12])
    adverse = AtRestRestep.paired_line(%{pair | corners: moved}, prepared)
    refute adverse.comparison.ordered_equal
    assert_in_delta adverse.comparison.maximum, 1.0e-12, 1.0e-15
    assert adverse.charts["A"].ordinary == corners
    assert adverse.charts["A"].candidate == moved
    assert adverse.charts["A"].return == corners
    assert adverse.refusal == equal.refusal
  end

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
