defmodule PublicSituationMachineTurnZero.Architecture.TwentySixthSupplementalTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    SensoryRegarding,
    TheatreMotor
  }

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

  test "a same-text File substitution withdraws the existing Lanterning result and UN-BUTTONING" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "synthetic"})

    text = "Synthetic signed File material"
    digest = FurnishingSurface.digest(text)
    file = %{"descriptor" => %{"id" => "file", "revision" => "first"}, "path" => ["folder"]}
    draft = %{"text" => text, "turn" => "0", "draft_source" => file}
    {:ok, authored} = FurnishingSurface.ordinary_draft(cards, draft)

    rule = %{
      "count" => 1,
      "predicate" => "seated",
      "effect" => "unbutton",
      "revision" => digest
    }

    assert {:ok, appointed, _, %{"result" => "unbutton", "fileBinding" => binding}} =
             TheatreMotor.appoint_station(authored, rule)

    assert is_binary(binding)
    assert %{"result" => "unbutton"} = TheatreMotor.stationary_rule(appointed)

    assert {:ok, _} =
             CardMotor.command(appointed, :ft, "ordinary_unbutton", %{
               "turn" => "0",
               "digest" => digest
             })

    substitute = put_in(file, ["descriptor", "revision"], "second")

    assert {:ok, changed} =
             FurnishingSurface.ordinary_draft(appointed, %{draft | "draft_source" => substitute})

    assert FurnishingSurface.ordinary_proposal(changed)["draftDigest"] == digest

    assert is_nil(TheatreMotor.stationary_rule(changed))

    assert {:error, _} =
             CardMotor.command(changed, :ft, "ordinary_unbutton", %{
               "turn" => "0",
               "digest" => digest
             })

    assert {:error, _} =
             SensoryRegarding.attention(changed, %{"target" => "staged", "revision" => digest})

    retained = %{"selected" => %{"target" => "first"}, "targets" => %{"first" => %{}}}
    changed = put_in(changed, ["theatre_standing", "sensory_attention"], retained)

    assert {:ok, renewed, _, %{"result" => "unbutton", "fileBinding" => refreshed}} =
             TheatreMotor.appoint_station(changed, rule)

    refute refreshed == binding

    assert get_in(renewed, ["theatre_standing", "sensory_attention"]) ==
             Map.delete(retained, "selected")
  end
end
