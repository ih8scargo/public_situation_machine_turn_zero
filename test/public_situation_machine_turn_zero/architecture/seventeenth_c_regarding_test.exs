defmodule PublicSituationMachineTurnZero.SeventeenthCRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.SeventeenthBRegarding, as: Regarding
  alias PublicSituationMachineTurnZero.Grounding.Operation

  @standing_table "17b:table:bb5dbb221971a8a43398fbd2672ba7b86e1c675d270c808afbc6af4915cc2f89"

  test "the new passage has exact independent addresses alongside retained Seventeenth B" do
    grounding = Operation.readback(Operation.initial(), 0)

    assert {:ok, %{"address" => @standing_table}} =
             Regarding.resolve(grounding, "table", "prepared", @standing_table)

    assert {:ok,
            %{
              "address" => "17c:material-throughing:" <> _ = address,
              "groundward" => nil,
              "receipt" => nil
            } = passage} = Regarding.resolve(grounding, "material-throughing")

    assert {:ok, ^passage} =
             Regarding.resolve(grounding, "material-throughing", "prepared", address)

    assert {:error, :regarding_address} =
             Regarding.resolve(grounding, "material-throughing", "prepared", @standing_table)

    assert {:error, :regarding_address} =
             Regarding.resolve(grounding, "c-quarter-region", "prepared", address)

    assert {:error, :regarding_basis} =
             Regarding.resolve(grounding, "material-throughing", "another-purchase", address)

    assert grounding == Operation.readback(Operation.initial(), 0)
  end
end
