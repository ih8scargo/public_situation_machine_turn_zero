defmodule PublicSituationMachineTurnZero.SeventeenthBRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.SeventeenthBRegarding, as: Regarding
  alias PublicSituationMachineTurnZero.Grounding.Operation

  @now ~U[2026-12-03 19:00:00Z]
  @reference %{
    "operativeFoot" => "left",
    "u" => "0.12",
    "v" => "-0.21",
    "scissor" => "0.3",
    "bias" => "0.1",
    "lanterning" => "Little ROUNDING Footing /12"
  }

  test "the common prepared chart is deterministic and supplies neither appointment nor receipt" do
    ready = Operation.readback(Operation.initial(), 0)
    assert {:ok, card} = Regarding.resolve(ready, "table")

    assert %{
             "subject" => "table",
             "basis" => "prepared",
             "address" => "17b:table:" <> _,
             "groundward" => nil,
             "reference" => nil,
             "scope" => nil,
             "receipt" => nil,
             "authority" => "read-only Regarding Standing"
           } = card

    assert {:ok, ^card} = Regarding.resolve(ready, "table", "prepared", card["address"])

    assert {:error, :regarding_address} =
             Regarding.resolve(ready, "table-camera", "prepared", card["address"])

    assert {:error, :regarding_subject} = Regarding.resolve(ready, "forged-table")
    assert {:error, :regarding_basis} = Regarding.resolve(ready, "table", "prepared-substitution")
    assert {:error, :regarding_unavailable} = Regarding.resolve(nil, "table")
    assert ready == Operation.readback(Operation.initial(), 0)
  end

  test "explicit re-referencing preserves an earlier address and exact signed File basis" do
    ground = from_file()
    first = appoint(ground, 3, @reference)
    read_first = Operation.readback(first, 4)
    assert {:ok, card} = Regarding.resolve(read_first, "here-here")
    assert card["basis"] == read_first["particularReference"]["id"]
    assert card["groundward"] == read_first["pittoning"]
    assert card["reference"]["anchor"] == [3.12, 2.19, -1]
    assert card["reference"]["file"] == card["groundward"]["file"]

    second = appoint(first, 4, %{@reference | "v" => "0.18", "operativeFoot" => "right"})
    read_second = Operation.readback(second, 5)
    assert {:ok, new} = Regarding.resolve(read_second, "here-here")
    assert new["address"] != card["address"]
    assert new["reference"]["predecessor"] == card["basis"]
    assert new["groundward"] == card["groundward"]

    assert {:ok, ^card} =
             Regarding.resolve(read_second, "here-here", card["basis"], card["address"])

    assert {:error, :regarding_address} =
             Regarding.resolve(read_second, "here-here", card["basis"], new["address"])

    assert read_second == Operation.readback(second, 5)
  end

  test "a later PITTONING and a separate lane cannot substitute for the earlier origin" do
    ground = from_file()
    first = appoint(ground, 3, @reference)
    assert {:ok, card} = Regarding.resolve(Operation.readback(first, 4), "hip-reference")

    later =
      advance(first, "appoint_pittoning", 4, %{
        "file" => "garden-notes",
        "bearing" => "OVER ACROSS"
      })

    later_reading = Operation.readback(later, 5)
    assert {:ok, other} = Regarding.resolve(later_reading, "hip-reference")
    assert other["reference"] == nil
    assert other["basis"] == later_reading["pittoning"]["id"]
    assert other["groundward"] != card["groundward"]

    assert {:ok, ^card} =
             Regarding.resolve(later_reading, "hip-reference", card["basis"], card["address"])

    elsewhere = advance(later, "ground", 5, %{"scope" => "work"})

    assert {:error, :regarding_basis} =
             Regarding.resolve(
               Operation.readback(elsewhere, 6),
               "hip-reference",
               card["basis"],
               card["address"]
             )

    returned = advance(elsewhere, "ground", 6, %{"scope" => "personal"})

    assert {:ok, ^card} =
             Regarding.resolve(
               Operation.readback(returned, 7),
               "hip-reference",
               card["basis"],
               card["address"]
             )
  end

  defp from_file do
    Operation.initial()
    |> advance("ground", 0, %{"scope" => "personal"})
    |> advance("navigate", 1, %{"folder" => "garden"})
    |> advance("appoint_pittoning", 2, %{"file" => "garden-notes", "bearing" => "XT TOWARD YT"})
  end

  defp appoint(state, revision, fields) do
    root = Operation.readback(state, revision)["pittoning"]["id"]
    advance(state, "appoint_reference", revision, Map.put(fields, "pittoning", root))
  end

  defp advance(state, action, revision, fields) do
    command = Map.merge(fields, %{"action" => action, "expected" => revision})
    {:ok, next} = Operation.advance(state, command, @now)
    next
  end
end
