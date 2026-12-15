defmodule PublicSituationMachineTurnZero.Architecture.EnFurnishingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{Bearingings, EnFurnishing}

  test "the Folder resolves the original signed Guide, U and scoped comparisons" do
    reference = EnFurnishing.reference()
    assert reference.guide.a == Bearingings.zeroeth("A")
    assert reference.guide.b == Bearingings.zeroeth("B")
    assert reference.guide.u.id == "inscription-letter-13"
    assert reference.celestial.ephemeris == nil
    assert reference.cartridge.mounted_receiver == nil
    assert length(reference.cards) == 10
    assert Enum.count(reference.cards, &(&1.status == "unchanged")) == 7
    assert [%{id: "guide", paths: [_]}, %{id: "wedging", paths: [_, _]}] = reference.overlays
    refute Map.has_key?(reference.celestial, :placement)
  end
end
