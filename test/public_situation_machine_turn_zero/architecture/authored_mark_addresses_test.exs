defmodule PublicSituationMachineTurnZero.Architecture.AuthoredMarkAddressesTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.AuthoredMarkAddresses

  test "accepted slots distinguish revision, occurrence identity, order and extent" do
    source = %{"path" => ["garden"]}
    region = %{"pocket" => "signed"}
    first = AuthoredMarkAddresses.revise("a é\n ", nil, region, source)
    assert Enum.map(first["marks"], & &1["mark"]) == ["a", " ", "é", "\n", " "]
    assert first["count"] == 5
    assert AuthoredMarkAddresses.revise("a é\n ", first, region, source) == first

    replacement = AuthoredMarkAddresses.revise("b é\n ", first, region, source)
    assert replacement["count"] == first["count"]
    refute replacement["revision"] == first["revision"]
    assert Enum.drop(replacement["marks"], 1) == Enum.drop(first["marks"], 1)
    inserted = AuthoredMarkAddresses.revise("zb é\n ", replacement, region, source)
    assert inserted["count"] == 6
    assert Enum.at(inserted["marks"], 1)["identity"] == hd(replacement["marks"])["identity"]

    deleted = AuthoredMarkAddresses.revise("b é\n ", inserted, region, source)
    assert deleted == replacement

    bound = AuthoredMarkAddresses.bind(deleted, %{"interval" => [0, 0.5]}, %{"turn" => 3})
    assert bound["reservedMarkAddresses"] == [1, 2, 3, 4, 5]
    assert bound["road"]["interval"] == [0, 0.5]
    assert bound["priorMaterial"] == %{"turn" => 3}
    assert bound["extentPerMark"] == nil
    assert bound["markDerivedExtent"] == nil
  end
end
