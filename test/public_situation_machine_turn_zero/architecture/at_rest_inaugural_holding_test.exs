defmodule PublicSituationMachineTurnZero.Architecture.AtRestInauguralHoldingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestInauguralHolding,
    AtRestNativeIII,
    AtRestStagePlate,
    CardMotor,
    CardRelationings,
    SeatEqualization
  }

  test "one accepted touch records both supported inaugural offices with the original input" do
    cards = CardMotor.initial()
    screen = AtRestStagePlate.first_touch_monitor()
    origin = screen.faces["A"].origin
    [x, y, z] = origin

    params = %{
      "holding" => "own",
      "firstTouchInput" => %{
        "mode" => "pointer",
        "viewport" => [0.5, 0.5],
        "origin" => [x, y, z + 1],
        "ray" => [0, 0, -1],
        "monitor" => screen.source
      }
    }

    assert {:ok, seated} = CardMotor.command(cards, :ft, "inaugural_seat", params)

    touch = get_in(seated, ~w(inaugural_coming_aboard firstTouch))

    %{"occasion" => at, "holding" => "own", "pair" => [seat, bar], "screen" => presentation} =
      touch["inauguralRegistrations"]

    assert at == touch["occasion"]
    assert seat["seat"]["A"] == SeatEqualization.read(seated)["seat"]
    assert seat["status"] == "registered"
    assert bar["letter"] == "I"
    assert bar["status"] == "prepared-reference"
    assert bar["authoredOccurrence"] == nil
    assert bar["fittedContact"] == nil
    assert presentation["presentedPoint"]["A"] == origin
    assert presentation["presentedPoint"]["B"] == CardRelationings.point(origin, "B")
    assert presentation["physicalFinger"] == nil
    assert {:error, _} = CardMotor.command(seated, :ft, "inaugural_seat", params)

    assert {:ok, later} =
             CardMotor.command(seated, :ft, "inaugural_within", %{
               "holding" => "own",
               "direction" => 1
             })

    assert get_in(later, ~w(inaugural_coming_aboard firstTouch)) == touch
    assert SeatEqualization.read(later)["turn"] == 0
  end

  test "preview distinguishes holding, Purchase, SQUEEZE and release without changing the receipt" do
    assert {:ok, cards} =
             CardMotor.command(CardMotor.initial(), :ft, "inaugural_seat", %{"holding" => "own"})

    local = AtRestNativeIII.initial()
    reading = AtRestNativeIII.read(cards, local, "owner").inaugural_holding
    assert reading.mark.tip
    assert reading.actual_mark == nil
    assert length(reading.prospective_pockets) == 2
    assert reading.registration["screen"]["presentedPoint"] == nil

    packet = %{"occasion" => reading.occasion}

    step = fn state, op ->
      AtRestInauguralHolding.operate(
        cards,
        state,
        "owner",
        "own",
        Map.put(packet, "operation", op)
      )
    end

    assert {:error, _} = step.(local, "squeeze-here")
    assert {:ok, held} = step.(local, "hold")
    assert {:error, _} = step.(held, "hold")
    assert {:ok, squeezed} = step.(held, "squeeze-here")

    assert AtRestNativeIII.read(cards, squeezed, "owner").inaugural_holding.hand == %{
             phase: :held,
             choice: "here"
           }

    assert AtRestNativeIII.read(cards, squeezed, "other").inaugural_holding.hand == %{
             phase: :idle,
             choice: nil
           }

    assert {:ok, selected} = step.(squeezed, "purchase")
    assert {:ok, released} = step.(selected, "release")
    assert {:ok, renewed} = step.(released, "hold")
    assert {:ok, withheld} = step.(renewed, "withhold")
    last = AtRestNativeIII.read(cards, withheld, "owner").inaugural_holding
    assert last.registration == reading.registration
    assert last.turn == 0
    assert last.authored_issuing == nil
    assert last.hand == %{phase: :withheld, choice: nil}

    assert {:error, _} =
             AtRestInauguralHolding.operate(
               cards,
               selected,
               "owner",
               "foreign",
               Map.put(packet, "operation", "release")
             )
  end
end
