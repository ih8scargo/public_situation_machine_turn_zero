defmodule PublicSituationMachineTurnZero.Architecture.TwentySixthSupplementalTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, FurnishingSurface, TheatreMotor}

  test "THROUGHBY evaluates only after a directed finite encounter on the appointed TURN" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

    text = "Synthetic current material"
    {:ok, cards} = FurnishingSurface.ordinary_draft(cards, %{"text" => text, "turn" => "0"})

    rule = %{
      "count" => 2,
      "predicate" => "seated",
      "branch" => "through",
      "effect" => "unbutton",
      "revision" => FurnishingSurface.digest(text)
    }

    assert {:ok, appointed, _,
            %{"throughby" => "withheld before presence", "result" => nil, "ground" => nil}} =
             TheatreMotor.appoint_station(cards, rule)

    tail = %{
      "incidence" => %{"forwardInsideSection" => true, "intersection" => [3, 1.63, -2]},
      "neighborDepths" => [-0.35, 0.35],
      "address" => ["synthetic", "tail"]
    }

    stage = %{"from" => %{"from" => 0}, "horn" => %{"tail" => tail}}
    staged = Map.put(appointed, "seventh_staging", stage)

    assert %{
             "throughby" => "evaluated THROUGHBY presence",
             "result" => "unbutton",
             "materialCourse" => ["synthetic", "tail"]
           } = TheatreMotor.stationary_rule(staged)

    stale = put_in(staged, ["seventh_staging", "from", "from"], 1)

    assert %{"throughby" => "withheld before presence", "result" => nil, "ground" => nil} =
             TheatreMotor.stationary_rule(stale)
  end
end
