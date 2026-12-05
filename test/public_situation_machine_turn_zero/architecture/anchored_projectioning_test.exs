defmodule PublicSituationMachineTurnZero.Architecture.AnchoredProjectioningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    CardMotor,
    CardRelationings,
    CardThreshold,
    TraversalingPurchase
  }

  test "distinct apertures carry indexed ancestry, independently elected FROM and material extension" do
    [a, b] = CardThreshold.source()["pockets"]
    state = command(CardMotor.initial(), :ft, "originate_rooming", %{"name" => "HOME"})
    first = open(state, a["key"], 0)
    one = turn(first)
    assert one["anchored"]["fromFace"] == "A"
    assert one["anchored"]["index"] == [1, a["key"], [0, 0]]
    assert one["anchored"]["seven"]["humanFraction"] == nil
    assert one["anchored"]["seven"]["available"] > 0
    assert one["anchored"]["seven"]["reciprocalResidual"] < 1.0e-10
    assert turn(command(first, :tf, "regard", %{"delta" => 15})) == one

    nominated =
      command(first, :tf, "appoint_projection_from", %{"holding" => "test", "preceding" => 1})

    assert turn(nominated) == one
    assert nominated["needle_from"] == first["needle_from"]
    elected = command(nominated, :ft, "interpolate", %{"index" => 2})
    second = open(elected, b["key"], 1)
    two = turn(second)
    assert two["anchored"]["fromFace"] == "B"
    assert two["anchored"]["fromChart"] == nominated["projection_from"]["point"]
    assert two["anchored"]["preceding"] == one["anchored"]["index"]
    assert two["anchored"]["seven"]["humanFraction"] == 0.5
    assert two["anchored"]["calibrationing"]["credited"] > 0
    assert two["anchored"]["chartResidual"] < 1.0e-10
    assert two["seat"] == one["seat"]
    assert two["sacral"] == one["sacral"]

    furnished = command(second, :ft, "fashion", %{"text" => "G", "door" => "ROOMING/01"})
    extension = CardMotor.rooming_piece(furnished)["furnishing"]["extension"]
    assert extension["office"] == "YT TOWARD YT FROM HERE"
    assert extension["anchor"] == two["anchored"]["index"]
    assert turn(furnished) == two

    third = open(furnished, a["key"], 2)
    assert turn(third)["anchored"]["fromFace"] == "A"
    assert turn(third)["anchored"]["preceding"] == two["anchored"]["index"]
  end

  test "two added measures have a distinct success condition and credit uses signed inherited depth" do
    zero = AnchoredProjectioning.calibrationing([0, 0, 0])
    forward = AnchoredProjectioning.calibrationing([0, -0.25, 0])
    assert length(zero["additional"]) == 2
    assert length(zero["references"]) == 3
    refute zero["projectioningReference"] in zero["references"]
    assert zero["medium"] == 0.5
    assert_in_delta forward["available"], zero["available"] - 0.25, 1.0e-10
    assert forward["success"]
  end

  test "Tongue requires exact threshold and Cross Magnifying retains the material and TURN" do
    [a, _] = CardThreshold.source()["pockets"]
    state = command(CardMotor.initial(), :ft, "originate_rooming", %{"name" => "HERE"})
    state = open(state, a["key"], 0)
    assert {:error, _} = CardMotor.command(state, :ft, "threshold_yes", %{"holding" => "test"})

    state =
      state
      |> command(:ft, "particularize", %{"u" => 0, "v" => 0})
      |> command(:ft, "ready_threshold", %{})
      |> command(:ft, "threshold_yes", %{"holding" => "test"})

    witness = state["threshold_return"]
    assert witness["seat"] == CardRelationings.source()["seat"]
    assert witness["seatResidual"] < 1.0e-10
    assert witness["oneTenth"]["groundwardRefusal"]["margin"] == -0.15
    assert witness["engagement"] == nil

    assert {:error, _} =
             CardMotor.command(state, :ft, "regarding_cross", %{"action" => "magnify"})

    shifted =
      state
      |> command(:ft, "regarding_cross", %{"action" => "take"})
      |> command(:ft, "regarding_cross", %{"action" => "magnify"})

    assert CardMotor.view(shifted, "A").optics["regarding_cross"] == "FOUR"
    assert CardMotor.view(shifted, "B").optics["regarding_cross"] == nil
    assert turn(shifted) == turn(state)
    assert shifted["needle_from"] == state["needle_from"]
    released = command(shifted, :ft, "regarding_cross", %{"action" => "release"})
    assert CardMotor.view(released, "A").optics["regarding_cross"] == nil
  end

  defp open(state, key, preceding) do
    state
    |> command(:ft, "elect_pocket", %{"id" => key})
    |> command(:ft, "open_pocket", %{"id" => key, "preceding" => preceding, "holding" => "test"})
  end

  defp turn(state), do: state |> TraversalingPurchase.course() |> TraversalingPurchase.current()

  defp command(state, role, operation, params) do
    assert {:ok, next} = CardMotor.command(state, role, operation, params)
    next
  end
end
