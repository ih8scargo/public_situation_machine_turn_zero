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

      occurrence = %{role: "fixture FIVE", reference: "ordinary-receipt", turn: 0}
      read = AtRestPurchaseComparison.read(profile, "fixture", occurrence)
      assert [first, second] = read.points
      refute first.face == second.face
      refute first.point == second.point
      refute read.center == first.point
      assert read.source_chart == chart
      assert read.inherited_half.developed == 0.5
      assert is_nil(read.acquired)
      assert read.refusal =~ "PITTONING"
      assert read.workshop.occurrence == occurrence
      assert is_nil(read.workshop.appointed_point)

      for line <- read.workshop.lines do
        filed_face = Enum.find(profile.faces, &(&1.id == line.face))

        assert [line.from, line.toward] ==
                 Enum.map(line.edge, &Enum.at(filed_face.native_corners, &1))

        assert line.parameter == [0, 1]
      end

      assert Enum.map(read.workshop.lines, & &1.edge) ==
               if(chart == "A", do: [[0, 1], [0, 1]], else: [[0, 1], [1, 2]])

      other =
        AtRestPurchaseComparison.read(profile, "fixture", %{occurrence | reference: "other"})

      refute read.workshop.revision == other.workshop.revision
    end
  end

  test "rejects a deformed fourth corner, repeated point and reversed source order" do
    profile = AtRestNeedlePurchases.profile(CardMotor.initial(), "A")
    [face, other] = profile.faces
    [a, b, c, _] = face.native_corners
    d = List.last(face.native_corners)

    for corners <- [[a, b, c, c], [a, c, b, d]] do
      malformed = %{profile | faces: [%{face | native_corners: corners}, other]}
      assert AtRestPurchaseComparison.read(malformed, "fixture").phase == "HELD"
    end

    [first, second] = profile.finite_pair.contacts

    for contacts <- [[first, first], [second, first]] do
      erroneous = put_in(profile, [:finite_pair, :contacts], contacts)
      assert AtRestPurchaseComparison.read(erroneous, "fixture").phase == "HELD"
    end
  end
end
