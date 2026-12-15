defmodule PublicSituationMachineTurnZero.Architecture.EnFurnishingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{Bearingings, EnFurnishing}

  test "the Folder resolves the original signed Guide, U and scoped comparisons" do
    reference = EnFurnishing.reference()
    assert reference.guide.a == Bearingings.zeroeth("A")
    assert reference.guide.b == Bearingings.zeroeth("B")
    [x, y, z] = reference.guide.u_pivot.a
    assert [x, z] == [3.0, -1.0]
    assert_in_delta y, 1.1, 1.0e-9
    assert reference.guide.u.id == "inscription-letter-13"
    assert reference.celestial.ephemeris.engine =~ "2.1.19"
    assert Enum.any?(reference.resources, &(&1.id == "manifold-3d" and &1.version == "3.5.5"))
    assert reference.cartridge.mounted_receiver == nil
    assert length(reference.cards) == 10
    assert Enum.count(reference.cards, &(&1.status == "unchanged")) == 7
    assert [%{id: "guide", paths: [_]}, %{id: "wedging", paths: [_, _]}] = reference.overlays
    refute Map.has_key?(reference.celestial, :placement)
  end
end
