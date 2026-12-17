defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeamAccountsTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.AtRestSeamAccounts

  test "missing historical operands and a shared local frame yield no paired seam account" do
    receiving = %{projection: %{}, frame: "saved receiver"}

    legacy = %{
      id: "private hailing",
      issuing: %{frame: "historical author", source: "private originating record"},
      receiving: receiving,
      purchase: %{kind: "line", boundary: []},
      reseating: %{issuing: %{}, receiving: %{facing: %{frame: receiving.frame}}}
    }

    assert AtRestSeamAccounts.read(legacy, nil) == nil

    current = %{legacy | issuing: %{projection: %{}, frame: receiving.frame}}
    assert AtRestSeamAccounts.read(current, nil) == nil
  end
end
