defmodule PublicSituationMachineTurnZero.Architecture.AtRestPreReferenceTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{AtRestPreReference, CardMotor}

  @trace %{
    file: %{"id" => "specimen", "revision" => "r"},
    owner_scope: "fixture",
    holding_revision: 1,
    term: nil,
    turn: 0
  }

  test "detents preserve the source P and the two prospective placements leave actual parent unset" do
    read = AtRestPreReference.read(CardMotor.initial(), @trace, "ROOMING/01", "fixture", "A")
    assert read.head_tail.tail == [0.0375, -0.020, 0]
    assert Enum.map(read.head_tail.samples, & &1.fraction) == [0, 0.5, 1]
    assert_in_delta List.last(read.head_tail.samples).bisector, 22.5, 1.0e-9
    assert read.arrangements.alongside.antecedent == nil
    assert read.arrangements.alongside.proposed_parent == nil
    assert read.arrangements.within.parent == nil
    assert read.arrangements.within.proposed_parent == hd(read.arrangements.addresses)
    assert read.arrangements.within.directed_preview == nil
    assert read.sights.supported_join == nil
  end

  test "B-first /05 retains its directed refusal without inheriting /01's opening" do
    read = AtRestPreReference.read(CardMotor.initial(), @trace, "ROOMING/05", "fixture", "B")
    assert read.arrangements.within.first_missing =~ "own directed FIRST"
    assert read.arrangements.within.directed_preview == nil
    assert read.arrangements.pair.support == nil
    assert read.arrangements.pair.inverse == Enum.reverse(read.arrangements.pair.forward)
    assert_in_delta read.arrangements.pair.centers, 1.728035085, 1.0e-9
  end
end
