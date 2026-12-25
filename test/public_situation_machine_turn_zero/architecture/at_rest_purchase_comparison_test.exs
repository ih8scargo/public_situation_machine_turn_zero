defmodule PublicSituationMachineTurnZero.Architecture.AtRestPurchaseComparisonTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNeedlePurchases,
    AtRestPurchaseComparison,
    CardMotor
  }

  test "each filed chart preserves a distinct finite comparison and its signed origin" do
    for chart <- ~w(A B), ordinal <- 0..9 do
      profile =
        AtRestNeedlePurchases.profile(%{CardMotor.initial() | "ordinal" => ordinal}, chart)

      read = AtRestPurchaseComparison.read(profile, "fixture")
      assert [first, second] = read.points
      refute first.face == second.face
      refute first.point == second.point
      refute read.center == first.point
      assert read.source_chart == chart
      assert read.inherited_half.developed == 0.5
      assert is_nil(read.acquired)
    end
  end

  test "rejects a deformed fourth corner, repeated point and reversed source order" do
    profile = AtRestNeedlePurchases.profile(CardMotor.initial(), "A")
    [face, other] = profile.faces
    [a, b, c, _] = face.native_corners
    malformed = %{profile | faces: [%{face | native_corners: [a, b, c, c]}, other]}
    assert AtRestPurchaseComparison.read(malformed, "fixture").phase == "HELD"

    [first, second] = profile.finite_pair.contacts

    for contacts <- [[first, first], [second, first]] do
      erroneous = put_in(profile, [:finite_pair, :contacts], contacts)
      assert AtRestPurchaseComparison.read(erroneous, "fixture").phase == "HELD"
    end
  end
end
