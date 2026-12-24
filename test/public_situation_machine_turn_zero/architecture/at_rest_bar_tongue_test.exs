defmodule PublicSituationMachineTurnZero.Architecture.AtRestBarTongueTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestRestep, CardMotor}

  test "the Bar path preserves the inherited Card, furnishing role and authored source gates" do
    cards = CardMotor.initial()
    assert AtRestRestep.tongue_source(cards, "personal") == nil

    selection = %{
      "holding" => "personal",
      "bar_selection" => %{
        "chart" => "B",
        "station" => "0",
        "owner_scope" => "scope",
        "face" => CardMotor.face(cards["ordinal"], "B")["id"],
        "source" => %{"phase" => "acquired", "turn" => 1}
      }
    }

    assert {:error, _} = CardMotor.command(cards, :ft, "select", selection)

    eligible_piece = Map.put(cards, "piece", %{"id" => "unregistered-piece"})
    assert {:error, _} = CardMotor.command(eligible_piece, :tf, "select", selection)
    assert {:error, _} = CardMotor.command(eligible_piece, :ft, "select", selection)
    assert eligible_piece["sequence"] == cards["sequence"]
  end
end
