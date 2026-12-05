defmodule PublicSituationMachineTurnZero.Architecture.SheetAugmentationTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardThreshold, SheetAugmentation}

  test "a signed bounded Sheet carries finite stock and rejects a changed or duplicate return" do
    [first, second] = CardThreshold.source()["pockets"]

    initial =
      CardMotor.initial()
      |> Map.put("developed_pretend", true)
      |> run("originate_rooming", %{"name" => "Test", "door" => "ROOMING/01"})
      |> run("take_seat", %{})

    inherited =
      Enum.reduce(0..8, initial, fn i, cards ->
        pocket = if rem(i, 2) == 0, do: first, else: second

        cards
        |> run("puff_seat", %{})
        |> run("elect_pocket", %{"id" => pocket["key"]})
        |> run("open_pocket", %{"id" => pocket["key"], "preceding" => i})
      end)

    authored =
      inherited
      |> run("sheet_appoint", %{})
      |> run("theatre_elect", %{"u" => "0.08", "v" => "-0.04", "index" => 2})
      |> run("sheet_panel", %{"index" => 1})
      |> run("sheet_fashion", %{
        "prior" => "",
        "width" => "1",
        "length" => "0.8",
        "thickness" => "0.02",
        "out" => "0.12",
        "up" => "0.23",
        "across" => "-0.25",
        "pair" => "out-up",
        "color" => "#32ffaa"
      })

    sheet = SheetAugmentation.current(authored)
    assert sheet["turn"] == 9
    assert sheet["panel"]["index"] == 1
    assert length(SheetAugmentation.wedges("A")) == 3
    assert sheet["election"]["address"] == [0.08, -0.04]
    assert sheet["dimensions"] == [1.0, 0.8, 0.02]
    assert sheet["directionSource"] == CardThreshold.source()["direction"]
    [origin, out_end | _] = sheet["ordered"]["out-up"]

    assert_in_delta Enum.at(out_end, 1) - Enum.at(origin, 1),
                    0.12 * Enum.at(sheet["directionSource"]["out"]["bearing"], 1),
                    1.0e-10

    assert sheet["ordered"]["out-up"] != sheet["ordered"]["up-out"]
    assert authored["traversaling_purchase"] == inherited["traversaling_purchase"]

    assert {:error, :geometry_changed} =
             SheetAugmentation.compare(
               sheet["vertices"],
               List.duplicate(hd(sheet["vertices"]), 8)
             )

    assert {:error, _} =
             CardMotor.command(authored, :tf, "sheet_return", %{
               "holding" => "test",
               "id" => sheet["id"]
             })

    result =
      run(authored, "sheet_return", %{
        "id" => sheet["id"],
        "formats" => %{"glb" => sheet["vertices"], "gltf" => Enum.reverse(sheet["vertices"])}
      })

    assert SheetAugmentation.current(result)["exchange"]["glb"] == 0.0
  end

  defp run(cards, operation, data) do
    assert {:ok, next} =
             CardMotor.command(cards, :ft, operation, Map.put(data, "holding", "test"))

    next
  end
end
